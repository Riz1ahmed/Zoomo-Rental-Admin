import 'package:ebike_admin/core/errors/bike_error.dart';
import 'package:ebike_admin/data/models/bike_data_model.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/data/datasources/remote/bike_service.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_firestore.dart';

void main() {
  late MemoryFirestore db;
  late BikeService service;
  setUp(() {
    db = MemoryFirestore();
    service = BikeService(db);
  });

  Future<void> create(
    String id, {
    BikeStatus status = BikeStatus.available,
  }) async {
    await service.createBike(id: id, color: 'black', status: status);
    // Synthetic legacy metadata for existing hidden-editor/stale-review regressions.
    db.documents['bikes/${BikeService.normalizeId(id)}']!['mainBatteryId'] =
        'BAT-1';
  }

  void client(String id, String bike) {
    db.documents['clients/$id'] = {'username': id, 'bikeNumber': bike};
  }

  Future<void> assign(
    String clientId,
    String old,
    String next, {
    BikeStatus returned = BikeStatus.available,
  }) => service.changeBike(
    clientId: clientId,
    expectedOldId: old,
    newId: next,
    returnedStatus: returned,
  );

  test(
    'New bikes save optional notes without writing a main battery field',
    () async {
      await service.createBike(
        id: 'NEW',
        color: 'white',
        status: BikeStatus.available,
        notes: ' Optional note ',
      );
      expect(db.documents['bikes/NEW']!['notes'], 'Optional note');
      expect(db.documents['bikes/NEW']!.containsKey('mainBatteryId'), false);
      await service.createBike(
        id: 'EMPTY',
        color: 'black',
        status: BikeStatus.available,
      );
      expect(db.documents['bikes/EMPTY']!['notes'], '');
      expect(db.documents['bikes/EMPTY']!.containsKey('mainBatteryId'), false);
    },
  );

  test('Bike status codec round trips all canonical stored strings', () {
    final expected = <BikeStatus, String>{
      BikeStatus.available: 'available',
      BikeStatus.rented: 'rented',
      BikeStatus.unavailable: 'unavailable',
      BikeStatus.sold: 'sold',
    };
    for (final status in BikeStatus.values) {
      expect(bikeStatusToString(status), expected[status]);
      expect(bikeStatusFromString(expected[status]), status);
    }
    expect(bikeStatusFromString('free'), BikeStatus.available);
    expect(bikeStatusFromString('assigned'), BikeStatus.rented);
    for (final invalid in <String?>[null, '', 'busy', 'invalid', 'AVAILABLE']) {
      expect(bikeStatusFromString(invalid), BikeStatus.unavailable);
    }
  });

  test('Unknown or missing bike statuses cannot be assigned', () async {
    client('alice', '');
    for (final raw in <String?>[null, 'unknown']) {
      await create('A');
      if (raw == null) {
        db.documents['bikes/A']!.remove('status');
      } else {
        db.documents['bikes/A']!['status'] = raw;
      }
      final mapped = bikeFromDoc(MemorySnapshot('A', db.documents['bikes/A']));
      expect(mapped.status, BikeStatus.unavailable);
      await expectLater(
        assign('alice', '', 'A'),
        throwsA(isA<BikeException>()),
      );
      expect(db.documents['clients/alice']!['bikeNumber'], '');
      expect(db.documents['bikes/A']!['status'], raw);
      db.documents.remove('bikes/A');
    }
  });

  test('Manual creation and returned status cannot use Rented', () async {
    await expectLater(
      create('A', status: BikeStatus.rented),
      throwsA(isA<BikeException>()),
    );
    expect(db.documents.containsKey('bikes/A'), false);
    client('alice', '');
    await create('A');
    await assign('alice', '', 'A');
    await expectLater(
      assign('alice', 'A', '', returned: BikeStatus.rented),
      throwsA(isA<BikeException>()),
    );
    expect(db.documents['clients/alice']!['bikeNumber'], 'A');
    expect(db.documents['bikes/A']!['status'], 'rented');
  });

  test('Bike assignment, replacement and return messages have no server read field', () async {
    client('alice', '');
    await create('A');
    await create('B');
    await assign('alice', '', 'A');
    await assign('alice', 'A', 'B');
    await assign('alice', 'B', '');
    final messages = db.documents.entries
        .where((entry) => entry.key.startsWith('messages/'))
        .map((entry) => entry.value);
    expect(messages, hasLength(3));
    expect(messages.map((message) => message['title']), [
      'Bike Assigned',
      'Bike Changed',
      'Bike Returned',
    ]);
    for (final message in messages) {
      expect(message.containsKey('read'), isFalse);
      expect(message['type'], 'bikeAssignment');
      expect(message['pushRequested'], isTrue);
    }
  });
  test('Bike IDs are normalized and invalid IDs rejected', () {
    expect(BikeService.normalizeId(' zm-01 '), 'ZM-01');
    expect(BikeService.validateId('zm-01'), isNull);
    for (final id in ['', '../bad', 'bad/id', 'space id', '__reserved__']) {
      expect(BikeService.validateId(id), isNotNull);
    }
  });

  test('Unique ID creation cannot overwrite an existing bike', () async {
    expect(await service.idAvailable('zm-01'), isTrue);
    await create(' zm-01 ');
    expect(db.documents['bikes/ZM-01']!['status'], 'available');
    expect(await service.idAvailable('ZM-01'), isFalse);
    await expectLater(create('zm-01'), throwsA(isA<BikeException>()));
    expect(db.documents.length, 1);
  });

  test('Assignment and exchange update both bikes, client and notification atomically', () async {
    client('alice', '');
    await create('A');
    await create('B');
    await assign('alice', '', 'A');
    expect(db.documents['bikes/A']!['status'], 'rented');
    expect(db.documents['clients/alice']!['bikeNumber'], 'A');
    await assign('alice', 'A', 'B', returned: BikeStatus.unavailable);
    expect(db.documents['bikes/A']!['status'], 'unavailable');
    expect(db.documents['bikes/B']!['status'], 'rented');
    expect(db.documents['clients/alice']!['bikeNumber'], 'B');
    final history = db.documents.entries
        .where((e) => e.key.startsWith('messages/'))
        .map((e) => e.value)
        .toList();
    expect(history.length, 2);
    expect(history.last['oldBikeNumber'], 'A');
    expect(history.last['newBikeNumber'], 'B');
    expect(history.last['pushRequested'], true);
    expect(history.last['clientId'], 'alice');
    expect(db.documents['bikes/B']!.containsKey('clientId'), false);
  });

  test('Unavailable or already assigned bike rejects assignment without partial writes', () async {
    client('alice', '');
    client('bob', '');
    await create('A');
    await create('B', status: BikeStatus.unavailable);
    await assign('alice', '', 'A');
    final writes = db.transactionWrites;
    for (final id in ['A', 'B', 'MISSING']) {
      await expectLater(assign('bob', '', id), throwsA(isA<BikeException>()));
    }
    expect(db.transactionWrites, writes);
    expect(db.documents['clients/bob']!['bikeNumber'], '');
  });

  test(
    'Stale client selection cannot overwrite a more recent assignment',
    () async {
      client('alice', '');
      await create('A');
      await create('B');
      await assign('alice', '', 'A');
      await expectLater(
        assign('alice', '', 'B'),
        throwsA(isA<BikeException>()),
      );
      expect(db.documents['bikes/B']!['status'], 'available');
      expect(db.documents['clients/alice']!['bikeNumber'], 'A');
    },
  );

  test('Return clears client reference and makes bike free', () async {
    client('alice', '');
    await create('A');
    await assign('alice', '', 'A');
    await assign('alice', 'A', '');
    expect(db.documents['clients/alice']!['bikeNumber'], '');
    expect(db.documents['bikes/A']!['status'], 'available');
  });

  test('Legacy bike without a document can be replaced', () async {
    client('alice', 'old / test');
    await create('B');
    await assign('alice', 'old / test', 'B');
    expect(db.documents['clients/alice']!['bikeNumber'], 'B');
    expect(db.documents.containsKey('bikes/old / test'), false);
  });

  test('Creation links an unambiguous legacy bike and rejects duplicate legacy owners', () async {
    client('alice', ' zm-1 ');
    await create('ZM-1');
    expect(db.documents['clients/alice']!['bikeNumber'], 'ZM-1');
    expect(db.documents['bikes/ZM-1']!['status'], 'rented');
    client('bob', 'C');
    client('charlie', 'c');
    await expectLater(create('C'), throwsA(isA<BikeException>()));
    expect(db.documents.containsKey('bikes/C'), false);
  });

  test(
    'Notes alone can change while a bike is rented; stale notes reject',
    () async {
      client('alice', '');
      await create('A');
      db.documents['bikes/A']!['mainBatteryId'] = 'LEGACY-MAIN';
      db.documents['bikes/A']!['extra'] = 'untouched';
      final original = bikeFromDoc(
        MemorySnapshot('A', db.documents['bikes/A']),
      );
      await assign('alice', '', 'A');
      final before = Map<String, dynamic>.of(db.documents['bikes/A']!);
      await service.updateBikeNotes(original, '  New note  ');
      final after = db.documents['bikes/A']!;
      expect(after, {
        ...before,
        'notes': 'New note',
        'updatedAt': after['updatedAt'],
      });
      expect(after['status'], 'rented');
      expect(after['mainBatteryId'], 'LEGACY-MAIN');
      expect(db.documents['clients/alice']!['bikeNumber'], 'A');
      await expectLater(
        service.updateBikeNotes(original, 'Stale'),
        throwsA(isA<BikeException>()),
      );
      final current = bikeFromDoc(MemorySnapshot('A', after));
      await service.updateBikeNotes(current, '');
      expect(db.documents['bikes/A']!['notes'], '');
      expect(db.documents['bikes/A']!['status'], 'rented');
    },
  );

  test(
    'Lost acknowledgement is recovered without duplicating notifications',
    () async {
      client('alice', '');
      await create('A');
      db.loseAcknowledgement = true;
      await assign('alice', '', 'A');
      expect(db.documents['clients/alice']!['bikeNumber'], 'A');
      expect(
        db.documents.keys.where((p) => p.startsWith('messages/')).length,
        1,
      );
    },
  );

  test(
    'Deleting an assigned client moves bike to busy for inspection',
    () async {
      client('alice', '');
      await create('A');
      await assign('alice', '', 'A');
      await FirestoreService(firestore: db).deleteClient('alice');
      expect(db.documents.containsKey('clients/alice'), false);
      expect(db.documents['bikes/A']!['status'], 'unavailable');
    },
  );

  test(
    'Legacy bike statuses remain compatible with assignment and note editing',
    () async {
      client('alice', '');
      await create('A');
      db.documents['bikes/A']!['status'] = 'free';
      final legacy = bikeFromDoc(MemorySnapshot('A', db.documents['bikes/A']));
      expect(legacy.status, BikeStatus.available);
      await service.updateBikeNotes(legacy, 'Legacy bike note');
      expect(db.documents['bikes/A']!['status'], 'free');
      await assign('alice', '', 'A');
      db.documents['bikes/A']!['status'] = 'assigned';
      await assign('alice', 'A', '', returned: BikeStatus.sold);
      expect(db.documents['bikes/A']!['status'], 'sold');
      expect(bikeStatusFromString('busy'), BikeStatus.unavailable);
    },
  );

  test('Manual inventory status only writes status and version; stale/assigned updates reject', () async {
    await create('A');
    db.documents['bikes/A']!['notes'] = 'fixed note';
    db.documents['bikes/A']!['extra'] = 'untouched';
    final before = Map<String, dynamic>.from(db.documents['bikes/A']!);
    final original = bikeFromDoc(MemorySnapshot('A', before));
    await service.updateBikeStatus(original, BikeStatus.unavailable);
    final after = db.documents['bikes/A']!;
    expect(after, {
      ...before,
      'status': 'unavailable',
      'updatedAt': after['updatedAt'],
    });
    await expectLater(
      service.updateBikeStatus(original, BikeStatus.sold),
      throwsA(isA<BikeException>()),
    );
    final latest = bikeFromDoc(MemorySnapshot('A', after));
    await expectLater(
      service.updateBikeStatus(latest, BikeStatus.rented),
      throwsA(isA<BikeException>()),
    );
    await service.updateBikeStatus(latest, BikeStatus.available);
    final available = bikeFromDoc(MemorySnapshot('A', db.documents['bikes/A']));
    client('alice', '');
    await assign('alice', '', 'A');
    await expectLater(
      service.updateBikeStatus(available, BikeStatus.sold),
      throwsA(isA<BikeException>()),
    );
    final rented = bikeFromDoc(MemorySnapshot('A', db.documents['bikes/A']));
    await expectLater(
      service.updateBikeStatus(rented, BikeStatus.available),
      throwsA(isA<BikeException>()),
    );
    expect(db.documents['bikes/A']!['status'], 'rented');
    expect(db.documents['clients/alice']!['bikeNumber'], 'A');
  });

  test('Sold bikes stay in inventory but cannot be rented', () async {
    client('alice', '');
    await create('S', status: BikeStatus.sold);
    await expectLater(assign('alice', '', 'S'), throwsA(isA<BikeException>()));
    expect(db.documents['bikes/S']!['status'], 'sold');
  });

  test('Delete removes bike and every matching client reference, retaining history', () async {
    client('alice', '');
    await create('A');
    await assign('alice', '', 'A');
    client('legacy', ' a ');
    client('other', 'OTHER');
    db.documents['payments/old'] = {'clientId': 'alice'};
    await service.deleteBike('A');
    expect(db.documents.containsKey('bikes/A'), false);
    expect(db.documents['clients/alice']!['bikeNumber'], '');
    expect(db.documents['clients/legacy']!['bikeNumber'], '');
    expect(db.documents['clients/other']!['bikeNumber'], 'OTHER');
    expect(db.documents.containsKey('payments/old'), true);
    expect(
      db.documents.keys.where((key) => key.startsWith('messages/')).length,
      1,
    );
    await service.deleteBike(
      'A',
    ); // Retrying an already completed deletion is safe.
  });

  test(
    'Concurrent rental stops deletion before any reference is lost',
    () async {
      client('alice', '');
      await create('A');
      db.beforeTransaction = () {
        db.documents['bikes/A'] = {
          ...db.documents['bikes/A']!,
          'status': 'rented',
          'updatedAt': 'changed',
        };
        db.documents['clients/alice']!['bikeNumber'] = 'A';
      };
      await expectLater(service.deleteBike('A'), throwsA(isA<BikeException>()));
      expect(db.documents.containsKey('bikes/A'), true);
      expect(db.documents['clients/alice']!['bikeNumber'], 'A');
    },
  );
  test(
    'Client deletion reserves identity, retains history and is retryable',
    () async {
      client('old-random-id', 'MISSING');
      db.documents['clients/old-random-id']!['username'] = 'alice';
      db.documents['payments/paid'] = {'clientId': 'old-random-id'};
      final service = FirestoreService(firestore: db);
      await service.deleteClient(
        'old-random-id',
        expectedUsername: 'alice',
        expectedBikeNumber: 'MISSING',
      );
      await service.deleteClient('old-random-id', expectedUsername: 'alice');
      expect(
        db.documents['deletedClients/old-random-id']!['cleanupStatus'],
        'pending',
      );
      expect(
        db.documents['deletedUsernames/alice']!['clientId'],
        'old-random-id',
      );
      expect(db.documents.containsKey('payments/paid'), true);
    },
  );

  test(
    'Stale deletion confirmation cannot delete a reassigned client',
    () async {
      client('alice', 'NEW');
      await expectLater(
        FirestoreService(firestore: db).deleteClient(
          'alice',
          expectedUsername: 'alice',
          expectedBikeNumber: 'OLD',
        ),
        throwsStateError,
      );
      expect(db.documents.containsKey('clients/alice'), true);
      expect(db.documents.containsKey('deletedClients/alice'), false);
    },
  );
  test('Bike edited while confirmation is open cannot be deleted', () async {
    await create('A');
    final reviewed = bikeFromDoc(MemorySnapshot('A', db.documents['bikes/A']));
    db.documents['bikes/A']!['mainBatteryId'] = 'REPLACEMENT';
    await expectLater(
      service.deleteBike('A', expectedBike: reviewed),
      throwsA(isA<BikeException>()),
    );
    expect(db.documents.containsKey('bikes/A'), true);
  });
}
