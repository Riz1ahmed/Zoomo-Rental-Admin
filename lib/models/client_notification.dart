import 'package:cloud_firestore/cloud_firestore.dart';

import 'client_model.dart';

class ClientNotification {
  final String id;
  final String clientId;
  final String title;
  final String message;
  final Timestamp? createdAt;
  final DocumentSnapshot<Map<String, dynamic>>? snapshot;

  const ClientNotification({
    required this.id,
    required this.clientId,
    required this.title,
    required this.message,
    this.createdAt,
    this.snapshot,
  });

  factory ClientNotification.fromDoc(
    String clientId,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return ClientNotification(
      id: doc.id,
      clientId: clientId,
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      createdAt: data['createdAt'] as Timestamp?,
      snapshot: doc,
    );
  }

  String get deletedRecipientLabel {
    final data = snapshot?.data();
    final username = data?['username'] as String? ?? clientId;
    final name = data?['clientName'] as String? ?? '';
    return '${name.isEmpty ? username : '$name ($username)'} (deleted client)';
  }

  static int newestFirst(ClientNotification a, ClientNotification b) {
    final aTime = a.createdAt;
    final bTime = b.createdAt;
    if (aTime != null && bTime != null) {
      final comparison = bTime.compareTo(aTime);
      if (comparison != 0) return comparison;
    } else if (aTime != null || bTime != null) {
      return aTime == null ? 1 : -1;
    }
    final byId = b.id.compareTo(a.id);
    return byId != 0 ? byId : b.clientId.compareTo(a.clientId);
  }
}

String notificationClientLabel(ClientModel client) => client.fullName.isEmpty
    ? client.username
    : '${client.fullName} (${client.username})';
