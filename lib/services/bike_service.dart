import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bike.dart';
import '../models/client_model.dart';

class BikeException implements Exception {
  final String message;
  const BikeException(this.message);
  @override
  String toString() => message;
}

class BikeService {
  final FirebaseFirestore db;
  BikeService(this.db);
  CollectionReference<Map<String, dynamic>> get _bikes =>
      db.collection('bikes');
  CollectionReference<Map<String, dynamic>> get _clients =>
      db.collection('clients');

  static String normalizeId(String value) => value.trim().toUpperCase();
  static String? validateId(String? value) {
    final id = normalizeId(value ?? '');
    if (!RegExp(r'^[A-Z0-9][A-Z0-9_-]{0,63}$').hasMatch(id)) {
      return 'Use 1–64 letters, numbers, hyphens or underscores. Start with a letter or number.';
    }
    return null;
  }

  Stream<List<Bike>> watchBikes() => _bikes.snapshots().map((snapshot) {
        final bikes = snapshot.docs.map(Bike.fromDoc).toList();
        bikes.sort((a, b) => a.id.compareTo(b.id));
        return bikes;
      });

  Stream<Bike?> watchBike(String id) {
    if (validateId(id) != null) return Stream.value(null);
    return _bikes
        .doc(normalizeId(id))
        .snapshots()
        .map((doc) => doc.exists ? Bike.fromDoc(doc) : null);
  }

  Stream<List<ClientModel>> watchBikeClients(String id) => _clients
      .where('bikeNumber', isEqualTo: normalizeId(id))
      .snapshots()
      .map((snapshot) => snapshot.docs.map(ClientModel.fromDoc).toList());

  Future<bool> idAvailable(String id) async {
    if (validateId(id) != null) return false;
    return !(await _bikes
            .doc(normalizeId(id))
            .get(const GetOptions(source: Source.server))
            .timeout(const Duration(seconds: 15)))
        .exists;
  }

  void _validateDetails(String color, String battery, String status) {
    if (!['black', 'white'].contains(color) ||
        battery.trim().isEmpty ||
        !['available', 'unavailable', 'sold'].contains(status)) {
      throw const BikeException(
          'Choose a color, enter the main battery ID and select Available, Unavailable or Sold.');
    }
  }

  Future<void> createBike(
      {required String id,
      required String color,
      required String mainBatteryId,
      required String status,
      String notes = ''}) async {
    id = normalizeId(id);
    final error = validateId(id);
    if (error != null) throw BikeException(error);
    _validateDetails(color, mainBatteryId, status);
    // Existing free-text bike numbers are adopted only when unambiguous.
    final clients = await _clients
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    final matches = clients.docs
        .where((doc) =>
            normalizeId(doc.data()['bikeNumber'] as String? ?? '') == id)
        .toList();
    if (matches.length > 1) {
      throw const BikeException(
          'Several existing clients use this bike ID. Change their bikes first, then create this bike.');
    }
    final ref = _bikes.doc(id);
    await db.runTransaction((tx) async {
      if ((await tx.get(ref)).exists) {
        throw const BikeException(
            'This bike ID already exists. Please use a different ID.');
      }
      DocumentSnapshot<Map<String, dynamic>>? client;
      if (matches.isNotEmpty) client = await tx.get(matches.single.reference);
      final assigned = client != null &&
          client.exists &&
          normalizeId(client.data()!['bikeNumber'] as String? ?? '') == id;
      tx.set(ref, {
        'color': color,
        'mainBatteryId': mainBatteryId.trim(),
        'status': assigned ? 'rented' : status,
        'notes': notes.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp()
      });
      if (assigned) tx.update(matches.single.reference, {'bikeNumber': id});
    }, timeout: const Duration(seconds: 20), maxAttempts: 3);
  }

  Future<void> updateBike(Bike original,
      {required String color,
      required String mainBatteryId,
      required String status,
      required String notes}) async {
    _validateDetails(
        color, mainBatteryId, status == 'rented' ? 'available' : status);
    await db.runTransaction((tx) async {
      final ref = _bikes.doc(original.id);
      final doc = await tx.get(ref);
      if (!doc.exists) throw const BikeException('Bike no longer exists.');
      final current = doc.data()!;
      if (Bike.normalizeStatus(current['status'] as String?) !=
              original.status ||
          current['color'] != original.color ||
          current['mainBatteryId'] != original.mainBatteryId ||
          (current['notes'] ?? '') != original.notes) {
        throw const BikeException(
            'Bike details changed. Reopen this screen and try again.');
      }
      if ((original.status == 'rented' && status != 'rented') ||
          (original.status != 'rented' && status == 'rented')) {
        throw const BikeException(
            'Use the client screen to assign or return a bike.');
      }
      tx.update(ref, {
        'color': color,
        'mainBatteryId': mainBatteryId.trim(),
        'status': status,
        'notes': notes.trim(),
        'updatedAt': FieldValue.serverTimestamp()
      });
    }, timeout: const Duration(seconds: 20), maxAttempts: 3);
  }

