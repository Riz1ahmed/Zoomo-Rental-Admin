import 'package:ebike_admin/presentation/common/username_display.dart';

import 'dart:convert';

import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/entities/payment_record.dart';
import 'package:ebike_admin/presentation/payments/payment_history_notifier.dart';
import 'package:intl/intl.dart';
import 'package:ebike_admin/presentation/common/rental_amount.dart';

typedef PaymentClientOption = ({String id, String label});

class PaymentHistoryFilterView {
  final List<PaymentClientOption> clients;
  final String? selectedClient, billingMonth;
  final String monthLabel, listKey;
  final DateTime pickerInitial;
  bool get hasMonthFilter => billingMonth != null;
  String get selectedValue => selectedClient ?? '';

  PaymentHistoryFilterView._(
    this.clients,
    this.selectedClient,
    this.billingMonth,
    this.monthLabel,
    this.listKey,
    this.pickerInitial,
  );

  factory PaymentHistoryFilterView.from(
    List<ClientModel> clients,
    String? clientId,
    String? month,
    DateTime now,
  ) {
    final sorted = [...clients]
      ..sort(
        (a, b) => a.username.toLowerCase().compareTo(b.username.toLowerCase()),
      );
    final selected = sorted.any((c) => c.id == clientId) ? clientId : null;
    return PaymentHistoryFilterView._(
      List.unmodifiable(
        sorted.map(
          (c) => (
            id: c.id,
            label: c.fullName.isEmpty
                ? c.username
                : '${c.fullName} (${c.username})',
          ),
        ),
      ),
      selected,
      month,
      month == null ? 'All months' : PaymentRecord.monthLabel(month),
      jsonEncode([selected, month]),
      month == null ? now : DateTime.parse('$month-01'),
    );
  }

  static String? clientId(String? value) => value == '' ? null : value;
  static String keyForMonth(DateTime month) => PaymentRecord.monthKey(month);
}

class PaymentTileView {
  final String? header;
  final String title, usernameLabel, subtitle, amount;
  final bool deletedClient;
  const PaymentTileView({
    required this.header,
    required this.title,
    required this.usernameLabel,
    required this.deletedClient,
    required this.subtitle,
    required this.amount,
  });

  factory PaymentTileView.fromRecord(
    PaymentRecord record, {
    String? previousMonth,
    Set<String>? knownClientIds,
  }) {
    final confirmed = record.confirmedAt == null
        ? 'Confirmation pending'
        : DateFormat('dd/MM/yy, HH:mm').format(record.confirmedAt!);
    return PaymentTileView(
      header: previousMonth == record.billingMonth
          ? null
          : PaymentRecord.monthLabel(record.billingMonth),
      title: record.clientName.trim().isNotEmpty
          ? record.clientName
          : record.username.trim().isEmpty
          ? record.clientId
          : '',
      usernameLabel: usernameDisplay(record.username),
      deletedClient:
          knownClientIds != null && !knownClientIds.contains(record.clientId),
      subtitle: 'Confirmed: $confirmed',
      amount: record.amount.isEmpty
          ? 'Amount not set'
          : formatEuroAmount(record.amount),
    );
  }
}

enum PaymentHistoryFooter { loading, failed, more, empty, end }

class PaymentHistoryView {
  final List<PaymentTileView> records;
  final PaymentHistoryFooter footer;
  const PaymentHistoryView(this.records, this.footer);

  factory PaymentHistoryView.from(
    PaymentHistoryState state, {
    Set<String>? knownClientIds,
  }) {
    String? previousMonth;
    final rows = <PaymentTileView>[];
    for (final record in state.records) {
      rows.add(
        PaymentTileView.fromRecord(
          record,
          previousMonth: previousMonth,
          knownClientIds: knownClientIds,
        ),
      );
      previousMonth = record.billingMonth;
    }
    final footer = state.loading
        ? PaymentHistoryFooter.loading
        : state.failed
        ? PaymentHistoryFooter.failed
        : state.lastPage?.hasMore == true
        ? PaymentHistoryFooter.more
        : rows.isEmpty
        ? PaymentHistoryFooter.empty
        : PaymentHistoryFooter.end;
    return PaymentHistoryView(List.unmodifiable(rows), footer);
  }
}

typedef MonthChoiceView = ({int month, String label, bool selected});

class MonthPickerView {
  final int year, month;
  const MonthPickerView(this.year, this.month);
  String get yearLabel => '$year';
  DateTime get selectedDate => DateTime(year, month);
  int get previousYear => year - 1;
  int get nextYear => year + 1;
  List<MonthChoiceView> get choices => List.generate(
    12,
    (i) => (
      month: i + 1,
      label: DateFormat('MMM').format(DateTime(year, i + 1)),
      selected: month == i + 1,
    ),
  );
}
