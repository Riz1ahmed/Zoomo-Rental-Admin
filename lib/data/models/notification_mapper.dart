import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/data/models/record_codecs.dart';

class NotificationMapper {
  static ClientNotification fromDoc(
    String clientId,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return ClientNotification(
      id: doc.id,
      clientId: clientId,
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      createdAt: recordInstant(data['createdAt'] as Timestamp?),
      cursor: FirestorePageCursor(doc),
      username: data['username'] as String?,
      clientName: data['clientName'] as String? ?? '',
    );
  }
}
