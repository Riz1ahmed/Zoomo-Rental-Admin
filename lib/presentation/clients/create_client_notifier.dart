import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/usecases/client_usecases.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/errors/client_errors.dart';
import 'package:ebike_admin/core/utils/username_utils.dart';

class CreatedCredentials {
  final String username, password;
  const CreatedCredentials(this.username, this.password);
  String get shareMessage =>
      'Username: $username\n'
      'Password: $password\n\n'
      '1. Log in to the Cycle Rental Customer app with these credentials.\n'
      '2. Fill in your information, upload the required documents, and tap Submit.\n'
      '3. Wait for admin approval to access your dashboard.';
}

class CreateClientState {
  final AsyncValue<CreatedCredentials?> request;
  const CreateClientState(this.request);
  bool get saving => request.isLoading || request.value != null;
  String? get usernameTakenError =>
      request.error is DuplicateClientUsernameException
      ? 'This username is already taken.'
      : null;
  String? get generalError => request.hasError && usernameTakenError == null
      ? 'Error: ${request.error}'
      : null;
}

final createClientProvider = NotifierProvider.autoDispose
    .family<CreateClientNotifier, CreateClientState, (Object, AdminRepository)>(
      CreateClientNotifier.new,
    );

class CreateClientNotifier extends Notifier<CreateClientState> {
  final (Object, AdminRepository) args;
  CreateClientNotifier(this.args);
  @override
  CreateClientState build() => const CreateClientState(AsyncData(null));
  void clearUsernameError() {
    if (state.usernameTakenError != null) {
      state = const CreateClientState(AsyncData(null));
    }
  }

  String? validateUsername(String? value) =>
      validateClientUsername(value) ?? state.usernameTakenError;
  String? validatePassword(String? value) =>
      value == null || value.trim().isEmpty ? 'Required' : null;

  Future<CreatedCredentials?> create(String username, String password) async {
    if (state.saving) return null;
    final details = CreatedCredentials(
      username.trim().toLowerCase(),
      password.trim(),
    );
    state = const CreateClientState(AsyncLoading());
    try {
      await ClientUseCases(args.$2)
          .createClient(details.username, details.password);
      if (ref.mounted) state = CreateClientState(AsyncData(details));
      return details;
    } catch (e, stack) {
      if (ref.mounted) state = CreateClientState(AsyncError(e, stack));
      return null;
    }
  }

  void complete() {
    if (ref.mounted && !state.request.hasError) {
      state = const CreateClientState(AsyncData(null));
    }
  }
}
