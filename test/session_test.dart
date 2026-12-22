import 'package:ebike_admin/data/datasources/local/session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Session.instance.init();
  });

  test('Logout keeps only remembered username and restart stays logged out',
      () async {
    await Session.instance.login("alice");
    await Session.instance.logout();
    await Session.instance.init();
    expect(Session.instance.isLoggedIn, false);
    expect(Session.instance.lastUsername, 'alice');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'last_login_username'});
    await Session.instance.login("bob");
    await Session.instance.logout();
    expect(Session.instance.lastUsername, 'bob');
  });
  test('Existing admin session retains username on first upgraded logout',
      () async {
    SharedPreferences.setMockInitialValues(
        {'session_admin_username': 'legacy-admin'});
    await Session.instance.init();
    await Session.instance.logout();
    await Session.instance.init();
    expect(Session.instance.lastUsername, 'legacy-admin');
    expect(Session.instance.isLoggedIn, false);
  });
}
