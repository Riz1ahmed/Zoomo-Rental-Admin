import 'package:ebike_admin/presentation/common/username_display.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_dialog.dart';
import 'package:ebike_admin/presentation/common/query_providers.dart';
import 'package:ebike_admin/presentation/common/route_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/payments/payment_history_notifier.dart';
import 'package:ebike_admin/presentation/payments/payment_history_view.dart';

import 'package:flutter/material.dart';

import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/widgets/admin_navigation.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_status_chip.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_header.dart';

class PaymentHistoryScreen extends ConsumerStatefulWidget {
  final String? initialClientId;
  final AdminRepository? firestore;
  final bool showNavigation;

  const PaymentHistoryScreen({
    super.key,
    this.initialClientId,
    this.firestore,
    this.showNavigation = true,
  });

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
    final selected = await showDialog<String>(
      context: context,
      builder: (_) => _MonthPickerDialog(initial: initial),
    );
    if (selected != null && mounted) {
      _setMonth(selected.isEmpty ? null : selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_filter);
    return Scaffold(
      extendBody: widget.showNavigation,
      backgroundColor: AppColors.background,
      appBar: RentalHeader(
        title: 'Payment History',
        subtitle: 'Monthly rental payments',
        showBack: widget.initialClientId != null,
      ),
      bottomNavigationBar: widget.showNavigation
          ? AdminNavigation(repository: _firestore, selected: AdminTab.payments)
          : null,
      body: Consumer(
        builder: (context, ref, _) {
          final snapshot = ref.watch(clientsProvider(_firestore));
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load riders.'));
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
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 3, bottom: 6),
                      child: Text(
                        'Filter by rider',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    DropdownButtonFormField<String>(
                      key: ValueKey(view.selectedClient),
                      initialValue: view.selectedValue,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('All Riders'),
                        ),
                        for (final client in view.clients)
                          DropdownMenuItem(
                            value: client.id,
                            child: RiderIdentityText(identity: client.identity),
                          ),
                      ],
                      onChanged: (value) =>
                          _setClient(PaymentHistoryFilterView.clientId(value)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _selectMonth(view.pickerInitial),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.calendar_month_outlined,
                          size: 19,
                        ),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              view.monthLabel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.keyboard_arrow_down, size: 18),
                          ],
                        ),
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
                  knownClientIds: {
                    for (final client in view.clients) client.id,
                  },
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
  final Set<String> knownClientIds;

  const _PaymentHistoryList({
    super.key,
    required this.firestore,
    this.clientId,
    this.billingMonth,
    required this.knownClientIds,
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
    final view = PaymentHistoryView.from(
      ref.watch(_provider),
      knownClientIds: widget.knownClientIds,
    );
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: adminNavigationListPadding(
          context,
          const EdgeInsets.fromLTRB(16, 0, 16, 16),
        ),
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
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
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
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (record.title.isNotEmpty)
                    Text(
                      record.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  if (record.usernameLabel.isNotEmpty)
                    Text(
                      record.usernameLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: usernameTextStyle,
                    ),
                  if (record.deletedClient)
                    const Text(
                      'Deleted rider',
                      style: TextStyle(color: RentalDesign.muted, fontSize: 12),
                    ),
                  const SizedBox(height: 5),
                  Text(
                    record.subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const RentalStatusChip(label: 'Paid'),
                const SizedBox(height: 5),
                Text(
                  record.amount,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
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
    return RentalDialog(
      title: 'Select month',
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Filter payment history by month',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _YearButton(
                  tooltip: 'Previous year',
                  icon: Icons.chevron_left,
                  onPressed: () => _changeYear(view.previousYear),
                ),
                Text(
                  view.yearLabel,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                _YearButton(
                  tooltip: 'Next year',
                  icon: Icons.chevron_right,
                  onPressed: () => _changeYear(view.nextYear),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var row = 0; row < 4; row++) ...[
              if (row != 0) const SizedBox(height: 8),
              Row(
                children: [
                  for (var col = 0; col < 3; col++) ...[
                    if (col != 0) const SizedBox(width: 8),
                    Expanded(
                      child: _MonthTile(
                        month: view.choices[row * 3 + col],
                        onSelected: _changeMonth,
                      ),
                    ),
                  ],
                ],
              ),
            ],
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context, ''),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
              ),
              child: const Text('Clear filter / All months'),
            ),
          ],
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            PaymentHistoryFilterView.keyForMonth(view.selectedDate),
          ),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

class _YearButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  const _YearButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon),
    style: IconButton.styleFrom(
      foregroundColor: AppColors.textPrimary,
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
  );
}

class _MonthTile extends StatelessWidget {
  final MonthChoiceView month;
  final ValueChanged<int> onSelected;
  const _MonthTile({required this.month, required this.onSelected});
  @override
  Widget build(BuildContext context) => Semantics(
    selected: month.selected,
    button: true,
    child: Material(
      color: month.selected ? RentalDesign.lime : AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: month.selected ? RentalDesign.lime : AppColors.border,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => onSelected(month.month),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Text(
            month.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ),
  );
}
