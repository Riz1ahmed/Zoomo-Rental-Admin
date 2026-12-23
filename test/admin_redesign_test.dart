import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_surface.dart';
import 'package:ebike_admin/main.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ebike_admin/presentation/auth/developer_credit.dart';
import 'package:ebike_admin/presentation/auth/login_hero.dart';
import 'package:ebike_admin/presentation/common/widgets/cycle_admin_logo.dart';
import 'package:ebike_admin/presentation/common/widgets/admin_bottom_safe_area.dart';
import 'package:ebike_admin/presentation/dashboard/dashboard_screen.dart';
import 'package:ebike_admin/presentation/clients/client_list_screen.dart';
import 'package:ebike_admin/presentation/bikes/bike_screens.dart';
import 'package:ebike_admin/presentation/payments/payment_history_screen.dart';
import 'package:ebike_admin/domain/entities/bike.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/repositories/bike_repository.dart';
import 'package:ebike_admin/presentation/common/admin_shell.dart';
import 'package:ebike_admin/presentation/common/widgets/admin_navigation.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/domain/repositories/session_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/auth/login_screen.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/rental_amount.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_status_chip.dart';

class _BikeRepository implements BikeRepository {
  @override
  Stream<List<Bike>> watchBikes() => Stream.value(const []);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Repository implements AdminRepository {
  @override
  final _BikeRepository bikes;
  _Repository([_BikeRepository? bikes]) : bikes = bikes ?? _BikeRepository();
  @override
  Future<PaymentHistoryPage> loadPaymentHistory({
    String? clientId,
    String? billingMonth,
    PageCursor? cursor,
    int limit = 30,
  }) async => const PaymentHistoryPage(records: []);

  int creations = 0;
  String? createdUsername, createdPassword;
  @override
  Future<bool> checkAdminCredentials(String username, String password) async =>
      username == 'admin' && password == 'test';
  @override
  Stream<List<ClientModel>> watchClients() => Stream.value([
    ClientModel(
      id: 'alex',
      username: 'alex01',

      fullName: 'Alex Weber',
      phone: '075•••3336',
      bikeNumber: 'ZM-102',
      status: ClientStatus.active,
    ),
    ClientModel(
      id: 'sara',
      username: 'sara02',

      fullName: 'Sara Klein',
      status: ClientStatus.active,
    ),
  ]);
  @override
  Stream<List<ClientNotification>> watchRecentNotifications(
    List<String> ids, {
    int limit = 5,
  }) => Stream.value([]);
  @override
  Future<void> createClient({
    required String username,
    required String password,
  }) async {
    creations++;
    createdUsername = username;
    createdPassword = password;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FloatingBikeRepository extends _BikeRepository {
  @override
  Stream<List<Bike>> watchBikes() => Stream.value([
    for (var i = 0; i < 16; i++)
      Bike(
        id: 'TEST-BIKE-${i.toString().padLeft(2, '0')}',
        color: 'black',
        mainBatteryId: '',
        status: BikeStatus.available,
      ),
  ]);
}

class _FloatingRepository extends _Repository {
  _FloatingRepository() : super(_FloatingBikeRepository());
  @override
  Stream<List<ClientModel>> watchClients() => Stream.value([
    for (var i = 0; i < 16; i++)
      ClientModel(
        id: 'demo-$i',
        username: 'demo$i',
        fullName: 'Demo rider ${i.toString().padLeft(2, '0')}',
        status: ClientStatus.active,
      ),
  ]);
  @override
  Stream<List<ClientNotification>> watchRecentNotifications(
    List<String> ids, {
    int limit = 5,
  }) => Stream.value([
    for (var i = 0; i < 5; i++)
      ClientNotification(
        id: 'note-$i',
        clientId: 'demo-$i',
        title: 'Demo notice $i',
        message: 'A sample message for this rider.',
      ),
  ]);
  @override
  Future<PaymentHistoryPage> loadPaymentHistory({
    String? clientId,
    String? billingMonth,
    PageCursor? cursor,
    int limit = 30,
  }) async => PaymentHistoryPage(
    records: [
      for (var i = 0; i < 16; i++)
        PaymentRecord(
          id: 'payment-${i.toString().padLeft(2, '0')}',
          clientId: 'demo-$i',
          username: 'demo$i',
          clientName: 'Demo payment ${i.toString().padLeft(2, '0')}',
          amount: '100',
          billingMonth: '2027-01',
        ),
    ],
  );
}

class _StatusListRepository extends _Repository {
  @override
  Stream<List<ClientModel>> watchClients() => Stream.value([
    for (final status in ClientStatus.values)
      ClientModel(
        id: status.name,
        username: status.name,
        fullName: 'Long example rider name ${status.name}',
        bikeNumber: 'ZM-102',
        status: status,
      ),
  ]);
}

class _Session implements SessionRepository {
  @override
  String? lastUsername;
  @override
  String? adminUsername;
  @override
  bool get isLoggedIn => adminUsername != null;
  @override
  Future<void> init() async {}
  @override
  Future<void> login(String username) async {
    lastUsername = username;
    adminUsername = username;
  }

  @override
  Future<void> logout() async {
    adminUsername = null;
  }

  @override
  Future<void> rememberUsername(String username) async {
    lastUsername = username;
  }
}

Finder floatingNavigationCard() => find.descendant(
  of: find.byType(AdminNavigation),
  matching: find.byWidgetPredicate(
    (w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration! as BoxDecoration).color == RentalDesign.surface &&
        (w.decoration! as BoxDecoration).borderRadius ==
            BorderRadius.circular(22),
  ),
);

// A subtle neutral shadow darkens underlying white card pixels without
// replacing their color with the tinted page background.
void expectWhiteContentThroughShadow(int pixel) {
  final red = (pixel >> 24) & 255;
  final green = (pixel >> 16) & 255;
  final blue = (pixel >> 8) & 255;
  expect(red, inInclusiveRange(234, 255));
  expect(green, red);
  expect(blue, red);
  expect(pixel & 255, 255);
}

Future<void> snapshot(
  WidgetTester tester,
  GlobalKey boundary,
  String name,
) async {
  await tester.runAsync(() async {
    final render =
        boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await render.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final path = Directory('build/admin_review');
    path.createSync(recursive: true);
    File('${path.path}/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  test(
    'Euro symbol display is idempotent and preserves missing/custom values',
    () {
      expect(formatEuroAmount('150.00'), '€150.00');
      expect(formatEuroAmount('120'), '€120');
      expect(formatEuroAmount('€150'), '€150');
      expect(formatEuroAmount('150 €'), '150 €');
      expect(formatEuroAmount(''), '');
      expect(formatEuroAmount('Amount not set'), 'Amount not set');
    },
  );
  testWidgets('Rider badges retain the full label and share the right edge', (
    tester,
  ) async {
    // Flutter's test-only Ahem font is much wider than Android Roboto. Load
    // Flutter's bundled Roboto to exercise actual phone typography.
    await tester.runAsync(() async {
      final font = File(
        '${File(Platform.resolvedExecutable).parent.parent.parent.path}/material_fonts/Roboto-Medium.ttf',
      );
      final loader = FontLoader('StatusTestRoboto');
      loader.addFont(
        font.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      );
      await loader.load();
    });
    final theme = buildAppTheme();
    final repo = _StatusListRepository();
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final width in [320.0, 360.0, 390.0]) {
      for (final scale in [1.0]) {
        tester.view.physicalSize = Size(width, 1200);
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: theme.copyWith(
                textTheme: theme.textTheme.apply(
                  fontFamily: 'StatusTestRoboto',
                ),
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: ClientListScreen(firestore: repo, showNavigation: false),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final label in [
          'Needs Confirmation',
          'Active',
          'Blocked',
          'Info Pending',
          'Inactive',
        ]) {
          if (label == 'Inactive') {
            await tester.tap(find.widgetWithText(ChoiceChip, 'Inactive'));
            await tester.pumpAndSettle();
          }
          final badge = find.widgetWithText(RentalStatusChip, label);
          expect(badge, findsOneWidget);
          final text = find.descendant(of: badge, matching: find.text(label));
          final rect = tester.getRect(badge);
          expect(rect.right, closeTo(width - 32, 1));
          expect(tester.widget<Text>(text).textAlign, TextAlign.center);
          expect(tester.getCenter(text).dx, closeTo(rect.center.dx, 0.5));
          final paragraph = tester.renderObject<RenderParagraph>(text);
          final style = paragraph.text.style!;
          final painter = TextPainter(
            text: TextSpan(text: label, style: style),
            textDirection: TextDirection.ltr,
            textScaler: TextScaler.linear(scale),
          )..layout();
          if (scale == 1) {
            expect(
              tester.getSize(text).height,
              closeTo(painter.height, 1),
              reason: '$label must be one line at $width',
            );
          }
          painter.dispose();
        }
        await tester.tap(find.widgetWithText(ChoiceChip, 'All riders'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets(
    'Long status at enlarged text scale wraps centered without clipping',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: Scaffold(
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 149),
                  child: const RentalStatusChip(label: 'Needs Confirmation'),
                ),
              ),
            ),
          ),
        ),
      );
      final badge = find.byType(RentalStatusChip);
      final label = find.text('Needs Confirmation');
      expect(tester.widget<Text>(label).textAlign, TextAlign.center);
      expect(
        tester.getCenter(label).dx,
        closeTo(tester.getCenter(badge).dx, .5),
      );
      expect(tester.getSize(badge).height, greaterThan(40));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Dashboard logout requires explicit confirmation, cancel preserves session',
    (tester) async {
      final repo = _Repository();
      final session = _Session()..adminUsername = 'admin';
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminRepositoryProvider.overrideWithValue(repo),
            sessionRepositoryProvider.overrideWithValue(session),
          ],
          child: MaterialApp(
            theme: buildAppTheme(),
            home: DashboardScreen(firestore: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Log out'));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to log out?'), findsOneWidget);
      expect(session.isLoggedIn, true);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(session.isLoggedIn, true);
      expect(find.byType(DashboardScreen), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
      await tester.pumpAndSettle();
      expect(session.isLoggedIn, false);
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Floating navigation reveals scrolling content in outer gaps and each tab can reach its last item',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 720);
      tester.view.systemGestureInsets = const FakeViewPadding(bottom: 32);
      addTearDown(tester.view.reset);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: RepaintBoundary(
            key: boundary,
            child: MaterialApp(
              theme: buildAppTheme(),
              builder: (_, child) => AdminBottomSafeArea(child: child!),
              home: AdminShell(firestore: _FloatingRepository()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final nav = find.byType(AdminNavigation);
      final navRect = tester.getRect(nav);
      expect(navRect.bottom, 688);
      final route = tester.element(nav);
      final tabCases = [
        ('Home', 'Demo notice 4', 12.0),
        ('Riders', 'Demo rider 15', 12.0),
        ('Bikes', 'TEST-BIKE-15', 16.0),
        ('Payments', 'Demo payment 00', 16.0),
      ];
      for (final (tab, lastLabel, baseBottom) in tabCases) {
        await tester.tap(find.descendant(of: nav, matching: find.text(tab)));
        await tester.pumpAndSettle();
        expect(identical(tester.element(nav), route), isTrue);
        expect(tester.getRect(nav), navRect);
        final list = find.byType(ListView).first;
        expect(tester.getRect(list).bottom, closeTo(navRect.bottom, 0.1));
        final listPadding =
            tester.widget<ListView>(list).padding! as EdgeInsets;
        expect(listPadding.bottom, closeTo(navRect.height + baseBottom, 0.1));
        final scroll = find
            .descendant(of: list, matching: find.byType(Scrollable))
            .first;
        final position = tester.state<ScrollableState>(scroll).position;
        expect(position.maxScrollExtent, greaterThan(0));
        // Propagate drags from an outer margin, not through the card itself.
        await tester.dragFrom(
          Offset(10, navRect.center.dy),
          const Offset(0, -90),
        );
        await tester.pumpAndSettle();
        expect(position.pixels, greaterThan(0));
        if (tab == 'Bikes') {
          // Bike content reaches x=16 while the nav starts at x=20. Sample a
          // card's white side edge showing through the gap, next to the green-grey backdrop.
          Rect? visibleCard;
          for (var attempt = 0; attempt < 4 && visibleCard == null; attempt++) {
            for (final element in find.byType(RentalSurface).evaluate()) {
              final rect = tester.getRect(
                find.byElementPredicate((e) => identical(e, element)),
              );
              if (rect.center.dy > navRect.top + 7 &&
                  rect.center.dy < navRect.bottom - 9) {
                visibleCard = rect;
                break;
              }
            }
            if (visibleCard == null) {
              position.jumpTo(
                (position.pixels + 12).clamp(0, position.maxScrollExtent),
              );
              await tester.pumpAndSettle();
            }
          }
          expect(visibleCard, isNotNull);
          await tester.runAsync(() async {
            final render =
                boundary.currentContext!.findRenderObject()
                    as RenderRepaintBoundary;
            final image = await render.toImage(pixelRatio: 1);
            final bytes = (await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
            int pixel(int x, int y) =>
                bytes.getUint32((y * image.width + x) * 4);
            final y = visibleCard!.center.dy.round();
            expectWhiteContentThroughShadow(pixel(18, y));
            expect(
              pixel(2, y),
              0xF4F5F1FF,
              reason: 'outer background remains unchanged',
            );
            image.dispose();
          });
          await snapshot(tester, boundary, 'floating-nav-under-bike-content');
        }
        // Lazy lists may adjust the scroll extent after building the final rows.
        for (var attempt = 0; attempt < 4; attempt++) {
          position.jumpTo(position.maxScrollExtent);
          await tester.pumpAndSettle();
        }
        final last = find.text(lastLabel);
        expect(last, findsOneWidget);
        expect(tester.getRect(last).bottom, lessThan(navRect.top));
        expect(last.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Floating tab card uses equal outer gaps without reserving hidden system gestures',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 720);
      // Actual S23 reports no visible bar and a 32dp mandatory gesture inset.
      tester.view.systemGestureInsets = const FakeViewPadding(bottom: 32);
      addTearDown(tester.view.reset);
      final boundary = GlobalKey();
      final session = _Session()..adminUsername = 'admin';
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionRepositoryProvider.overrideWithValue(session),
            adminRepositoryProvider.overrideWithValue(_FloatingRepository()),
          ],
          child: RepaintBoundary(key: boundary, child: const AdminApp()),
        ),
      );
      await tester.pumpAndSettle();
      final nav = find.byType(AdminNavigation);
      final card = floatingNavigationCard();
      final decoration =
          tester.widget<Container>(card).decoration! as BoxDecoration;
      expect(decoration.color, RentalDesign.surface);
      expect(decoration.borderRadius, BorderRadius.circular(22));
      expect(decoration.boxShadow, const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ]);
      final safeArea = find.byType(AdminBottomSafeArea);
      expect(
        tester.widget<AdminBottomSafeArea>(safeArea).extendShellBody,
        isTrue,
      );
      expect(tester.getRect(nav).bottom, 720);
      expect(tester.getRect(card).left, 20);
      expect(390 - tester.getRect(card).right, 20);
      expect(720 - tester.getRect(card).bottom, 20);
      // The card retains a usable target above the mandatory gesture region.
      final bikesTarget = find.descendant(
        of: nav,
        matching: find.text('Bikes'),
      );
      expect(tester.getSize(card).height, greaterThan(52));
      await tester.tapAt(
        Offset(tester.getCenter(bikesTarget).dx, tester.getRect(card).top + 12),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<AdminNavigation>(nav).selected, AdminTab.bikes);
      final list = find.byType(ListView).first;
      expect(tester.getRect(list).bottom, 720);
      final listPadding = tester.widget<ListView>(list).padding! as EdgeInsets;
      expect(listPadding.bottom, closeTo(tester.getSize(nav).height + 16, 0.1));
      final scroll = find
          .descendant(of: list, matching: find.byType(Scrollable))
          .first;
      final position = tester.state<ScrollableState>(scroll).position;
      final beforeDrag = position.pixels;
      await tester.dragFrom(const Offset(10, 704), const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(
        position.pixels,
        greaterThan(beforeDrag),
        reason: 'a hidden bar has no app gesture blocker across the margin',
      );
      await tester.dragFrom(
        Offset(10, tester.getRect(card).center.dy),
        const Offset(0, -90),
      );
      await tester.pumpAndSettle();
      expect(
        position.pixels,
        greaterThan(beforeDrag),
        reason: 'safe side margin still scrolls',
      );
      Rect? underlay;
      for (var attempt = 0; attempt < 12 && underlay == null; attempt++) {
        for (final element in find.byType(RentalSurface).evaluate()) {
          final rect = tester.getRect(
            find.byElementPredicate((e) => identical(e, element)),
          );
          if (rect.center.dy > 691 && rect.center.dy < 717) {
            underlay = rect;
            break;
          }
        }
        if (underlay == null) {
          position.jumpTo(
            (position.pixels + 9).clamp(0, position.maxScrollExtent),
          );
          await tester.pumpAndSettle();
        }
      }
      expect(underlay, isNotNull);
      await tester.runAsync(() async {
        final render =
            boundary.currentContext!.findRenderObject()
                as RenderRepaintBoundary;
        final image = await render.toImage(pixelRatio: 1);
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final y = underlay!.center.dy.round();
        int pixel(int x) => bytes.getUint32((y * image.width + x) * 4);
        expectWhiteContentThroughShadow(pixel(18));
        expect(
          pixel(2),
          0xF4F5F1FF,
          reason: 'outer background stays unchanged',
        );
        image.dispose();
      });
      await snapshot(
        tester,
        boundary,
        'floating-nav-under-system-gesture-strip',
      );
      // The last item clears the bar with equal decorative margins.
      for (var i = 0; i < 4; i++) {
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
      }
      expect(find.text('TEST-BIKE-15').hitTestable(), findsOneWidget);
      expect(
        tester.getRect(find.text('TEST-BIKE-15')).bottom,
        lessThan(tester.getRect(card).top),
      );
      // The visible navigation bar, if present, is still honored.
      tester.view.padding = const FakeViewPadding(bottom: 48);
      tester.view.viewPadding = tester.view.padding;
      await tester.pumpAndSettle();
      expect(tester.getRect(nav).bottom, 720);
      expect(tester.getRect(card).left, 20);
      expect(390 - tester.getRect(card).right, 20);
      expect(720 - 48 - tester.getRect(card).bottom, 20);
      expect(tester.getRect(list).bottom, 720);
      position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(10, 704), const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(
        position.pixels,
        0,
        reason: 'actual visible platform inset blocks app touches',
      );
      for (var i = 0; i < 4; i++) {
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
      }
      final last = find.text('TEST-BIKE-15');
      expect(last.hitTestable(), findsOneWidget);
      expect(tester.getRect(last).bottom, lessThan(tester.getRect(card).top));
      // Detail/editor routes preserve their previously protected viewport, then
      // the returning shell edge policy is restored.
      await tester.tap(find.byTooltip('Add Bike'));
      await tester.pumpAndSettle();
      expect(find.byType(AddBikeScreen), findsOneWidget);
      expect(
        tester.widget<AdminBottomSafeArea>(safeArea).extendShellBody,
        isFalse,
      );
      expect(tester.getRect(find.byType(Scaffold).last).bottom, 720 - 48);
      Navigator.of(tester.element(find.byType(AddBikeScreen))).pop();
      await tester.pumpAndSettle();
      expect(
        tester.widget<AdminBottomSafeArea>(safeArea).extendShellBody,
        isTrue,
      );
      expect(tester.getRect(card).left, 20);
      expect(390 - tester.getRect(card).right, 20);
      expect(720 - 48 - tester.getRect(card).bottom, 20);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Global bottom safe area protects navigation and floating snackbars without double insets',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      addTearDown(tester.view.resetSystemGestureInsets);
      final repo = _Repository();
      for (final (padding, gesture, expected) in [
        (0.0, 0.0, 0.0),
        (24.0, 24.0, 24.0),
        (0.0, 34.0, 34.0),
      ]) {
        tester.view.padding = FakeViewPadding(bottom: padding);
        tester.view.viewPadding = FakeViewPadding(bottom: padding);
        tester.view.systemGestureInsets = FakeViewPadding(bottom: gesture);
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(expected),
            child: MaterialApp(
              theme: buildAppTheme(),
              builder: (_, child) => AdminBottomSafeArea(child: child!),
              home: AdminShell(firestore: repo),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final nav = find.byType(AdminNavigation);
        expect(tester.getRect(nav).bottom, closeTo(720 - expected, 0.001));
        final navPosition = tester.getRect(nav);
        await tester.tap(
          find.descendant(of: nav, matching: find.text('Bikes')),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(nav), navPosition);
        final messenger = ScaffoldMessenger.of(
          tester.element(find.byType(AdminShell)),
        );
        messenger.showSnackBar(const SnackBar(content: Text('Safe feedback')));
        await tester.pumpAndSettle();
        final snack = find.byType(SnackBar);
        expect(snack, findsOneWidget);
        expect(
          tester.getRect(snack).bottom,
          lessThanOrEqualTo(navPosition.top + 0.001),
        );
        expect(
          tester.getRect(find.text('Safe feedback')).bottom,
          lessThan(720 - expected),
        );
        expect(tester.takeException(), isNull);
        messenger.removeCurrentSnackBar();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'Standalone route and snackbar are safe above bottom inset; keyboard does not double pad',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.view.resetSystemGestureInsets);
      tester.view.padding = const FakeViewPadding(bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(bottom: 24);
      tester.view.systemGestureInsets = const FakeViewPadding(bottom: 34);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          builder: (_, child) => AdminBottomSafeArea(child: child!),
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Builder(
                builder: (context) => FilledButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Standalone feedback')),
                  ),
                  child: const Text('Open feedback'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = find.widgetWithText(FilledButton, 'Open feedback');
      expect(tester.getRect(button).bottom, closeTo(686, 0.001));
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(SnackBar)).bottom,
        lessThanOrEqualTo(686),
      );
      ScaffoldMessenger.of(tester.element(button)).removeCurrentSnackBar();
      tester.view.padding = const FakeViewPadding();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.getRect(button).bottom, closeTo(420, 0.001));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Body slides directionally while bottom navigation remains fixed across all tabs',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _Repository();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: AdminShell(firestore: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final finder = find.byType(AdminNavigation);
      final element = tester.element(finder);
      final position = tester.getRect(finder);
      final initialTabRects = {
        for (final tab in AdminTab.values)
          tab: tester.getRect(
            find.descendant(of: finder, matching: find.text(tab.label)),
          ),
      };
      expect(tester.widget<AdminNavigation>(finder).selected, AdminTab.home);
      var previous = AdminTab.home;
      for (final tab in [
        AdminTab.clients,
        AdminTab.bikes,
        AdminTab.payments,
        AdminTab.home,
        AdminTab.payments,
        AdminTab.clients,
        AdminTab.home,
      ]) {
        await tester.tap(
          find.descendant(of: finder, matching: find.text(tab.label)),
        );
        final incoming = find.byType(switch (tab) {
          AdminTab.home => DashboardScreen,
          AdminTab.clients => ClientListScreen,
          AdminTab.bikes => BikesScreen,
          AdminTab.payments => PaymentHistoryScreen,
        });
        final direction = tab.index > previous.index ? 1 : -1;
        for (final time in [
          Duration.zero,
          const Duration(milliseconds: 60),
          const Duration(milliseconds: 120),
          const Duration(milliseconds: 240),
        ]) {
          await tester.pump(time);
          expect(finder, findsOneWidget);
          expect(identical(tester.element(finder), element), true);
          expect(tester.getRect(finder), position);
          expect(tester.widget<AdminNavigation>(finder).selected, tab);
          final incomingOffset = tester.getTopLeft(incoming).dx * direction;
          if (time == Duration.zero) {
            expect(incomingOffset, greaterThan(300));
          } else if (time == const Duration(milliseconds: 60)) {
            expect(incomingOffset, greaterThan(0));
            expect(incomingOffset, lessThan(390));
          } else if (time == const Duration(milliseconds: 240)) {
            expect(incomingOffset, closeTo(0, 0.001));
          }

          for (final item in AdminTab.values) {
            final label = find.descendant(
              of: finder,
              matching: find.text(item.label),
            );
            expect(
              tester.getCenter(label).dx,
              moreOrLessEquals(initialTabRects[item]!.center.dx, epsilon: 2),
            );
          }
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        previous = tab;
      }
      // Rapidly reverse direction before either transition finishes.
      for (final tab in [
        AdminTab.clients,
        AdminTab.payments,
        AdminTab.clients,
        AdminTab.home,
      ]) {
        await tester.tap(
          find.descendant(of: finder, matching: find.text(tab.label)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 35));
        expect(identical(tester.element(finder), element), true);
        expect(tester.getRect(finder), position);
      }
      await tester.pumpAndSettle();
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(ClientListScreen), findsNothing);
      expect(find.byType(PaymentHistoryScreen), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Active'));
      await tester.pumpAndSettle();
      expect(tester.widget<AdminNavigation>(finder).selected, AdminTab.clients);
      expect(identical(tester.element(finder), element), true);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(tester.widget<AdminNavigation>(finder).selected, AdminTab.home);
      expect(tester.getRect(finder), position);
    },
  );
  testWidgets(
    'Reduced motion switches body immediately while keeping the same bar',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: AdminShell(firestore: _Repository()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final finder = find.byType(AdminNavigation);
      final element = tester.element(finder);
      final position = tester.getRect(finder);
      await tester.tap(
        find.descendant(of: finder, matching: find.text('Riders')),
      );
      await tester.pump();
      expect(
        tester.getTopLeft(find.byType(ClientListScreen)).dx,
        closeTo(0, 0.001),
      );
      expect(find.byType(DashboardScreen), findsNothing);
      expect(identical(tester.element(finder), element), true);
      expect(tester.getRect(finder), position);
    },
  );
  testWidgets(
    'Fit-first login gives decorative hero only leftover space and keeps controls visible',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      addTearDown(tester.view.resetSystemGestureInsets);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      tester.view.viewPadding = tester.view.padding;
      tester.view.systemGestureInsets = const FakeViewPadding(bottom: 24);
      double heroHeight() => tester.getSize(find.byType(LoginHero)).height;
      ScrollPosition position() => tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(SingleChildScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      void mandatoryVisible() {
        expect(find.text('Sign in').hitTestable(), findsOneWidget);
        expect(find.byType(TextField).first.hitTestable(), findsOneWidget);
        expect(find.byType(TextField).last.hitTestable(), findsOneWidget);
        expect(find.text('Login').hitTestable(), findsOneWidget);
        expect(find.text('Tricode Lab').hitTestable(), findsOneWidget);
        expect(position().maxScrollExtent, closeTo(0, 1));
      }

      for (final (width, height, scale, mustFit) in [
        (411.0, 891.0, 0.8, true),
        (390.0, 844.0, 1.0, true),
        (393.0, 851.0, 1.0, true), // Pixel 5 emulator: 1080/2.75 × 2340/2.75.
        (320.0, 640.0, 1.0, true),
        (320.0, 640.0, 1.6, false),
        (320.0, 480.0, 1.6, false),
      ]) {
        final topInset = width == 393 ? 52.0 : 24.0;
        final bottomInset = width == 393 ? 48.0 : 24.0;
        tester.view.padding = FakeViewPadding(
          top: topInset,
          bottom: bottomInset,
        );
        tester.view.viewPadding = tester.view.padding;
        tester.view.systemGestureInsets = FakeViewPadding(bottom: bottomInset);
        tester.view.physicalSize = Size(width, height);
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey((width, height, scale)),
            overrides: [
              sessionRepositoryProvider.overrideWithValue(_Session()),
            ],
            child: MaterialApp(
              theme: buildAppTheme(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: AdminBottomSafeArea(child: child!),
              ),
              home: const LoginScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        debugPrint(
          '$width x $height @ $scale: hero ${heroHeight()}; scroll ${position().maxScrollExtent}',
        );
        if (mustFit) mandatoryVisible();
        expect(heroHeight(), lessThanOrEqualTo(184));
        if (position().maxScrollExtent > 1) expect(heroHeight(), 0);
        final credit = find.byType(DeveloperCredit);
        expect(
          tester.getRect(credit).bottom,
          closeTo(height - bottomInset - 12, 1),
        );
        expect(tester.getRect(credit).right, closeTo(width - 20, 1));
        tester.view.viewInsets = FakeViewPadding(
          bottom: height < 600 ? 180 : 260,
        );
        tester.view.padding = FakeViewPadding(top: topInset);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Tricode Lab'));
        await tester.pumpAndSettle();
        expect(find.text('Tricode Lab').hitTestable(), findsOneWidget);
        expect(
          tester.getRect(credit).bottom,
          lessThanOrEqualTo(height - (height < 600 ? 180 : 260) + 1),
        );
        expect(tester.takeException(), isNull);
        tester.view.resetViewInsets();
        tester.view.padding = FakeViewPadding(
          top: topInset,
          bottom: bottomInset,
        );
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'Real S23 viewport shrinks in place to pop-up; footer remains pinned and hero collapses before scrolling',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      addTearDown(tester.view.resetSystemGestureInsets);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      tester.view.viewPadding = tester.view.padding;
      tester.view.systemGestureInsets = const FakeViewPadding(bottom: 24);
      tester.view.physicalSize = const Size(411, 891);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sessionRepositoryProvider.overrideWithValue(_Session())],
          child: MaterialApp(
            theme: buildAppTheme(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(0.8)),
              child: AdminBottomSafeArea(child: child!),
            ),
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final hero = find.byType(LoginHero);
      final scroll = find.byType(SingleChildScrollView);
      final credit = find.byType(DeveloperCredit);
      ScrollPosition position() => tester
          .state<ScrollableState>(
            find
                .descendant(of: scroll, matching: find.byType(Scrollable))
                .first,
          )
          .position;
      final fullHeight = tester.getSize(hero).height;
      expect(fullHeight, inInclusiveRange(100, 184));
      expect(position().maxScrollExtent, closeTo(0, 1));
      expect(tester.getRect(credit).bottom, closeTo(891 - 24 - 12, 1));
      for (final (width, height) in [
        (411.0, 700.0),
        (411.0, 440.0),
        (300.0, 600.0),
        (280.0, 400.0),
      ]) {
        tester.view.physicalSize = Size(width, height);
        await tester.pumpAndSettle();
        final compactHeight = tester.getSize(hero).height;
        debugPrint(
          '$width x $height @ 0.8: hero $compactHeight; scroll ${position().maxScrollExtent}',
        );
        expect(compactHeight, lessThan(fullHeight));
        if (position().maxScrollExtent > 1) expect(compactHeight, 0);
        final footerPosition = tester.getRect(credit);
        expect(footerPosition.bottom, closeTo(height - 24 - 12, 1));
        expect(footerPosition.right, closeTo(width - 20, 1));
        await tester.ensureVisible(find.text('Login'));
        await tester.pumpAndSettle();
        expect(find.text('Login').hitTestable(), findsOneWidget);
        expect(tester.getRect(credit), footerPosition);
        expect(tester.takeException(), isNull);
      }
      tester.view.physicalSize = const Size(411, 891);
      await tester.pumpAndSettle();
      expect(tester.getSize(hero).height, closeTo(fullHeight, 1));
      expect(position().maxScrollExtent, closeTo(0, 1));
      expect(tester.getRect(credit).bottom, closeTo(891 - 24 - 12, 1));
    },
  );

  testWidgets(
    'Real S23 gesture-only inset matches Rider login while Admin navigation stays protected after sign-in',
    (tester) async {
      const dpr = 2.625; // 420dpi S23.
      tester.view.devicePixelRatio = dpr;
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.padding = const FakeViewPadding(top: 98);
      tester.view.viewPadding = tester.view.padding;
      tester.view.systemGestureInsets = const FakeViewPadding(bottom: 84);
      tester.platformDispatcher.textScaleFactorTestValue = 0.8;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final session = _Session();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminRepositoryProvider.overrideWithValue(_Repository()),
            sessionRepositoryProvider.overrideWithValue(session),
          ],
          child: const AdminApp(),
        ),
      );
      await tester.pumpAndSettle();
      final credit = find.byType(DeveloperCredit);
      expect(tester.getRect(credit).bottom, closeTo(2340 / dpr - 12, 0.1));
      expect(tester.getRect(credit).right, closeTo(1080 / dpr - 20, 0.1));
      expect(
        tester
            .widget<AdminBottomSafeArea>(find.byType(AdminBottomSafeArea))
            .protectSystemGestures,
        isFalse,
      );
      expect(find.text('Login').hitTestable(), findsOneWidget);
      // Actual Rider popup had no bottom visible/system gesture inset.
      tester.view.physicalSize = const Size(865, 1697);
      tester.view.padding = const FakeViewPadding();
      tester.view.viewPadding = tester.view.padding;
      tester.view.systemGestureInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      expect(tester.getRect(credit).bottom, closeTo(1697 / dpr - 12, 0.1));
      expect(tester.getRect(credit).right, closeTo(865 / dpr - 20, 0.1));
      // A visible bottom bar remains reserved even during login.
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.padding = const FakeViewPadding(top: 98, bottom: 63);
      tester.view.viewPadding = tester.view.padding;
      tester.view.systemGestureInsets = const FakeViewPadding(bottom: 84);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(credit).bottom,
        closeTo((2340 - 63) / dpr - 12, 0.1),
      );
      tester.view.padding = const FakeViewPadding(top: 98);
      tester.view.viewPadding = tester.view.padding;
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'admin');
      await tester.enterText(find.byType(TextField).last, 'test');
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      expect(session.isLoggedIn, isTrue);
      expect(
        tester
            .widget<AdminBottomSafeArea>(find.byType(AdminBottomSafeArea))
            .protectSystemGestures,
        isTrue,
      );
      final nav = find.byType(AdminNavigation);
      expect(nav, findsOneWidget);
      expect(tester.getRect(nav).bottom, closeTo(2340 / dpr, 0.1));
      final navCard = tester.getRect(floatingNavigationCard());
      expect(navCard.left, closeTo(20, 0.1));
      expect(1080 / dpr - navCard.right, closeTo(20, 0.1));
      expect(2340 / dpr - navCard.bottom, closeTo(20, 0.1));
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log out').last);
      await tester.pumpAndSettle();
      expect(session.isLoggedIn, isFalse);
      expect(
        tester
            .widget<AdminBottomSafeArea>(find.byType(AdminBottomSafeArea))
            .protectSystemGestures,
        isFalse,
      );
      expect(tester.getRect(credit).bottom, closeTo(2340 / dpr - 12, 0.1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Login developer credit stays pinned at the bottom, scrolls with the keyboard and opens the exact URL',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.view.resetPadding);
      for (final (width, height) in [
        (390.0, 844.0),
        (320.0, 640.0),
        (700.0, 950.0),
      ]) {
        tester.view.physicalSize = Size(width, height);
        tester.view.padding = const FakeViewPadding(bottom: 24);
        Uri? launched;
        LaunchMode? openedMode;
        bool succeed = true;
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(width),
            overrides: [
              sessionRepositoryProvider.overrideWithValue(_Session()),
            ],
            child: MaterialApp(
              theme: buildAppTheme(),
              home: LoginScreen(
                websiteLauncher:
                    (uri, {mode = LaunchMode.platformDefault}) async {
                      launched = uri;
                      openedMode = mode;
                      return succeed;
                    },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final credit = find.byType(DeveloperCredit);
        final developer = find.text('Tricode Lab');
        final label = find.text('Developed by');
        final linkIcon = find.descendant(
          of: credit,
          matching: find.byIcon(Icons.chevron_right),
        );
        expect(credit, findsOneWidget);
        expect(linkIcon, findsOneWidget);
        expect(tester.widget<Icon>(linkIcon).size, 16);
        await tester.ensureVisible(developer);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(label).right,
          closeTo(tester.getRect(developer).right, 0.5),
        );
        expect(tester.getRect(linkIcon).right, closeTo(width - 20, 1));
        expect(
          tester.getCenter(linkIcon).dy,
          closeTo(
            (tester.getRect(label).top + tester.getRect(developer).bottom) / 2,
            0.5,
          ),
        );
        expect(
          tester.getRect(linkIcon).left - tester.getRect(developer).right,
          closeTo(4, 1),
        );
        expect(tester.getRect(developer).bottom, lessThan(height - 24));
        expect(tester.getRect(credit).bottom, closeTo(height - 24 - 12, 1));
        await tester.tap(developer);
        await tester.pumpAndSettle();
        expect(launched.toString(), 'https://tricodelab.com');
        expect(openedMode, LaunchMode.externalApplication);
        launched = null;
        await tester.tap(linkIcon);
        await tester.pumpAndSettle();
        expect(launched.toString(), 'https://tricodelab.com');
        succeed = false;
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        await tester.pumpAndSettle();
        await tester.ensureVisible(developer);
        await tester.pumpAndSettle();
        expect(tester.getRect(developer).bottom, lessThan(height - 260));
        await tester.tap(developer);
        await tester.pumpAndSettle();
        expect(
          find.text('Could not open the website. Please try again.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'Approved Admin login, dashboard, clients and single-screen creation',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _Repository(), session = _Session(), boundary = GlobalKey();
      MethodCall? shareCall;
      const channel = MethodChannel('dev.fluttercommunity.plus/share');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        shareCall = call;
        return '';
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminRepositoryProvider.overrideWithValue(repo),
            sessionRepositoryProvider.overrideWithValue(session),
          ],
          child: RepaintBoundary(
            key: boundary,
            child: MaterialApp(
              theme: buildAppTheme(),
              home: const LoginScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('Cycle Admin'), findsOneWidget);
      expect(find.byType(CycleAdminLogo), findsOneWidget);
      await snapshot(tester, boundary, '01-login');
      await tester.enterText(find.byType(TextField).at(0), 'admin');
      await tester.enterText(find.byType(TextField).at(1), 'test');
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Payments'), findsOneWidget);
      expect(find.text('Total Riders'), findsOneWidget);
      expect(find.text('Cycle Admin'), findsOneWidget);
      expect(find.byType(CycleAdminLogo), findsOneWidget);
      await snapshot(tester, boundary, '02-dashboard');
      await tester.tap(find.text('Riders'));
      await tester.pumpAndSettle();
      expect(find.text('Alex Weber'), findsOneWidget);
      expect(find.text('Sara Klein'), findsOneWidget);
      expect(find.text('ZM-102'), findsOneWidget);
      expect(find.textContaining('Bike: ZM-102'), findsNothing);
      expect(find.textContaining('075•••3336'), findsNothing);
      expect(find.text('No bike assigned'), findsNothing);
      await snapshot(tester, boundary, '03-clients');
      await tester.tap(find.byTooltip('Create New Rider'));
      await tester.pumpAndSettle();
      expect(find.text('Create rider'), findsWidgets);
      await snapshot(tester, boundary, '04-create');
      final usernameField = find.byType(TextFormField).at(0);
      for (final invalid in ['Demo', 'de mo', 'de@mo', '  Demo  ']) {
        await tester.enterText(usernameField, invalid);
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextFormField>(usernameField).controller!.text,
          invalid,
        );
        expect(
          find.text('Use small letters (a–z), numbers or underscores only.'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Use small letters (a–z), numbers (0–9), or underscores (_).',
          ),
          findsOneWidget,
        );
      }
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create rider'));
      await tester.pumpAndSettle();
      expect(repo.creations, 0);
      expect(
        find.text('Use small letters (a–z), numbers or underscores only.'),
        findsOneWidget,
      );
      await tester.enterText(usernameField, 'demo');
      await tester.pumpAndSettle();
      expect(
        find.text('Use small letters (a–z), numbers or underscores only.'),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create rider'));
      await tester.pumpAndSettle();
      expect(repo.creations, 1);
      expect(repo.createdUsername, 'demo');
      expect(repo.createdPassword, 'secret');
      expect(find.text('Rider created successfully'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        tester.widget<TextFormField>(find.byType(TextFormField).at(0)).enabled,
        false,
      );
      expect(
        tester.widget<TextFormField>(find.byType(TextFormField).at(1)).enabled,
        false,
      );
      await snapshot(tester, boundary, '05-created');
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(shareCall?.method, 'share');
      final msg = (shareCall?.arguments as Map)['text'] as String;
      expect(msg, startsWith('Username: demo\nPassword: secret'));
      expect(msg, contains('Cycle Rider app'));
      expect(msg, contains('tap Submit'));
      expect(msg, contains('Wait for admin approval'));
      expect(repo.creations, 1);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Alex Weber'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
