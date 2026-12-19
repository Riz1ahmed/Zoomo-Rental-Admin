import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/client_model.dart';
import '../models/client_notification.dart';
import '../services/firestore_service.dart';
import '../services/notification_history_pager.dart';
import '../theme.dart';
import '../widgets/notification_tile.dart';

class NotificationHistoryScreen extends StatefulWidget {
  final String? initialClientId;
  final FirestoreService? firestore;

  const NotificationHistoryScreen(
      {super.key, this.initialClientId, this.firestore});

  @override
  State<NotificationHistoryScreen> createState() =>
      _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState extends State<NotificationHistoryScreen> {
  late final _firestore = widget.firestore ?? FirestoreService();
  late final _clients = _firestore.watchClients();
  late String? _selectedClientId = widget.initialClientId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification History')),
      body: StreamBuilder<List<ClientModel>>(
        stream: _clients,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load clients.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final clients = [...snapshot.data!]..sort((a, b) =>
              notificationClientLabel(a)
                  .toLowerCase()
                  .compareTo(notificationClientLabel(b).toLowerCase()));
          final names = {
            for (final client in clients)
              client.id: notificationClientLabel(client)
          };
          final selected =
              names.containsKey(_selectedClientId) ? _selectedClientId! : '';
          final ids =
              selected.isEmpty ? (names.keys.toList()..sort()) : [selected];

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: DropdownButtonFormField<String>(
                  key: ValueKey(selected),
                  initialValue: selected,
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Filter by client'),
                  items: [
                    const DropdownMenuItem(
                        value: '', child: Text('All Clients')),
                    for (final client in clients)
                      DropdownMenuItem(
                        value: client.id,
                        child: Text(names[client.id]!,
                            overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _selectedClientId = value),
                ),
              ),
              Expanded(
                child: _NotificationHistoryList(
                  key: ValueKey(jsonEncode(ids)),
                  firestore: _firestore,
                  clientIds: ids,
                  names: names,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationHistoryList extends StatefulWidget {
  final FirestoreService firestore;
  final List<String> clientIds;
  final Map<String, String> names;

  const _NotificationHistoryList(
      {super.key,
      required this.firestore,
      required this.clientIds,
      required this.names});

  @override
  State<_NotificationHistoryList> createState() =>
      _NotificationHistoryListState();
}

class _NotificationHistoryListState extends State<_NotificationHistoryList> {
  late NotificationHistoryPager _pager =
      widget.firestore.notificationHistory(widget.clientIds);
  late Future<int> _totalCount =
      widget.firestore.notificationCount(widget.clientIds);
  final _items = <ClientNotification>[];
  bool _loading = false;
  bool _hasMore = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _refresh() async {
    setState(() {
      _pager = widget.firestore.notificationHistory(widget.clientIds);
      _totalCount = widget.firestore.notificationCount(widget.clientIds);
      _items.clear();
      _loading = false;
      _hasMore = true;
      _loadFailed = false;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final pager = _pager;
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final page = await pager.nextPage();
      if (!mounted || pager != _pager) return;
      setState(() {
        _items.addAll(page.items);
        _hasMore = page.hasMore;
      });
    } catch (_) {
      if (mounted && pager == _pager) setState(() => _loadFailed = true);
    } finally {
      if (mounted && pager == _pager) setState(() => _loading = false);
    }
  }

  Widget _footer() {
    if (_loading) {
      return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()));
    }
    if (_loadFailed) {
      return Column(
        children: [
          const Text('Unable to load notifications. Check your connection.'),
          TextButton(onPressed: _loadMore, child: const Text('Retry')),
        ],
      );
    }
    if (_hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: OutlinedButton(
            onPressed: _loadMore, child: const Text('Load more')),
      );
    }
    if (_items.isEmpty) {
      return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(
              child: Text('No notifications yet',
                  style: TextStyle(color: AppColors.textSecondary))));
    }
    return const SizedBox(height: 12);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: FutureBuilder<int>(
            future: _totalCount,
            builder: (context, snapshot) {
              final total = snapshot.data;
              final text = total == null
                  ? '${_items.length} loaded'
                  : '$total ${total == 1 ? 'notification' : 'notifications'}';
              return Text(text,
                  style: const TextStyle(color: AppColors.textSecondary));
            },
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: _items.length + 1,
              itemBuilder: (context, index) {
                if (index == _items.length) return _footer();
                final notification = _items[index];
                return NotificationTile(
                  notification: notification,
                  recipient: widget.names[notification.clientId] ??
                      notification.clientId,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
