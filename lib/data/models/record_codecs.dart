import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/domain/entities/record_instant.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';

RecordInstant? recordInstant(Timestamp? timestamp) => timestamp == null
    ? null
    : RecordInstant(timestamp.seconds, timestamp.nanoseconds);

class FirestorePageCursor implements PageCursor {
  final DocumentSnapshot<Map<String, dynamic>> document;
  const FirestorePageCursor(this.document);
}
