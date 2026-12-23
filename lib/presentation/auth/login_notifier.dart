import 'package:ebike_admin/core/errors/user_visible_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/common/query_providers.dart';

class LoginState {
  final AsyncValue<bool?> request;
  final bool obscurePassword;
  const LoginState(this.request, this.obscurePassword);
  bool get loading => request.isLoading;
  String? get error => request.hasError
      ? userErrorMessage(
          request.error,
          'Could not log in. Check your connection and try again.',
        )
      : null;
  String get passwordTooltip =>
      obscurePassword ? 'Show password' : 'Hide password';
}

final loginProvider = NotifierProvider.autoDispose
    .family<LoginNotifier, LoginState, Object>(LoginNotifier.new);

class LoginNotifier extends Notifier<LoginState> {
  LoginNotifier(Object _);
  @override
  LoginState build() => const LoginState(AsyncData(null), true);
  void togglePassword() =>
      state = LoginState(state.request, !state.obscurePassword);
  Future<bool> login(String username, String password) async {
    if (state.loading) return false;
    username = username.trim();
    password = password.trim();
    if (username.isEmpty || password.isEmpty) {
      state = LoginState(
        AsyncError(
          UserVisibleStateError('Enter your username and password.'),
          StackTrace.current,
        ),
        state.obscurePassword,
      );
      return false;
    }
    final useCases = ref.read(authUseCasesProvider);
    state = LoginState(const AsyncLoading(), state.obscurePassword);
    try {
      final ok = await useCases.login(username, password);
      if (ref.mounted) {
        state = LoginState(
          ok
              ? const AsyncData(true)
              : AsyncError(
                  UserVisibleStateError('Invalid username or password.'),
                  StackTrace.current,
                ),
          state.obscurePassword,
        );
      }
      return ok;
    } catch (e, stack) {
      if (ref.mounted) {
        state = LoginState(AsyncError(e, stack), state.obscurePassword);
      }
      return false;
    }
  }
}
