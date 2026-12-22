import '../services/bike_service.dart';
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
          onDelete: onDelete),
    ) ??
    false;

class _TypedDeleteDialog extends StatefulWidget {
  final String title, identifier, explanation;
  final List<String> bulletPoints;
  final Future<void> Function() onDelete;
  const _TypedDeleteDialog(
      {required this.title,
      required this.identifier,
      required this.explanation,
      required this.bulletPoints,
      required this.onDelete});
  @override
  State<_TypedDeleteDialog> createState() => _TypedDeleteDialogState();
}

class _TypedDeleteDialogState extends State<_TypedDeleteDialog> {
  String _typed = '';
  String? _error;
  bool _busy = false;
  Widget _bullet(Widget content) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('•'),
          const SizedBox(width: 8),
          Expanded(child: content),
        ]),
      );

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_busy,
        child: AlertDialog(
          title: Text(widget.title),
          content: SingleChildScrollView(
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(widget.explanation),
                const SizedBox(height: 16),
                for (final point in widget.bulletPoints) _bullet(Text(point)),
                _bullet(const Text('This cannot be undone.')),
                _bullet(Text.rich(TextSpan(children: [
                  const TextSpan(text: 'Type '),
                  TextSpan(
                      text: widget.identifier,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.bold,
                      )),
                  const TextSpan(text: ' to confirm.'),
                ]))),
                const SizedBox(height: 8),
                TextField(
                    enabled: !_busy,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration:
                        const InputDecoration(labelText: 'Confirmation'),
                    onChanged: (value) => setState(() => _typed = value)),
                if (_error != null)
                  Text(_error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
              ])),
          actions: [
            TextButton(
                onPressed: _busy ? null : () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error),
                onPressed: _busy ||
                        widget.identifier.isEmpty ||
                        _typed != widget.identifier
                    ? null
                    : () async {
                        setState(() {
                          _busy = true;
                          _error = null;
                        });
                        try {
                          await widget.onDelete();
                          if (context.mounted) Navigator.pop(context, true);
                        } catch (error) {
                          if (mounted) {
                            setState(() {
                              _busy = false;
                              _error = error is BikeException
                                  ? error.message
                                  : error is StateError
                                      ? error.message
                                      : 'Unable to confirm deletion. Check your connection and retry. If details changed, cancel and reopen this screen.';
                            });
                          }
                        }
                      },
                child: Text(_busy ? 'Deleting…' : 'Delete')),
          ],
        ),
      );
}
