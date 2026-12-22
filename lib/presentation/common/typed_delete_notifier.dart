import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/core/errors/bike_error.dart';

class TypedDeleteState {
  final String identifier, typed;
  final AsyncValue<void> request;
  const TypedDeleteState(this.identifier, this.typed, this.request);
  bool get busy => request.isLoading;
  bool get canDelete => !busy && identifier.isNotEmpty && typed == identifier;
  String? get error => request.error?.toString();
  String get actionLabel => busy ? 'Deleting…' : 'Delete';
}

final typedDeleteProvider = NotifierProvider.autoDispose
    .family<TypedDeleteNotifier, TypedDeleteState, (Object, String)>(
      TypedDeleteNotifier.new,
    );

class TypedDeleteNotifier extends Notifier<TypedDeleteState> {
  final (Object, String) args;
  TypedDeleteNotifier(this.args);
  @override
  TypedDeleteState build() =>
      TypedDeleteState(args.$2, '', const AsyncData(null));
  void type(String value) =>
      state = TypedDeleteState(args.$2, value, state.request);
  Future<bool> delete(Future<void> Function() action) async {
    if (!state.canDelete) return false;
    state = TypedDeleteState(args.$2, state.typed, const AsyncLoading());
    try {
      await action();
      if (ref.mounted) {
        state = TypedDeleteState(args.$2, state.typed, const AsyncData(null));
      }
      return true;
    } catch (error, stack) {
      final message = error is BikeException
          ? error.message
          : error is StateError
          ? error.message
          : 'Unable to confirm deletion. Check your connection and retry. If details changed, cancel and reopen this screen.';
      if (ref.mounted) {
        state = TypedDeleteState(
          args.$2,
          state.typed,
          AsyncError(message, stack),
        );
      }
      return false;
    }
  }
}
