import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/core/errors/bike_error.dart';
import 'package:ebike_admin/core/utils/bike_id_utils.dart';
import 'package:ebike_admin/data/models/bike_mapper.dart';
import 'package:ebike_admin/data/models/client_mapper.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';

class BikeService implements BikeRepository {
  final FirebaseFirestore db;
  BikeService(this.db);
  CollectionReference<Map<String, dynamic>> get _bikes =>
      db.collection('bikes');
  CollectionReference<Map<String, dynamic>> get _clients =>
      db.collection('clients');

  static String normalizeId(String value) => normalizeBikeId(value);
  static String? validateId(String? value) => validateBikeId(value);

  @override
  Stream<List<Bike>> watchBikes() => _bikes.snapshots().map((snapshot) {
    final bikes = snapshot.docs.map(BikeMapper.fromDoc).toList();
    bikes.sort((a, b) => a.id.compareTo(b.id));
    return bikes;
  });

  @override
  Stream<Bike?> watchBike(String id) {
    if (validateId(id) != null) return Stream.value(null);
    return _bikes
        .doc(normalizeId(id))
        .snapshots()
        .map((doc) => doc.exists ? BikeMapper.fromDoc(doc) : null);
  }

  @override
  Stream<List<ClientModel>> watchBikeClients(String id) => _clients
      .where('bikeNumber', isEqualTo: normalizeId(id))
      .snapshots()
      .map((snapshot) => snapshot.docs.map(ClientMapper.fromDoc).toList());

  @override
  Future<bool> idAvailable(String id) async {
    if (validateId(id) != null) return false;
    return !(await _bikes
            .doc(normalizeId(id))
            .get(const GetOptions(source: Source.server))
            .timeout(const Duration(seconds: 15)))
        .exists;
  }

  void _validateDetails(String color, String battery, BikeStatus status) {
    if (!['black', 'white'].contains(color) ||
        battery.trim().isEmpty ||
        status == BikeStatus.rented) {
      throw const BikeException(
        'Choose a color, enter the main battery ID and select Available, Unavailable or Sold.',
      );
    }
  }

