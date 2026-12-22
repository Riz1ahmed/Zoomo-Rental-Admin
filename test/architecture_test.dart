import 'dart:io';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/record_instant.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/usecases/client_usecases.dart';
import 'package:flutter_test/flutter_test.dart';

class _ClientRepository implements ClientRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('Firebase SDK imports are confined to the data layer', () {
    final violations = <String>[];
    for (final file
        in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart') || file.path.startsWith('lib/data/')) {
        continue;
      }
      final source = file.readAsStringSync();
      if (source.contains('package:cloud_firestore/') ||
          source.contains('package:firebase_')) {
        violations.add(file.path);
      }
    }
    expect(violations, isEmpty);
  });
  test('domain never imports presentation, Flutter, or data', () {
    for (final file in Directory('lib/domain')
        .listSync(recursive: true)
        .whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      expect(
          source.contains('package:flutter/') ||
              source.contains('package:ebike_admin/presentation/') ||
              source.contains('package:ebike_admin/data/'),
          false,
          reason: file.path);
    }
  });
  test('client edits do not include a stale due date', () {
    final client = ClientModel(
        id: 'x',
        username: 'x',
        password: '',
        nextPaymentDate: DateTime(2027, 1, 1),
        paymentDayOfMonth: 1);
    final useCases = ClientUseCases(_ClientRepository());
    expect(
        useCases.changes(client, client.copyWith(fullName: 'Other'),
            dateChanged: false),
        {'fullName': 'Other'});
    expect(
        useCases.changes(
            client,
            client.copyWith(
                nextPaymentDate: DateTime(2027, 1, 2), paymentDayOfMonth: 2),
            dateChanged: true),
        {'nextPaymentDate': DateTime(2027, 1, 2), 'paymentDayOfMonth': 2});
  });
  test('record timestamp preserves ordering at nanosecond resolution', () {
    const a = RecordInstant(100, 1);
    const b = RecordInstant(100, 2);
    expect(a.compareTo(b), lessThan(0));
    expect(a, isNot(b));
    expect(a, const RecordInstant(100, 1));
  });
}
