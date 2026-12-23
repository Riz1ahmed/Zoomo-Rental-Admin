import 'package:ebike_admin/presentation/common/widgets/confirmation_dialog.dart';
import 'package:ebike_admin/presentation/common/widgets/rental_dialog.dart';

import '../battery_editor_notifier.dart';

import 'package:ebike_admin/presentation/common/widgets/phone_number_formatter.dart';
import 'package:ebike_admin/core/utils/phone_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/domain/entities/client_model.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/presentation/common/theme.dart';
import 'package:ebike_admin/presentation/common/rental_design.dart';

import '../client_detail_notifier.dart';

typedef DetailArgs = (Object, AdminRepository, String);

class DetailCard extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  const DetailCard({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(14),
  });
  @override
  Widget build(BuildContext context) => Material(
    color: RentalDesign.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: RentalDesign.border),
    ),
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );
}

class DetailHeading extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onPressed;
  const DetailHeading({
    super.key,
    required this.title,
    this.action,
    this.onPressed,
  });
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
      if (action != null)
        if (onPressed != null)
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 40),
              alignment: Alignment.centerRight,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onPressed,
            child: Text(action!),
          )
        else
          Text(
            action!,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
    ],
  );
}

class DetailValueRow extends StatelessWidget {
  final String label, value;
  const DetailValueRow({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class DetailColumnValue extends StatelessWidget {
  final String label, value;
  final double valueFontSize;
  final bool alignEnd;
  const DetailColumnValue({
    super.key,
    required this.label,
    required this.value,
    this.valueFontSize = 16,
    this.alignEnd = false,
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(
        label,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: valueFontSize),
      ),
    ],
  );
}

class _EditorBar extends StatelessWidget {
  final bool busy;
  final VoidCallback save;
  const _EditorBar({required this.busy, required this.save});
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: busy ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: busy ? null : save,
              child: busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save changes'),
            ),
          ),
        ],
      ),
    ),
  );
}

PreferredSizeWidget _editorHeader(String title, String subtitle) => AppBar(
  titleSpacing: 0,
  title: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
      ),
      Text(
        subtitle,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      ),
    ],
  ),
);
Widget _field(
  String label,
  TextEditingController controller, {
  int maxLines = 1,
  TextInputType? keyboardType,
  bool enabled = true,
}) => Padding(
  padding: const EdgeInsets.only(top: 12),
  child: TextField(
    controller: controller,
    maxLines: maxLines,
    keyboardType: keyboardType,
    enabled: enabled,
    decoration: InputDecoration(labelText: label),
  ),
);

class PersonalEditor extends ConsumerStatefulWidget {
  final DetailArgs args;
  const PersonalEditor({super.key, required this.args});
  @override
  ConsumerState<PersonalEditor> createState() => _PersonalEditorState();
}

class _PersonalEditorState extends ConsumerState<PersonalEditor> {
  late final _provider = clientDetailProvider(widget.args);
  late final ClientModel _client = ref.read(_provider).client!;
  late final _name = TextEditingController(text: _client.fullName);
  late final _phone = TextEditingController(text: _client.phone);
  final _phoneField = GlobalKey<FormFieldState<String>>();
  late final _address = TextEditingController(text: _client.address);
  @override
  void dispose() {
    for (final ctrl in [_name, _phone, _address]) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_phoneField.currentState?.validate() != true) return;
    final message = await ref
        .read(_provider.notifier)
        .savePersonal(
          fullName: _name.text,
          phone: _phone.text,
          address: _address.text,
        );
    if (!mounted || message == null) return;
    final failed = ref.read(_provider).saveStatus.hasError;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    if (!failed) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    return PopScope(
      canPop: !state.busy,
      child: Scaffold(
        appBar: _editorHeader('Edit rider', state.view!.title),
        body: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            DetailCard(
              children: [
                const DetailHeading(title: 'Personal information'),
                _field('Full Name', _name, enabled: !state.busy),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: TextFormField(
                    key: _phoneField,
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    inputFormatters: const [PhoneNumberFormatter()],
                    enabled: !state.busy,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      errorMaxLines: 2,
                    ),
                    validator: (value) =>
                        validateEditedPhoneNumber(value ?? '', _client.phone),
                  ),
                ),
                _field(
                  'Current Address',
                  _address,
                  maxLines: 2,
                  enabled: !state.busy,
                ),
              ],
            ),
          ],
        ),
        bottomNavigationBar: _EditorBar(busy: state.busy, save: _save),
      ),
    );
  }
}

class PaymentEditor extends ConsumerStatefulWidget {
  final DetailArgs args;
  const PaymentEditor({super.key, required this.args});
  @override
  ConsumerState<PaymentEditor> createState() => _PaymentEditorState();
}

class _PaymentEditorState extends ConsumerState<PaymentEditor> {
  late final _provider = clientDetailProvider(widget.args);
  late final _amount = TextEditingController(
    text: ref.read(_provider).client!.rentalAmount,
  );
  ClientDetailNotifier get _notifier => ref.read(_provider.notifier);
  void _feedback(String? message) {
    if (mounted && message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final message = await _notifier.savePayment(_amount.text);
    if (!mounted || message == null) return;
    _feedback(message);
    if (!ref.read(_provider).saveStatus.hasError) Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = ref.read(_provider).nextPaymentDate ?? now;
    final first = now.subtract(const Duration(days: 365));
    final last = now.add(const Duration(days: 730));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(first) ? initial : first,
      lastDate: initial.isAfter(last) ? initial : last,
    );
    if (date != null && mounted) _notifier.pickDate(date);
  }

