import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Accepts valid usernames, including Unicode and uppercase input', () {
    expect(FirestoreService.validateUsername('  RIZWAN-01  '), isNull);
    expect(FirestoreService.validateUsername('রিজওয়ান'), isNull);
  });

  test('Rejects empty, invalid path, and reserved document IDs', () {
    for (final username in [
      '',
      '   ',
      'user/name',
      'a\nb',
      '.',
      '..',
      '__name__'
    ]) {
      expect(FirestoreService.validateUsername(username), isNotNull);
    }
  });

  test('Checks the UTF-8 byte limit for Storage paths', () {
    expect(FirestoreService.validateUsername('a' * 500), isNull);
    expect(FirestoreService.validateUsername('a' * 501), isNotNull);
    expect(FirestoreService.validateUsername('ক' * 167), isNotNull);
  });
}
