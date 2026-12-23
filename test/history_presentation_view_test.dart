import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/client_notification.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/domain/entities/record_instant.dart';
import 'package:ebike_admin/presentation/messages/message_history_view.dart';
import 'package:ebike_admin/presentation/payments/payment_history_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final clients = [
    ClientModel(id: '1', username: 'z', fullName: 'Alice'),
    ClientModel(id: '2', username: 'A', fullName: 'Zed'),
  ];

  test('Payment and message filter views keep their original distinct sorting and unknown selections', () {
    final now = DateTime(2027, 1);
    final payments = PaymentHistoryFilterView.from(
      clients,
      'missing',
      null,
      now,
    );
    expect(payments.clients.map((c) => c.id), ['2', '1']);
    expect(payments.selectedClient, isNull);
    expect(payments.monthLabel, 'All months');
    expect(payments.pickerInitial, now);
    final messages = MessageHistoryFilterView.from(clients, 'missing');
    expect(messages.clients.map((c) => c.id), ['1', '2']);
    expect(messages.ids, isEmpty);
    expect(messages.names['1']!.label, 'Alice @z');
  });

  test(
    'Payment view adds a month heading once and preserves fallback copy',
    () {
      final records = [
        PaymentRecord(
          id: '1',
          clientId: 'a',
          username: '',
          billingMonth: '2027-01',
          dueDate: DateTime(2027, 1, 20),
          confirmedAt: DateTime(2026, 12, 20, 3, 19),
          amount: '120',
        ),
        const PaymentRecord(
          id: '2',
          clientId: 'b',
          username: 'b',
          billingMonth: '2027-01',
        ),
      ];
      final view = PaymentHistoryView.from((
        records: records,
        lastPage: null,
        loading: false,
        failed: false,
      ));
      expect(records.first.dueDate, DateTime(2027, 1, 20));
      expect(view.records.first.header, 'January 2027');
      expect(view.records.last.header, isNull);
      expect(view.records.first.title, 'a');
      expect(view.records.first.subtitle, 'Confirmed: 20/12/26, 03:19');
      expect(view.records.first.amount, '€120');
      expect(view.records.last.title, isEmpty);
      expect(view.records.last.usernameLabel, '@b');
      expect(view.records.last.amount, 'Amount not set');
      expect(view.records.last.subtitle, 'Confirmed: Confirmation pending');
    },
  );

  test('Message view prepares deleted recipient, time, and count labels', () {
    final notification = ClientNotification(
      id: '1',
      clientId: 'deleted',
      title: 'T',
      message: '',
      createdAt: RecordInstant.fromDate(DateTime(2026, 12, 19, 14, 30)),
    );
    final view = MessageHistoryView.from((
      items: [notification],
      totalCount: 1,
      loading: false,
      hasMore: false,
      loadFailed: false,
    ), const {});
    expect(view.countLabel, '1 message');
    expect(view.items.single.recipientLabel, 'To: @deleted (deleted rider)');
    expect(view.items.single.date, '19/12/26');
    expect(view.items.single.time, '14:30');
    expect(view.items.single.hasMessage, false);
    expect(view.footer, MessageHistoryFooter.end);
  });
}
