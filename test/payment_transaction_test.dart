import 'package:ebike_admin/core/errors/client_errors.dart';
// Test-only doubles record transaction operations without writing to Firebase.
// ignore_for_file: subtype_of_sealed_class

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryFirestore implements FirebaseFirestore {
  final documents = <String, Map<String, dynamic>>{};
  int transactionWrites = 0;
  bool loseAcknowledgement = false;
  int _nextId = 0;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      _MemoryCollection(this, collectionPath);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    final transaction = _MemoryTransaction(this);
    final result = await transactionHandler(transaction);
    documents.addAll(transaction.writes);
    transactionWrites += transaction.writes.length;
    if (loseAcknowledgement) {
      throw TimeoutException('Test lost confirmation response');
    }
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoryCollection implements CollectionReference<Map<String, dynamic>> {
  final _MemoryFirestore database;
  @override
  final String path;

  _MemoryCollection(this.database, this.path);

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _MemoryReference(
        database,
        '${this.path}/${path ?? 'notification-${database._nextId++}'}',
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoryReference implements DocumentReference<Map<String, dynamic>> {
  final _MemoryFirestore database;
  @override
  final String path;

  _MemoryReference(this.database, this.path);

  @override
  String get id => path.split('/').last;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      _MemoryCollection(database, '$path/$collectionPath');

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => _MemorySnapshot(id, database.documents[path]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemorySnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  final Map<String, dynamic>? _data;

  _MemorySnapshot(this.id, this._data);

  @override
  bool get exists => _data != null;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoryTransaction implements Transaction {
  final _MemoryFirestore database;
  final writes = <String, Map<String, dynamic>>{};

  _MemoryTransaction(this.database);

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> documentReference,
  ) async => _MemorySnapshot(
    documentReference.id,
    database.documents[documentReference.path],
  ) as DocumentSnapshot<T>;

  @override
  Transaction update(
    DocumentReference documentReference,
    Map<String, dynamic> data,
  ) {
    writes[documentReference.path] = {
      ...database.documents[documentReference.path]!,
      ...data,
    };
    return this;
  }

  @override
  Transaction set<T>(
    DocumentReference<T> documentReference,
    T data, [
    SetOptions? options,
  ]) {
    writes[documentReference.path] = data as Map<String, dynamic>;
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final due = DateTime(2027, 1, 31);

  _MemoryFirestore databaseWithClient() => _MemoryFirestore()
    ..documents['clients/example'] = {
      'username': 'example',
      'fullName': 'Example Client',
      'rentalAmount': '150',
      'status': 'active',
      'nextPaymentDate': Timestamp.fromDate(due),
    };

  test('One confirmation writes a global payment record, due date and notification', () async {
    final database = databaseWithClient();
    final service = FirestoreService(firestore: database);
    final result = await service.confirmPayment('example', due);

    expect(result.nextPaymentDate, DateTime(2027, 2, 28));
    expect(database.transactionWrites, 3);
    final saved = database.documents['clients/example']!;
    expect(
      (saved['nextPaymentDate'] as Timestamp).toDate(),
      DateTime(2027, 2, 28),
    );
    expect(saved['paymentDayOfMonth'], 31);
    final payment = database.documents['payments/example_2027-01']!;
    expect(payment['clientId'], 'example');
    expect(payment['username'], 'example');
    expect(payment['clientName'], 'Example Client');
    expect(payment['billingMonth'], '2027-01');
    expect(payment['amount'], '150');
    expect((payment['dueDate'] as Timestamp).toDate(), due);
    expect(
      (payment['nextPaymentDate'] as Timestamp).toDate(),
      DateTime(2027, 2, 28),
    );
    final notification = database.documents.entries
        .singleWhere((entry) => entry.key.startsWith('messages/'))
        .value;
    expect(notification['title'], 'Payment Confirmed');
    expect(notification['message'], contains('January 2027'));
    expect(notification['pushRequested'], isTrue);
    expect(notification.containsKey('read'), isFalse);
    expect(notification['clientId'], 'example');

    await expectLater(
      service.confirmPayment('example', due),
      throwsA(isA<PaymentDateChangedException>()),
    );
    expect(database.transactionWrites, 3);
    expect(
      database.documents.keys
          .where((path) => path.startsWith('messages/'))
          .length,
      1,
    );

    // Even manually resetting the date cannot create another payment for the month.
    saved['nextPaymentDate'] = Timestamp.fromDate(due);
    await expectLater(
      service.confirmPayment('example', due),
      throwsA(isA<PaymentAlreadyRecordedException>()),
    );
    expect(database.transactionWrites, 3);
    expect(
      database.documents.keys
          .where((path) => path.startsWith('payments/'))
          .length,
      1,
    );
  });

  test(
    'A lost acknowledgement is recovered from the committed notification',
    () async {
      final database = databaseWithClient()..loseAcknowledgement = true;
      final service = FirestoreService(firestore: database);
      final result = await service.confirmPayment('example', due);
      expect(result.nextPaymentDate, DateTime(2027, 2, 28));
      expect(database.transactionWrites, 3);
      expect(
        database.documents.containsKey('payments/example_2027-01'),
        isTrue,
      );
    },
  );

  test(
    'Historical amounts are retained when the next month has a different rent',
    () async {
      final database = databaseWithClient();
      final service = FirestoreService(firestore: database);
      final first = await service.confirmPayment('example', due);
      database.documents['clients/example']!['rentalAmount'] = '175';
      final second = await service.confirmPayment(
        'example',
        first.nextPaymentDate,
      );

      expect(second.nextPaymentDate, DateTime(2027, 3, 31));
      expect(database.documents['payments/example_2027-01']!['amount'], '150');
      expect(database.documents['payments/example_2027-02']!['amount'], '175');
    },
  );
}
