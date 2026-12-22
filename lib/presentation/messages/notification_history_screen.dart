import 'package:ebike_admin/presentation/common/query_providers.dart';
import 'package:ebike_admin/presentation/common/route_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/messages/message_history_notifier.dart';
import 'package:ebike_admin/presentation/messages/message_history_view.dart';

import 'package:flutter/material.dart';

import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_header.dart';
import 'package:ebike_admin/presentation/messages/widgets/notification_tile.dart';

class NotificationHistoryScreen extends ConsumerStatefulWidget {
  final String? initialClientId;
  final AdminRepository? firestore;

  const NotificationHistoryScreen({
    super.key,
    this.initialClientId,
    this.firestore,
  });

  @override
  ConsumerState<NotificationHistoryScreen> createState() =>
      _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState
    extends ConsumerState<NotificationHistoryScreen> {
  late final AdminRepository _firestore =
      widget.firestore ?? ref.read(adminRepositoryProvider);
  final _instance = Object();
  late final _filter = nullableStringSelectionProvider((
    _instance,
    widget.initialClientId,
  ));
  String? get _selectedClientId => ref.read(_filter);

  @override
  Widget build(BuildContext context) {
    ref.watch(_filter);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const RentalHeader(title: 'Message History', showBack: true),
      body: Consumer(
        builder: (context, ref, _) {
          final snapshot = ref.watch(clientsProvider(_firestore));
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load clients.'));
          }
          if (!snapshot.hasValue) {
            return const Center(child: CircularProgressIndicator());
          }

          final view = MessageHistoryFilterView.from(
            snapshot.value!,
            _selectedClientId,
          );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 3, bottom: 6),
                      child: Text(
                        'Filter by client',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    DropdownButtonFormField<String>(
                      key: ValueKey(view.selected),
                      initialValue: view.selected,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('All Clients'),
                        ),
                        for (final client in view.clients)
                          DropdownMenuItem(
                            value: client.id,
                            child: Text(
                              client.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) =>
                          ref.read(_filter.notifier).set(value),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _NotificationHistoryList(
                  key: ValueKey(view.listKey),
                  firestore: _firestore,
                  clientIds: view.ids,
                  names: view.names,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationHistoryList extends ConsumerStatefulWidget {
  final AdminRepository firestore;
  final List<String> clientIds;
  final Map<String, String> names;

  const _NotificationHistoryList({
    super.key,
    required this.firestore,
    required this.clientIds,
    required this.names,
  });

  @override
  ConsumerState<_NotificationHistoryList> createState() =>
      _NotificationHistoryListState();
}

class _NotificationHistoryListState
    extends ConsumerState<_NotificationHistoryList> {
  final _instance = Object();
  late final _provider = messageHistoryProvider((
    _instance,
    widget.firestore,
    widget.clientIds,
  ));
  Future<void> _refresh() => ref.read(_provider.notifier).refresh();
  Future<void> _loadMore() => ref.read(_provider.notifier).loadMore();

  Widget _footer(MessageHistoryFooter footer) {
    if (footer == MessageHistoryFooter.loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (footer == MessageHistoryFooter.failed) {
      return Column(
        children: [
          const Text('Unable to load messages. Check your connection.'),
          TextButton(onPressed: _loadMore, child: const Text('Retry')),
        ],
      );
    }
    if (footer == MessageHistoryFooter.more) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: OutlinedButton(
          onPressed: _loadMore,
          child: const Text('Load more'),
        ),
      );
    }
    if (footer == MessageHistoryFooter.empty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No messages yet',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }
    return const SizedBox(height: 12);
  }

  @override
  Widget build(BuildContext context) {
    final view = MessageHistoryView.from(ref.watch(_provider), widget.names);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            view.countLabel,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: view.items.length + 1,
              itemBuilder: (context, index) {
                if (index == view.items.length) return _footer(view.footer);
                return NotificationTile.view(view: view.items[index]);
              },
            ),
          ),
        ),
      ],
    );
  }
}
