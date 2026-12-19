import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../theme.dart';

class ClientCreatedDialog extends StatefulWidget {
  final String username;
  final String password;

  const ClientCreatedDialog({
    super.key,
    required this.username,
    required this.password,
  });

  @override
  State<ClientCreatedDialog> createState() => _ClientCreatedDialogState();
}

class _ClientCreatedDialogState extends State<ClientCreatedDialog> {
  bool _sharing = false;
  bool _shareFailed = false;

  String get _message =>
      'Username: ${widget.username}\n'
      'Password: ${widget.password}\n\n'
      '1. Log in to the Cycle Rental Customer app with these credentials.\n'
      '2. Fill in your information, upload the required documents, and tap Submit.\n'
      '3. Wait for admin approval to access your dashboard.';

  Future<void> _share(BuildContext buttonContext) async {
    final box = buttonContext.findRenderObject();
    final origin = box is RenderBox ? box.localToGlobal(Offset.zero) & box.size : null;
    setState(() {
      _sharing = true;
      _shareFailed = false;
    });
    try {
      await SharePlus.instance.share(ShareParams(
        text: _message,
        subject: 'Zoomo Rental Login Details',
        sharePositionOrigin: origin,
      ));
    } catch (_) {
      if (mounted) setState(() => _shareFailed = true);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
