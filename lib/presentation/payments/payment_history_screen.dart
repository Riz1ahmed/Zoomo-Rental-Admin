import 'package:ebike_admin/presentation/common/query_providers.dart';
import 'package:ebike_admin/presentation/common/route_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/payments/payment_history_notifier.dart';
import 'package:ebike_admin/presentation/payments/payment_history_view.dart';

import 'package:flutter/material.dart';

import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';

class PaymentHistoryScreen extends ConsumerStatefulWidget {
  final String? initialClientId;
  final AdminRepository? firestore;

  const PaymentHistoryScreen({super.key, this.initialClientId, this.firestore});

  @override
  ConsumerState<PaymentHistoryScreen> createState() =>
      _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends ConsumerState<PaymentHistoryScreen> {
  late final AdminRepository _firestore =
      widget.firestore ?? ref.read(adminRepositoryProvider);
  final _instance = Object();
  late final _filter = paymentFilterProvider((
    _instance,
    (widget.initialClientId, null),
  ));
  String? get _clientId => ref.read(_filter).$1;
  String? get _billingMonth => ref.read(_filter).$2;
  void _setClient(String? value) =>
      ref.read(_filter.notifier).set((value, _billingMonth));
  void _setMonth(String? value) =>
      ref.read(_filter.notifier).set((_clientId, value));

  Future<void> _selectMonth(DateTime initial) async {
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (_) => _MonthPickerDialog(initial: initial),
    );
    if (selected != null && mounted) {
      _setMonth(PaymentHistoryFilterView.keyForMonth(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_filter);
    return Scaffold(
      appBar: AppBar(title: const Text('Payment History')),
      body: Consumer(
        builder: (context, ref, _) {
          final snapshot = ref.watch(clientsProvider(_firestore));
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load clients.'));
          }
          if (!snapshot.hasValue) {
            return const Center(child: CircularProgressIndicator());
          }

          final view = PaymentHistoryFilterView.from(
            snapshot.value!,
            _clientId,
            _billingMonth,
            DateTime.now(),
          );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: DropdownButtonFormField<String>(
                  key: ValueKey(view.selectedClient),
                  initialValue: view.selectedValue,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Filter by client',
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('All Clients'),
                    ),
                    for (final client in view.clients)
                      DropdownMenuItem(
                        value: client.id,
                        child: Text(
                          client.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      _setClient(PaymentHistoryFilterView.clientId(value)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _selectMonth(view.pickerInitial),
                        icon: const Icon(Icons.calendar_month),
                        label: Text(view.monthLabel),
                      ),
                    ),
                    if (view.hasMonthFilter)
                      IconButton(
                        tooltip: 'Clear month filter',
                        icon: const Icon(Icons.close),
                        onPressed: () => _setMonth(null),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: _PaymentHistoryList(
                  key: ValueKey(view.listKey),
                  firestore: _firestore,
                  clientId: view.selectedClient,
                  billingMonth: view.billingMonth,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PaymentHistoryList extends ConsumerStatefulWidget {
  final AdminRepository firestore;
  final String? clientId;
  final String? billingMonth;

  const _PaymentHistoryList({
    super.key,
    required this.firestore,
    this.clientId,
    this.billingMonth,
  });

  @override
  ConsumerState<_PaymentHistoryList> createState() =>
      _PaymentHistoryListState();
}

class _PaymentHistoryListState extends ConsumerState<_PaymentHistoryList> {
  final _instance = Object();
  late final _provider = paymentHistoryProvider((
    _instance,
    widget.firestore,
    widget.clientId,
    widget.billingMonth,
  ));
  Future<void> _refresh() => ref.read(_provider.notifier).refresh();
  Future<void> _loadMore() => ref.read(_provider.notifier).loadMore();

  Widget _footer(PaymentHistoryFooter footer) {
    if (footer == PaymentHistoryFooter.loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (footer == PaymentHistoryFooter.failed) {
      return Column(
        children: [
          const Text('Unable to load payment history.'),
          TextButton(onPressed: _loadMore, child: const Text('Retry')),
        ],
      );
    }
    if (footer == PaymentHistoryFooter.more) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: OutlinedButton(
          onPressed: _loadMore,
          child: const Text('Load more'),
        ),
      );
    }
    if (footer == PaymentHistoryFooter.empty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No recorded payments',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }
    return const SizedBox(height: 8);
  }

  @override
  Widget build(BuildContext context) {
    final view = PaymentHistoryView.from(ref.watch(_provider));
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: view.records.length + 1,
        itemBuilder: (context, index) {
          if (index == view.records.length) return _footer(view.footer);
          final record = view.records[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (record.header != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                  child: Text(
                    record.header!,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              _PaymentTile(record: record),
            ],
          );
        },
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final PaymentTileView record;
  const _PaymentTile({required this.record});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        isThreeLine: record.isThreeLine,
        title: Text(
          record.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(record.subtitle),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Paid',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              record.amount,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthPickerDialog extends ConsumerStatefulWidget {
  final DateTime initial;
  const _MonthPickerDialog({required this.initial});

  @override
  ConsumerState<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends ConsumerState<_MonthPickerDialog> {
  final _instance = Object();
  late final _provider = monthSelectionProvider((
    _instance,
    (widget.initial.year, widget.initial.month),
  ));
  int get _year => ref.read(_provider).$1;
  int get _month => ref.read(_provider).$2;
  void _changeYear(int year) =>
      ref.read(_provider.notifier).set((year, _month));
  void _changeMonth(int month) =>
      ref.read(_provider.notifier).set((_year, month));

  @override
  Widget build(BuildContext context) {
    final view = MonthPickerView(_year, _month);
    ref.watch(_provider);
    return AlertDialog(
      scrollable: true,
      title: const Text('Select month'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Previous year',
                onPressed: () => _changeYear(view.previousYear),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                view.yearLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: 'Next year',
                onPressed: () => _changeYear(view.nextYear),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              for (final month in view.choices)
                ChoiceChip(
                  label: Text(month.label),
                  selected: month.selected,
                  onSelected: (_) => _changeMonth(month.month),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, view.selectedDate),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
