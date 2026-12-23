import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import 'package:ebike_admin/presentation/common/widgets/typed_delete_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Exact username required; pending action cannot repeat; failure can retry',
    (tester) async {
      var calls = 0;
      var result = Completer<void>();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showTypedDeleteDialog(
                    context,
                    title: 'Delete rider?',
                    identifier: 'alice',
                    explanation: 'Permanent deletion',
                    onDelete: () {
                      calls++;
                      return result.future;
                    },
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      for (final value in ['', 'Alice', 'alice ']) {
        await tester.enterText(find.byType(TextField), value);
        await tester.pump();
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
      }
      await tester.enterText(find.byType(TextField), 'alice');
      await tester.pump();
      await tester.tap(find.text('Delete'));
      await tester.pump();
      expect(calls, 1);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Cancel'),
            )
            .onPressed,
        isNull,
      );
      result.completeError(Exception('network'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Unable to confirm deletion'), findsOneWidget);
      result = Completer<void>();
      await tester.tap(find.text('Delete'));
      await tester.pump();
      result.complete();
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );
}
