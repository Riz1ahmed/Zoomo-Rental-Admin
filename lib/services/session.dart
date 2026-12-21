import 'package:shared_preferences/shared_preferences.dart';

/// Persists the admin username locally after a successful Firestore check so
/// the user stays signed in across app restarts. Logout clears the session but retains the last username.
class Session {
  Session._();
  static final Session instance = Session._();

  static const _usernameKey = 'session_admin_username';

  static const _lastUsernameKey = 'last_login_username';
  String? lastUsername;

  String? adminUsername;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    adminUsername = prefs.getString(_usernameKey);
    lastUsername = prefs.getString(_lastUsernameKey) ?? adminUsername;
  }

  Future<void> login(String username) async {
    await rememberUsername(username);
    adminUsername = username;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usernameKey, username);
  }

  Future<void> logout() async {
    if (adminUsername != null) await rememberUsername(adminUsername!);
    adminUsername = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_usernameKey);
  }

  Future<void> rememberUsername(String username) async {
    lastUsername = username.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUsernameKey, lastUsername!);
  }

  bool get isLoggedIn => adminUsername != null;
}
