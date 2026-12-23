import 'package:ebike_admin/presentation/common/widgets/cycle_admin_logo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/presentation/dashboard/dashboard_screen.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _DashboardFirestore implements FirestoreService {
  @override
  Stream<List<ClientModel>> watchClients() => Stream.value([
    ClientModel(id: 'alice', username: 'alice', status: ClientStatus.active),
    ClientModel(id: 'bob', username: 'bob', status: ClientStatus.blocked),
  ]);

  @override
  Stream<List<ClientNotification>> watchRecentNotifications(
    List<String> clientIds, {
    int limit = 5,
  }) => Stream.value([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'Four compact dashboard metrics keep larger arrows centered at right without overlap',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final width in [320.0, 360.0, 390.0]) {
        tester.view.physicalSize = Size(width, 720);
        ClientFilter? selected;
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(width),
            child: MaterialApp(
              theme: buildAppTheme(),
              home: DashboardScreen(
                firestore: _DashboardFirestore(),
                onClientFilter: (filter) => selected = filter,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final logo = find.byType(CycleAdminLogo);
        final brand = find.text('Cycle Admin');
        final dashboard = find.text('Dashboard');
        expect(logo, findsOneWidget);
        expect(brand, findsOneWidget);
        expect(dashboard, findsOneWidget);
        final logoRect = tester.getRect(logo);
        final brandRect = tester.getRect(brand);
        final titleRect = tester.getRect(dashboard);
        expect(logoRect.size, const Size(48, 48));
        expect(logoRect.right, lessThan(titleRect.left));
        expect(titleRect.left, closeTo(brandRect.left, 0.5));
        expect(
          logoRect.center.dy,
          closeTo((titleRect.top + brandRect.bottom) / 2, 0.5),
        );
        expect(
          titleRect.right,
          lessThan(tester.getRect(find.text('Log out')).left),
        );
        expect(logoRect.top, lessThanOrEqualTo(titleRect.top));
        expect(logoRect.bottom, greaterThanOrEqualTo(brandRect.bottom));
        for (final (label, arrowColor) in [
          ('Total Riders', RentalDesign.lime),
          ('Active', RentalDesign.ink),
          ('Payment Due Soon', RentalDesign.muted),
          ('Blocked', RentalDesign.muted),
        ]) {
          final text = find.text(label);
          expect(text, findsOneWidget);
          expect(tester.widget<Text>(text).style!.fontSize, 15);
          final card = find.ancestor(of: text, matching: find.byType(Card));
          final rect = tester.getRect(card);
          expect(rect.height, closeTo(96, 0.001));
          final arrow = find.descendant(
            of: card,
            matching: find.byIcon(Icons.chevron_right),
          );
          expect(arrow, findsOneWidget);
          expect(tester.widget<Icon>(arrow).size, 22);
          expect(tester.widget<Icon>(arrow).color, arrowColor);
          final arrowRect = tester.getRect(arrow);
          expect(arrowRect.center.dy, closeTo(rect.center.dy, 0.001));
          expect(rect.right - arrowRect.right, closeTo(12, 0.001));
          for (final childText in tester.widgetList<Text>(
            find.descendant(of: card, matching: find.byType(Text)),
          )) {
            final textRect = tester.getRect(find.byWidget(childText));
            expect(textRect.right, lessThanOrEqualTo(arrowRect.left));
            expect(textRect.top, greaterThanOrEqualTo(rect.top));
            expect(textRect.bottom, lessThanOrEqualTo(rect.bottom));
          }
        }
        await tester.tap(find.text('Active'));
        await tester.pump();
        expect(selected, ClientFilter.active);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
