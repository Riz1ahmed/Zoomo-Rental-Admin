import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/payments/payment_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _HistoryRepository implements AdminRepository {
  String? month;

  @override
  Stream<List<ClientModel>> watchClients() => Stream.value([
    ClientModel(
      id: 'sample',
      username: 'sample',

      fullName: 'Sample Client',
    ),
  ]);

  @override
  Future<PaymentHistoryPage> loadPaymentHistory({
    String? clientId,
    String? billingMonth,
    PageCursor? cursor,
    int limit = 30,
  }) async {
    month = billingMonth;
    const record = PaymentRecord(
      id: 'payment',
      clientId: 'sample',
      username: 'sample',
      clientName: 'Sample Client',
      amount: '150',
      billingMonth: '2027-01',
    );
    return PaymentHistoryPage(
      records: billingMonth == null || billingMonth == record.billingMonth
          ? [record]
          : [],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'Payment redesign fits a phone and supports clear month inside the dialog',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _HistoryRepository();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: PaymentHistoryScreen(firestore: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Monthly rental payments'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      expect(find.text('Payments'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('All months'));
      await tester.pumpAndSettle();
      expect(find.text('Select month'), findsOneWidget);
      expect(find.text('Filter payment history by month'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Jan'));
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(repo.month, isNotNull);
      await tester.tap(find.byTooltip('Clear month filter'));
      await tester.pumpAndSettle();
      expect(repo.month, isNull);
      await tester.tap(find.text('All months'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear filter / All months'));
      await tester.pumpAndSettle();
      expect(repo.month, isNull);
      expect(tester.takeException(), isNull);
    },
  );
}
