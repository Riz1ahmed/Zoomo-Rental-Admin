import 'package:ebike_admin/core/errors/client_errors.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'support/memory_firestore.dart';

// Simulate availability being checked before another admin deleted an account.
class _StaleAvailability extends FirestoreService {
  _StaleAvailability(MemoryFirestore db) : super(firestore: db);
  @override
  Future<bool> usernameExists(String username) async => false;
}

void main() {
  test(
      'Creation transaction rejects retired usernames even with stale availability',
      () async {
    for (final path in ['deletedClients/alice', 'deletedUsernames/alice']) {
      final db = MemoryFirestore();
      db.documents[path] = {};
      await expectLater(
          _StaleAvailability(db)
              .createClient(username: 'alice', password: 'test'),
          throwsA(isA<DuplicateClientUsernameException>()));
      expect(db.documents.containsKey('clients/alice'), false);
    }
  });
  test('Missing client is an idempotent retry with no extra writes', () async {
    final db = MemoryFirestore();
    await FirestoreService(firestore: db)
        .deleteClient('gone', expectedUsername: 'gone');
    expect(db.documents, isEmpty);
  });
}
