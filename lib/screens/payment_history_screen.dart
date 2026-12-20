import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/client_model.dart';
import '../models/payment_record.dart';
import '../services/firestore_service.dart';
import '../theme.dart';

class PaymentHistoryScreen extends StatefulWidget {
  final String? initialClientId;
  final FirestoreService? firestore;

  const PaymentHistoryScreen({super.key, this.initialClientId, this.firestore});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  late final _firestore = widget.firestore ?? FirestoreService();
  late final _clients = _firestore.watchClients();
  late String? _clientId = widget.initialClientId;
  String? _billingMonth;

  Future<void> _selectMonth() async {
    final initial = _billingMonth == null
        ? DateTime.now()
        : DateTime.parse('$_billingMonth-01');
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (_) => _MonthPickerDialog(initial: initial),
    );
    if (selected != null && mounted) {
      setState(() => _billingMonth = PaymentRecord.monthKey(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment History')),
      body: StreamBuilder<List<ClientModel>>(
        stream: _clients,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load clients.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final clients = [...snapshot.data!]..sort((a, b) =>
              a.username.toLowerCase().compareTo(b.username.toLowerCase()));
          final selectedClient = clients.any((client) => client.id == _clientId)
              ? _clientId
              : null;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: DropdownButtonFormField<String>(
                  key: ValueKey(selectedClient),
                  initialValue: selectedClient ?? '',
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Filter by client'),
                  items: [
                    const DropdownMenuItem(
                        value: '', child: Text('All Clients')),
                    for (final client in clients)
                      DropdownMenuItem(
                          value: client.id,
                          child: Text(
                            client.fullName.isEmpty
                                ? client.username
                                : '${client.fullName} (${client.username})',
                            overflow: TextOverflow.ellipsis,
                          )),
                  ],
                  onChanged: (value) =>
                      setState(() => _clientId = value == '' ? null : value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                        child: OutlinedButton.icon(
                      onPressed: _selectMonth,
                      icon: const Icon(Icons.calendar_month),
                      label: Text(_billingMonth == null
                          ? 'All months'
                          : PaymentRecord.monthLabel(_billingMonth!)),
                    )),
                    if (_billingMonth != null)
                      IconButton(
                          tooltip: 'Clear month filter',
                          icon: const Icon(Icons.close),
                          onPressed: () =>
                              setState(() => _billingMonth = null)),
                  ],
                ),
              ),
              Expanded(
                child: _PaymentHistoryList(
                  key: ValueKey(jsonEncode([selectedClient, _billingMonth])),
                  firestore: _firestore,
                  clientId: selectedClient,
                  billingMonth: _billingMonth,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PaymentHistoryList extends StatefulWidget {
  final FirestoreService firestore;
  final String? clientId;
  final String? billingMonth;

  const _PaymentHistoryList(
      {super.key, required this.firestore, this.clientId, this.billingMonth});

  @override
  State<_PaymentHistoryList> createState() => _PaymentHistoryListState();
}

class _PaymentHistoryListState extends State<_PaymentHistoryList> {
  final _records = <PaymentRecord>[];
  PaymentHistoryPage? _lastPage;
  bool _loading = false;
  bool _failed = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _refresh() async {
    setState(() {
      _generation++;
      _records.clear();
      _lastPage = null;
      _loading = false;
      _failed = false;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || _lastPage?.hasMore == false) return;
    final generation = _generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await widget.firestore.loadPaymentHistory(
        clientId: widget.clientId,
        billingMonth: widget.billingMonth,
        cursor: _lastPage?.cursor,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _records.addAll(page.records);
        _records.sort(PaymentRecord.newestFirst);
        _lastPage = page;
      });
    } catch (_) {
      if (mounted && generation == _generation) setState(() => _failed = true);
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _footer() {
    if (_loading) {
      return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()));
    }
    if (_failed) {
      return Column(children: [
        const Text('Unable to load payment history.'),
        TextButton(onPressed: _loadMore, child: const Text('Retry')),
      ]);
    }
    if (_lastPage?.hasMore == true) {
      return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: OutlinedButton(
              onPressed: _loadMore, child: const Text('Load more')));
    }
    if (_records.isEmpty) {
      return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(
              child: Text('No recorded payments',
                  style: TextStyle(color: AppColors.textSecondary))));
    }
    return const SizedBox(height: 8);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: _records.length + 1,
        itemBuilder: (context, index) {
          if (index == _records.length) return _footer();
          final record = _records[index];
          final newMonth = index == 0 ||
              _records[index - 1].billingMonth != record.billingMonth;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (newMonth)
                Padding(
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                    child: Text(PaymentRecord.monthLabel(record.billingMonth),
                        style: Theme.of(context).textTheme.titleMedium)),
              _PaymentTile(record: record),
            ],
          );
        },
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final PaymentRecord record;
  const _PaymentTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final confirmed = record.confirmedAt == null
        ? 'Confirmation pending'
        : DateFormat('dd/MM/yy, HH:mm').format(record.confirmedAt!);
    final due = record.dueDate == null
        ? null
        : DateFormat('dd/MM/yy').format(record.dueDate!);
    return Card(
      child: ListTile(
        isThreeLine: due != null,
        title: Text(
            record.clientLabel.isEmpty ? record.clientId : record.clientLabel,
            style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(due == null
            ? 'Confirmed: $confirmed'
            : 'Due: $due\nConfirmed: $confirmed'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text('Paid',
                style: TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w600)),
            Text(record.amount.isEmpty ? 'Amount not set' : record.amount,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _MonthPickerDialog extends StatefulWidget {
  final DateTime initial;
  const _MonthPickerDialog({required this.initial});

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  late int _year = widget.initial.year;
  late int _month = widget.initial.month;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Select month'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton(
                tooltip: 'Previous year',
                onPressed: () => setState(() => _year--),
                icon: const Icon(Icons.chevron_left)),
            Text('$_year', style: Theme.of(context).textTheme.titleMedium),
            IconButton(
                tooltip: 'Next year',
                onPressed: () => setState(() => _year++),
                icon: const Icon(Icons.chevron_right)),
          ]),
          Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                for (var month = 1; month <= 12; month++)
                  ChoiceChip(
                      label: Text(
                          DateFormat('MMM').format(DateTime(_year, month))),
                      selected: _month == month,
                      onSelected: (_) => setState(() => _month = month)),
              ]),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(context, DateTime(_year, _month)),
            child: const Text('Apply')),
      ],
    );
  }
}
