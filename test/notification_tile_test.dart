import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:ebike_admin/presentation/common/username_display.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/record_instant.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/presentation/messages/widgets/notification_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Compact notification opens a scrollable full-message dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final message = List.filled(
      25,
      'This is a longer notification message.',
    ).join(' ');
    final notification = ClientNotification(
      id: 'notice-1',
      clientId: 'rizwan',
      title: 'Payment reminder',
      message: message,
      createdAt: RecordInstant.fromDate(DateTime(2026, 12, 19, 14, 30)),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: NotificationTile(
              notification: notification,
              recipient: const RiderIdentity('Sample Rider', 'sample'),
            ),
          ),
        ),
      ),
    );

    final preview = tester.widget<Text>(find.text(message));
    expect(preview.maxLines, 1);
    expect(preview.overflow, TextOverflow.ellipsis);
    expect(tester.getSize(find.byType(Card)).height, lessThan(100));
    expect(find.text('19/12/26'), findsOneWidget);
    expect(find.text('14:30'), findsOneWidget);
    expect(find.text('To: Sample Rider @sample'), findsOneWidget);
    final recipient = tester.widget<Text>(
      find.text('To: Sample Rider @sample'),
    );
    final spans = (recipient.textSpan! as TextSpan).children!.cast<TextSpan>();
    expect(spans.last.style!.fontStyle, FontStyle.italic);
    expect(spans.last.style!.fontWeight, FontWeight.w400);
    expect(spans[1].style?.fontStyle, isNot(FontStyle.italic));
    expect(find.byIcon(Icons.notifications_none), findsNothing);

    await tester.tap(find.text('Payment reminder'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
      isTrue,
    );
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      message,
    );
    expect(find.text('19 Dec 2026, 14:30'), findsOneWidget);

    final close = find.widgetWithText(FilledButton, 'Close');
    expect(close, findsOneWidget);
    expect(
      Theme.of(tester.element(close)).filledButtonTheme.style!.backgroundColor!
          .resolve({}),
      RentalDesign.lime,
    );
    expect(tester.getRect(close).width, greaterThan(250));
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
