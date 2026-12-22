import 'package:ebike_admin/presentation/clients/create_client_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Created client shares credentials and onboarding instructions', () {
    const credentials = CreatedCredentials('testclient', 'test-password');
    final message = credentials.shareMessage;
    expect(
      message,
      startsWith('Username: testclient\nPassword: test-password'),
    );
    expect(message, contains('Cycle Rental Customer app'));
    expect(message, contains('tap Submit'));
    expect(message, contains('Wait for admin approval'));
  });
}
