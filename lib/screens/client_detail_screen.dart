import '../widgets/typed_delete_dialog.dart';
import 'bike_screens.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/client_model.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/send_notification_dialog.dart';
import 'notification_history_screen.dart';
import 'payment_history_screen.dart';

class ClientDetailScreen extends StatefulWidget {
  final String clientId;
  final FirestoreService? firestore;
  const ClientDetailScreen({super.key, required this.clientId, this.firestore});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  late final _firestore = widget.firestore ?? FirestoreService();
  ClientModel? _client;
  bool _loading = true;
  bool _saving = false;
  bool _confirmingPayment = false;
  bool _updatingVisibility = false;
  bool get _busy => _saving || _confirmingPayment || _updatingVisibility;

  // Controllers, filled once the client loads.
  final _fullNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _battery1Ctrl = TextEditingController();
  final _battery2Ctrl = TextEditingController();
  final _rentalAmountCtrl = TextEditingController();
  final _referrerNameCtrl = TextEditingController();
  final _referrerPhoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  DateTime? _nextPaymentDate;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() => _loading = true);
    try {
      await _load();
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _load() async {
    final client = await _firestore
        .getClient(widget.clientId)
        .timeout(const Duration(seconds: 15));
    if (!mounted) return;
    if (client == null) throw StateError('Client account no longer exists.');
    setState(() {
      _client = client;
      _fullNameCtrl.text = client.fullName;
      _phoneCtrl.text = client.phone;
      _battery1Ctrl.text = client.battery1;
      _battery2Ctrl.text = client.battery2;
      _rentalAmountCtrl.text = client.rentalAmount;
      _referrerNameCtrl.text = client.referrerName;
      _referrerPhoneCtrl.text = client.referrerPhone;
      _addressCtrl.text = client.address;
      _nextPaymentDate = client.nextPaymentDate;
      _loading = false;
    });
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
    if (_busy) return;
    final client = _client!;
    final dateChanged =
        _nextPaymentDate != null && _nextPaymentDate != client.nextPaymentDate;
    final updated = client.copyWith(
      fullName: _fullNameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      battery1: _battery1Ctrl.text.trim(),
      battery2: _battery2Ctrl.text.trim(),
      rentalAmount: _rentalAmountCtrl.text.trim(),
      referrerName: _referrerNameCtrl.text.trim(),
      referrerPhone: _referrerPhoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      nextPaymentDate: _nextPaymentDate,
      paymentDayOfMonth: dateChanged ? _nextPaymentDate!.day : null,
    );
    final fields = <String, dynamic>{
      if (updated.fullName != client.fullName) 'fullName': updated.fullName,
      if (updated.phone != client.phone) 'phone': updated.phone,
      if (updated.battery1 != client.battery1) 'battery1': updated.battery1,
      if (updated.battery2 != client.battery2) 'battery2': updated.battery2,
      if (updated.rentalAmount != client.rentalAmount)
        'rentalAmount': updated.rentalAmount,
      if (updated.referrerName != client.referrerName)
        'referrerName': updated.referrerName,
      if (updated.referrerPhone != client.referrerPhone)
        'referrerPhone': updated.referrerPhone,
      if (updated.address != client.address) 'address': updated.address,
      // Saving other data must never restore a previously advanced date.
      if (dateChanged) ...{
        'nextPaymentDate': updated.nextPaymentDate,
        'paymentDayOfMonth': updated.paymentDayOfMonth,
      },
    };
    if (fields.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No changes to save.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await _firestore
          .updateClient(widget.clientId, fields)
          .timeout(const Duration(seconds: 20));
      if (!mounted) return;
      setState(() => _client = updated);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Changes saved')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unable to save changes: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmClient() async {
    try {
      final confirmed = await _firestore.confirmClient(
        widget.clientId,
        _client!.infoUpdatedAt,
      );
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
        confirmed
            ? 'Client confirmed — dashboard is now unlocked'
            : 'Client information changed. Please review the latest information and confirm again.',
      )));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to confirm client: $e')));
    }
  }

  Future<void> _toggleBlock() async {
    final newStatus = _client!.status == ClientStatus.blocked
        ? ClientStatus.active
        : ClientStatus.blocked;
    try {
      await _firestore.setStatus(widget.clientId, newStatus);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unable to update status: $e')));
    }
  }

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
    if (picked != null && mounted) setState(() => _nextPaymentDate = picked);
  }

  Future<void> _setRentalAmountVisibility(bool visible) async {
    if (_busy) return;
    setState(() => _updatingVisibility = true);
    try {
      await _firestore.updateClient(widget.clientId,
          {'showRentalAmount': visible}).timeout(const Duration(seconds: 20));
      if (!mounted) return;
      setState(() => _client = _client!.copyWith(showRentalAmount: visible));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to update visibility: $e')));
    } finally {
      if (mounted) setState(() => _updatingVisibility = false);
    }
  }

  Future<void> _openBikeDetails() async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => BikeDetailScreen(
            bikeId: _client!.bikeNumber, firestore: _firestore)));
    try {
      final latest = await _firestore
          .getClient(widget.clientId)
          .timeout(const Duration(seconds: 15));
      if (mounted && latest != null) {
        setState(
            () => _client = _client!.copyWith(bikeNumber: latest.bikeNumber));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Unable to refresh bike. Please reopen the client.')));
      }
    }
  }

  Future<void> _changeBike({bool returnOnly = false}) async {
    if (_busy) return;
    setState(() => _saving = true);
    try {
      final changed = await showBikeChange(context, _firestore, _client!,
          returnOnly: returnOnly);
      if (!changed) return;
      final client = await _firestore
          .getClient(widget.clientId)
          .timeout(const Duration(seconds: 15));
      if (!mounted || client == null) return;
      setState(
          () => _client = _client!.copyWith(bikeNumber: client.bikeNumber));
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bike assignment updated')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Please reopen the client to review the bike: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toggleInactive() async {
    if (_busy) return;
    final client = _client!;
    final restoring = client.status == ClientStatus.inactive;
    if (!restoring && client.bikeNumber.trim().isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Return the assigned bike before making this client inactive.')));
      return;
    }
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text(restoring ? 'Reactivate client?' : 'Make client inactive?'),
      content: Text(restoring
        ? 'Restore the previous account status. Please review the payment date before starting a new rental. All information and history will remain.'
        : 'Hide this client from regular lists and payment-due counts. All information and history will remain, and you can reactivate later.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(restoring ? 'Reactivate' : 'Make Inactive'))],
    ));
    if (confirmed != true || !mounted || _busy) return;
    setState(() => _saving = true);
    try {
      await _firestore.setInactive(client.id, inactive: !restoring, expectedStatus: client.status);
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(restoring ? 'Client reactivated. Review the payment date before renting again.' : 'Client is now inactive.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error is StateError ? error.message : 'Unable to update status. Reopen the client and try again.')));
    } finally { if (mounted) setState(() => _saving = false); }
  }

  Future<void> _deleteClient() async {
    if (_busy) return;
    final client = _client!;
    setState(() => _saving = true);
    final deleted = await showTypedDeleteDialog(context,
        title: 'Delete client?',
        identifier: client.username,
        explanation:
            'The account will be permanently removed.',
        bulletPoints: const [
          'Uploaded documents and push registrations will be cleaned up on the server.',
          'An assigned bike will become Unavailable for inspection.',
          'Payment and message history will remain.',
          'This username cannot be reused.',
        ],
        onDelete: () => _firestore.deleteClient(client.id,
            expectedUsername: client.username,
            expectedBikeNumber: client.bikeNumber));
    if (!mounted) return;
    setState(() => _saving = false);
    if (deleted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Client deleted. Server cleanup will finish automatically.')));
      Navigator.pop(context);
    }
  }

  void _showSendNotificationDialog() {
    SendNotificationDialog.show(context, widget.clientId);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_client == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Client Details')),
        body: Center(
            child: TextButton(
                onPressed: _loadInitial,
                child: const Text('Unable to load client. Retry'))),
      );
    }
    final client = _client!;
    return Scaffold(
      appBar: AppBar(
        title:
            Text(client.fullName.isEmpty ? client.username : client.fullName),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.history),
            label: const Text('Messages'),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) =>
                  NotificationHistoryScreen(initialClientId: client.id),
            )),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatusBanner(
            client: client,
            onConfirm: _busy ? null : _confirmClient,
            onToggleBlock: _busy ? null : _toggleBlock,
            onSendNotification: _showSendNotificationDialog,
          ),
          const SizedBox(height: 20),
          Text('Client Information',
              style: Theme.of(context).textTheme.titleMedium),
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
                  initialValue: client.username,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Username'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone Number')),
          const SizedBox(height: 12),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Bike Number'),
                      if (client.bikeNumber.isEmpty)
                        const Text('No bike assigned')
                      else
                        TextButton.icon(
                          icon: const Icon(Icons.pedal_bike),
                          label: Text(client.bikeNumber),
                          onPressed: _openBikeDetails,
                        ),
                      Wrap(spacing: 8, children: [
                        OutlinedButton(
                            onPressed: _busy || client.status == ClientStatus.inactive ? null : () => _changeBike(),
                            child: Text(client.bikeNumber.isEmpty
                                ? 'Assign Bike'
                                : 'Change Bike')),
                        if (client.bikeNumber.isNotEmpty)
                          TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => _changeBike(returnOnly: true),
                              child: const Text('Return Bike')),
                      ]),
                    ],
                  ))),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: TextField(
                    controller: _battery1Ctrl,
                    decoration:
                        const InputDecoration(labelText: 'Battery No. 1'))),
            const SizedBox(width: 12),
            Expanded(
                child: TextField(
                    controller: _battery2Ctrl,
                    decoration:
                        const InputDecoration(labelText: 'Battery No. 2'))),
          ]),
          const SizedBox(height: 12),
          TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(labelText: 'Current Address'),
              maxLines: 2),
          const SizedBox(height: 12),
          TextField(
              controller: _referrerNameCtrl,
              decoration:
                  const InputDecoration(labelText: 'Referer Full Name')),
          const SizedBox(height: 12),
          TextField(
              controller: _referrerPhoneCtrl,
              decoration:
                  const InputDecoration(labelText: 'Referer Phone Number')),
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
                    decoration:
                        const InputDecoration(labelText: 'Next Payment Date'),
                    child: Text(
                      _nextPaymentDate != null
                          ? DateFormat('dd MMM yyyy').format(_nextPaymentDate!)
                          : 'Select date',
                    ),
                  ),
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show rental amount to client'),
            value: client.showRentalAmount,
            onChanged: _busy ? null : _setRentalAmountVisibility,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy || client.status == ClientStatus.inactive ? null : _confirmPayment,
                  child: _confirmingPayment
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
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
                              strokeWidth: 2, color: Colors.black))
                      : const Text('Save Info'),
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PaymentHistoryScreen(
                  initialClientId: client.id, firestore: _firestore),
            )),
            icon: const Icon(Icons.receipt_long_outlined),
            label: const Text('Payment History'),
          ),
          const SizedBox(height: 24),
          Text('Documents', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _DocumentRow(label: 'Passport Copy', url: client.passportUrl),
          const SizedBox(height: 8),
          _DocumentRow(
              label: 'Récépissé / Séjour Copy', url: client.recepisseUrl),
          const SizedBox(height: 8),
          _DocumentRow(
              label: 'Domicile / Proof of Address', url: client.domicileUrl),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : _toggleInactive,
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: Text(client.status == ClientStatus.inactive ? 'Reactivate' : 'Inactive'),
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
    final dueDate = _client!.nextPaymentDate;
    if (dueDate == null || _nextPaymentDate != dueDate) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Set and save the next payment date before confirming payment.'),
      ));
      return;
    }

    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: const Text('Confirm Payment'),
              content: const Text(
                  "Confirm this month's payment for this client? Once confirmed, the user will receive a payment confirmation message, and the next payment date will be updated."),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Confirm'),
                ),
              ],
            ));
    if (confirmed != true || !mounted || _busy) return;

    setState(() => _confirmingPayment = true);
    try {
      final result = await _firestore.confirmPayment(widget.clientId, dueDate);
      if (!mounted) return;
      setState(() {
        _nextPaymentDate = result.nextPaymentDate;
        _client = _client!.copyWith(
          nextPaymentDate: result.nextPaymentDate,
          paymentDayOfMonth: result.paymentDayOfMonth,
        );
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Payment confirmed')));
    } on PaymentDateChangedException catch (e) {
      try {
        await _load();
      } catch (_) {
        // The confirmation was rejected; keep the error visible even offline.
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to confirm payment: $e')));
    } finally {
      if (mounted) setState(() => _confirmingPayment = false);
    }
  }
}

class _StatusBanner extends StatelessWidget {
  final ClientModel client;
  final VoidCallback? onConfirm;
  final VoidCallback? onToggleBlock;
  final VoidCallback onSendNotification;

  const _StatusBanner({
    required this.client,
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
                _label(client.status),
                style: TextStyle(
                    color: _color(client.status), fontWeight: FontWeight.w600),
              ),
            ),
            if (client.status == ClientStatus.pendingConfirmation) ...[
              const SizedBox(width: 4),
              ElevatedButton(
                  onPressed: onConfirm, child: const Text('Confirm')),
            ],
            if (client.status == ClientStatus.active ||
                client.status == ClientStatus.blocked) ...[
              const SizedBox(width: 4),
              OutlinedButton(
                onPressed: onToggleBlock,
                style: OutlinedButton.styleFrom(
                  foregroundColor: client.status == ClientStatus.blocked
                      ? AppColors.primary
                      : AppColors.danger,
                  side: BorderSide(
                      color: client.status == ClientStatus.blocked
                          ? AppColors.primary
                          : AppColors.danger),
                ),
                child: Text(client.status == ClientStatus.blocked
                    ? 'Unblock'
                    : 'Block'),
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

  String _label(ClientStatus s) {
    switch (s) {
      case ClientStatus.inactive:
        return 'Inactive';
      case ClientStatus.pendingInfo:
        return 'Waiting for client to fill info';
      case ClientStatus.pendingConfirmation:
        return 'Client submitted — needs your confirmation';
      case ClientStatus.active:
        return 'Active';
      case ClientStatus.blocked:
        return 'Blocked';
    }
  }

  Color _color(ClientStatus s) {
    switch (s) {
      case ClientStatus.inactive:
        return AppColors.textSecondary;
      case ClientStatus.pendingInfo:
        return AppColors.textSecondary;
      case ClientStatus.pendingConfirmation:
        return AppColors.warning;
      case ClientStatus.active:
        return AppColors.primary;
      case ClientStatus.blocked:
        return AppColors.danger;
    }
  }
}

class _DocumentRow extends StatelessWidget {
  final String label;
  final String url;
  const _DocumentRow({required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    final hasFile = url.isNotEmpty;
    return Card(
      child: ListTile(
        leading: Icon(hasFile ? Icons.description : Icons.description_outlined,
            color: hasFile ? AppColors.primary : AppColors.textSecondary),
        title: Text(label),
        subtitle: Text(hasFile ? 'Uploaded by client' : 'Not uploaded yet',
            style: const TextStyle(fontSize: 12)),
        trailing: hasFile
            ? TextButton(
                onPressed: () => launchUrl(Uri.parse(url),
                    mode: LaunchMode.externalApplication),
                child: const Text('Open'),
              )
            : null,
      ),
    );
  }
}
