import 'package:ebike_admin/data/datasources/local/session.dart';
import 'package:ebike_admin/domain/repositories/session_repository.dart';

class SessionRepositoryImpl implements SessionRepository {
  final Session source;
  const SessionRepositoryImpl(this.source);
  @override
  String? get lastUsername => source.lastUsername;
  @override
  String? get adminUsername => source.adminUsername;
  @override
  bool get isLoggedIn => source.isLoggedIn;
  @override
  Future<void> init() => source.init();
  @override
  Future<void> login(String username) => source.login(username);
  @override
  Future<void> logout() => source.logout();
  @override
  Future<void> rememberUsername(String username) =>
      source.rememberUsername(username);
}
