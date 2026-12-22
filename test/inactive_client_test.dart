import 'package:ebike_admin/data/models/client_mapper.dart';
import 'package:ebike_admin/core/errors/bike_error.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:ebike_admin/data/datasources/remote/bike_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_firestore.dart';

void main() {
  late MemoryFirestore db;
  late FirestoreService service;
  setUp(() {
    db = MemoryFirestore();
    service = FirestoreService(firestore: db);
    db.documents['clients/alice'] = {
      'username': 'alice',
      'status': 'active',
      'bikeNumber': '',
      'fullName': 'Alice',
      'passportUrl': 'saved-document',
      'rentalAmount': '100',
    };
    db.documents['payments/old'] = {'clientId': 'alice'};
    db.documents['messages/old'] = {'clientId': 'alice'};
  });
  test(
    'Inactive appears only in its filter, including when a payment is due',
    () {
      final now = DateTime(2027, 1, 1);
      final client = ClientModel(
        id: 'alice',
        username: 'alice',
        password: '',
        status: ClientStatus.inactive,
        nextPaymentDate: now,
      );
      for (final filter in ClientFilter.values) {
        expect(filter.matches(client, now), filter == ClientFilter.inactive);
      }
      expect(ClientMapper.statusFromString('inactive'), ClientStatus.inactive);
    },
  );
  test(
    'Deactivate/reactivate preserves information, history and prior status',
    () async {
      for (final status in ClientStatus.values.where(
        (s) => s != ClientStatus.inactive,
      )) {
        db.documents['clients/alice']!['status'] = status.name;
        await service.setInactive(
          'alice',
          inactive: true,
          expectedStatus: status,
        );
        await service.setInactive(
          'alice',
          inactive: true,
          expectedStatus: status,
        );
        expect(db.documents['clients/alice']!['status'], 'inactive');
        await service.setInactive(
          'alice',
          inactive: false,
          expectedStatus: ClientStatus.inactive,
        );
        expect(db.documents['clients/alice']!['status'], status.name);
        expect(db.documents['clients/alice']!['passportUrl'], 'saved-document');
        expect(db.documents['clients/alice']!['rentalAmount'], '100');
        expect(db.documents.containsKey('payments/old'), true);
        expect(db.documents.containsKey('messages/old'), true);
      }
    },
  );
  test(
    'Assigned bike and stale status prevent deactivation without writes',
    () async {
      db.documents['clients/alice']!['bikeNumber'] = 'A';
      await expectLater(
        service.setInactive(
          'alice',
          inactive: true,
          expectedStatus: ClientStatus.active,
        ),
        throwsStateError,
      );
      db.documents['clients/alice']!['bikeNumber'] = '';
      db.documents['clients/alice']!['status'] = 'blocked';
      await expectLater(
        service.setInactive(
          'alice',
          inactive: true,
          expectedStatus: ClientStatus.active,
        ),
        throwsStateError,
      );
      expect(db.transactionWrites, 0);
    },
  );
  test('Inactive cannot be unblocked, assigned a bike or charged by a stale screen', () async {
    await service.setInactive(
      'alice',
      inactive: true,
      expectedStatus: ClientStatus.active,
    );
    final writes = db.transactionWrites;
    await expectLater(
      service.setStatus('alice', ClientStatus.active),
      throwsStateError,
    );
    await expectLater(
      service.confirmPayment('alice', DateTime(2027, 1, 1)),
      throwsStateError,
    );
    await expectLater(
      BikeService(db).changeBike(
        clientId: 'alice',
        expectedOldId: '',
        newId: 'A',
        returnedStatus: BikeStatus.available,
      ),
      throwsA(isA<BikeException>()),
    );
    expect(db.transactionWrites, writes);
  });
}
