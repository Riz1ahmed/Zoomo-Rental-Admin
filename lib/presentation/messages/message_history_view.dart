import 'package:ebike_admin/presentation/common/username_display.dart';

import 'dart:convert';

import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/presentation/messages/message_history_notifier.dart';
import 'package:intl/intl.dart';

typedef MessageClientOption = ({String id, RiderIdentity identity});

class MessageHistoryFilterView {
  final List<MessageClientOption> clients;
  final Map<String, RiderIdentity> names;
  final String selected;
  final List<String> ids;
  final String listKey;

  MessageHistoryFilterView._(
    this.clients,
    this.names,
    this.selected,
    this.ids,
    this.listKey,
  );

  factory MessageHistoryFilterView.from(
    List<ClientModel> clients,
    String? selectedId,
  ) {
    final options =
        clients
            .map(
              (client) => (
                id: client.id,
                identity: RiderIdentity(client.fullName, client.username),
              ),
            )
            .toList()
          ..sort(
            (a, b) => a.identity.label.toLowerCase().compareTo(
              b.identity.label.toLowerCase(),
            ),
          );
    final names = {for (final option in options) option.id: option.identity};
    final selected = names.containsKey(selectedId) ? selectedId! : '';
    final ids = selected.isEmpty ? <String>[] : [selected];
    return MessageHistoryFilterView._(
      List.unmodifiable(options),
      Map.unmodifiable(names),
      selected,
      List.unmodifiable(ids),
      jsonEncode(ids),
    );
  }
}

class NotificationTileView {
  final String title, message, date, sentAt;
  final RiderIdentity recipient;
  String get recipientLabel => 'To: ${recipient.label}';
  final String? time;
  bool get hasMessage => message.isNotEmpty;

  const NotificationTileView._(
    this.title,
    this.message,
    this.recipient,
    this.date,
    this.time,
    this.sentAt,
  );

  factory NotificationTileView.fromNotification(
    ClientNotification notification,
    RiderIdentity recipient,
  ) {
    final timestamp = notification.createdAt?.toDate();
    return NotificationTileView._(
      notification.title,
      notification.message,
      recipient,
      timestamp == null ? 'No date' : DateFormat('dd/MM/yy').format(timestamp),
      timestamp == null ? null : DateFormat('HH:mm').format(timestamp),
      timestamp == null
          ? 'Time unavailable'
          : DateFormat('dd MMM yyyy, HH:mm').format(timestamp),
    );
  }

  factory NotificationTileView.forClientNames(
    ClientNotification notification,
    Map<String, RiderIdentity> names,
  ) => NotificationTileView.fromNotification(
    notification,
    names[notification.clientId] ??
        RiderIdentity(
          notification.clientName,
          notification.username ?? notification.clientId,
          deleted: true,
        ),
  );
}

enum MessageHistoryFooter { loading, failed, more, empty, end }

class MessageHistoryView {
  final List<NotificationTileView> items;
  final String countLabel;
  final MessageHistoryFooter footer;
  const MessageHistoryView(this.items, this.countLabel, this.footer);

  factory MessageHistoryView.from(
    MessageHistoryState state,
    Map<String, RiderIdentity> names,
  ) {
    final items = state.items
        .map((n) => NotificationTileView.forClientNames(n, names))
        .toList(growable: false);
    final count = state.totalCount;
    final countLabel = count == null
        ? '${items.length} loaded'
        : '$count ${count == 1 ? 'message' : 'messages'}';
    final footer = state.loading
        ? MessageHistoryFooter.loading
        : state.loadFailed
        ? MessageHistoryFooter.failed
        : state.hasMore
        ? MessageHistoryFooter.more
        : items.isEmpty
        ? MessageHistoryFooter.empty
        : MessageHistoryFooter.end;
    return MessageHistoryView(List.unmodifiable(items), countLabel, footer);
  }
}
