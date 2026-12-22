import 'package:ebike_admin/domain/entities/battery.dart';
import 'package:ebike_admin/data/mappers/battery_codec.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';

import 'support/memory_firestore.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/data/models/admin_data_model.dart';
import 'package:ebike_admin/data/models/bike_data_model.dart';
import 'package:ebike_admin/data/models/client_data_model.dart';
import 'package:ebike_admin/data/models/deleted_client_data_model.dart';
import 'package:ebike_admin/data/models/deleted_username_data_model.dart';
import 'package:ebike_admin/data/models/message_data_model.dart';
import 'package:ebike_admin/data/models/payment_data_model.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final instant = Timestamp(1797000000, 123456789);

  test('client JSON preserves Firestore fields and native timestamps', () {
    final json = <String, dynamic>{
      'username': 'demo',
      'password': 'temporary',
      'createdAt': instant,
      'fullName': 'Example',
      'status': 'inactive',
      'inactivePreviousStatus': 'blocked',
      'inactivatedAt': instant,
      'nextPaymentDate': instant,
      'showRentalAmount': false,
      'paymentDayOfMonth': 23,
      'passportUrl': 'example',
      'bikeNumber': '',
      'rentalAmount': '150',
    };
    final model = ClientDataModel.fromJson(json).copyWith(id: 'doc');
    expect(model.toJson(), json);
    expect(model.toEntity().id, 'doc');
    expect(model.toEntity().status, ClientStatus.inactive);
    expect(model.toEntity().nextPaymentDate, instant.toDate());
    expect(
      ClientDataModel.fromJson({'status': 'unknown'}).toEntity().status,
      ClientStatus.pendingInfo,
    );
    expect(const ClientDataModel(fullName: 'Edited').toJson(), {
      'fullName': 'Edited',
    });
  });

  test('client stream keeps newest-first ordering without exposing storage metadata', () async {
    final db = MemoryFirestore();
    db.documents['clients/old'] = {
      'username': 'older',
      'createdAt': Timestamp(1, 0),
      'password': 'old-pass',
    };
    db.documents['clients/new'] = {
      'username': 'newer',
      'createdAt': Timestamp(2, 0),
      'password': 'new-pass',
    };
    db.documents['clients/legacy'] = {'username': 'legacy'};
    final service = FirestoreService(firestore: db);
    final clients = await service.watchClients().first;
    expect(clients.map((client) => client.id), ['new', 'old', 'legacy']);
    expect(db.documents['clients/new']!['password'], 'new-pass');
    expect(db.documents['clients/new']!['createdAt'], Timestamp(2, 0));
    expect(db.transactionWrites, 0);
  });

  test('Battery list is authoritative, marked entries decode explicitly and legacy fallback is unmarked', () {
    final json = {
      'battery1': 'OLD-1',
      'battery2': 'OLD-2',
      'batteries': ['#BAT50', 'BAT41', '#BAT60'],
    };
    final model = ClientDataModel.fromJson(json);
    expect(model.toJson(), json);
    expect(model.toEntity().batteries, const [
      Battery(id: 'BAT50', isMain: true),
      Battery(id: 'BAT41'),
      Battery(id: 'BAT60', isMain: true),
    ]);
    expect(
      () => model.toEntity().batteries.add(const Battery(id: 'overflow')),
      throwsUnsupportedError,
    );
    expect(
      ClientDataModel.fromJson({'battery1': '', 'battery2': ' SECOND '})
          .toEntity()
          .batteries,
      const [Battery(id: 'SECOND')],
    );
    expect(
      ClientDataModel.fromJson({'battery1': 'FIRST', 'batteries': <String>[]})
          .toEntity()
          .batteries,
      isEmpty,
    );
    for (final invalid in [
      null,
      'bad',
      [''],
      ['##BAT'],
      ['BAT', ' #BAT'],
      ['BAT', '#BAT'],
      [12],
    ]) {
      expect(
        () =>
            ClientDataModel.fromJson({'batteries': invalid, 'battery1': 'OLD'})
                .toEntity(),
        throwsFormatException,
      );
    }
    expect(
      () => encodeBatteries(const [Battery(id: '#BAT')]),
      throwsFormatException,
    );
    expect(
      () => encodeBatteries(const [
        Battery(id: 'BAT'),
        Battery(id: 'BAT', isMain: true),
      ]),
      throwsFormatException,
    );
    expect(
      encodeBatteries(const [
        Battery(id: 'BAT', isMain: true),
        Battery(id: 'OTHER'),
      ]),
      ['#BAT', 'OTHER'],
    );
  });

  test(
    'Battery edits write only new list field and reject stale edits atomically',
    () async {
      final db = MemoryFirestore();
      db.documents['clients/demo'] = {
        'username': 'demo',
        'battery1': 'OLD',
        'battery2': '',
        'unrelated': true,
      };
      final service = FirestoreService(firestore: db);
      final client = (await service.getClient('demo'))!;
      const updated = [
        Battery(id: 'NEW', isMain: true),
        Battery(id: 'SECOND'),
        Battery(id: 'THIRD', isMain: true),
      ];
      await service.updateClient('demo', {
        'batteries': (original: client.batteries, updated: updated),
      });
      expect(db.documents['clients/demo'], {
        'username': 'demo',
        'battery1': 'OLD',
        'battery2': '',
        'unrelated': true,
        'batteries': ['#NEW', 'SECOND', '#THIRD'],
      });
      final receipt = db.documents.entries
          .where((entry) => entry.key.startsWith('messages/'))
          .single
          .value;
      expect(receipt['title'], 'Batteries updated');
      expect(
        receipt['message'],
        'Assigned batteries: NEW (Main), SECOND, THIRD (Main).',
      );
      expect(receipt['type'], 'battery');
      expect(receipt['clientId'], 'demo');
      expect(receipt['username'], 'demo');
      expect(receipt['pushRequested'], true);
      expect(receipt['createdAt'], isA<Timestamp>());
      expect(receipt.containsKey('read'), false);
      expect(db.transactionWrites, 2);
      await service.updateClient('demo', {
        'batteries': (original: updated, updated: updated),
      });
      expect(db.transactionWrites, 2);
      await expectLater(
        service.updateClient('demo', {
          'batteries': (original: client.batteries, updated: <Battery>[]),
        }),
        throwsStateError,
      );
      expect(db.documents['clients/demo']!['batteries'], [
        '#NEW',
        'SECOND',
        '#THIRD',
      ]);
      expect(db.transactionWrites, 2);
      db.loseAcknowledgement = true;
      await service.updateClient('demo', {
        'batteries': (original: updated, updated: <Battery>[]),
      });
      db.loseAcknowledgement = false;
      expect(db.transactionWrites, 4);
      final notices = db.documents.entries
          .where((entry) => entry.key.startsWith('messages/'))
          .map((entry) => entry.value)
          .toList();
      expect(notices, hasLength(2));
      expect(notices.last['message'], 'No batteries assigned.');
      await expectLater(
        service.updateClient('demo', {
          'batteries': (original: updated, updated: <Battery>[]),
        }),
        throwsStateError,
      );
      expect(db.transactionWrites, 4);
      expect(db.documents['clients/demo']!['batteries'], isEmpty);
      expect(db.documents['clients/demo']!['battery1'], 'OLD');
      expect((await service.getClient('demo'))!.batteries, isEmpty);
    },
  );

  test('bike JSON retains legacy raw status and timestamp precision', () {
    final json = {'color': 'white', 'status': 'free', 'updatedAt': instant};
    final model = BikeDataModel.fromJson(json).copyWith(id: 'bike1');
    expect(model.toJson(), json);
    expect(model.toEntity().status, BikeStatus.available);
    expect(model.toEntity().updatedAt!.nanoseconds, instant.nanoseconds);
    expect(
      BikeDataModel.fromJson({}).toEntity().status,
      BikeStatus.unavailable,
    );
  });

  test('message JSON never round-trips server read field or document ID', () {
    final json = {
      'clientId': 'demo',
      'type': 'statusChange',
      'title': 'Account',
      'message': 'Updated',
      'createdAt': instant,
      'pushRequested': true,
      'legacyPath': 'clients/demo/notifications/old',
    };
    final model = MessageDataModel.fromJson({
      ...json,
      'read': true,
      'id': 'wrong',
    }).copyWith(id: 'real');
    expect(model.toJson(), json);
    expect(model.toEntity().id, 'real');
    expect(model.type, 'statusChange');
    expect(MessageDataModel.fromJson({'type': 12}).type, isNull);
  });

  test('payment and support models preserve collection-specific fields', () {
    final json = {
      'clientId': 'demo',
      'amount': '150',
      'billingMonth': '2026-12',
      'notificationId': 'notification',
      'dueDate': instant,
      'confirmedAt': instant,
      'nextPaymentDate': instant,
    };
    final model = PaymentDataModel.fromJson(json);
    expect(model.toJson(), json);
    expect(model.toEntity().dueDate, instant.toDate());
    expect(
      AdminDataModel.fromJson({'username': 'demo', 'password': 'example'})
          .toJson(),
      {'username': 'demo', 'password': 'example'},
    );
    expect(
      DeletedClientDataModel.fromJson({
        'deletedAt': instant,
        'cleanupStatus': 'complete',
        'cleanedAt': instant,
      }).toJson(),
      {'deletedAt': instant, 'cleanupStatus': 'complete', 'cleanedAt': instant},
    );
    expect(DeletedUsernameDataModel.fromJson({'clientId': 'demo'}).toJson(), {
      'clientId': 'demo',
    });
  });
}
