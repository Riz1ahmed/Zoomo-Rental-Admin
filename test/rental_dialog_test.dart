import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/widgets/confirmation_dialog.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Shared confirmation cancels and dismisses safely, then confirms',
    (tester) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showConfirmationDialog(
                    context,
                    title: 'Confirm action?',
                    message: 'Please review this action.',
                    cancelLabel: 'Keep',
                    confirmLabel: 'Remove',
                    destructive: true,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      Future<void> open() async {
        result = null;
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.byType(RentalDialog), findsOneWidget);
      }

      await open();
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      final secondary = find.widgetWithText(OutlinedButton, 'Keep');
      final primary = find.widgetWithText(FilledButton, 'Remove');
      final theme = Theme.of(tester.element(secondary));
      expect(dialog.backgroundColor, RentalDesign.surface);
      expect(dialog.surfaceTintColor, Colors.transparent);
      expect(dialog.titleTextStyle!.fontWeight, FontWeight.w800);
      expect(dialog.titleTextStyle!.color, RentalDesign.ink);
      expect(
        (dialog.shape! as RoundedRectangleBorder).side.color,
        RentalDesign.border,
      );
      expect(
        theme.outlinedButtonTheme.style!.minimumSize!.resolve({})!.height,
        48,
      );
      expect(
        theme.filledButtonTheme.style!.backgroundColor!.resolve({}),
        RentalDesign.lime,
      );
      expect(
        tester
            .widget<FilledButton>(primary)
            .style!
            .backgroundColor!
            .resolve({}),
        RentalDesign.danger,
      );
      expect(
        tester.getRect(primary).width,
        closeTo(tester.getRect(secondary).width, 0.5),
      );
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      expect(result, false);
      await open();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(result, false);
      await open();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(result, true);
    },
  );

  testWidgets(
    'Shared long form stays scrollable on narrow view with keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => RentalDialog(
                    title: 'Long form',
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var index = 0; index < 8; index++)
                          TextField(
                            decoration: InputDecoration(
                              labelText: 'Field $index',
                            ),
                          ),
                      ],
                    ),
                    actions: [
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(onPressed: () {}, child: const Text('Save')),
                    ],
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Field 7'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text('Save')).bottom, lessThan(400));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(RentalDialog), findsNothing);
    },
  );
}