  Future<void> _confirmPayment() async {
    final validation = _notifier.paymentValidation;
    if (validation != null) {
      _feedback(validation);
      return;
    }
    final reviewedDate = _notifier.reviewedPaymentDate!;
    final view = ref.read(_provider).view!;
    final confirmed = await showContentConfirmationDialog(
      context,
      icon: Container(
        width: 46,
        height: 46,
        decoration: const BoxDecoration(
          color: RentalDesign.lime,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, color: Colors.black87),
      ),
      title: view.paymentDialogTitleFor(reviewedDate),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            view.title,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: RentalDesign.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                for (final (label, value) in view.paymentReview(reviewedDate))
                  DetailValueRow(label: label, value: value),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'The rider will receive a payment confirmation message.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
      confirmLabel: view.paymentActionLabelFor(reviewedDate),
    );
    if (confirmed != true || !mounted) return;
    final result = await _notifier.confirmPayment(reviewedDate);
    if (!mounted) return;
    if (result.client != null) _amount.text = result.client!.rentalAmount;
    _feedback(result.message);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    final view = state.view!;
    return PopScope(
      canPop: !state.busy,
      child: Scaffold(
        appBar: _editorHeader('Edit payment', view.title),
        body: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            DetailCard(
              children: [
                const DetailHeading(title: 'Record payment'),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: RentalDesign.ink,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: view.canConfirmPayment ? _confirmPayment : null,
                    icon: state.confirmingPayment
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.check_circle,
                            color: RentalDesign.lime,
                          ),
                    label: Text(
                      view.paymentActionLabel,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DetailCard(
              children: [
                const DetailHeading(title: 'Rental payment'),
                _field(
                  'Rental Amount',
                  _amount,
                  keyboardType: TextInputType.number,
                  enabled: !state.busy,
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: state.busy ? null : _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Next Payment Date',
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(view.paymentDateLabel),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DetailCard(
              children: [
                const DetailHeading(title: 'Rider visibility'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show rental amount to rider'),
                  value: view.showRentalAmount,
                  onChanged: state.busy
                      ? null
                      : (value) async =>
                            _feedback(await _notifier.updateVisibility(value)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF5D6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Changes do not affect previous payment history.',
                style: TextStyle(color: Color(0xFF33512B), fontSize: 12),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _EditorBar(busy: state.busy, save: _save),
      ),
    );
  }
}

class BatteryEditor extends ConsumerStatefulWidget {
  final DetailArgs args;
  const BatteryEditor({super.key, required this.args});
  @override
  ConsumerState<BatteryEditor> createState() => _BatteryEditorState();
}

class _BatteryEditorState extends ConsumerState<BatteryEditor> {
  late final _provider = clientDetailProvider(widget.args);
  late final _reviewedBatteries = ref.read(_provider).client!.batteries;
  late final _draft = batteryEditorProvider((Object(), _reviewedBatteries));

  Future<void> _save() async {
    final message = await ref
        .read(_provider.notifier)
        .saveBatteries(
          _reviewedBatteries,
          ref.read(_draft).map((row) => row.battery).toList(),
        );
    if (!mounted || message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    if (!ref.read(_provider).saveStatus.hasError) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    final rows = ref.watch(_draft);
    final editor = ref.read(_draft.notifier);
    return PopScope(
      canPop: !state.busy,
      child: RentalDialog(
        title: 'Edit batteries',
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0) const SizedBox(height: 12),
                _BatteryRow(
                  key: ValueKey(row.key),
                  row: row,
                  slot: index + 1,
                  busy: state.busy,
                  onChanged: (id) => editor.editId(row.key, id),
                  onMainChanged: (main) => editor.setMain(row.key, main),
                  onRemove: () => editor.remove(row.key),
                ),
              ],
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: state.busy ? null : editor.add,
                  icon: const Icon(Icons.add),
                  label: const Text('Add battery'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: state.busy ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: state.busy ? null : _save,
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _BatteryRow extends StatelessWidget {
  final BatteryDraft row;
  final int slot;
  final bool busy;
  final ValueChanged<String> onChanged;
  final ValueChanged<bool> onMainChanged;
  final VoidCallback onRemove;
  const _BatteryRow({
    super.key,
    required this.row,
    required this.slot,
    required this.busy,
    required this.onChanged,
    required this.onMainChanged,
    required this.onRemove,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(10, 12, 10, 4),
    decoration: BoxDecoration(
      border: Border.all(color: RentalDesign.border),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          initialValue: row.battery.id,
          enabled: !busy,
          onChanged: onChanged,
          decoration: InputDecoration(labelText: 'Battery ID $slot'),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Checkbox(
              value: row.battery.isMain,
              semanticLabel: 'Main battery $slot',
              onChanged: busy ? null : (value) => onMainChanged(value ?? false),
            ),
            Expanded(
              child: InkWell(
                onTap: busy ? null : () => onMainChanged(!row.battery.isMain),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Main battery'),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Remove battery $slot',
              onPressed: busy ? null : onRemove,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(
                Icons.delete_outline,
                color: RentalDesign.danger,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
