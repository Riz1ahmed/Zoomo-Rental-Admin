import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/utils/username_utils.dart';
import 'package:ebike_admin/core/errors/client_errors.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';
import 'package:ebike_admin/data/models/client_mapper.dart';
import 'package:ebike_admin/data/models/payment_mapper.dart';
import 'package:ebike_admin/data/models/notification_mapper.dart';
import 'package:ebike_admin/data/models/record_codecs.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/entities/payment_confirmation.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/domain/usecases/notification_history_pager.dart';
import 'package:ebike_admin/data/datasources/remote/bike_service.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/data/models/bike_mapper.dart';

/// All Firestore reads/writes go through here, so screens never touch
/// FirebaseFirestore directly. Makes it trivial to change collection
/// names or add caching later without hunting through every screen.
class FirestoreService implements AdminRepository {
  final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _clients =>
      _db.collection('clients');
  CollectionReference<Map<String, dynamic>> get _admins =>
      _db.collection('admins');
  CollectionReference<Map<String, dynamic>> get _messages =>
      _db.collection('messages');
  CollectionReference<Map<String, dynamic>> get _payments =>
      _db.collection('payments');

  @override
  BikeService get bikes => BikeService(_db);

  // ---------- Admin login ----------
  @override
  Future<bool> checkAdminCredentials(String username, String password) async {
    final query = await _admins
        .where('username', isEqualTo: username)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  // ---------- Clients ----------
  @override
  Stream<List<ClientModel>> watchClients() {
    return _clients.snapshots().map((snap) {
      final clients = snap.docs.map(ClientMapper.fromDoc).toList();
      clients.sort(
        (a, b) => (b.createdAt?.millisecondsSinceEpoch ?? 0).compareTo(
          a.createdAt?.millisecondsSinceEpoch ?? 0,
        ),
      );
      return clients;
    });
  }

  @override
  Future<ClientModel?> getClient(String id) async {
    final doc = await _clients.doc(id).get();
    if (!doc.exists) return null;
    return ClientMapper.fromDoc(doc);
  }

  @override
  Future<bool> usernameExists(String username) async {
    final query = await _clients
        .where('username', isEqualTo: username)
        .limit(1)
        .get(const GetOptions(source: Source.server));
    if (query.docs.isNotEmpty) return true;
    if (validateUsername(username) != null) return false;
    return (await _db
                .collection('deletedUsernames')
                .doc(username)
                .get(const GetOptions(source: Source.server)))
            .exists ||
        (await _db
                .collection('deletedClients')
                .doc(username)
                .get(const GetOptions(source: Source.server)))
            .exists;
  }

  static String? validateUsername(String? value) =>
      validateClientUsername(value);

  /// Creates a client using their normalized username as the document ID.
  /// The username field is retained for compatibility with existing logins.
  @override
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
      final retiredId = await transaction.get(
        _db.collection('deletedClients').doc(normalizedUsername),
      );
      final retiredName = await transaction.get(
        _db.collection('deletedUsernames').doc(normalizedUsername),
      );
      if (existing.exists || retiredId.exists || retiredName.exists) {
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

  @override
  Future<void> updateClient(String id, Map<String, dynamic> fields) async {
    await _clients.doc(id).update(fields);
  }

  @override
  Future<void> setStatus(String id, ClientStatus status) async {
    if (![ClientStatus.active, ClientStatus.blocked].contains(status)) {
      throw StateError(
        'Use the account lifecycle actions to change this status.',
      );
    }
    await _db.runTransaction((tx) async {
      final ref = _clients.doc(id);
      final doc = await tx.get(ref);
      if (!doc.exists ||
          !['active', 'blocked'].contains(doc.data()!['status'])) {
        throw StateError('Account status changed. Reopen the client.');
      }
      tx.update(ref, {'status': status.name});
    });
  }

  @override
  Future<void> setInactive(
    String id, {
    required bool inactive,
    required ClientStatus expectedStatus,
  }) async {
    await _db.runTransaction(
      (tx) async {
        final ref = _clients.doc(id);
        final doc = await tx.get(ref);
        if (!doc.exists) throw StateError('Client no longer exists.');
        final data = doc.data()!;
        final current = ClientMapper.statusFromString(data['status']);
        // A repeated request after a lost response must not overwrite the saved status.
        if (inactive && current == ClientStatus.inactive) return;
        if (current != expectedStatus) {
          throw StateError('Account status changed. Reopen the client.');
        }
        if (inactive) {
          if ((data['bikeNumber'] as String? ?? '').trim().isNotEmpty) {
            throw StateError(
              'Return the assigned bike before making this client inactive.',
            );
          }
          tx.update(ref, {
            'status': 'inactive',
            'inactivePreviousStatus': current.name,
            'inactivatedAt': FieldValue.serverTimestamp(),
          });
        } else {
          if (current != ClientStatus.inactive) {
            throw StateError('Client is not inactive.');
          }
          final previous = ClientMapper.statusFromString(
            data['inactivePreviousStatus'] as String?,
          );
          tx.update(ref, {
            'status': previous == ClientStatus.inactive
                ? 'pendingInfo'
                : previous.name,
            'reactivatedAt': FieldValue.serverTimestamp(),
          });
        }
      },
      timeout: const Duration(seconds: 20),
      maxAttempts: 3,
    );
  }

  /// Confirms only the version of the client's information that was reviewed.
  @override
  Future<bool> confirmClient(String id, DateTime? reviewedInfoUpdatedAt) async {
    final ref = _clients.doc(id);
    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) return false;
      final client = ClientMapper.fromDoc(snapshot);
      if (client.status != ClientStatus.pendingConfirmation ||
          client.infoUpdatedAt != reviewedInfoUpdatedAt) {
        return false;
      }
      transaction.update(ref, {
        'status': ClientMapper.statusToString(ClientStatus.active),
      });
      return true;
    });
  }

  @override
  Future<void> deleteClient(
    String id, {
    String? expectedUsername,
    String? expectedBikeNumber,
  }) async {
    await _db.runTransaction(
      (tx) async {
        final clientRef = _clients.doc(id);
        final client = await tx.get(clientRef);
        if (!client.exists) return;
        final data = client.data()!;
        if ((expectedUsername != null &&
                data['username'] != expectedUsername) ||
            (expectedBikeNumber != null &&
                (data['bikeNumber'] ?? '') != expectedBikeNumber)) {
          throw StateError(
            'Client details changed. Reopen the client before deleting.',
          );
        }
        final username = (data['username'] as String? ?? '')
            .trim()
            .toLowerCase();
        final bikeId = BikeService.normalizeId(
          client.data()!['bikeNumber'] as String? ?? '',
        );
        final bikeRef = BikeService.validateId(bikeId) == null
            ? _db.collection('bikes').doc(bikeId)
            : null;
        final bike = bikeRef == null ? null : await tx.get(bikeRef);
        if (bike != null &&
            bike.exists &&
            BikeMapper.statusFromString(bike.data()!['status'] as String?) ==
                BikeStatus.rented) {
          // Require an explicit inspection before reassigning a deleted client's bike.
          tx.update(bikeRef!, {
            'status': BikeMapper.statusToString(BikeStatus.unavailable),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        tx.set(_db.collection('deletedClients').doc(id), {
          'deletedAt': FieldValue.serverTimestamp(),
          'cleanupStatus': 'pending',
        });
        if (validateUsername(username) == null) {
          tx.set(_db.collection('deletedUsernames').doc(username), {
            'clientId': id,
          });
        }
        tx.delete(clientRef);
      },
      timeout: const Duration(seconds: 20),
      maxAttempts: 3,
    );
  }

  // ---------- Monthly rental payment ----------
  @override
  Future<PaymentConfirmationResult> confirmPayment(
    String clientId,
    DateTime expectedPaymentDate,
  ) async {
    final clientRef = _clients.doc(clientId);
    final notificationRef = _messages.doc();
    final billingMonth = PaymentRecord.monthKey(expectedPaymentDate);
    final paymentRef = _payments.doc('${clientId}_$billingMonth');
    PaymentConfirmationResult? prepared;

    try {
      return await _db
          .runTransaction(
            (transaction) async {
              final snapshot = await transaction.get(clientRef);
              if (!snapshot.exists) {
                throw StateError('Client account no longer exists.');
              }
              final client = ClientMapper.fromDoc(snapshot);
              if (client.status == ClientStatus.inactive) {
                throw StateError(
                  'Reactivate the client before confirming a rental payment.',
                );
              }
              final dueDate = client.nextPaymentDate;
              if (dueDate == null ||
                  !dueDate.isAtSameMomentAs(expectedPaymentDate)) {
                throw PaymentDateChangedException();
              }
              if ((await transaction.get(paymentRef)).exists) {
                throw PaymentAlreadyRecordedException();
              }

              final result = PaymentConfirmationResult.forDueDate(
                dueDate,
                client.paymentDayOfMonth,
              );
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
              transaction.set(notificationRef, {
                ..._notificationFields(
                  'Payment Confirmed',
                  result.notificationMessage,
                ),
                'clientId': client.id,
                'username': client.username,
                'clientName': client.fullName,
                'type': 'payment',
              });
              return result;
            },
            timeout: const Duration(seconds: 15),
            maxAttempts: 3,
          )
          .timeout(const Duration(seconds: 40));
    } catch (error) {
      // Check the notification written by this attempt if the server response
      // was lost. Its existence proves the atomic transaction committed.
      if (prepared != null) {
        try {
          final notification = await notificationRef
              .get(const GetOptions(source: Source.server))
              .timeout(const Duration(seconds: 8));
          if (notification.exists) return prepared!;
        } catch (_) {
          throw PaymentConfirmationUncertainException();
        }
      }
      if (error is TimeoutException) {
        throw PaymentConfirmationUncertainException();
      }
      rethrow;
    }
  }

  /// Global history is paginated by billing month. A single client's history
  /// is small (one record per month), so it can be sorted locally without a
  /// composite index on client ID and billing month.
  @override
  Future<PaymentHistoryPage> loadPaymentHistory({
    String? clientId,
    String? billingMonth,
    PageCursor? cursor,
    int limit = 30,
  }) async {
    Query<Map<String, dynamic>> query = _payments;
    if (clientId != null) query = query.where('clientId', isEqualTo: clientId);
    if (billingMonth != null) {
      query = query.where('billingMonth', isEqualTo: billingMonth);
    }

    if (clientId != null) {
      final snapshot = await query
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 20));
      final records = snapshot.docs.map(PaymentMapper.fromDoc).toList()
        ..sort(PaymentRecord.newestFirst);
      return PaymentHistoryPage(records: records);
    }

    query = query.orderBy('billingMonth', descending: true);
    if (cursor != null) {
      query = query.startAfterDocument(
        (cursor as FirestorePageCursor).document,
      );
    }
    final snapshot = await query
        .limit(limit + 1)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    final docs = snapshot.docs.take(limit).toList();
    final records = docs.map(PaymentMapper.fromDoc).toList()
      ..sort(PaymentRecord.newestFirst);
    return PaymentHistoryPage(
      records: records,
      cursor: docs.isEmpty ? null : FirestorePageCursor(docs.last),
      hasMore: snapshot.docs.length > limit,
    );
  }

  // ---------- Global messages ----------
  @override
  Future<void> sendNotification(
    String clientId,
    String title,
    String message,
  ) async {
    final client = await getClient(clientId);
    if (client == null) throw StateError('Client no longer exists.');
    await _messages.add({
      ..._notificationFields(title, message),
      'clientId': client.id,
      'username': client.username,
      'clientName': client.fullName,
      'type': 'manual',
    });
  }

  Map<String, dynamic> _notificationFields(String title, String message) => {
    'title': title,
    'message': message,
    'createdAt': FieldValue.serverTimestamp(),
    'pushRequested': true,
  };

  Query<Map<String, dynamic>> _messageQuery(List<String> clientIds) {
    Query<Map<String, dynamic>> query = _messages;
    if (clientIds.length == 1) {
      query = query.where('clientId', isEqualTo: clientIds.single);
    }
    return query.orderBy('createdAt', descending: true);
  }

  Stream<List<Map<String, dynamic>>> watchNotifications(String clientId) =>
      _messageQuery([clientId]).snapshots().map(
        (snap) =>
            snap.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList(),
      );

  @override
  Stream<List<ClientNotification>> watchRecentNotifications(
    List<String> clientIds, {
    int limit = 5,
  }) => _messages
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map(
        (snap) => snap.docs
            .map(
              (doc) => NotificationMapper.fromDoc(
                doc.data()['clientId'] as String? ?? '',
                doc,
              ),
            )
            .toList(),
      );

  @override
  NotificationHistoryPager notificationHistory(List<String> clientIds) =>
      NotificationHistoryPager.global((after, limit) async {
        var query = _messageQuery(clientIds);
        if (after != null) {
          query = query.startAfterDocument(
            (after.cursor as FirestorePageCursor).document,
          );
        }
        final snapshot = await query
            .limit(limit)
            .get(const GetOptions(source: Source.server))
            .timeout(const Duration(seconds: 20));
        return snapshot.docs
            .map(
              (doc) => NotificationMapper.fromDoc(
                doc.data()['clientId'] as String? ?? '',
                doc,
              ),
            )
            .toList();
      });

  @override
  Future<int> notificationCount(List<String> clientIds) async {
    final result = await _messageQuery(clientIds)
        .count()
        .get()
        .timeout(const Duration(seconds: 20));
    return result.count ?? 0;
  }
}
