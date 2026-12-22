import 'dart:collection';

import 'package:ebike_admin/domain/entities/client_notification.dart';

typedef NotificationBatchLoader = Future<List<ClientNotification>> Function(
  String clientId,
  ClientNotification? after,
  int limit,
);

class NotificationPage {
  final List<ClientNotification> items;
  final bool hasMore;

  const NotificationPage(this.items, this.hasMore);
}

/// Merges bounded pages from the existing per-client notification collections.
/// Unused records stay buffered for the next page, avoiding repeated reads.
class NotificationHistoryPager {
  final NotificationBatchLoader _loadBatch;
  final int _pageSize;
  final int _batchSize;
  List<_ClientNotificationCursor> _cursors;

  NotificationHistoryPager(
    List<String> clientIds,
    this._loadBatch, {
    int pageSize = 25,
  })  : _pageSize = pageSize,
        _batchSize = clientIds.length == 1 ? pageSize : 10,
        _cursors =
            clientIds.toSet().map(_ClientNotificationCursor.new).toList();

  Future<void> _fill(_ClientNotificationCursor cursor) async {
    if (cursor.exhausted || cursor.buffer.isNotEmpty) return;
    final batch =
        await _loadBatch(cursor.clientId, cursor.lastFetched, _batchSize);
    cursor.buffer.addAll(batch);
    if (batch.isNotEmpty) cursor.lastFetched = batch.last;
    cursor.exhausted = batch.length < _batchSize;
  }

  Future<List<ClientNotification>> Function(ClientNotification?, int)?
      _globalLoader;
  ClientNotification? _lastGlobal;
  bool _globalExhausted = false;

  NotificationHistoryPager.global(
      Future<List<ClientNotification>> Function(ClientNotification?, int)
          loader,
      {int pageSize = 25})
      : _loadBatch = ((_, __, ___) async => []),
        _pageSize = pageSize,
        _batchSize = pageSize,
        _cursors = [] {
    _globalLoader = loader;
  }

  Future<NotificationPage> nextPage() async {
    if (_globalLoader != null) {
      if (_globalExhausted) return const NotificationPage([], false);
      final items = await _globalLoader!(_lastGlobal, _pageSize);
      if (items.isNotEmpty) _lastGlobal = items.last;
      _globalExhausted = items.length < _pageSize;
      return NotificationPage(items, !_globalExhausted);
    }
    // Work on a copy so a failed network request can be retried without
    // losing any records that were already merged into an unfinished page.
    final cursors = _cursors.map((cursor) => cursor.copy()).toList();
    await Future.wait(cursors.map(_fill));
    final items = <ClientNotification>[];

    while (items.length < _pageSize) {
      final available = cursors.where((cursor) => cursor.buffer.isNotEmpty);
      if (available.isEmpty) break;
      final newest = available.reduce((a, b) =>
          ClientNotification.newestFirst(a.buffer.first, b.buffer.first) <= 0
              ? a
              : b);
      items.add(newest.buffer.removeFirst());
      if (items.length < _pageSize) await _fill(newest);
    }

    _cursors = cursors;
    final hasMore =
        cursors.any((cursor) => !cursor.exhausted || cursor.buffer.isNotEmpty);
    return NotificationPage(items, hasMore);
  }
}

class _ClientNotificationCursor {
  final String clientId;
  final Queue<ClientNotification> buffer = Queue();
  ClientNotification? lastFetched;
  bool exhausted = false;

  _ClientNotificationCursor(this.clientId);

  _ClientNotificationCursor copy() => _ClientNotificationCursor(clientId)
    ..buffer.addAll(buffer)
    ..lastFetched = lastFetched
    ..exhausted = exhausted;
}
