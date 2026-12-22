import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/usecases/message_usecases.dart';
import 'package:ebike_admin/domain/usecases/notification_history_pager.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';

typedef MessageHistoryState = ({
  List<ClientNotification> items,
  int? totalCount,
  bool loading,
  bool hasMore,
  bool loadFailed,
});
final messageHistoryProvider = NotifierProvider.autoDispose
    .family<
      MessageHistoryNotifier,
      MessageHistoryState,
      (Object, AdminRepository, List<String>)
    >(MessageHistoryNotifier.new);

class MessageHistoryNotifier extends Notifier<MessageHistoryState> {
  final (Object, AdminRepository, List<String>) args;
  MessageHistoryNotifier(this.args);
  late NotificationHistoryPager _pager;
  MessageUseCases get _useCases => MessageUseCases(args.$2);
  @override
  MessageHistoryState build() {
    _pager = _useCases.history(args.$3);
    Future.microtask(() {
      if (ref.mounted) {
        _loadCount();
        loadMore();
      }
    });
    return (
      items: const <ClientNotification>[],
      totalCount: null,
      loading: false,
      hasMore: true,
      loadFailed: false,
    );
  }

  Future<void> _loadCount() async {
    final pager = _pager;
    try {
      final total = await _useCases.count(args.$3);
      if (ref.mounted && pager == _pager) {
        state = (
          items: state.items,
          totalCount: total,
          loading: state.loading,
          hasMore: state.hasMore,
          loadFailed: state.loadFailed,
        );
      }
    } catch (_) {
      /* Loaded count remains visible on failure. */
    }
  }

  Future<void> refresh() async {
    _pager = _useCases.history(args.$3);
    state = (
      items: const <ClientNotification>[],
      totalCount: null,
      loading: false,
      hasMore: true,
      loadFailed: false,
    );
    _loadCount();
    await loadMore();
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    final pager = _pager;
    state = (
      items: state.items,
      totalCount: state.totalCount,
      loading: true,
      hasMore: state.hasMore,
      loadFailed: false,
    );
    try {
      final page = await pager.nextPage();
      if (!ref.mounted || pager != _pager) return;
      state = (
        items: List.unmodifiable([...state.items, ...page.items]),
        totalCount: state.totalCount,
        loading: false,
        hasMore: page.hasMore,
        loadFailed: false,
      );
    } catch (_) {
      if (ref.mounted && pager == _pager) {
        state = (
          items: state.items,
          totalCount: state.totalCount,
          loading: false,
          hasMore: state.hasMore,
          loadFailed: true,
        );
      }
    }
  }
}
