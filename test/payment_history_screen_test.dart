import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_admin/models/client_model.dart';
import 'package:ebike_admin/models/payment_record.dart';
import 'package:ebike_admin/screens/payment_history_screen.dart';
import 'package:ebike_admin/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _HistoryFirestore implements FirestoreService {
  final records = const [
    PaymentRecord(
        id: 'a',
        clientId: 'alice',
        username: 'alice',
        clientName: 'Alice',
        billingMonth: '2027-01',
        amount: '150'),
    PaymentRecord(
        id: 'b',
        clientId: 'alice',
        username: 'alice',
        clientName: 'Alice',
        billingMonth: '2026-12',
        amount: '140'),
    PaymentRecord(
        id: 'c',
        clientId: 'bob',
        username: 'bob',
        clientName: 'Bob',
        billingMonth: '2027-01',
        amount: '180'),
  ];
  String? latestClientId;
  String? latestMonth;

  @override
  Stream<List<ClientModel>> watchClients() => Stream.value([
        ClientModel(id: 'alice', username: 'alice', password: ''),
        ClientModel(id: 'bob', username: 'bob', password: ''),
      ]);

  @override
  Future<PaymentHistoryPage> loadPaymentHistory(
      {String? clientId,
      String? billingMonth,
      DocumentSnapshot<Map<String, dynamic>>? cursor,
      int limit = 30}) async {
    latestClientId = clientId;
    latestMonth = billingMonth;
    return PaymentHistoryPage(
        records: records
            .where((record) =>
                (clientId == null || record.clientId == clientId) &&
                (billingMonth == null || record.billingMonth == billingMonth))
            .toList());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
      'Admin history groups payments by month and preselects the client',
      (tester) async {
    final service = _HistoryFirestore();
    await tester.pumpWidget(MaterialApp(
        home: PaymentHistoryScreen(
      initialClientId: 'alice',
      firestore: service,
    )));
    await tester.pumpAndSettle();
    expect(service.latestClientId, 'alice');
    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('150'), findsOneWidget);
    expect(find.text('180'), findsNothing);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Clients').last);
    await tester.pumpAndSettle();
    expect(service.latestClientId, isNull);
    expect(find.text('180'), findsOneWidget);

    await tester.tap(find.text('All months'));
    await tester.pumpAndSettle();
    var pickerYear = DateTime.now().year;
    while (pickerYear != 2026) {
      final previous = pickerYear > 2026;
      await tester
          .tap(find.byTooltip(previous ? 'Previous year' : 'Next year'));
      pickerYear += previous ? -1 : 1;
      await tester.pump();
    }
    await tester.tap(find.text('Dec'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(service.latestMonth, '2026-12');
    expect(find.text('140'), findsOneWidget);
    expect(find.text('180'), findsNothing);
  });
}
