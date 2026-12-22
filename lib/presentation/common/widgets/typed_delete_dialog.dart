import 'package:ebike_admin/presentation/common/widgets/rental_dialog.dart';

import '../rental_design.dart';

import 'package:ebike_admin/presentation/common/typed_delete_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

/// Confirmation stays open on failure; repeated taps and dismissal during a
/// pending deletion are disabled. The exact identifier must be typed.
Future<bool> showTypedDeleteDialog(
  BuildContext context, {
  required String title,
  required String identifier,
  required String explanation,
  List<String> bulletPoints = const [],
  required Future<void> Function() onDelete,
}) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _TypedDeleteDialog(
        title: title,
        identifier: identifier,
        explanation: explanation,
        bulletPoints: bulletPoints,
        onDelete: onDelete,
      ),
    ) ??
    false;

class _TypedDeleteDialog extends ConsumerStatefulWidget {
  final String title, identifier, explanation;
  final List<String> bulletPoints;
  final Future<void> Function() onDelete;
  const _TypedDeleteDialog({
    required this.title,
    required this.identifier,
    required this.explanation,
    required this.bulletPoints,
    required this.onDelete,
  });
  @override
  ConsumerState<_TypedDeleteDialog> createState() => _TypedDeleteDialogState();
}

class _TypedDeleteDialogState extends ConsumerState<_TypedDeleteDialog> {
  final _instance = Object();
  late final _provider = typedDeleteProvider((_instance, widget.identifier));
  TypedDeleteState get _state => ref.read(_provider);
  String? get _error => _state.error;
  bool get _busy => _state.busy;

  Widget _bullet(Widget content) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('•'),
        const SizedBox(width: 8),
        Expanded(child: content),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    ref.watch(_provider);
    return PopScope(
      canPop: !_busy,
      child: RentalDialog(
        title: widget.title,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.explanation,
              style: const TextStyle(fontSize: 13, color: RentalDesign.muted),
            ),
            const SizedBox(height: 16),
            for (final point in widget.bulletPoints) _bullet(Text(point)),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: RentalDesign.dangerTint,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Text(
                'This cannot be undone.',
                style: TextStyle(
                  color: RentalDesign.danger,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _bullet(
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Type '),
                    TextSpan(
                      text: widget.identifier,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const TextSpan(text: ' to confirm.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              enabled: !_busy,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(hintText: 'Enter confirmation'),
              onChanged: (value) => ref.read(_provider.notifier).type(value),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: RentalDesign.surface,
                    foregroundColor: RentalDesign.ink,
                    minimumSize: const Size(0, 46),
                    side: const BorderSide(color: RentalDesign.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _busy ? null : () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: RentalDesign.danger,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: RentalDesign.border,
                    disabledForegroundColor: RentalDesign.muted,
                    minimumSize: const Size(0, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: !_state.canDelete
                      ? null
                      : () async {
                          final deleted = await ref
                              .read(_provider.notifier)
                              .delete(widget.onDelete);
                          if (deleted && context.mounted) {
                            Navigator.pop(context, true);
                          }
                        },
                  child: Text(_state.actionLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
