import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/client_model.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/send_notification_dialog.dart';
import 'notification_history_screen.dart';

class ClientDetailScreen extends StatefulWidget {
  final String clientId;
  const ClientDetailScreen({super.key, required this.clientId});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  final _firestore = FirestoreService();
  ClientModel? _client;
  bool _loading = true;
  bool _saving = false;

  // Controllers, filled once the client loads.
  late TextEditingController _fullNameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _bikeNumberCtrl;
  late TextEditingController _battery1Ctrl;
  late TextEditingController _battery2Ctrl;
  late TextEditingController _rentalAmountCtrl;
  late TextEditingController _referrerNameCtrl;
  late TextEditingController _referrerPhoneCtrl;
  late TextEditingController _addressCtrl;
  DateTime? _nextPaymentDate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final client = await _firestore.getClient(widget.clientId);
    if (client == null || !mounted) return;
    setState(() {
      _client = client;
      _fullNameCtrl = TextEditingController(text: client.fullName);
      _phoneCtrl = TextEditingController(text: client.phone);
      _bikeNumberCtrl = TextEditingController(text: client.bikeNumber);
      _battery1Ctrl = TextEditingController(text: client.battery1);
      _battery2Ctrl = TextEditingController(text: client.battery2);
      _rentalAmountCtrl = TextEditingController(text: client.rentalAmount);
      _referrerNameCtrl = TextEditingController(text: client.referrerName);
      _referrerPhoneCtrl = TextEditingController(text: client.referrerPhone);
      _addressCtrl = TextEditingController(text: client.address);
      _nextPaymentDate = client.nextPaymentDate;
      _loading = false;
    });
  }

  Future<void> _saveInfo() async {
    setState(() => _saving = true);
    try {
      final client = _client!;
      await _firestore.updateClient(widget.clientId, {
        if (_fullNameCtrl.text.trim() != client.fullName)
          'fullName': _fullNameCtrl.text.trim(),
        if (_phoneCtrl.text.trim() != client.phone)
          'phone': _phoneCtrl.text.trim(),
        'bikeNumber': _bikeNumberCtrl.text.trim(),
        'battery1': _battery1Ctrl.text.trim(),
        'battery2': _battery2Ctrl.text.trim(),
        'rentalAmount': _rentalAmountCtrl.text.trim(),
        if (_referrerNameCtrl.text.trim() != client.referrerName)
          'referrerName': _referrerNameCtrl.text.trim(),
        if (_referrerPhoneCtrl.text.trim() != client.referrerPhone)
          'referrerPhone': _referrerPhoneCtrl.text.trim(),
        if (_addressCtrl.text.trim() != client.address)
          'address': _addressCtrl.text.trim(),
        if (_nextPaymentDate != null) 'nextPaymentDate': _nextPaymentDate,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Changes saved')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmClient() async {
    try {
      final confirmed = await _firestore.confirmClient(
        widget.clientId, _client!.infoUpdatedAt,
      );
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        confirmed
            ? 'Client confirmed — dashboard is now unlocked'
            : 'Client information changed. Please review the latest information and confirm again.',
      )));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to confirm client: $e')));
    }
  }

  Future<void> _toggleBlock() async {
    final newStatus = _client!.status == ClientStatus.blocked ? ClientStatus.active : ClientStatus.blocked;
    await _firestore.setStatus(widget.clientId, newStatus);
    await _load();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextPaymentDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _nextPaymentDate = picked);
  }

  void _showSendNotificationDialog() {
    SendNotificationDialog.show(context, widget.clientId);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _client == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final client = _client!;
    return Scaffold(
      appBar: AppBar(
        title: Text(client.fullName.isEmpty ? client.username : client.fullName),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.history),
            label: const Text('History'),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => NotificationHistoryScreen(initialClientId: client.id),
            )),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatusBanner(
            client: client,
            onConfirm: _confirmClient,
            onToggleBlock: _toggleBlock,
            onSendNotification: _showSendNotificationDialog,
          ),
          const SizedBox(height: 20),

          Text('Client Information', style: Theme.of(context).textTheme.titleMedium),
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
          TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone Number')),
          const SizedBox(height: 12),
          TextField(controller: _bikeNumberCtrl, decoration: const InputDecoration(labelText: 'Bike Number')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: _battery1Ctrl, decoration: const InputDecoration(labelText: 'Battery No. 1'))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: _battery2Ctrl, decoration: const InputDecoration(labelText: 'Battery No. 2'))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'Current Address'), maxLines: 2),
          const SizedBox(height: 12),
          TextField(controller: _referrerNameCtrl, decoration: const InputDecoration(labelText: 'Referer Full Name')),
          const SizedBox(height: 12),
          TextField(controller: _referrerPhoneCtrl, decoration: const InputDecoration(labelText: 'Referer Phone Number')),
          const SizedBox(height: 16),


          Row(
            children: [
              SizedBox(
                width: 110,
                child: TextField(
                  controller: _rentalAmountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Next Payment Date'),
                    child: Text(
                      _nextPaymentDate != null ? DateFormat('dd MMM yyyy').format(_nextPaymentDate!) : 'Select date',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(onPressed: _confirmPayment, child: const Text('Is Paid?')),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saving ? null : _saveInfo,
            child: _saving
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Text('Save Info'),
          ),

          const SizedBox(height: 24),
          Text('Documents', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _DocumentRow(label: 'Passport Copy', url: client.passportUrl),
          const SizedBox(height: 8),
          _DocumentRow(label: 'Récépissé / Séjour Copy', url: client.recepisseUrl),
          const SizedBox(height: 8),
          _DocumentRow(label: 'Domicile / Proof of Address', url: client.domicileUrl),
        ],
      ),
    );
  }

  void _confirmPayment() {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Confirm Payment'),
      content: const Text(
          "Confirm this month's payment for this client? Once confirmed, the user will receive a payment confirmation notification, and the next payment date will be updated."
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () async {
            Navigator.of(context).pop();
            /*await _firestore.confirmPayment(widget.clientId);
            await _load();*/
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment confirmed')));
          },
          child: const Text('Confirm'),
        ),
      ],
    ));
  }
}

