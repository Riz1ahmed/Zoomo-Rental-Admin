import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/presentation/dashboard/dashboard_screen.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _DashboardFirestore implements FirestoreService {
  @override
  Stream<List<ClientModel>> watchClients() => Stream.value([
        ClientModel(
            id: 'alice',
            username: 'alice',
            password: '',
            status: ClientStatus.active),
        ClientModel(
            id: 'bob',
            username: 'bob',
            password: '',
            status: ClientStatus.blocked),
      ]);

  @override
  Stream<List<ClientNotification>> watchRecentNotifications(
          List<String> clientIds,
          {int limit = 5}) =>
      Stream.value([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
      'Dashboard cards are compact with readable labels on a narrow phone',
      (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
      theme: buildAppTheme(),
      home: DashboardScreen(firestore: _DashboardFirestore()),
    )));
    await tester.pumpAndSettle();

    for (final label in [
      'Total Clients',
      'Active',
      'Payment Due Soon',
      'Blocked'
    ]) {
      final text = find.text(label);
      expect(text, findsOneWidget);
      expect(
          tester.widget<Text>(text).style!.fontSize, greaterThanOrEqualTo(15));
      final card = find.ancestor(of: text, matching: find.byType(Card));
      expect(tester.getSize(card).height, lessThan(100));
    }
    expect(tester.takeException(), isNull);
  });
}
