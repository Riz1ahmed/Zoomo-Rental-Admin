import 'package:ebike_admin/core/errors/user_visible_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/usecases/message_usecases.dart';

final sendNotificationProvider = NotifierProvider.autoDispose
    .family<
      SendNotificationNotifier,
      AsyncValue<void>,
      (Object, AdminRepository, String)
    >(SendNotificationNotifier.new);

class SendNotificationNotifier extends Notifier<AsyncValue<void>> {
  final (Object, AdminRepository, String) args;
  SendNotificationNotifier(this.args);

  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<bool?> send(String rawTitle, String rawMessage) async {
    final title = rawTitle.trim();
    if (title.isEmpty || state.isLoading) return null;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => MessageUseCases(args.$2).send(args.$3, title, rawMessage.trim()),
    );
    if (ref.mounted) state = result;
    return !result.hasError;
  }

  String? get failureMessage => state.hasError
      ? userErrorMessage(
          state.error,
          'Could not send the message. Check your connection and try again.',
        )
      : null;
}
