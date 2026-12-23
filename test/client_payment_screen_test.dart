import 'package:ebike_admin/domain/entities/battery.dart';
import 'package:ebike_admin/presentation/clients/widgets/document_viewer_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/payment_confirmation.dart';
import 'package:ebike_admin/presentation/clients/client_detail_screen.dart';
import 'package:ebike_admin/presentation/clients/widgets/client_detail_editors.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _PaymentFirestore implements FirestoreService {
  ClientModel client = ClientModel(
    id: 'example',
    username: 'example',

    fullName: 'Example Client',
    rentalAmount: '150',
    status: ClientStatus.active,
    nextPaymentDate: DateTime(2027, 1, 31),
  );
  ClientStatus? previousStatus;
  int statusCalls = 0, inactiveCalls = 0;
  bool failStatus = false;
  @override
  Future<bool> setStatus(String id, ClientStatus status) async {
    statusCalls++;
    if (failStatus) throw StateError('Status update rejected.');
    if (client.status == status) return false;
    client = client.copyWith(status: status);
    return true;
  }

  @override
  Future<bool> setInactive(
    String id, {
    required bool inactive,
    required ClientStatus expectedStatus,
  }) async {
    inactiveCalls++;
    expect(client.status, expectedStatus);
    if (inactive) previousStatus = client.status;
    client = client.copyWith(
      status: inactive ? ClientStatus.inactive : previousStatus!,
    );
    return true;
  }

  int approvalCalls = 0;
  @override
  Future<bool> confirmClient(String id, DateTime? reviewedInfoUpdatedAt) async {
    approvalCalls++;
    if (client.status != ClientStatus.pendingConfirmation ||
        client.infoUpdatedAt != reviewedInfoUpdatedAt) {
      return false;
    }
    client = client.copyWith(status: ClientStatus.active);
    return true;
  }

  int paymentCalls = 0;
  Map<String, dynamic>? lastUpdate;

  @override
  Future<ClientModel?> getClient(String id) async => client;

  @override
  Future<void> updateClient(String id, Map<String, dynamic> fields) async {
    lastUpdate = fields;
    client = client.copyWith(
      fullName: fields['fullName'] as String?,
      phone: fields['phone'] as String?,
      address: fields['address'] as String?,
      batteries: (fields['batteries'] as BatteryEdit?)?.updated,
      rentalAmount: fields['rentalAmount'] as String?,
      showRentalAmount: fields['showRentalAmount'] as bool?,
    );
  }

  @override
  Future<PaymentConfirmationResult> confirmPayment(
    String clientId,
    DateTime expectedPaymentDate,
  ) async {
    expect(expectedPaymentDate, client.nextPaymentDate);
    paymentCalls++;
    final result = PaymentConfirmationResult.forDueDate(
      expectedPaymentDate,
      client.paymentDayOfMonth,
    );
    client = client.copyWith(
      nextPaymentDate: result.nextPaymentDate,
      paymentDayOfMonth: result.paymentDayOfMonth,
    );
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
}

Future<void> _openPaymentEditor(WidgetTester tester) async {
  final heading = find.ancestor(
    of: find.text('Payment information'),
    matching: find.byType(DetailHeading),
  );
  await _scrollTo(tester, heading);
  final edit = find.descendant(of: heading, matching: find.text('Edit'));
  await tester.ensureVisible(edit);
  await tester.pumpAndSettle();
  await tester.tap(edit);
  await tester.pumpAndSettle();
  expect(find.byType(PaymentEditor), findsOneWidget);
}

