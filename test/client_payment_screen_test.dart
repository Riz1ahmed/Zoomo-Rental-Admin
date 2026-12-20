import 'package:ebike_admin/models/client_model.dart';
import 'package:ebike_admin/models/payment_confirmation.dart';
import 'package:ebike_admin/screens/client_detail_screen.dart';
import 'package:ebike_admin/services/firestore_service.dart';
import 'package:ebike_admin/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _PaymentFirestore implements FirestoreService {
  ClientModel client = ClientModel(
    id: 'example',
    username: 'example',
    password: '',
    fullName: 'Example Client',
    rentalAmount: '150',
    status: ClientStatus.active,
    nextPaymentDate: DateTime(2027, 1, 31),
  );
  int paymentCalls = 0;
  Map<String, dynamic>? lastUpdate;

  @override
  Future<ClientModel?> getClient(String id) async => client;

  @override
  Future<void> updateClient(String id, Map<String, dynamic> fields) async {
    lastUpdate = fields;
    client = client.copyWith(
      rentalAmount: fields['rentalAmount'] as String?,
      showRentalAmount: fields['showRentalAmount'] as bool?,
    );
  }

  @override
  Future<PaymentConfirmationResult> confirmPayment(
      String clientId, DateTime expectedPaymentDate) async {
    expect(expectedPaymentDate, client.nextPaymentDate);
    paymentCalls++;
    final result = PaymentConfirmationResult.forDueDate(
        expectedPaymentDate, client.paymentDayOfMonth);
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
  await tester.scrollUntilVisible(finder, 250,
      scrollable: find
          .descendant(
              of: find.byType(ListView), matching: find.byType(Scrollable))
          .first);
}

void main() {
  testWidgets(
      'Payment dialog cancels or confirms and advances the displayed date',
      (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _PaymentFirestore();
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: ClientDetailScreen(clientId: 'example', firestore: service),
    ));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Is Paid?'));
    expect(find.text('31 Jan 2027'), findsOneWidget);

    await tester.tap(find.text('Is Paid?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(service.paymentCalls, 0);

    await tester.tap(find.text('Is Paid?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(service.paymentCalls, 1);
    expect(find.text('28 Feb 2027'), findsOneWidget);
    expect(find.text('Payment confirmed'), findsOneWidget);

    final amountField = find.widgetWithText(TextField, 'Rental Amount');
    await tester.ensureVisible(amountField);
    await tester.enterText(amountField, '160');
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Save Info'));
    await tester.tap(find.text('Save Info'));
    await tester.pumpAndSettle();
    expect(service.lastUpdate, {'rentalAmount': '160'});
    expect(service.client.nextPaymentDate, DateTime(2027, 2, 28));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Rental amount visibility starts off and can be changed independently',
      (tester) async {
    final service = _PaymentFirestore();
    await tester.pumpWidget(MaterialApp(
        home: ClientDetailScreen(clientId: 'example', firestore: service)));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byType(Switch));
    await tester.ensureVisible(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(service.lastUpdate, {'showRentalAmount': true});
    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(service.lastUpdate, {'showRentalAmount': false});
    expect(service.client.rentalAmount, '150');
  });
}