  /// Read the bike before discovering references, then verify its version in
  /// the transaction. A concurrent assignment changes updatedAt and forces
  /// the admin to retry instead of leaving a newly assigned client behind.
  Future<void> deleteBike(String id, {Bike? expectedBike}) async {
    id = normalizeId(id);
    if (validateId(id) != null) throw const BikeException('Invalid bike ID.');
    final ref = _bikes.doc(id);
    final before = await ref
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    if (expectedBike != null && before.exists) {
      final current = Bike.fromDoc(before);
      if (current.status != expectedBike.status || current.color != expectedBike.color ||
          current.mainBatteryId != expectedBike.mainBatteryId || current.notes != expectedBike.notes ||
          current.createdAt != expectedBike.createdAt || current.updatedAt != expectedBike.updatedAt) {
        throw const BikeException('Bike details changed. Reopen the bike before deleting.');
      }
    }
    final clients = await _clients
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 15));
    final matches = clients.docs
        .where((doc) =>
            normalizeId(doc.data()['bikeNumber'] as String? ?? '') == id)
        .toList();
    if (matches.length > 450) {
      throw const BikeException(
          'Too many linked clients. Please contact support before deleting this bike.');
    }
    await db.runTransaction((tx) async {
      final current = await tx.get(ref);
      if (current.exists != before.exists ||
          current.data()?['updatedAt'] != before.data()?['updatedAt'] ||
          current.data()?['status'] != before.data()?['status']) {
        throw const BikeException(
            'This bike changed while deleting. Review the bike and try again.');
      }
      final linked = <DocumentReference<Map<String, dynamic>>>[];
      for (final match in matches) {
        final client = await tx.get(match.reference);
        if (client.exists &&
            normalizeId(client.data()!['bikeNumber'] as String? ?? '') == id) {
          linked.add(match.reference);
        }
      }
      for (final clientRef in linked) {
        tx.update(clientRef, {'bikeNumber': ''});
      }
      if (current.exists) tx.delete(ref);
    }, timeout: const Duration(seconds: 20), maxAttempts: 3);
  }

  Future<void> changeBike(
      {required String clientId,
      required String expectedOldId,
      required String newId,
      required String returnedStatus}) async {
    if (!['available', 'unavailable', 'sold'].contains(returnedStatus)) {
      throw const BikeException(
          'Choose Available, Unavailable or Sold for the returned bike.');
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
      await db.runTransaction((tx) async {
        final client = await tx.get(clientRef);
        if (!client.exists) {
          throw const BikeException('Client no longer exists.');
        }
        if (targetId.isNotEmpty && client.data()!['status'] == 'inactive') {
          throw const BikeException('Reactivate the client before assigning a bike.');
        }
        if ((client.data()!['bikeNumber'] ?? '') != expectedOldId) {
          throw const BikeException(
              'This client’s bike changed. Reopen the client and try again.');
        }
        final targetRef = targetId.isEmpty ? null : _bikes.doc(targetId);
        final target = targetRef == null ? null : await tx.get(targetRef);
        if (targetRef != null &&
            (target == null ||
                !target.exists ||
                Bike.normalizeStatus(target.data()!['status'] as String?) !=
                    'available')) {
          throw const BikeException(
              'This bike is no longer available. Please choose another bike.');
        }
        final oldRef = oldId.isEmpty || validateId(oldId) != null
            ? null
            : _bikes.doc(oldId);
        final old = oldRef == null ? null : await tx.get(oldRef);
        // Missing legacy bike documents can be replaced without a migration.
        if (old != null && old.exists) {
          if (Bike.normalizeStatus(old.data()!['status'] as String?) !=
              'rented') {
            throw const BikeException(
                'The old bike’s status is inconsistent. Please review its details.');
          }
          tx.update(oldRef!, {
            'status': returnedStatus,
            'updatedAt': FieldValue.serverTimestamp()
          });
        }
        if (targetRef != null) {
          tx.update(targetRef,
              {'status': 'rented', 'updatedAt': FieldValue.serverTimestamp()});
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
          'returnedStatus': returnedStatus,
          'read': false,
          'createdAt': FieldValue.serverTimestamp()
        });
      }, timeout: const Duration(seconds: 20), maxAttempts: 3);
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
            'Unable to verify the change. Check your connection and reopen the client before retrying.');
      }
      rethrow;
    }
  }
}
