import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/payment_history_page.dart';
import 'package:ebike_admin/domain/entities/page_cursor.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/presentation/payments/payment_history_screen.dart';
import 'package:ebike_admin/data/datasources/remote/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _HistoryFirestore implements FirestoreService {
  final records = [
    PaymentRecord(
      id: 'a',
      clientId: 'alice',
      username: 'alice',
      clientName: 'Alice',
      billingMonth: '2027-01',
      amount: '150',
      dueDate: DateTime(2027, 1, 20),
      confirmedAt: DateTime(2026, 12, 20, 3, 19),
    ),
    const PaymentRecord(
      id: 'b',
      clientId: 'alice',
      username: 'alice',
      clientName: 'Alice',
      billingMonth: '2026-12',
      amount: '140',
    ),
    const PaymentRecord(
      id: 'deleted',
      clientId: 'deleted',
      username: '@old_user',
      clientName: 'Former Client',
      billingMonth: '2027-01',
      amount: '90',
    ),
    const PaymentRecord(
      id: 'c',
      clientId: 'bob',
      username: 'bob',
      clientName: 'Bob',
      billingMonth: '2027-01',
      amount: '180',
    ),
  ];
  String? latestClientId;
  String? latestMonth;

  @override
  Stream<List<ClientModel>> watchClients() => Stream.value([
    ClientModel(id: 'alice', username: 'alice'),
    ClientModel(id: 'bob', username: 'bob'),
  ]);

  @override
  Future<PaymentHistoryPage> loadPaymentHistory({
    String? clientId,
    String? billingMonth,
    PageCursor? cursor,
    int limit = 30,
  }) async {
    latestClientId = clientId;
    latestMonth = billingMonth;
    return PaymentHistoryPage(
      records: records
          .where(
            (record) =>
                (clientId == null || record.clientId == clientId) &&
                (billingMonth == null || record.billingMonth == billingMonth),
          )
          .toList(),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'Admin history groups payments by month and preselects the client',
    (tester) async {
      final service = _HistoryFirestore();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: PaymentHistoryScreen(
              initialClientId: 'alice',
              firestore: service,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(service.latestClientId, 'alice');
      expect(find.text('January 2027'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('€150'), findsOneWidget);
      final name = find.text('Alice').first;
      final username = find
          .byWidgetPredicate(
            (widget) => widget is Text && widget.data == '@alice',
          )
          .first;
      expect(tester.widget<Text>(name).style!.fontWeight, FontWeight.w700);
      expect(tester.widget<Text>(username).style!.fontWeight, FontWeight.w400);
      expect(tester.widget<Text>(username).style!.fontStyle, FontStyle.italic);
      expect(find.text('Alice (alice)'), findsNothing);
      expect(find.text('Confirmed: 20/12/26, 03:19'), findsOneWidget);
      expect(find.textContaining('Due:'), findsNothing);
      expect(find.textContaining('20/01/27'), findsNothing);
      expect(find.text('€180'), findsNothing);

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All Riders').last);
      await tester.pumpAndSettle();
      expect(service.latestClientId, isNull);
      expect(find.text('€180'), findsOneWidget);
      expect(find.text('Former Client'), findsOneWidget);
      expect(find.text('@old_user'), findsOneWidget);
      expect(find.text('@@old_user'), findsNothing);
      expect(find.text('Deleted rider'), findsOneWidget);

      await tester.tap(find.text('All months'));
      await tester.pumpAndSettle();
      var pickerYear = DateTime.now().year;
      while (pickerYear != 2026) {
        final previous = pickerYear > 2026;
        await tester.tap(
          find.byTooltip(previous ? 'Previous year' : 'Next year'),
        );
        pickerYear += previous ? -1 : 1;
        await tester.pump();
      }
      await tester.tap(find.text('Dec'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(service.latestMonth, '2026-12');
      expect(find.text('€140'), findsOneWidget);
      expect(find.text('€180'), findsNothing);
    },
  );
}