class _StatusBanner extends StatelessWidget {
  final ClientModel client;
  final VoidCallback onConfirm;
  final VoidCallback onToggleBlock;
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
                style: TextStyle(color: _color(client.status), fontWeight: FontWeight.w600),
              ),
            ),
            if (client.status == ClientStatus.pendingConfirmation) ...[
              const SizedBox(width: 4),
              ElevatedButton(onPressed: onConfirm, child: const Text('Confirm')),
            ],
            if (client.status == ClientStatus.active || client.status == ClientStatus.blocked) ...[
              const SizedBox(width: 4),
              OutlinedButton(
                onPressed: onToggleBlock,
                style: OutlinedButton.styleFrom(
                  foregroundColor: client.status == ClientStatus.blocked ? AppColors.primary : AppColors.danger,
                  side: BorderSide(color: client.status == ClientStatus.blocked ? AppColors.primary : AppColors.danger),
                ),
                child: Text(client.status == ClientStatus.blocked ? 'Unblock' : 'Block'),
              ),
            ],
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.notifications_active_outlined),
              color: AppColors.primary,
              tooltip: 'Send Notification',
              onPressed: onSendNotification,
            ),
          ],
        ),
      ),
    );
  }

  String _label(ClientStatus s) {
    switch (s) {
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
        leading: Icon(hasFile ? Icons.description : Icons.description_outlined, color: hasFile ? AppColors.primary : AppColors.textSecondary),
        title: Text(label),
        subtitle: Text(hasFile ? 'Uploaded by client' : 'Not uploaded yet', style: const TextStyle(fontSize: 12)),
        trailing: hasFile
            ? TextButton(
                onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                child: const Text('Open'),
              )
            : null,
      ),
    );
  }
}