void main() {
  testWidgets(
    'Open document routes inside app; back returns to client details',
    (tester) async {
      final service = _PaymentFirestore();
      // Unsupported synthetic URI ensures no network request takes place.
      service.client = ClientModel(
        id: 'example',
        username: 'example',
        fullName: 'Example Client',
        passportUrl: 'file:///synthetic.jpg',
        status: ClientStatus.active,
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: ClientDetailScreen(clientId: 'example', firestore: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final open = find.widgetWithText(TextButton, 'Preview');
      await _scrollTo(tester, open);
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.byType(DocumentViewerScreen), findsOneWidget);
      expect(find.text('Passport Copy'), findsOneWidget);
      expect(find.text('Unable to open document'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentViewerScreen), findsNothing);
      expect(find.byType(ClientDetailScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Assigned bike, pills, payment and card margins stay aligned at 320/360/390',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final width in [320.0, 360.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        final service = _PaymentFirestore();
        service.client = service.client.copyWith(
          bikeNumber: 'ZM-102',
          batteries: const [
            Battery(id: 'BAT-500', isMain: true),
            Battery(id: 'BAT-501'),
          ],
        );
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(width),
            child: MaterialApp(
              theme: buildAppTheme(),
              home: ClientDetailScreen(clientId: 'example', firestore: service),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.text('@example')).style!.fontWeight,
          FontWeight.w400,
        );
        expect(
          tester.widget<Text>(find.text('@example')).style!.fontStyle,
          FontStyle.italic,
        );
        final assigned = find.text('Assigned bike'),
            personal = find.text('Rider information');
        final bikeText = find.text('ZM-102'),
            bikeLink = find.byKey(const ValueKey('assigned-bike-link'));
        final arrow = find.descendant(
          of: bikeLink,
          matching: find.byIcon(Icons.chevron_right_rounded),
        );
        final headingLeft = tester.getTopLeft(assigned).dx;
        expect(tester.getTopLeft(personal).dx, closeTo(headingLeft, 0.5));
        expect(tester.getTopLeft(bikeText).dx, closeTo(headingLeft, 0.5));
        expect(
          tester.getRect(arrow).left - tester.getRect(bikeText).right,
          closeTo(3, 0.5),
        );
        expect(tester.widget<Text>(bikeText).style!.fontSize, 22);
        expect(tester.widget<TextButton>(bikeLink).onPressed, isNotNull);
        final change = find.widgetWithText(OutlinedButton, 'Change Bike');
        final back = find.widgetWithText(OutlinedButton, 'Return bike');
        for (final button in [change, back]) {
          expect(
            tester.widget<OutlinedButton>(button).style!.shape!.resolve({}),
            isA<StadiumBorder>(),
          );
        }
        expect(tester.getRect(change).overlaps(tester.getRect(back)), isFalse);
        expect(
          tester.getCenter(change).dy,
          closeTo(tester.getCenter(back).dy, 1),
        );
        expect(
          tester.getRect(change).right,
          lessThanOrEqualTo(tester.getRect(back).left),
        );
        final divider = tester.widget<Divider>(
          find.byKey(const ValueKey('bike-battery-divider')),
        );
        expect(divider.color, const Color(0xFFE5E7E0));
        expect(divider.thickness, 1);
        final payment = find.text('Payment information');
        await _scrollTo(tester, payment);
        await tester.pumpAndSettle();
        final rent = find.text('Monthly rent'), amount = find.text('€150');
        final next = find.text('Next payment'), date = find.text('31 Jan 2027');
        expect(tester.getTopLeft(payment).dx, closeTo(headingLeft, 0.5));
        expect(tester.getTopLeft(rent).dx, closeTo(headingLeft, 0.5));
        expect(
          tester.getTopLeft(amount).dx,
          closeTo(tester.getTopLeft(rent).dx, 0.5),
        );
        expect(tester.getRect(next).right, closeTo(width - headingLeft, 0.5));
        expect(tester.getRect(date).right, closeTo(width - headingLeft, 0.5));
        expect(
          tester.getTopLeft(next).dy,
          closeTo(tester.getTopLeft(rent).dy, 0.5),
        );
        expect(
          tester.getRect(amount).right,
          lessThan(tester.getRect(date).left),
        );

        expect(tester.widget<Text>(amount).style!.fontSize, 22);
        expect(tester.widget<Text>(rent).style!.fontSize, 12);
        expect(tester.takeException(), isNull, reason: 'width $width');
      }
    },
  );
  testWidgets(
    'Client overview cards and document action share comfortable horizontal anchors',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final width in [320.0, 360.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        final service = _PaymentFirestore();
        service.client = ClientModel(
          id: 'example',
          username: 'example',
          fullName: 'Example Client',
          phone: '030 12345',
          address: 'Example Street',
          bikeNumber: 'ZM-102',
          batteries: const [
            Battery(id: 'BAT-500', isMain: true),
            Battery(id: 'BAT-501'),
          ],
          rentalAmount: '150',
          status: ClientStatus.active,
          nextPaymentDate: DateTime(2027, 1, 31),
          passportUrl: 'file:///synthetic.jpg',
        );
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(width),
            child: MaterialApp(
              theme: buildAppTheme(),
              home: ClientDetailScreen(clientId: 'example', firestore: service),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final personal = find.text('Rider information');
        final personalCard = find.ancestor(
          of: personal,
          matching: find.byType(DetailCard),
        );
        final outer = tester.getRect(personalCard);
        final left = outer.left + 18, right = outer.right - 18;
        expect(tester.getRect(personal).left, closeTo(left, 0.5));
        expect(
          tester.getRect(find.text('Phone number')).left,
          closeTo(left, 0.5),
        );
        expect(
          tester.getRect(find.text('030 12345')).right,
          closeTo(right, 0.5),
        );
        final personalEdit = find.descendant(
          of: personalCard,
          matching: find.text('Edit'),
        );
        expect(tester.getRect(personalEdit).right, closeTo(right, 0.5));
        expect(
          tester.getRect(find.text('Account status')).left,
          closeTo(left, 0.5),
        );
        expect(
          tester
              .getRect(find.byKey(const ValueKey('account-status-menu')))
              .right,
          closeTo(right, 0.5),
        );
        expect(
          tester.getRect(find.text('Assigned bike')).left,
          closeTo(left, 0.5),
        );
        final document = find.text('Documents');
        await _scrollTo(tester, document);
        await tester.pumpAndSettle();
        final docCard = find.ancestor(
          of: document,
          matching: find.byType(DetailCard),
        );
        expect(tester.getRect(docCard).left, closeTo(outer.left, 0.5));
        expect(tester.getRect(document).left, closeTo(left, 0.5));
        expect(tester.getRect(find.text('1/3')).right, closeTo(right, 0.5));
        expect(tester.getRect(find.text('Preview')).right, closeTo(right, 0.5));
        final action = tester.getRect(
          find.widgetWithText(TextButton, 'Preview'),
        );
        expect(action.width, greaterThanOrEqualTo(48));
        expect(action.height, greaterThanOrEqualTo(48));
        final icon = find.descendant(
          of: docCard,
          matching: find.byIcon(Icons.description),
        );
        expect(tester.getRect(icon).left, closeTo(left, 0.5));
        expect(
          tester.getRect(find.text('Passport Copy')).left,
          greaterThan(tester.getRect(icon).right),
        );
        expect(
          tester.getRect(find.text('Passport Copy')).right,
          lessThan(action.left),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Account status badge remains aligned right of its label and actions at phone widths',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final width in [320.0, 360.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        final service = _PaymentFirestore();
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(width),
            child: MaterialApp(
              theme: buildAppTheme(),
              home: ClientDetailScreen(clientId: 'example', firestore: service),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final label = find.text('Account status'),
            badge = find.byKey(const ValueKey('account-status-badge')),
            actions = find.byTooltip('Account actions');
        final labelRect = tester.getRect(label),
            badgeRect = tester.getRect(badge),
            actionsRect = tester.getRect(actions);
        expect(
          badgeRect.left,
          greaterThanOrEqualTo(labelRect.right),
          reason: 'width $width',
        );
        expect(
          badgeRect.center.dy,
          closeTo(labelRect.center.dy, 1),
          reason: 'width $width',
        );
        expect(
          actionsRect.left,
          greaterThanOrEqualTo(badgeRect.right),
          reason: 'width $width',
        );
        final bannerRect = tester.getRect(
          find.byKey(const ValueKey('account-status-banner')),
        );
        expect(
          bannerRect.right -
              tester
                  .getRect(find.byKey(const ValueKey('account-status-menu')))
                  .right,
          closeTo(18, 1),
          reason: 'menu must be flush right at width $width',
        );
        final dots = find.descendant(
          of: find.byKey(const ValueKey('account-status-menu')),
          matching: find.byIcon(Icons.more_vert),
        );
        final dotsRect = tester.getRect(dots);
        expect(dotsRect.right, closeTo(bannerRect.right - 18, 1));
        expect(actionsRect.width, greaterThanOrEqualTo(48));
        expect(actionsRect.height, greaterThanOrEqualTo(48));
        expect(dotsRect.center.dy, closeTo(labelRect.center.dy, 1));
        expect(
          find.descendant(of: badge, matching: find.text('Active')),
          findsOneWidget,
        );
        await tester.tap(actions);
        await tester.pumpAndSettle();
        expect(find.text('Block'), findsOneWidget);
        expect(find.text('Set inactive'), findsOneWidget);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );
  testWidgets(
    'Pending confirmation banner aligns badge, guidance and CTA at 320/360/390',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final width in [320.0, 360.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        final service = _PaymentFirestore();
        service.client = service.client.copyWith(
          status: ClientStatus.pendingConfirmation,
        );
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(width),
            child: MaterialApp(
              theme: buildAppTheme(),
              home: ClientDetailScreen(clientId: 'example', firestore: service),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final banner = tester.getRect(
          find.byKey(const ValueKey('account-status-banner')),
        );
        final label = tester.getRect(find.text('Account status'));
        final badge = tester.getRect(
          find.byKey(const ValueKey('account-status-badge')),
        );
        final menu = tester.getRect(
          find.byKey(const ValueKey('account-status-menu')),
        );
        final explanation = tester.getRect(
          find.text(
            'Rider submitted their information. Review it before confirming.',
          ),
        );
        final action = find.widgetWithText(FilledButton, 'Confirm');
        final actionRect = tester.getRect(action);
        expect(find.text('Needs confirmation'), findsOneWidget);
        expect(badge.left, greaterThanOrEqualTo(label.right));
        expect(badge.center.dy, closeTo(label.center.dy, 1));
        expect(menu.left, greaterThanOrEqualTo(badge.right));
        expect(menu.right, closeTo(banner.right - 18, 0.5));
        expect(explanation.top, greaterThanOrEqualTo(menu.bottom));
        for (final rect in [explanation, actionRect]) {
          expect(rect.left, closeTo(banner.left + 18, 0.5));
          expect(rect.right, closeTo(banner.right - 18, 0.5));
        }
        expect(actionRect.top, greaterThan(explanation.bottom));
        expect(actionRect.height, greaterThanOrEqualTo(46));
        expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
        await tester.tap(find.byTooltip('Account actions'));
        await tester.pumpAndSettle();
        expect(find.text('Set inactive'), findsOneWidget);
        await tester.tapAt(const Offset(8, 8));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );
  testWidgets(
    'Initial approval requires confirmation and reports queued notification only after approval',
    (tester) async {
      final service = _PaymentFirestore();
      service.client = service.client.copyWith(
        status: ClientStatus.pendingConfirmation,
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: ClientDetailScreen(clientId: 'example', firestore: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm rider?'), findsOneWidget);
      expect(service.approvalCalls, 0);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(service.approvalCalls, 0);
      expect(service.client.status, ClientStatus.pendingConfirmation);
      await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Confirm'),
        ),
      );
      await tester.pumpAndSettle();
      expect(service.approvalCalls, 1);
      expect(service.client.status, ClientStatus.active);
      expect(
        find.text(
          'Rider confirmed. They can now open their dashboard. The rider has a new notification.',
        ),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'Personal details edit only approved fields and preserve referrer values',
    (tester) async {
      final service = _PaymentFirestore();
      service.client = service.client.copyWith(
        referrerName: 'Existing referral',
        referrerPhone: '111',
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: ClientDetailScreen(clientId: 'example', firestore: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final heading = find.ancestor(
        of: find.text('Rider information'),
        matching: find.byType(DetailHeading),
      );
      final edit = find.descendant(of: heading, matching: find.text('Edit'));
      await tester.ensureVisible(edit);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(find.byType(PersonalEditor), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Full Name'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Phone Number'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Current Address'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(3));
      await tester.enterText(
        find.widgetWithText(TextField, 'Full Name'),
        'New Client',
      );
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(service.lastUpdate, {'fullName': 'New Client'});
      expect(service.client.referrerName, 'Existing referral');
      expect(service.client.referrerPhone, '111');
    },
  );

  testWidgets(
    'Phone edit rejects 16 digits without truncation and allows corrected 15 digits',
    (tester) async {
      final service = _PaymentFirestore();
      service.client = service.client.copyWith(
        phone: ' legacy phone ',
        referrerPhone: '1234567890123456',
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: ClientDetailScreen(clientId: 'example', firestore: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final heading = find.ancestor(
        of: find.text('Rider information'),
        matching: find.byType(DetailHeading),
      );
      await tester.tap(
        find.descendant(of: heading, matching: find.text('Edit')),
      );
      await tester.pumpAndSettle();
      final phone = find.widgetWithText(TextField, 'Phone Number');
      await tester.enterText(phone, '+1234567890123456');
      expect(
        tester.widget<TextField>(phone).controller!.text,
        ' legacy phone ',
      );
      await tester.enterText(phone, '12 34');
      expect(
        tester.widget<TextField>(phone).controller!.text,
        ' legacy phone ',
      );
      await tester.enterText(phone, '+');
      expect(tester.widget<TextField>(phone).controller!.text, '+');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(
        find.text('Use digits only, with an optional leading +.'),
        findsOneWidget,
      );
      expect(service.lastUpdate, isNull);
      expect(find.byType(PersonalEditor), findsOneWidget);
      await tester.enterText(phone, '+123456789');
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(phone).controller!.text, '+123456789');
      expect(find.text('Minimum 10 digits required.'), findsOneWidget);
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(service.lastUpdate, isNull);
      await tester.enterText(phone, '+123456789012345');
      await tester.pumpAndSettle();
      expect(find.text('Minimum 10 digits required.'), findsNothing);
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(service.lastUpdate, {'phone': '+123456789012345'});
      expect(service.client.referrerPhone, '1234567890123456');
    },
  );

  testWidgets(
    'Battery dialog supports variable rows, independently marked main batteries and removing rows',
    (tester) async {
      final service = _PaymentFirestore();
      service.client = service.client.copyWith(
        batteries: const [Battery(id: 'BAT100')],
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: ClientDetailScreen(clientId: 'example', firestore: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final edit = find.descendant(
        of: find.byKey(const ValueKey('edit-batteries-heading')),
        matching: find.text('Edit'),
      );
      await _scrollTo(tester, edit);
      await tester.ensureVisible(edit);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(find.byType(BatteryEditor), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Battery ID 1'), findsOneWidget);
      await tester.tap(find.text('Add battery'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Battery ID 2'),
        'BAT200',
      );
      await tester.tap(find.text('Add battery'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Battery ID 3'),
        'BAT300',
      );
      expect(find.text('Add battery'), findsOneWidget);
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final editValue = service.lastUpdate!['batteries'] as BatteryEdit;
      expect(editValue.original, const [Battery(id: 'BAT100')]);
      expect(editValue.updated, const [
        Battery(id: 'BAT100', isMain: true),
        Battery(id: 'BAT200'),
        Battery(id: 'BAT300', isMain: true),
      ]);
      expect(service.client.batteries, editValue.updated);
      expect(find.text('#BAT100'), findsNothing);
    },
  );
  testWidgets(
    'Battery editor uses available phone width with roomy controls and scrolls long lists above the keyboard',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      for (final width in [320.0, 360.0, 390.0]) {
        tester.view.physicalSize = Size(width, 720);
        final service = _PaymentFirestore();
        service.client = service.client.copyWith(
          batteries: [for (var i = 1; i <= 5; i++) Battery(id: 'BAT-LONG-$i')],
        );
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(width),
            child: MaterialApp(
              theme: buildAppTheme(),
              home: ClientDetailScreen(clientId: 'example', firestore: service),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final edit = find.descendant(
          of: find.byKey(const ValueKey('edit-batteries-heading')),
          matching: find.text('Edit'),
        );
        await _scrollTo(tester, edit);
        await tester.ensureVisible(edit);
        await tester.tap(edit);
        await tester.pumpAndSettle();
        final field = find.widgetWithText(TextField, 'Battery ID 1');
        final delete = find.byTooltip('Remove battery 1');
        expect(
          tester
              .getRect(
                find
                    .descendant(
                      of: find.byType(Dialog),
                      matching: find.byType(Material),
                    )
                    .first,
              )
              .width,
          closeTo(width - 32, 1),
        );
        expect(tester.getRect(field).width, greaterThanOrEqualTo(width - 92));
        expect(tester.getRect(delete).width, greaterThanOrEqualTo(48));
        expect(tester.getRect(delete).height, greaterThanOrEqualTo(48));
        expect(
          tester.getRect(delete).top,
          greaterThan(tester.getRect(field).bottom),
        );
        expect(tester.takeException(), isNull);
        tester.view.viewInsets = const FakeViewPadding(bottom: 270);
        await tester.pumpAndSettle();
        final add = find.text('Add battery');
        await tester.ensureVisible(add);
        await tester.pumpAndSettle();
        await tester.tap(add);
        await tester.pumpAndSettle();
        final sixth = find.widgetWithText(TextField, 'Battery ID 6');
        await tester.ensureVisible(sixth);
        await tester.pumpAndSettle();
        await tester.enterText(sixth, 'BAT-LONG-6');
        await tester.pumpAndSettle();
        final save = find.text('Save');
        expect(tester.getRect(save).bottom, lessThan(450));
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(service.lastUpdate, isNull);
        expect(find.byType(BatteryEditor), findsNothing);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'Block and unblock require confirmation; cancellation and failure do not show success',
    (tester) async {
      final service = _PaymentFirestore();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: ClientDetailScreen(clientId: 'example', firestore: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> open(String action) async {
        await tester.tap(find.byTooltip('Account actions'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(action));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(
          find.textContaining('notification will be sent'),
          findsOneWidget,
        );
      }

      await open('Block');
      expect(service.statusCalls, 0);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(service.statusCalls, 0);
      expect(service.client.status, ClientStatus.active);
      await open('Block');
      await tester.tap(find.widgetWithText(FilledButton, 'Block'));
      await tester.pumpAndSettle();
      expect(service.statusCalls, 1);
      expect(service.client.status, ClientStatus.blocked);
      expect(
        find.text('Rider blocked. The rider has a new notification.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await open('Unblock');
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(service.statusCalls, 1);
      expect(service.client.status, ClientStatus.blocked);
      service.failStatus = true;
      await open('Unblock');
      await tester.tap(find.widgetWithText(FilledButton, 'Unblock'));
      await tester.pumpAndSettle();
      expect(service.statusCalls, 2);
      expect(service.client.status, ClientStatus.blocked);
      expect(
        find.text('Could not change the account status. Please try again.'),
        findsOneWidget,
      );
      expect(
        find.text('Rider unblocked. The rider has a new notification.'),
        findsNothing,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      service.failStatus = false;
      await open('Unblock');
      await tester.tap(find.widgetWithText(FilledButton, 'Unblock'));
      await tester.pumpAndSettle();
      expect(service.statusCalls, 3);
      expect(service.client.status, ClientStatus.active);
      expect(
        find.text('Rider unblocked. The rider has a new notification.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Client details can confirm inactivity then reactivate', (
    tester,
  ) async {
    final service = _PaymentFirestore();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: ClientDetailScreen(clientId: 'example', firestore: service),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Account actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set inactive'));
    await tester.pumpAndSettle();
    expect(service.inactiveCalls, 0);
    expect(find.textContaining('notification will be sent'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(service.inactiveCalls, 0);
    expect(service.client.status, ClientStatus.active);
    await tester.tap(find.byTooltip('Account actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set inactive'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Make Inactive'));
    await tester.pumpAndSettle();
    expect(service.client.status, ClientStatus.inactive);
    expect(find.text('Inactive'), findsOneWidget);
    // Let the success snackbar above the bottom actions disappear.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Account actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reactivate'));
    await tester.pumpAndSettle();
    expect(service.inactiveCalls, 1);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(service.inactiveCalls, 1);
    expect(service.client.status, ClientStatus.inactive);
    await tester.tap(find.byTooltip('Account actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reactivate'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reactivate'));
    await tester.pumpAndSettle();
    expect(service.client.status, ClientStatus.active);
    expect(service.client.rentalAmount, '150');
    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets(
    'Payment dialog cancels or confirms and advances the displayed date',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _PaymentFirestore();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: ClientDetailScreen(clientId: 'example', firestore: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _openPaymentEditor(tester);
      expect(find.text('31 Jan 2027'), findsOneWidget);

      await tester.tap(find.text('Confirm January payment').first);
      await tester.pumpAndSettle();
      expect(find.text('Confirm January 2027 payment?'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Cancel'),
        ),
      );
      await tester.pumpAndSettle();
      expect(service.paymentCalls, 0);

      await tester.tap(find.text('Confirm January payment').first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Confirm January payment'),
        ),
      );
      await tester.pumpAndSettle();
      expect(service.paymentCalls, 1);
      expect(find.text('Confirm February payment'), findsOneWidget);
      expect(find.text('28 Feb 2027'), findsOneWidget);
      expect(find.text('Payment confirmed'), findsOneWidget);

      final amountField = find.widgetWithText(TextField, 'Rental Amount');
      await tester.ensureVisible(amountField);
      await tester.enterText(amountField, '160');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(service.lastUpdate, {'rentalAmount': '160'});
      expect(service.client.nextPaymentDate, DateTime(2027, 2, 28));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Rental amount visibility starts off and can be changed independently',
    (tester) async {
      final service = _PaymentFirestore();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: ClientDetailScreen(clientId: 'example', firestore: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _openPaymentEditor(tester);
      await _scrollTo(tester, find.byType(Switch));
      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(service.lastUpdate, {'showRentalAmount': true});
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(service.lastUpdate, {'showRentalAmount': false});
      expect(service.client.rentalAmount, '150');
    },
  );
}
