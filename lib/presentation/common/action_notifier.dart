import 'package:ebike_admin/core/errors/user_visible_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The request itself uses Riverpod's loading/data/error representation.
class ActionState {
  final AsyncValue<void> request;
  const ActionState(this.request);
  bool get busy => request.isLoading;
  String? get error => request.hasError
      ? userErrorMessage(
          request.error,
          'Could not save your changes. Please try again.',
        )
      : null;
}

final actionProvider = NotifierProvider.autoDispose
    .family<ActionNotifier, ActionState, Object>(ActionNotifier.new);

class ActionNotifier extends Notifier<ActionState> {
  ActionNotifier(Object _);
  @override
  ActionState build() => const ActionState(AsyncData(null));
  Future<T> run<T>(Future<T> Function() action) async {
    if (state.busy) throw StateError('Action already running.');
    state = const ActionState(AsyncLoading());
    try {
      final result = await action();
      if (ref.mounted) state = const ActionState(AsyncData(null));
      return result;
    } catch (e, stack) {
      if (ref.mounted) state = ActionState(AsyncError(e, stack));
      rethrow;
    }
  }
}
