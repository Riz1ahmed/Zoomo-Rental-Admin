import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/clients/widgets/client_created_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Shares the credentials and onboarding instructions',
      (tester) async {
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final messenger = tester.binding.defaultBinaryMessenger;
    MethodCall? shareCall;
    messenger.setMockMethodCallHandler(channel, (call) async {
      shareCall = call;
      return '';
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const ClientCreatedDialog(
                username: 'testclient',
                password: 'test-password',
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    )));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Client created successfully'), findsOneWidget);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();

    expect(shareCall?.method, 'share');
    final message = (shareCall?.arguments as Map)['text'] as String;
    expect(
        message, startsWith('Username: testclient\nPassword: test-password'));
    expect(message, contains('Cycle Rental Customer app'));
    expect(message, contains('tap Submit'));
    expect(message, contains('Wait for admin approval'));
    expect(find.text('Client created successfully'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Client created successfully'), findsNothing);
  });
}
