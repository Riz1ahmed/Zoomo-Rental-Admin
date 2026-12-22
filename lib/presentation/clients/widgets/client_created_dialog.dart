import 'package:ebike_admin/presentation/clients/create_client_notifier.dart';
import 'package:ebike_admin/presentation/common/action_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'package:ebike_admin/presentation/common/theme.dart';

class ClientCreatedDialog extends ConsumerStatefulWidget {
  final String username;
  final String password;

  const ClientCreatedDialog({
    super.key,
    required this.username,
    required this.password,
  });

  @override
  ConsumerState<ClientCreatedDialog> createState() =>
      _ClientCreatedDialogState();
}

class _ClientCreatedDialogState extends ConsumerState<ClientCreatedDialog> {
  final _instance = Object();
  late final _provider = actionProvider(_instance);
  bool get _sharing => ref.read(_provider).busy;
  bool get _shareFailed => ref.read(_provider).error != null;

  late final _message = CreatedCredentials(
    widget.username,
    widget.password,
  ).shareMessage;

  Future<void> _share(BuildContext buttonContext) async {
    final box = buttonContext.findRenderObject();
    final origin = box is RenderBox
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    try {
      await ref
          .read(_provider.notifier)
          .run(
            () => SharePlus.instance.share(
              ShareParams(
                text: _message,
                subject: 'Zoomo Rental Login Details',
                sharePositionOrigin: origin,
              ),
            ),
          );
    } catch (_) {
      /* The provider exposes the failed share state. */
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_provider);
    return AlertDialog(
      icon: const Icon(Icons.check_circle, color: AppColors.primary, size: 40),
      title: const Text('Client created successfully'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(_message),
            if (_shareFailed) ...[
              const SizedBox(height: 12),
              const Text(
                'Could not open sharing. Please try again.',
                style: TextStyle(color: AppColors.danger),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sharing ? null : () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
        Builder(
          builder: (buttonContext) => FilledButton.icon(
            onPressed: _sharing ? null : () => _share(buttonContext),
            icon: const Icon(Icons.share),
            label: const Text('Share'),
          ),
        ),
      ],
    );
  }
}
