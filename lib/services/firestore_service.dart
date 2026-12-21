import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/client_model.dart';
import '../models/client_notification.dart';
import '../models/payment_confirmation.dart';
import '../models/payment_record.dart';
import 'notification_history_pager.dart';
import 'bike_service.dart';
import '../models/bike.dart';

class DuplicateClientUsernameException implements Exception {
  @override
  String toString() => 'A client with this username already exists.';
}

class PaymentDateChangedException implements Exception {
  @override
  String toString() =>
      'The next payment date has changed. Please review it before confirming again.';
}

class PaymentAlreadyRecordedException extends PaymentDateChangedException {
  @override
  String toString() => 'Payment for this month has already been recorded.';
}

class PaymentConfirmationUncertainException implements Exception {
  @override
  String toString() =>
      'Could not verify the payment confirmation. Check your connection and review the payment date before retrying.';
}

class PaymentHistoryPage {
  final List<PaymentRecord> records;
  final DocumentSnapshot<Map<String, dynamic>>? cursor;
  final bool hasMore;

  const PaymentHistoryPage({required this.records, this.cursor, this.hasMore = false});
}

/// All Firestore reads/writes go through here, so screens never touch
/// FirebaseFirestore directly. Makes it trivial to change collection
/// names or add caching later without hunting through every screen.
class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _clients => _db.collection('clients');
  CollectionReference<Map<String, dynamic>> get _admins => _db.collection('admins');
  CollectionReference<Map<String, dynamic>> get _payments => _db.collection('payments');

  BikeService get bikes => BikeService(_db);

  // ---------- Admin login ----------
  Future<bool> checkAdminCredentials(String username, String password) async {
    final query = await _admins
        .where('username', isEqualTo: username)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  // ---------- Clients ----------
  Stream<List<ClientModel>> watchClients() {
    return _clients.snapshots().map((snap) {
      final clients = snap.docs.map(ClientModel.fromDoc).toList();
      clients.sort((a, b) => (b.createdAt?.millisecondsSinceEpoch ?? 0)
          .compareTo(a.createdAt?.millisecondsSinceEpoch ?? 0));
      return clients;
    });
  }

  Future<ClientModel?> getClient(String id) async {
    final doc = await _clients.doc(id).get();
    if (!doc.exists) return null;
    return ClientModel.fromDoc(doc);
  }

  Future<bool> usernameExists(String username) async {
    final query = await _clients
        .where('username', isEqualTo: username)
        .limit(1)
        .get(const GetOptions(source: Source.server));
    return query.docs.isNotEmpty;
  }

  static String? validateUsername(String? value) {
    final username = (value ?? '').trim().toLowerCase();
    if (username.isEmpty) return 'Required';
    if (username.contains(RegExp(r'[/\r\n]'))) {
      return 'Username cannot contain / or line breaks.';
    }
    if (username == '.' || username == '..') {
      return 'Username cannot be . or ..';
    }
    if (RegExp(r'^__.*__$').hasMatch(username)) {
      return 'Usernames of the form __name__ are reserved.';
    }
    // The username is also a folder name in Firebase Storage. Leave room
    // for the clients/ prefix and document filenames in Storage paths.
    if (utf8.encode(username).length > 500) {
      return 'Username is too long (maximum 500 UTF-8 bytes).';
    }
    return null;
  }

  /// Creates a client using their normalized username as the document ID.
  /// The username field is retained for compatibility with existing logins.
  Future<void> createClient({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    final validationError = validateUsername(normalizedUsername);
    if (validationError != null) {
      throw ArgumentError(validationError);
    }

    // Check legacy accounts, which may have an auto-generated document ID.
    if (await usernameExists(normalizedUsername)) {
      throw DuplicateClientUsernameException();
    }

    final clientRef = _clients.doc(normalizedUsername);
    // A transaction prevents two simultaneous creations from overwriting
    // an existing account at the same document path.
    await _db.runTransaction((transaction) async {
      final existing = await transaction.get(clientRef);
      if (existing.exists) {
        throw DuplicateClientUsernameException();
      }

      transaction.set(clientRef, {
        'username': normalizedUsername,
        'password': password,
        'fullName': '',
        'phone': '',
        'bikeNumber': '',
        'battery1': '',
        'battery2': '',
        'rentalAmount': '',
        'showRentalAmount': false,
        'referrerName': '',
        'referrerPhone': '',
        'address': '',
        'nextPaymentDate': null,
        'status': 'pendingInfo',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> updateClient(String id, Map<String, dynamic> fields) async {
    await _clients.doc(id).update(fields);
  }

  Future<void> setStatus(String id, ClientStatus status) async {
    await _clients.doc(id).update({'status': statusToString(status)});
  }

  /// Confirms only the version of the client's information that was reviewed.
  Future<bool> confirmClient(String id, DateTime? reviewedInfoUpdatedAt) async {
    final ref = _clients.doc(id);
    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) return false;
      final client = ClientModel.fromDoc(snapshot);
      if (client.status != ClientStatus.pendingConfirmation ||
          client.infoUpdatedAt != reviewedInfoUpdatedAt) {
        return false;
      }
      transaction.update(ref, {'status': statusToString(ClientStatus.active)});
      return true;
    });
  }

  Future<void> deleteClient(String id) async {
    await _db.runTransaction((tx) async {
      final clientRef = _clients.doc(id);
      final client = await tx.get(clientRef);
      if (!client.exists) return;
      final bikeId = BikeService.normalizeId(client.data()!['bikeNumber'] as String? ?? '');
      final bikeRef = BikeService.validateId(bikeId) == null ? _db.collection('bikes').doc(bikeId) : null;
      final bike = bikeRef == null ? null : await tx.get(bikeRef);
      if (bike != null && bike.exists && Bike.normalizeStatus(bike.data()!['status'] as String?) == 'rented') {
        // Require an explicit inspection before reassigning a deleted client's bike.
        tx.update(bikeRef!, {'status': 'unavailable', 'updatedAt': FieldValue.serverTimestamp()});
      }
      tx.delete(clientRef);
    });
  }

  // ---------- Monthly rental payment ----------
  Future<PaymentConfirmationResult> confirmPayment(
    String clientId, DateTime expectedPaymentDate,
  ) async {
    final clientRef = _clients.doc(clientId);
    final notificationRef = clientRef.collection('notifications').doc();
    final billingMonth = PaymentRecord.monthKey(expectedPaymentDate);
    final paymentRef = _payments.doc('${clientId}_$billingMonth');
    PaymentConfirmationResult? prepared;

    try {
      return await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(clientRef);
        if (!snapshot.exists) throw StateError('Client account no longer exists.');
        final client = ClientModel.fromDoc(snapshot);
        final dueDate = client.nextPaymentDate;
        if (dueDate == null || !dueDate.isAtSameMomentAs(expectedPaymentDate)) {
          throw PaymentDateChangedException();
        }
        if ((await transaction.get(paymentRef)).exists) {
          throw PaymentAlreadyRecordedException();
        }

        final result = PaymentConfirmationResult.forDueDate(dueDate, client.paymentDayOfMonth);
        prepared = result;
        // The payment record, due date advance and notification commit together.
        // The deterministic payment ID also prevents a duplicate month.
        transaction.update(clientRef, {
          'nextPaymentDate': Timestamp.fromDate(result.nextPaymentDate),
          'paymentDayOfMonth': result.paymentDayOfMonth,
        });
        transaction.set(paymentRef, {
          'clientId': client.id,
          'username': client.username,
          'clientName': client.fullName,
          'billingMonth': billingMonth,
          'amount': client.rentalAmount,
          'dueDate': Timestamp.fromDate(dueDate),
          'nextPaymentDate': Timestamp.fromDate(result.nextPaymentDate),
          'confirmedAt': FieldValue.serverTimestamp(),
          'notificationId': notificationRef.id,
        });
        transaction.set(notificationRef, _notificationFields('Payment Confirmed', result.notificationMessage));
        return result;
      }, timeout: const Duration(seconds: 15), maxAttempts: 3)
          .timeout(const Duration(seconds: 40));
    } catch (error) {
      // Check the notification written by this attempt if the server response
      // was lost. Its existence proves the atomic transaction committed.
      if (prepared != null) {
        try {
          final notification = await notificationRef.get(const GetOptions(source: Source.server))
              .timeout(const Duration(seconds: 8));
          if (notification.exists) return prepared!;
        } catch (_) {
          throw PaymentConfirmationUncertainException();
        }
      }
      if (error is TimeoutException) throw PaymentConfirmationUncertainException();
      rethrow;
    }
  }

  /// Global history is paginated by billing month. A single client's history
  /// is small (one record per month), so it can be sorted locally without a
  /// composite index on client ID and billing month.
  Future<PaymentHistoryPage> loadPaymentHistory({
    String? clientId,
    String? billingMonth,
    DocumentSnapshot<Map<String, dynamic>>? cursor,
    int limit = 30,
  }) async {
    Query<Map<String, dynamic>> query = _payments;
    if (clientId != null) query = query.where('clientId', isEqualTo: clientId);
    if (billingMonth != null) query = query.where('billingMonth', isEqualTo: billingMonth);

    if (clientId != null) {
      final snapshot = await query.get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 20));
      final records = snapshot.docs.map(PaymentRecord.fromDoc).toList()
        ..sort(PaymentRecord.newestFirst);
      return PaymentHistoryPage(records: records);
    }

    query = query.orderBy('billingMonth', descending: true);
    if (cursor != null) query = query.startAfterDocument(cursor);
    final snapshot = await query.limit(limit + 1).get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    final docs = snapshot.docs.take(limit).toList();
    final records = docs.map(PaymentRecord.fromDoc).toList()
      ..sort(PaymentRecord.newestFirst);
    return PaymentHistoryPage(
      records: records,
      cursor: docs.isEmpty ? null : docs.last,
      hasMore: snapshot.docs.length > limit,
    );
  }

  // ---------- Notifications (per client) ----------
  Future<void> sendNotification(String clientId, String title, String message) async {
    await _clients.doc(clientId).collection('notifications').add(_notificationFields(title, message));
  }

  Map<String, dynamic> _notificationFields(String title, String message) => {
      'title': title,
      'message': message,
      'createdAt': FieldValue.serverTimestamp(),
      'read': false,
    };

  Stream<List<Map<String, dynamic>>> watchNotifications(String clientId) {
    return _clients
        .doc(clientId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {...d.data(), 'id': d.id}).toList());
  }

  Query<Map<String, dynamic>> _notificationQuery(String clientId) =>
      _clients.doc(clientId).collection('notifications')
          .orderBy('createdAt', descending: true);

  /// Shows the global recent notifications while retaining the existing
  /// per-client collections and their Firestore security rules.
  Stream<List<ClientNotification>> watchRecentNotifications(
    List<String> clientIds, {int limit = 5}
  ) {
    final ids = clientIds.toSet();
    if (ids.isEmpty) return Stream.value([]);

    final recent = <String, List<ClientNotification>>{};
    final subscriptions = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
    late final StreamController<List<ClientNotification>> controller;
    controller = StreamController<List<ClientNotification>>(
      onListen: () {
        for (final id in ids) {
          subscriptions.add(_notificationQuery(id).limit(limit).snapshots().listen((snapshot) {
            recent[id] = snapshot.docs.map((doc) => ClientNotification.fromDoc(id, doc)).toList();
            if (recent.length == ids.length) {
              final items = recent.values.expand((items) => items).toList()
                ..sort(ClientNotification.newestFirst);
              controller.add(items.take(limit).toList());
            }
          }, onError: controller.addError));
        }
      },
      onCancel: () async {
        await Future.wait(subscriptions.map((subscription) => subscription.cancel()));
      },
    );
    return controller.stream;
  }

  NotificationHistoryPager notificationHistory(List<String> clientIds) =>
      NotificationHistoryPager(clientIds, _loadNotificationBatch);

  Future<int> notificationCount(List<String> clientIds) async {
    final counts = await Future.wait(clientIds.toSet().map((id) async {
      final result = await _notificationQuery(id).count().get()
          .timeout(const Duration(seconds: 20));
      return result.count ?? 0;
    }));
    return counts.fold<int>(0, (total, itemCount) => total + itemCount);
  }

  Future<List<ClientNotification>> _loadNotificationBatch(
    String clientId, ClientNotification? after, int limit,
  ) async {
    var query = _notificationQuery(clientId);
    if (after != null) query = query.startAfterDocument(after.snapshot!);
    final snapshot = await query.limit(limit).get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    return snapshot.docs.map((doc) => ClientNotification.fromDoc(clientId, doc)).toList();
  }
}
