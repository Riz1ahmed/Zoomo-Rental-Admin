import 'package:ebike_admin/data/models/message_data_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_status_notice.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_firestore.dart';

void main() {
  late MemoryFirestore db;
  late FirestoreService service;

  List<Map<String, dynamic>> messages() => db.documents.entries
      .where((entry) => entry.key.startsWith('messages/'))
      .map((entry) => entry.value)
      .toList();

  void expectNotice(ClientStatusNotice notice) {
    final message = messages().last;
    expect(message['title'], notice.title);
    expect(message['message'], notice.message);
    expect(message['clientId'], 'alice');
    expect(message['username'], 'alice');
    expect(message['clientName'], 'Alice Example');
    expect(message['type'], 'account');
    expect(message['pushRequested'], isTrue);
    expect(message.containsKey('read'), isFalse);
    expect(message['createdAt'], isA<Timestamp>());
  }

  setUp(() {
    db = MemoryFirestore();
    service = FirestoreService(firestore: db);
    db.documents['clients/alice'] = {
      'username': 'alice',
      'fullName': 'Alice Example',
      'status': 'active',
      'bikeNumber': '',
    };
  });

  test('Manual messages omit server read and legacy read values do not affect decoding', () async {
    await service.sendNotification('alice', 'Test title', 'Test message');
    final message = messages().single;
    expect(message.containsKey('read'), isFalse);
    expect(message['type'], 'manual');
    expect(message['pushRequested'], isTrue);
    for (final legacyRead in [true, false, null, 'legacy']) {
      final legacy = {...message, 'read': legacyRead};
      final mapped = notificationFromDoc(
        'alice',
        MemoryQueryDocument(db, 'messages/legacy', legacy),
      );
      expect(mapped.title, 'Test title');
      expect(mapped.message, 'Test message');
      expect(MessageDataModel.fromJson(legacy).type, 'manual');
      expect(
        legacy.containsKey('read'),
        isTrue,
        reason: 'Decoding must not mutate any old document',
      );
    }
  });
  test('Admin history displays all legacy and canonical types; DTO preserves stored category', () {
    final cases = <Object?>[
      'account',
      'statusChange',
      'payment',
      'bikeAssignment',
      'manual',
      'future-type',
      null,
      4,
    ];
    for (final type in cases) {
      final data = <String, dynamic>{
        'title': 'Account change',
        'message': 'Message',
        'type': type,
      };
      final doc = MemoryQueryDocument(db, 'messages/sample', data);
      final mapped = notificationFromDoc('alice', doc);
      expect(
        MessageDataModel.fromJson(data).type,
        type is String ? type : null,
      );
      expect(mapped.title, 'Account change');
      expect(mapped.message, 'Message');
    }
  });
  test('approval queues one notification only for exact reviewed information version', () async {
    final reviewed = DateTime.utc(2026, 12, 22, 12);
    db.documents['clients/alice']!['status'] = 'pendingConfirmation';
    db.documents['clients/alice']!['infoUpdatedAt'] = Timestamp.fromDate(
      reviewed,
    );
    expect(
      await service.confirmClient(
        'alice',
        reviewed.subtract(const Duration(seconds: 1)),
      ),
      isFalse,
    );
    expect(await service.confirmClient('missing', reviewed), isFalse);
    expect(messages(), isEmpty);
    expect(db.transactionWrites, 0);
    final exactReviewedDate =
        (db.documents['clients/alice']!['infoUpdatedAt'] as Timestamp).toDate();
    expect(await service.confirmClient('alice', exactReviewedDate), isTrue);
    expect(db.documents['clients/alice']!['status'], 'active');
    expectNotice(ClientStatusNotice.approved);
    expect(await service.confirmClient('alice', exactReviewedDate), isFalse);
    expect(messages(), hasLength(1));
    expect(db.transactionWrites, 2);
  });

  test(
    'lost approval acknowledgement recovers true, reapproval remains false',
    () async {
      db.documents['clients/alice']!['status'] = 'pendingConfirmation';
      db.loseAcknowledgement = true;
      expect(await service.confirmClient('alice', null), isTrue);
      expectNotice(ClientStatusNotice.approved);
      expect(await service.confirmClient('alice', null), isFalse);
      expect(messages(), hasLength(1));
      expect(db.transactionWrites, 2);
    },
  );

  test(
    'status changes atomically create one customer message per transition',
    () async {
      await service.setStatus('alice', ClientStatus.blocked);
      expect(db.documents['clients/alice']!['status'], 'blocked');
      expectNotice(ClientStatusNotice.blocked);
      expect(db.transactionWrites, 2);

      await service.setStatus('alice', ClientStatus.active);
      expect(db.documents['clients/alice']!['status'], 'active');
      expectNotice(ClientStatusNotice.unblocked);
      expect(db.transactionWrites, 4);

      await service.setInactive(
        'alice',
        inactive: true,
        expectedStatus: ClientStatus.active,
      );
      expect(db.documents['clients/alice']!['status'], 'inactive');
      expect(
        db.documents['clients/alice']!['inactivePreviousStatus'],
        'active',
      );
      expectNotice(ClientStatusNotice.inactive);
      expect(db.transactionWrites, 6);

      await service.setInactive(
        'alice',
        inactive: false,
        expectedStatus: ClientStatus.inactive,
      );
      expect(db.documents['clients/alice']!['status'], 'active');
      expectNotice(ClientStatusNotice.reactivated);
      expect(db.transactionWrites, 8);
      expect(messages(), hasLength(4));
    },
  );

  test(
    'same-target and repeated lifecycle requests produce no duplicate notice',
    () async {
      expect(await service.setStatus('alice', ClientStatus.active), isFalse);
      expect(db.transactionWrites, 0);
      expect(await service.setStatus('alice', ClientStatus.blocked), isTrue);
      expect(await service.setStatus('alice', ClientStatus.blocked), isFalse);
      expect(
        await service.setInactive(
          'alice',
          inactive: true,
          expectedStatus: ClientStatus.blocked,
        ),
        isTrue,
      );
      expect(
        await service.setInactive(
          'alice',
          inactive: true,
          expectedStatus: ClientStatus.blocked,
        ),
        isFalse,
      );
      await service.setInactive(
        'alice',
        inactive: false,
        expectedStatus: ClientStatus.inactive,
      );
      expect(db.documents['clients/alice']!['status'], 'blocked');
      await expectLater(
        service.setInactive(
          'alice',
          inactive: false,
          expectedStatus: ClientStatus.inactive,
        ),
        throwsStateError,
      );
      expect(messages(), hasLength(3));
      expect(db.transactionWrites, 6);
    },
  );

  test(
    'lost server acknowledgement is recovered by this exact notice document',
    () async {
      db.loseAcknowledgement = true;
      await service.setStatus('alice', ClientStatus.blocked);
      expectNotice(ClientStatusNotice.blocked);
      await service.setStatus('alice', ClientStatus.blocked);
      expect(messages(), hasLength(1));

      await service.setStatus('alice', ClientStatus.active);
      expectNotice(ClientStatusNotice.unblocked);
      await service.setInactive(
        'alice',
        inactive: true,
        expectedStatus: ClientStatus.active,
      );
      expectNotice(ClientStatusNotice.inactive);
      await service.setInactive(
        'alice',
        inactive: false,
        expectedStatus: ClientStatus.inactive,
      );
      expectNotice(ClientStatusNotice.reactivated);
      expect(messages(), hasLength(4));
      expect(db.documents['clients/alice']!['status'], 'active');
      expect(db.transactionWrites, 8);
    },
  );

  test('rejected transitions do not emit messages or mutate account', () async {
    db.documents['clients/alice']!['bikeNumber'] = 'A';
    await expectLater(
      service.setInactive(
        'alice',
        inactive: true,
        expectedStatus: ClientStatus.active,
      ),
      throwsStateError,
    );
    await expectLater(
      service.setStatus('alice', ClientStatus.inactive),
      throwsStateError,
    );
    db.documents['clients/alice']!['bikeNumber'] = '';
    db.documents['clients/alice']!['status'] = 'pendingInfo';
    await expectLater(
      service.setStatus('alice', ClientStatus.blocked),
      throwsStateError,
    );
    await expectLater(
      service.setInactive(
        'alice',
        inactive: true,
        expectedStatus: ClientStatus.active,
      ),
      throwsStateError,
    );
    expect(db.documents['clients/alice']!['status'], 'pendingInfo');
    expect(db.transactionWrites, 0);
    expect(messages(), isEmpty);
  });
}
