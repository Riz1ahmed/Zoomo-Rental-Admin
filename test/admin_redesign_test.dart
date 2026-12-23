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

class _BikeRepository implements BikeRepository {
  @override
  Stream<List<Bike>> watchBikes() => Stream.value(const []);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Repository implements AdminRepository {
  @override
  final bikes = _BikeRepository();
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
      await snapshot(tester, boundary, '03-clients');
      await tester.tap(find.byTooltip('Create New Rider'));
      await tester.pumpAndSettle();
      expect(find.text('Create rider'), findsWidgets);
      await snapshot(tester, boundary, '04-create');
      await tester.enterText(find.byType(TextFormField).at(0), '  Demo  ');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create rider'));
      await tester.pumpAndSettle();
      expect(repo.creations, 0);
      expect(
        find.text('Use only letters (A-Z), numbers and underscores.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextFormField).at(0), 'Demo');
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