  @override
  Future<void> createBike({
    required String id,
    required String color,
    required String mainBatteryId,
    required BikeStatus status,
    String notes = '',
  }) async {
    id = normalizeId(id);
    final error = validateId(id);
    if (error != null) throw BikeException(error);
    _validateDetails(color, mainBatteryId, status);
    // Existing free-text bike numbers are adopted only when unambiguous.
    final clients = await _clients
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    final matches = clients.docs
        .where(
          (doc) => normalizeId(doc.data()['bikeNumber'] as String? ?? '') == id,
        )
        .toList();
    if (matches.length > 1) {
      throw const BikeException(
        'Several existing clients use this bike ID. Change their bikes first, then create this bike.',
      );
    }
    final ref = _bikes.doc(id);
    await db.runTransaction(
      (tx) async {
        if ((await tx.get(ref)).exists) {
          throw const BikeException(
            'This bike ID already exists. Please use a different ID.',
          );
        }
        DocumentSnapshot<Map<String, dynamic>>? client;
        if (matches.isNotEmpty) client = await tx.get(matches.single.reference);
        final assigned =
            client != null &&
            client.exists &&
            normalizeId(client.data()!['bikeNumber'] as String? ?? '') == id;
        tx.set(ref, {
          'color': color,
          'mainBatteryId': mainBatteryId.trim(),
          'status': BikeMapper.statusToString(
            assigned ? BikeStatus.rented : status,
          ),
          'notes': notes.trim(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        if (assigned) tx.update(matches.single.reference, {'bikeNumber': id});
      },
      timeout: const Duration(seconds: 20),
      maxAttempts: 3,
    );
  }

  @override
  Future<void> updateBike(
    Bike original, {
    required String color,
    required String mainBatteryId,
    required BikeStatus status,
    required String notes,
  }) async {
    _validateDetails(
      color,
      mainBatteryId,
      status == BikeStatus.rented ? BikeStatus.available : status,
    );
    await db.runTransaction(
      (tx) async {
        final ref = _bikes.doc(original.id);
        final doc = await tx.get(ref);
        if (!doc.exists) throw const BikeException('Bike no longer exists.');
        final current = doc.data()!;
        if (BikeMapper.statusFromString(current['status'] as String?) !=
                original.status ||
            current['color'] != original.color ||
            current['mainBatteryId'] != original.mainBatteryId ||
            (current['notes'] ?? '') != original.notes) {
          throw const BikeException(
            'Bike details changed. Reopen this screen and try again.',
          );
        }
        if ((original.status == BikeStatus.rented &&
                status != BikeStatus.rented) ||
            (original.status != BikeStatus.rented &&
                status == BikeStatus.rented)) {
          throw const BikeException(
            'Use the client screen to assign or return a bike.',
          );
        }
        tx.update(ref, {
          'color': color,
          'mainBatteryId': mainBatteryId.trim(),
          'status': BikeMapper.statusToString(status),
          'notes': notes.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      },
      timeout: const Duration(seconds: 20),
      maxAttempts: 3,
    );
  }

  /// Read the bike before discovering references, then verify its version in
  /// the transaction. A concurrent assignment changes updatedAt and forces
  /// the admin to retry instead of leaving a newly assigned client behind.
  @override
  Future<void> deleteBike(String id, {Bike? expectedBike}) async {
    id = normalizeId(id);
    if (validateId(id) != null) throw const BikeException('Invalid bike ID.');
    final ref = _bikes.doc(id);
    final before = await ref
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    if (expectedBike != null && before.exists) {
      final current = BikeMapper.fromDoc(before);
      if (current.status != expectedBike.status ||
          current.color != expectedBike.color ||
          current.mainBatteryId != expectedBike.mainBatteryId ||
          current.notes != expectedBike.notes ||
          current.createdAt != expectedBike.createdAt ||
          current.updatedAt != expectedBike.updatedAt) {
        throw const BikeException(
          'Bike details changed. Reopen the bike before deleting.',
        );
      }
    }
    final clients = await _clients
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    final matches = clients.docs
        .where(
          (doc) => normalizeId(doc.data()['bikeNumber'] as String? ?? '') == id,
        )
        .toList();
    if (matches.length > 450) {
      throw const BikeException(
        'Too many linked clients. Please contact support before deleting this bike.',
      );
    }
    await db.runTransaction(
      (tx) async {
        final current = await tx.get(ref);
        if (current.exists != before.exists ||
            current.data()?['updatedAt'] != before.data()?['updatedAt'] ||
            current.data()?['status'] != before.data()?['status']) {
          throw const BikeException(
            'This bike changed while deleting. Review the bike and try again.',
          );
        }
        final linked = <DocumentReference<Map<String, dynamic>>>[];
        for (final match in matches) {
          final client = await tx.get(match.reference);
          if (client.exists &&
              normalizeId(client.data()!['bikeNumber'] as String? ?? '') ==
                  id) {
            linked.add(match.reference);
          }
        }
        for (final clientRef in linked) {
          tx.update(clientRef, {'bikeNumber': ''});
        }
        if (current.exists) tx.delete(ref);
      },
      timeout: const Duration(seconds: 20),
      maxAttempts: 3,
    );
  }

  @override
  Future<void> changeBike({
    required String clientId,
    required String expectedOldId,
    required String newId,
    required BikeStatus returnedStatus,
  }) async {
    if (returnedStatus == BikeStatus.rented) {
      throw const BikeException(
        'Choose Available, Unavailable or Sold for the returned bike.',
      );
    }
    final targetId = normalizeId(newId);
    if (targetId.isNotEmpty && validateId(targetId) != null) {
      throw const BikeException('Invalid bike ID.');
    }
    final oldId = normalizeId(expectedOldId);
    if (oldId == targetId) {
      throw const BikeException('Please select a different bike.');
    }
    final clientRef = _clients.doc(clientId);
    final notificationRef = db.collection('messages').doc();
    try {
      await db.runTransaction(
        (tx) async {
          final client = await tx.get(clientRef);
          if (!client.exists) {
            throw const BikeException('Client no longer exists.');
          }
          if (targetId.isNotEmpty && client.data()!['status'] == 'inactive') {
            throw const BikeException(
              'Reactivate the client before assigning a bike.',
            );
          }
          if ((client.data()!['bikeNumber'] ?? '') != expectedOldId) {
            throw const BikeException(
              'This client’s bike changed. Reopen the client and try again.',
            );
          }
          final targetRef = targetId.isEmpty ? null : _bikes.doc(targetId);
          final target = targetRef == null ? null : await tx.get(targetRef);
          if (targetRef != null &&
              (target == null ||
                  !target.exists ||
                  BikeMapper.statusFromString(
                        target.data()!['status'] as String?,
                      ) !=
                      BikeStatus.available)) {
            throw const BikeException(
              'This bike is no longer available. Please choose another bike.',
            );
          }
          final oldRef = oldId.isEmpty || validateId(oldId) != null
              ? null
              : _bikes.doc(oldId);
          final old = oldRef == null ? null : await tx.get(oldRef);
          // Missing legacy bike documents can be replaced without a migration.
          if (old != null && old.exists) {
            if (BikeMapper.statusFromString(old.data()!['status'] as String?) !=
                BikeStatus.rented) {
              throw const BikeException(
                'The old bike’s status is inconsistent. Please review its details.',
              );
            }
            tx.update(oldRef!, {
              'status': BikeMapper.statusToString(returnedStatus),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
          if (targetRef != null) {
            tx.update(targetRef, {
              'status': BikeMapper.statusToString(BikeStatus.rented),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
          tx.update(clientRef, {'bikeNumber': targetId});
          final title = targetId.isEmpty
              ? 'Bike Returned'
              : oldId.isEmpty
              ? 'Bike Assigned'
              : 'Bike Changed';
          final message = targetId.isEmpty
              ? 'Your bike $expectedOldId has been returned.'
              : oldId.isEmpty
              ? 'Bike $targetId has been assigned to you.'
              : 'Your bike has been changed from $expectedOldId to $targetId.';
          tx.set(notificationRef, {
            'clientId': clientId,
            'username': client.data()!['username'] ?? '',
            'clientName': client.data()!['fullName'] ?? '',
            'pushRequested': true,
            'title': title,
            'message': message,
            'type': 'bikeAssignment',
            'oldBikeNumber': expectedOldId,
            'newBikeNumber': targetId,
            'returnedStatus': BikeMapper.statusToString(returnedStatus),
            'read': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        },
        timeout: const Duration(seconds: 20),
        maxAttempts: 3,
      );
    } catch (error) {
      if (error is BikeException) rethrow;
      try {
        if ((await notificationRef
                .get(const GetOptions(source: Source.server))
                .timeout(const Duration(seconds: 8)))
            .exists) {
          return;
        }
      } catch (_) {
        throw const BikeException(
          'Unable to verify the change. Check your connection and reopen the client before retrying.',
        );
      }
      rethrow;
    }
  }
}
