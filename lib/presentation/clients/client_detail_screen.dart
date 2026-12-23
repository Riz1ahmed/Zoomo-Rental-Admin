import 'package:ebike_admin/presentation/common/username_display.dart';
import 'package:ebike_admin/presentation/common/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';
import 'package:ebike_admin/presentation/common/widgets/typed_delete_dialog.dart';
import 'package:ebike_admin/presentation/bikes/bike_screens.dart';
import 'package:ebike_admin/presentation/messages/widgets/send_notification_dialog.dart';
import 'package:ebike_admin/presentation/messages/notification_history_screen.dart';
import 'package:ebike_admin/presentation/payments/payment_history_screen.dart';

import 'client_detail_notifier.dart';
import 'client_detail_view_state.dart';
import 'widgets/client_detail_editors.dart';
import 'widgets/document_viewer_screen.dart';

// Consistent visual anchors across all overview cards, with extra breathing
// room horizontally while retaining the existing vertical layout.
const _overviewCardPadding = EdgeInsets.symmetric(horizontal: 18, vertical: 14);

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
  late final _args = (_instance, _firestore, widget.clientId);
  late final _provider = clientDetailProvider(_args);
  ClientDetailNotifier get _notifier => ref.read(_provider.notifier);
  ClientDetailState get _state => ref.read(_provider);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) _loadInitial();
    });
  }

  Future<void> _loadInitial() async {
    try {
      await _notifier.load(initial: true);
    } catch (_) {}
  }

  void _feedback(String? message) {
    if (mounted && message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _openBike() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BikeDetailScreen(
          bikeId: _state.view!.bikeNumber,
          firestore: _firestore,
        ),
      ),
    );
    if (mounted) _feedback(await _notifier.refreshBikeAfterDetails());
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
      if (mounted) _feedback(await _notifier.finishBikeChange(changed));
    } catch (e) {
      if (mounted) _feedback(_notifier.failBikeChange(e));
    }
  }

  Future<bool> _confirmStatusAction({
    required String title,
    required String message,
    required String action,
  }) async => showConfirmationDialog(
    context,
    title: title,
    message: message,
    confirmLabel: action,
  );

  Future<void> _confirmClient() async {
    if (_state.busy) return;
    final view = _state.view!;
    final confirmed = await _confirmStatusAction(
      title: view.approvalDialogTitle,
      message: view.approvalDialogMessage,
      action: view.approvalDialogAction,
    );
    if (confirmed && mounted) {
      _feedback((await _notifier.confirmClient()).message);
    }
  }

  Future<void> _toggleBlock() async {
    if (_state.busy) return;
    final view = _state.view!;
    final confirmed = await _confirmStatusAction(
      title: view.blockDialogTitle,
      message: view.blockDialogMessage,
      action: view.blockLabel,
    );
    if (confirmed && mounted) {
      _feedback((await _notifier.toggleBlock()).message);
    }
  }

  Future<void> _toggleInactive() async {
    if (_state.busy) return;
    final validation = _notifier.inactiveValidation;
    if (validation != null) {
      _feedback(validation);
      return;
    }
    final view = _state.view!;
    final confirmed = await _confirmStatusAction(
      title: view.inactiveDialogTitle,
      message: view.inactiveDialogMessage,
      action: view.inactiveDialogAction,
    );
    if (confirmed && mounted) {
      _feedback((await _notifier.toggleInactive()).message);
    }
  }

  Future<void> _deleteClient() async {
    if (_state.busy) return;
    final client = _state.client!;
    _notifier.setSaving(true);
    final deleted = await showTypedDeleteDialog(
      context,
      title: 'Delete rider?',
      identifier: client.username,
      explanation: 'The account will be permanently removed.',
      bulletPoints: const [
        'The rider’s uploaded documents will be removed and they will stop receiving notifications.',
        'An assigned bike will become Unavailable for inspection.',
        'Payment and message history will remain.',
        'This username cannot be reused.',
      ],
      onDelete: _notifier.deleteClient,
    );
    if (!mounted) return;
    _notifier.setSaving(false);
    if (deleted) {
      _feedback(
        'Rider deleted. Their documents will be removed automatically.',
      );
      Navigator.pop(context);
    }
  }

  void _paymentHistory() => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => PaymentHistoryScreen(
        initialClientId: widget.clientId,
        firestore: _firestore,
      ),
    ),
  );

  void _messageHistory() => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => NotificationHistoryScreen(
        initialClientId: widget.clientId,
        firestore: _firestore,
      ),
    ),
  );

  void _sendMessage() => SendNotificationDialog.show(
    context,
    widget.clientId,
    firestore: _firestore,
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    if (state.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final view = state.view;
    if (view == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rider Details')),
        body: Center(
          child: TextButton(
            onPressed: _loadInitial,
            child: const Text('Unable to load rider. Retry'),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: _IconSquare(
            icon: Icons.arrow_back,
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        titleSpacing: 2,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              view.hasFullName ? view.title : view.usernameLabel,
              overflow: TextOverflow.ellipsis,
              style: view.hasFullName
                  ? const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)
                  : usernameTextStyle.copyWith(fontSize: 18),
            ),
            if (view.hasFullName && view.usernameLabel.isNotEmpty)
              Text(
                view.usernameLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: usernameTextStyle,
              ),
          ],
        ),
        actions: [
          _IconSquare(
            icon: Icons.account_balance_wallet_outlined,
            tooltip: 'Payment History',
            onPressed: _paymentHistory,
          ),
          const SizedBox(width: 6),
          PopupMenuButton<String>(
            tooltip: 'Messages',
            position: PopupMenuPosition.under,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: const _IconSquare(
              icon: Icons.mail_outline,
              tooltip: 'Messages',
            ),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'send', child: Text('Send Message')),
              PopupMenuItem(value: 'history', child: Text('Message History')),
            ],
            onSelected: (value) {
              if (value == 'send') {
                _sendMessage();
              } else {
                _messageHistory();
              }
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
        children: [
          Container(
            key: const ValueKey('account-status-banner'),
            padding: _overviewCardPadding,
            decoration: BoxDecoration(
              color: const Color(0xFF171B17),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Expanded(
                      child: Text(
                        'Account status',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          key: const ValueKey('account-status-badge'),
                          decoration: BoxDecoration(
                            color: view.showConfirm
                                ? RentalDesign.warningTint
                                : const Color(0xFFEAF5D6),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          child: Text(
                            view.statusLabel,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: view.showConfirm
                                  ? RentalDesign.warning
                                  : const Color(0xFF233322),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(
                      key: const ValueKey('account-status-menu'),
                      enabled: !state.busy,
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      padding: EdgeInsets.zero,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        fixedSize: const Size(48, 48),
                        padding: EdgeInsets.zero,
                        alignment: Alignment.centerRight,
                        visualDensity: VisualDensity.standard,
                        tapTargetSize: MaterialTapTargetSize.padded,
                      ),
                      tooltip: 'Account actions',
                      itemBuilder: (_) => [
                        if (view.showToggleBlock)
                          PopupMenuItem(
                            value: 'block',
                            child: Text(view.blockLabel),
                          ),
                        PopupMenuItem(
                          value: 'inactive',
                          child: Text(
                            view.restoring ? 'Reactivate' : 'Set inactive',
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Delete rider',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                      onSelected: (value) async {
                        switch (value) {
                          case 'block':
                            await _toggleBlock();
                          case 'inactive':
                            await _toggleInactive();
                          case 'delete':
                            await _deleteClient();
                        }
                      },
                    ),
                  ],
                ),
                if (view.showConfirm) ...[
                  const SizedBox(height: 8),
                  Text(
                    view.approvalBannerMessage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: state.busy ? null : _confirmClient,
                      child: const Text('Confirm'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          DetailCard(
            padding: _overviewCardPadding,
            children: [
              DetailHeading(
                title: 'Rider information',
                action: 'Edit',
                onPressed: state.busy
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PersonalEditor(args: _args),
                        ),
                      ),
              ),
              const SizedBox(height: 5),
              for (final (label, value) in view.personalRows)
                DetailValueRow(label: label, value: value),
            ],
          ),
          const SizedBox(height: 12),
          DetailCard(
            padding: _overviewCardPadding,
            children: [
              const DetailHeading(title: 'Assigned bike'),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (view.hasBike)
                      _AssignedBikeLink(
                        id: view.bikeNumber,
                        onPressed: _openBike,
                      )
                    else
                      const Text('No bike assigned'),
                    if (view.hasBike)
                      SizedBox(
                        width: 188,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: _BikeActionPill(
                                label: view.assignBikeLabel,
                                filled: true,
                                onPressed: view.canAssignBike
                                    ? () => _changeBike()
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _BikeActionPill(
                                label: 'Return bike',
                                onPressed: state.busy
                                    ? null
                                    : () => _changeBike(returnOnly: true),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      _BikeActionPill(
                        label: view.assignBikeLabel,
                        filled: true,
                        onPressed: view.canAssignBike
                            ? () => _changeBike()
                            : null,
                      ),
                  ],
                ),
              ),
              const Divider(
                key: ValueKey('bike-battery-divider'),
                height: 16,
                thickness: 1,
                color: RentalDesign.border,
              ),
              DetailHeading(
                key: const ValueKey('edit-batteries-heading'),
                title: 'Batteries (${view.batteriesCount})',
                action: 'Edit',
                onPressed: state.busy
                    ? null
                    : () => showDialog<void>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => BatteryEditor(args: _args),
                      ),
              ),
              if (view.batteries.isEmpty)
                const Text(
                  'No batteries assigned',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (battery, primary) in view.batteries)
                    Chip(
                      label: Text(battery),
                      backgroundColor: primary
                          ? const Color(0xFFEAF5D6)
                          : const Color(0xFFF1F2F0),
                      side: BorderSide.none,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          DetailCard(
            padding: _overviewCardPadding,
            children: [
              DetailHeading(
                title: 'Payment information',
                action: 'Edit',
                onPressed: state.busy
                    ? null
                    : () async {
                        _notifier.resetPaymentDraft();
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PaymentEditor(args: _args),
                          ),
                        );
                        if (mounted) _notifier.resetPaymentDraft();
                      },
              ),
              const SizedBox(height: 7),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DetailColumnValue(
                      label: 'Monthly rent',
                      value: view.rentalAmountLabel,
                      valueFontSize: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DetailColumnValue(
                      label: 'Next payment',
                      value: view.paymentDateLabel,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          DetailCard(
            padding: _overviewCardPadding,
            children: [
              DetailHeading(title: 'Documents', action: view.documentsCount),
              for (final document in view.documents)
                _DocumentRow(document: document),
            ],
          ),
        ],
      ),
    );
  }
}

/// A visually clickable ID, with the chevron directly following the ID.
class _AssignedBikeLink extends StatelessWidget {
  final String id;
  final VoidCallback onPressed;
  const _AssignedBikeLink({required this.id, required this.onPressed});
  @override
  Widget build(BuildContext context) => TextButton(
    key: const ValueKey('assigned-bike-link'),
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: RentalDesign.green,
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.zero,
      minimumSize: const Size(0, 42),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            id,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
          ),
        ),
        const SizedBox(width: 3),
        const Icon(Icons.chevron_right_rounded, size: 22),
      ],
    ),
  );
}

class _BikeActionPill extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  const _BikeActionPill({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });
  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      backgroundColor: filled ? RentalDesign.background : RentalDesign.surface,
      side: const BorderSide(color: RentalDesign.border),
      foregroundColor: RentalDesign.ink,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      minimumSize: const Size(0, 40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    ),
    onPressed: onPressed,
    child: Text(label, textAlign: TextAlign.center),
  );
}

class _IconSquare extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  const _IconSquare({
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFE5E7E3)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: onPressed == null
        ? Icon(icon, size: 20, color: Colors.black87)
        : IconButton(
            padding: EdgeInsets.zero,
            tooltip: tooltip,
            onPressed: onPressed,
            icon: Icon(icon, size: 20, color: Colors.black87),
          ),
  );
}

class _DocumentRow extends StatelessWidget {
  final ClientDocumentView document;
  const _DocumentRow({required this.document});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(document.icon, color: document.color, size: 22),
      const SizedBox(width: 10),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                document.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                document.status,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
      if (document.canOpen) ...[
        const SizedBox(width: 8),
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(48, 48),
            alignment: Alignment.centerRight,
          ),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DocumentViewerScreen(
                label: document.label,
                url: document.url,
              ),
            ),
          ),
          child: const Text('Preview'),
        ),
      ],
    ],
  );
}
