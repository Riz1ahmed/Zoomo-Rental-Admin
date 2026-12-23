import 'package:ebike_admin/core/errors/client_errors.dart';
import 'package:ebike_admin/core/utils/username_utils.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_firestore.dart';

void main() {
  test('Accepts only lowercase ASCII letters, numbers and underscore', () {
    for (final username in ['rizwan_01', 'demo', 'abc123', '_', '0']) {
      expect(FirestoreService.validateUsername(username), isNull);
    }
    expect(normalizeClientUsername('RIZWAN_01'), 'rizwan_01');
  });

  test('Rejects empty, whitespace, Unicode, path and other symbols', () {
    for (final username in [
      '',
      '   ',
      ' RIZWAN',
      'RIZWAN ',
      'RIZ WAN',
      'a\tb',
      'user/name',
      'a\nb',
      'a\r',
      '.',
      '..',
      '__name__',
      'RIZWAN-01',
      'ALICE',
      'bOb',
      'user.name',
      'a@b',
      'রিজওয়ান',
      'é',
      'Ａ',
      'a\u00a0b',
    ]) {
      expect(
        FirestoreService.validateUsername(username),
        isNotNull,
        reason: username,
      );
    }
    expect(FirestoreService.validateUsername('a' * 500), isNull);
    expect(FirestoreService.validateUsername('a' * 501), isNotNull);
  });

  test(
    'Creation validates raw lowercase input and rejects duplicate names',
    () async {
      final db = MemoryFirestore();
      final service = FirestoreService(firestore: db);
      for (final invalid in [
        ' ALICE',
        'AL ICE',
        'alice-1',
        'Älice',
        'ALICE_1',
      ]) {
        await expectLater(
          service.createClient(username: invalid, password: 'test'),
          throwsArgumentError,
        );
      }
      expect(db.documents, isEmpty);
      await service.createClient(username: 'alice_1', password: 'test');
      expect(db.documents['clients/alice_1']!['username'], 'alice_1');
      expect(await service.usernameExists('Alice_1'), isTrue);
      await expectLater(
        service.createClient(username: 'alice_1', password: 'other'),
        throwsA(isA<DuplicateClientUsernameException>()),
      );
      expect(db.documents['clients/alice_1']!['password'], 'test');
    },
  );

  test('Legacy auto-ID normalized names and retired names block new collisions without edits', () async {
    final db = MemoryFirestore();
    final service = FirestoreService(firestore: db);
    db.documents['clients/legacy-id'] = {'username': 'bob', 'password': 'old'};
    db.documents['deletedUsernames/carol'] = {'clientId': 'retired'};
    for (final username in ['bob', 'carol']) {
      await expectLater(
        service.createClient(username: username, password: 'new'),
        throwsA(isA<DuplicateClientUsernameException>()),
      );
    }
    expect(db.documents['clients/legacy-id'], {
      'username': 'bob',
      'password': 'old',
    });
    expect(db.documents.length, 2);
    expect(db.transactionWrites, 0);
  });

  test('Deleting legacy punctuation username keeps its original tombstone protection', () async {
    final db = MemoryFirestore();
    final service = FirestoreService(firestore: db);
    db.documents['clients/legacy'] = {'username': 'Old-Name', 'bikeNumber': ''};
    await service.deleteClient('legacy', expectedUsername: 'Old-Name');
    expect(db.documents['deletedUsernames/old-name'], {'clientId': 'legacy'});
    expect(db.documents['deletedClients/legacy']!['cleanupStatus'], 'pending');
  });
}
