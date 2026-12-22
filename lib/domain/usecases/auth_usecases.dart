import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/repositories/session_repository.dart';

class AuthUseCases {
  final AuthRepository repository;
  final SessionRepository session;
  const AuthUseCases(this.repository, this.session);
  Future<bool> login(String username, String password) async {
    if (!await repository.checkAdminCredentials(username, password)) {
      return false;
    }
    await session.login(username);
    return true;
  }

  Future<void> logout() => session.logout();
}
