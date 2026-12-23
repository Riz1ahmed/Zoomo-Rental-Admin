import 'package:ebike_admin/core/errors/user_visible_error.dart';
import 'package:ebike_admin/domain/entities/battery.dart';
import 'package:ebike_admin/data/models/admin_data_model.dart';
import 'package:ebike_admin/data/models/deleted_client_data_model.dart';
import 'package:ebike_admin/data/models/deleted_username_data_model.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/utils/username_utils.dart';
import 'package:ebike_admin/core/errors/client_errors.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';
import 'package:ebike_admin/data/models/client_data_model.dart';
import 'package:ebike_admin/data/models/payment_data_model.dart';
import 'package:ebike_admin/data/models/message_data_model.dart';
import 'package:ebike_admin/data/mappers/record_codecs.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_status_notice.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/entities/payment_confirmation.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/domain/usecases/notification_history_pager.dart';
import 'package:ebike_admin/data/datasources/remote/bike_service.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/data/models/bike_data_model.dart';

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
    final credentials = AdminDataModel(username: username, password: password);
    final query = await _admins
        .where('username', isEqualTo: credentials.username)
        .where('password', isEqualTo: credentials.password)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  // ---------- Clients ----------
  @override
  Stream<List<ClientModel>> watchClients() {
    return _clients.snapshots().map((snap) {
      final clients = snap.docs
          .map(
            (doc) => ClientDataModel.fromJson(doc.data()).copyWith(id: doc.id),
          )
          .toList();
      clients.sort(
        (a, b) => (b.createdAt?.toDate().millisecondsSinceEpoch ?? 0).compareTo(
          a.createdAt?.toDate().millisecondsSinceEpoch ?? 0,
        ),
      );
      return clients.map((client) => client.toEntity()).toList();
    });
  }

  @override
  Future<ClientModel?> getClient(String id) async {
    final doc = await _clients.doc(id).get();
    if (!doc.exists) return null;
    return clientFromDoc(doc);
  }

  @override
  Future<bool> usernameExists(String username) async {
    username = normalizeClientUsername(username);
    final query = await _clients
        .where('username', isEqualTo: username)
        .limit(1)
        .get(const GetOptions(source: Source.server));
    if (query.docs.isNotEmpty) return true;
    if (validateLegacyUsernamePath(username) != null) return false;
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
    final validationError = validateUsername(username);
    if (validationError != null) {
      throw UserVisibleArgumentError(validationError);
    }
    final normalizedUsername = normalizeClientUsername(username);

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
        ...ClientDataModel(
          username: normalizedUsername,
          password: password,
          fullName: '',
          phone: '',
          bikeNumber: '',
          batteries: const [],
          rentalAmount: '',
          showRentalAmount: false,
          referrerName: '',
          referrerPhone: '',
          address: '',
          status: 'pendingInfo',
        ).toJson(),
        'nextPaymentDate': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> updateClient(String id, Map<String, dynamic> fields) async {
    final patch = Map<String, dynamic>.of(fields);
    if (!patch.containsKey('batteries')) {
      if (patch.isNotEmpty) await _clients.doc(id).update(patch);
      return;
    }
    final edit = patch.remove('batteries') as BatteryEdit;
    final batteryChanged = !sameBatteries(edit.original, edit.updated);
    if (batteryChanged) patch.addAll(encodeBatteryEdit(edit));
    final ref = _clients.doc(id);
    final notificationRef = _messages.doc();
    var prepared = false;
    // Compare the reviewed list, then apply the edit and queue its receipt
    // together. A unique notification reference confirms a lost response.
    try {
      await _db.runTransaction(
        (tx) async {
          prepared = false;
          final doc = await tx.get(ref);
          if (!doc.exists) {
            throw UserVisibleStateError('Rider no longer exists.');
          }
          final data = ClientDataModel.fromJson(doc.data()!);
          if (!sameBatteries(
            data.copyWith(id: doc.id).toEntity().batteries,
            edit.original,
          )) {
            throw UserVisibleStateError(
              'Batteries changed. Reopen the rider before saving.',
            );
          }
          if (patch.isEmpty) return;
          tx.update(ref, patch);
          if (!batteryChanged) return;
          tx.set(notificationRef, {
            ...MessageDataModel(
              clientId: id,
              username: data.username ?? '',
              clientName: data.fullName ?? '',
              title: 'Batteries updated',
              message: batteryUpdateMessage(edit.updated),
              type: 'battery',
              pushRequested: true,
            ).toJson(),
            'createdAt': FieldValue.serverTimestamp(),
          });
          prepared = true;
        },
        timeout: const Duration(seconds: 20),
        maxAttempts: 3,
      );
    } catch (error) {
      if (error is StateError) rethrow;
      if (prepared) {
        try {
          if ((await notificationRef
                  .get(const GetOptions(source: Source.server))
                  .timeout(const Duration(seconds: 8)))
              .exists) {
            return;
          }
        } catch (_) {
          throw UserVisibleStateError(
            'Unable to verify the battery change. Check your connection and reopen the rider before retrying.',
          );
        }
      }
      rethrow;
    }
  }

  @override
  Future<bool> setStatus(String id, ClientStatus status) async {
    if (![ClientStatus.active, ClientStatus.blocked].contains(status)) {
      throw UserVisibleStateError(
        'Use the account lifecycle actions to change this status.',
      );
    }
    return _commitStatusChange(
      id,
      missingMessage: 'Account status changed. Reopen the rider.',
      prepare: (doc) {
        final data = ClientDataModel.fromJson(doc.data()!);
        final current = data.status;
        if (!['active', 'blocked'].contains(current)) {
          throw UserVisibleStateError(
            'Account status changed. Reopen the rider.',
          );
        }
        if (current == status.name) return null;
        return (
          fields: {'status': status.name},
          notice: status == ClientStatus.blocked
              ? ClientStatusNotice.blocked
              : ClientStatusNotice.unblocked,
        );
      },
    );
  }

  @override
  Future<bool> setInactive(
    String id, {
    required bool inactive,
    required ClientStatus expectedStatus,
  }) async {
    return _commitStatusChange(
      id,
      missingMessage: 'Rider no longer exists.',
      prepare: (doc) {
        final data = ClientDataModel.fromJson(doc.data()!);
        final current = clientStatusFromString(data.status);
        // A repeated request after a lost response must not overwrite the saved status.
        if (inactive && current == ClientStatus.inactive) return null;
        if (current != expectedStatus) {
          throw UserVisibleStateError(
            'Account status changed. Reopen the rider.',
          );
        }
        if (inactive) {
          if ((data.bikeNumber ?? '').trim().isNotEmpty) {
            throw UserVisibleStateError(
              'Return the assigned bike before making this rider inactive.',
            );
          }
          return (
            fields: {
              'status': 'inactive',
              'inactivePreviousStatus': current.name,
              'inactivatedAt': FieldValue.serverTimestamp(),
            },
            notice: ClientStatusNotice.inactive,
          );
        }
        if (current != ClientStatus.inactive) {
          throw UserVisibleStateError('Rider is not inactive.');
        }
        final previous = clientStatusFromString(data.inactivePreviousStatus);
        final restored = previous == ClientStatus.inactive
            ? ClientStatus.pendingInfo
            : previous;
        return (
          fields: {
            'status': restored.name,
            'reactivatedAt': FieldValue.serverTimestamp(),
          },
          notice: ClientStatusNotice.reactivated,
        );
      },
    );
  }

  /// Account status and its notification are committed together. A distinct
  /// notification reference per request proves a particular attempted write
  /// succeeded if the server response was lost.
  Future<bool> _commitStatusChange(
    String id, {
    String? missingMessage,
    required ({Map<String, dynamic> fields, ClientStatusNotice notice})?
    Function(DocumentSnapshot<Map<String, dynamic>>)
    prepare,
  }) async {
    final clientRef = _clients.doc(id);
    final notificationRef = _messages.doc();
    var prepared = false;
    var noChange = false;
    try {
      return await _db.runTransaction<bool>(
        (tx) async {
          // Reset these on Firestore's automatic transaction retries.
          prepared = false;
          noChange = false;
          final doc = await tx.get(clientRef);
          if (!doc.exists) {
            if (missingMessage != null) {
              throw UserVisibleStateError(missingMessage);
            }
            noChange = true;
            return false;
          }
          final data = ClientDataModel.fromJson(doc.data()!);
          final update = prepare(doc);
          if (update == null) {
            noChange = true;
            return false;
          }
          tx.update(clientRef, update.fields);
          tx.set(notificationRef, {
            ...MessageDataModel(
              title: update.notice.title,
              message: update.notice.message,
              clientId: id,
              username: data.username ?? '',
              clientName: data.fullName ?? '',
              type: 'account',
              pushRequested: true,
            ).toJson(),
            'createdAt': FieldValue.serverTimestamp(),
          });
          prepared = true;
          return true;
        },
        timeout: const Duration(seconds: 20),
        maxAttempts: 3,
      );
    } catch (error) {
      if (error is StateError) rethrow;
      if (noChange) return false;
      if (prepared) {
        try {
          if ((await notificationRef
                  .get(const GetOptions(source: Source.server))
                  .timeout(const Duration(seconds: 8)))
              .exists) {
            return true;
          }
        } catch (_) {
          throw UserVisibleStateError(
            'Unable to verify the status change. Check your connection and reopen the rider before retrying.',
          );
        }
      }
      rethrow;
    }
  }

  /// Confirms only the version of the client's information that was reviewed.
  @override
  Future<bool> confirmClient(String id, DateTime? reviewedInfoUpdatedAt) =>
      _commitStatusChange(
        id,
        prepare: (snapshot) {
          final client = clientFromDoc(snapshot);
          if (client.status != ClientStatus.pendingConfirmation ||
              client.infoUpdatedAt != reviewedInfoUpdatedAt) {
            return null;
          }
          return (
            fields: {'status': clientStatusToString(ClientStatus.active)},
            notice: ClientStatusNotice.approved,
          );
        },
      );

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
        final data = ClientDataModel.fromJson(client.data()!);
        if ((expectedUsername != null && data.username != expectedUsername) ||
            (expectedBikeNumber != null &&
                (data.bikeNumber ?? '') != expectedBikeNumber)) {
          throw UserVisibleStateError(
            'Rider details changed. Reopen the rider before deleting.',
          );
        }
        final username = (data.username ?? '').trim().toLowerCase();
        final bikeId = BikeService.normalizeId(data.bikeNumber ?? '');
        final bikeRef = BikeService.validateId(bikeId) == null
            ? _db.collection('bikes').doc(bikeId)
            : null;
        final bike = bikeRef == null ? null : await tx.get(bikeRef);
        if (bike != null &&
            bike.exists &&
            bikeStatusFromString(BikeDataModel.fromJson(bike.data()!).status) ==
                BikeStatus.rented) {
          // Require an explicit inspection before reassigning a deleted client's bike.
          tx.update(bikeRef!, {
            'status': bikeStatusToString(BikeStatus.unavailable),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        tx.set(_db.collection('deletedClients').doc(id), {
          ...const DeletedClientDataModel(cleanupStatus: 'pending').toJson(),
          'deletedAt': FieldValue.serverTimestamp(),
        });
        if (validateLegacyUsernamePath(username) == null) {
          tx.set(
            _db.collection('deletedUsernames').doc(username),
            DeletedUsernameDataModel(clientId: id).toJson(),
          );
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
                throw UserVisibleStateError('Rider account no longer exists.');
              }
              final client = clientFromDoc(snapshot);
              if (client.status == ClientStatus.inactive) {
                throw UserVisibleStateError(
                  'Reactivate the rider before confirming a rental payment.',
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
                ...PaymentDataModel(
                  clientId: client.id,
                  username: client.username,
                  clientName: client.fullName,
                  billingMonth: billingMonth,
                  amount: client.rentalAmount,
                  dueDate: Timestamp.fromDate(dueDate),
                  nextPaymentDate: Timestamp.fromDate(result.nextPaymentDate),
                  notificationId: notificationRef.id,
                ).toJson(),
                'confirmedAt': FieldValue.serverTimestamp(),
              });
              transaction.set(notificationRef, {
                ...MessageDataModel(
                  title: 'Payment Confirmed',
                  message: result.notificationMessage,
                  clientId: client.id,
                  username: client.username,
                  clientName: client.fullName,
                  type: 'payment',
                  pushRequested: true,
                ).toJson(),
                'createdAt': FieldValue.serverTimestamp(),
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
      final records = snapshot.docs.map(paymentFromDoc).toList()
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
    final records = docs.map(paymentFromDoc).toList()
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
    if (client == null) throw UserVisibleStateError('Rider no longer exists.');
    await _messages.add({
      ...MessageDataModel(
        title: title,
        message: message,
        clientId: client.id,
        username: client.username,
        clientName: client.fullName,
        type: 'manual',
        pushRequested: true,
      ).toJson(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Query<Map<String, dynamic>> _messageQuery(List<String> clientIds) {
    Query<Map<String, dynamic>> query = _messages;
    if (clientIds.length == 1) {
      query = query.where('clientId', isEqualTo: clientIds.single);
    }
    return query.orderBy('createdAt', descending: true);
  }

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
              (doc) =>
                  MessageDataModel.fromJson(doc.data())
                      .copyWith(id: doc.id)
                      .toEntity(cursor: FirestorePageCursor(doc)),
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
              (doc) =>
                  MessageDataModel.fromJson(doc.data())
                      .copyWith(id: doc.id)
                      .toEntity(cursor: FirestorePageCursor(doc)),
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
