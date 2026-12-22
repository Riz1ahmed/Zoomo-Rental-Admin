import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/clients/client_detail_notifier.dart';

import 'client_detail_view_state.dart';

import 'package:ebike_admin/presentation/common/widgets/typed_delete_dialog.dart';
import 'package:ebike_admin/presentation/bikes/bike_screens.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/messages/widgets/send_notification_dialog.dart';
import 'package:ebike_admin/presentation/messages/notification_history_screen.dart';
import 'package:ebike_admin/presentation/payments/payment_history_screen.dart';

class ClientDetailScreen extends ConsumerStatefulWidget {
  final String clientId;
  final AdminRepository? firestore;
  const ClientDetailScreen({super.key, required this.clientId, this.firestore});

  @override
  ConsumerState<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends ConsumerState<ClientDetailScreen> {
  late final AdminRepository _firestore =
      widget.firestore ?? ref.read(adminRepositoryProvider);
  final _instance = Object();
  late final _provider = clientDetailProvider((
    _instance,
    _firestore,
    widget.clientId,
  ));
  ClientDetailNotifier get _notifier => ref.read(_provider.notifier);
  ClientDetailState get _state => ref.read(_provider);
  ClientModel? get _client => _state.client;
  bool get _loading => _state.loading;
  bool get _saving => _state.saving;
  bool get _confirmingPayment => _state.confirmingPayment;
  bool get _busy => _state.busy;
  DateTime? get _nextPaymentDate => _state.nextPaymentDate;

  // Controllers, filled once the client loads.
  final _fullNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _battery1Ctrl = TextEditingController();
  final _battery2Ctrl = TextEditingController();
  final _rentalAmountCtrl = TextEditingController();
  final _referrerNameCtrl = TextEditingController();
  final _referrerPhoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) _loadInitial();
    });
  }

  Future<void> _loadInitial() async {
    try {
      final client = await _notifier.load(initial: true);
      if (mounted) _fillControllers(client);
    } catch (_) {
      // The notifier exposes the failure and the screen offers retry.
    }
  }

  void _fillControllers(ClientModel client) {
    _fullNameCtrl.text = client.fullName;
    _phoneCtrl.text = client.phone;
    _battery1Ctrl.text = client.battery1;
    _battery2Ctrl.text = client.battery2;
    _rentalAmountCtrl.text = client.rentalAmount;
    _referrerNameCtrl.text = client.referrerName;
    _referrerPhoneCtrl.text = client.referrerPhone;
    _addressCtrl.text = client.address;
  }

  void _showFeedback(String? message) {
    if (!mounted || message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _applyResult(({ClientModel? client, String? message}) result) {
    if (!mounted) return;
    if (result.client != null) _fillControllers(result.client!);
    _showFeedback(result.message);
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    _battery1Ctrl.dispose();
    _battery2Ctrl.dispose();
    _rentalAmountCtrl.dispose();
    _referrerNameCtrl.dispose();
    _referrerPhoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveInfo() async {
    _showFeedback(
      await _notifier.saveInfo((
        fullName: _fullNameCtrl.text,
        phone: _phoneCtrl.text,
        battery1: _battery1Ctrl.text,
        battery2: _battery2Ctrl.text,
        rentalAmount: _rentalAmountCtrl.text,
        referrerName: _referrerNameCtrl.text,
        referrerPhone: _referrerPhoneCtrl.text,
        address: _addressCtrl.text,
      )),
    );
  }

  Future<void> _confirmClient() async =>
      _applyResult(await _notifier.confirmClient());

  Future<void> _toggleBlock() async =>
      _applyResult(await _notifier.toggleBlock());

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _nextPaymentDate ?? now;
    final first = now.subtract(const Duration(days: 365));
    final last = now.add(const Duration(days: 365 * 2));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(first) ? initial : first,
      lastDate: initial.isAfter(last) ? initial : last,
    );
    if (picked != null && mounted) _notifier.pickDate(picked);
  }

  Future<void> _setRentalAmountVisibility(bool visible) async =>
      _showFeedback(await _notifier.updateVisibility(visible));

  Future<void> _openBikeDetails() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BikeDetailScreen(
          bikeId: _client!.bikeNumber,
          firestore: _firestore,
        ),
      ),
    );
    if (mounted) _showFeedback(await _notifier.refreshBikeAfterDetails());
  }

  Future<void> _changeBike({bool returnOnly = false}) async {
    final client = _notifier.beginBikeChange();
    if (client == null) return;
    try {
      final changed = await showBikeChange(
        context,
        _firestore,
        client,
        returnOnly: returnOnly,
      );
      if (mounted) _showFeedback(await _notifier.finishBikeChange(changed));
    } catch (e) {
      if (mounted) _showFeedback(_notifier.failBikeChange(e));
    }
  }

  Future<void> _toggleInactive() async {
    if (_busy) return;
    final validation = _notifier.inactiveValidation;
    if (validation != null) {
      _showFeedback(validation);
      return;
    }
    final view = _state.view!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(view.inactiveDialogTitle),
        content: Text(view.inactiveDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(view.inactiveDialogAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _applyResult(await _notifier.toggleInactive());
  }

  Future<void> _deleteClient() async {
    if (_busy) return;
    final client = _client!;
    _notifier.setSaving(true);
    final deleted = await showTypedDeleteDialog(
      context,
      title: 'Delete client?',
      identifier: client.username,
      explanation: 'The account will be permanently removed.',
      bulletPoints: const [
        'Uploaded documents and push registrations will be cleaned up on the server.',
        'An assigned bike will become Unavailable for inspection.',
        'Payment and message history will remain.',
        'This username cannot be reused.',
      ],
      onDelete: _notifier.deleteClient,
    );
    if (!mounted) return;
    _notifier.setSaving(false);
    if (deleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Client deleted. Server cleanup will finish automatically.',
          ),
        ),
      );
      Navigator.pop(context);
    }
  }

  void _showSendNotificationDialog() {
    SendNotificationDialog.show(
      context,
      widget.clientId,
      firestore: _firestore,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_provider);
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_client == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Client Details')),
        body: Center(
          child: TextButton(
            onPressed: _loadInitial,
            child: const Text('Unable to load client. Retry'),
          ),
        ),
      );
    }
    final view = _state.view!;
    return Scaffold(
      appBar: AppBar(
        title: Text(view.title),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.history),
            label: const Text('Messages'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    NotificationHistoryScreen(initialClientId: view.id),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatusBanner(
            view: view,
            onConfirm: _busy ? null : _confirmClient,
            onToggleBlock: _busy ? null : _toggleBlock,
            onSendNotification: _showSendNotificationDialog,
          ),
          const SizedBox(height: 20),
          Text(
            'Client Information',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _fullNameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: view.username,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Username'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneCtrl,
            decoration: const InputDecoration(labelText: 'Phone Number'),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Bike Number'),
                  if (!view.hasBike)
                    const Text('No bike assigned')
                  else
                    TextButton.icon(
                      icon: const Icon(Icons.pedal_bike),
                      label: Text(view.bikeNumber),
                      onPressed: _openBikeDetails,
                    ),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: view.canAssignBike
                            ? () => _changeBike()
                            : null,
                        child: Text(view.assignBikeLabel),
                      ),
                      if (view.hasBike)
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => _changeBike(returnOnly: true),
                          child: const Text('Return Bike'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _battery1Ctrl,
                  decoration: const InputDecoration(labelText: 'Battery No. 1'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _battery2Ctrl,
                  decoration: const InputDecoration(labelText: 'Battery No. 2'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _addressCtrl,
            decoration: const InputDecoration(labelText: 'Current Address'),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _referrerNameCtrl,
            decoration: const InputDecoration(labelText: 'Referer Full Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _referrerPhoneCtrl,
            decoration: const InputDecoration(
              labelText: 'Referer Phone Number',
            ),
          ),
          const SizedBox(height: 16),
          Text('Payment', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _rentalAmountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Rental Amount'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: _busy ? null : _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Next Payment Date',
                    ),
                    child: Text(view.paymentDateLabel),
                  ),
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show rental amount to client'),
            value: view.showRentalAmount,
            onChanged: _busy ? null : _setRentalAmountVisibility,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: view.canConfirmPayment ? _confirmPayment : null,
                  child: _confirmingPayment
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Is Paid?'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _busy ? null : _saveInfo,
                  child: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Text('Save Info'),
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PaymentHistoryScreen(
                  initialClientId: view.id,
                  firestore: _firestore,
                ),
              ),
            ),
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('Payment History'),
          ),
          const SizedBox(height: 24),
          Text('Documents', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final (index, document) in view.documents.indexed) ...[
            if (index > 0) const SizedBox(height: 8),
            _DocumentRow(document: document),
          ],
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : _toggleInactive,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text(view.inactiveLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : _deleteClient,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: const Text('Delete Client'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmPayment() async {
    if (_busy) return;
    final reviewedDate = _notifier.reviewedPaymentDate;
    final validation = _notifier.paymentValidation;
    if (validation != null) {
      _showFeedback(validation);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Payment'),
        content: const Text(
          "Confirm this month's payment for this client? Once confirmed, the user will receive a payment confirmation message, and the next payment date will be updated.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _applyResult(await _notifier.confirmPayment(reviewedDate!));
  }
}

class _StatusBanner extends StatelessWidget {
  final ClientDetailView view;
  final VoidCallback? onConfirm;
  final VoidCallback? onToggleBlock;
  final VoidCallback onSendNotification;

  const _StatusBanner({
    required this.view,
    required this.onConfirm,
    required this.onToggleBlock,
    required this.onSendNotification,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                view.statusLabel,
                style: TextStyle(
                  color: view.statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (view.showConfirm) ...[
              const SizedBox(width: 4),
              ElevatedButton(
                onPressed: onConfirm,
                child: const Text('Confirm'),
              ),
            ],
            if (view.showToggleBlock) ...[
              const SizedBox(width: 4),
              OutlinedButton(
                onPressed: onToggleBlock,
                style: OutlinedButton.styleFrom(
                  foregroundColor: view.blockColor,
                  side: BorderSide(color: view.blockColor),
                ),
                child: Text(view.blockLabel),
              ),
            ],
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.mail_outline),
              color: AppColors.primary,
              tooltip: 'Send Message',
              onPressed: onSendNotification,
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  final ClientDocumentView document;
  const _DocumentRow({required this.document});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(document.icon, color: document.color),
        title: Text(document.label),
        subtitle: Text(document.status, style: const TextStyle(fontSize: 12)),
        trailing: document.canOpen
            ? TextButton(
                onPressed: () => launchUrl(
                  Uri.parse(document.url),
                  mode: LaunchMode.externalApplication,
                ),
                child: const Text('Open'),
              )
            : null,
      ),
    );
  }
}
