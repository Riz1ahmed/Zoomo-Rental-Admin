// Test-only doubles record transaction operations without writing to Firebase.
// ignore_for_file: subtype_of_sealed_class

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

class MemoryFirestore implements FirebaseFirestore {
  final documents = <String, Map<String, dynamic>>{};
  int transactionWrites = 0;
  bool loseAcknowledgement = false;
  int _nextId = 0;
  void Function()? beforeTransaction;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      MemoryCollection(this, collectionPath);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    final hook = beforeTransaction;
    beforeTransaction = null;
    hook?.call();
    final transaction = MemoryTransaction(this);
    final result = await transactionHandler(transaction);
    // Resolve server timestamp sentinels like a committed Firestore snapshot.
    final now = Timestamp.now();
    documents.addAll(
      transaction.writes.map(
        (path, fields) => MapEntry(
          path,
          fields.map(
            (key, value) => MapEntry(key, value is FieldValue ? now : value),
          ),
        ),
      ),
    );
    for (final path in transaction.deleted) {
      documents.remove(path);
    }
    transactionWrites += transaction.writes.length;
    if (loseAcknowledgement) {
      throw TimeoutException('Test lost confirmation response');
    }
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MemoryCollection implements CollectionReference<Map<String, dynamic>> {
  final MemoryFirestore database;
  @override
  final String path;

  MemoryCollection(this.database, this.path);

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      MemoryReference(
        database,
        '${this.path}/${path ?? 'notification-${database._nextId++}'}',
      );

  @override
  Future<DocumentReference<Map<String, dynamic>>> add(
    Map<String, dynamic> data,
  ) async {
    final ref = doc() as MemoryReference;
    database.documents[ref.path] = data.map(
      (key, value) =>
          MapEntry(key, value is FieldValue ? Timestamp.now() : value),
    );
    return ref;
  }

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => MemoryQuerySnapshot(
    database.documents.entries
        .where(
          (entry) =>
              entry.key.startsWith('$path/') &&
              entry.key.split('/').length == path.split('/').length + 1,
        )
        .map((entry) => MemoryQueryDocument(database, entry.key, entry.value))
        .toList(),
  );

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => Stream.fromFuture(get());

  @override
  Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) => _MemoryEqualityQuery(this, field as String, isEqualTo);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Supports the equality/limit query used for username availability.
class _MemoryEqualityQuery implements Query<Map<String, dynamic>> {
  final MemoryCollection collection;
  final String field;
  final Object? expected;
  final int? resultLimit;
  _MemoryEqualityQuery(
    this.collection,
    this.field,
    this.expected, [
    this.resultLimit,
  ]);
  @override
  Query<Map<String, dynamic>> limit(int limit) =>
      _MemoryEqualityQuery(collection, field, expected, limit);
  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    final docs = (await collection.get(options)).docs
        .where((doc) => doc.data()[field] == expected);
    return MemoryQuerySnapshot(
      (resultLimit == null ? docs : docs.take(resultLimit!)).toList(),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MemoryReference implements DocumentReference<Map<String, dynamic>> {
  final MemoryFirestore database;
  @override
  final String path;

  MemoryReference(this.database, this.path);

  @override
  String get id => path.split('/').last;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      MemoryCollection(database, '$path/$collectionPath');

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => MemorySnapshot(id, database.documents[path]);

  @override
  Future<void> update(Map<Object, Object?> data) async {
    database.documents[path]!.addAll(
      data.map((key, value) => MapEntry(key as String, value)),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MemorySnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  final Map<String, dynamic>? _data;

  MemorySnapshot(this.id, this._data);

  @override
  bool get exists => _data != null;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MemoryTransaction implements Transaction {
  final MemoryFirestore database;
  final writes = <String, Map<String, dynamic>>{};

  MemoryTransaction(this.database);

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> documentReference,
  ) async => MemorySnapshot(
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
  Transaction delete(DocumentReference documentReference) {
    deleted.add(documentReference.path);
    return this;
  }

  final deleted = <String>[];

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

class MemoryQuerySnapshot implements QuerySnapshot<Map<String, dynamic>> {
  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
  MemoryQuerySnapshot(this.docs);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MemoryQueryDocument extends MemorySnapshot
    implements QueryDocumentSnapshot<Map<String, dynamic>> {
  final MemoryFirestore database;
  final String path;
  MemoryQueryDocument(this.database, this.path, Map<String, dynamic> data)
    : super(path.split('/').last, data);
  @override
  Map<String, dynamic> data() => super.data()!;
  @override
  DocumentReference<Map<String, dynamic>> get reference =>
      MemoryReference(database, path);
}
