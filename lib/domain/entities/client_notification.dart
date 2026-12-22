import 'package:ebike_admin/domain/entities/record_instant.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';

import 'package:ebike_admin/domain/entities/client_model.dart';

class ClientNotification {
  final String id;
  final String clientId;
  final String title;
  final String message;
  final RecordInstant? createdAt;
  final PageCursor? cursor;
  final String? username;
  final String clientName;

  const ClientNotification({
    required this.id,
    required this.clientId,
    required this.title,
    required this.message,
    this.createdAt,
    this.cursor,
    this.username,
    this.clientName = '',
  });

  String get deletedRecipientLabel {
    final username = this.username ?? clientId;
    final name = clientName;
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
