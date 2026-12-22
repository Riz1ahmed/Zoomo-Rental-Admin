abstract interface class SessionRepository {
  String? get lastUsername;
  String? get adminUsername;
  bool get isLoggedIn;
  Future<void> init();
  Future<void> login(String username);
  Future<void> logout();
  Future<void> rememberUsername(String username);
}
