import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/presentation/messages/send_notification_notifier.dart';
import 'package:flutter/material.dart';
import 'package:ebike_admin/domain/repositories/admin_repository.dart';
import 'package:ebike_admin/core/di/dependencies.dart';

class SendNotificationDialog extends ConsumerStatefulWidget {
  final String clientId;
  final AdminRepository? firestore;

  const SendNotificationDialog({
    super.key,
    required this.clientId,
    this.firestore,
  });

  static Future<void> show(
    BuildContext context,
    String clientId, {
    AdminRepository? firestore,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) =>
          SendNotificationDialog(clientId: clientId, firestore: firestore),
    );
  }

  @override
  ConsumerState<SendNotificationDialog> createState() =>
      _SendNotificationDialogState();
}

class _SendNotificationDialogState
    extends ConsumerState<SendNotificationDialog> {
  final _instance = Object();
  late final _provider = sendNotificationProvider((
    _instance,
    widget.firestore ?? ref.read(adminRepositoryProvider),
    widget.clientId,
  ));
  SendNotificationNotifier get _action => ref.read(_provider.notifier);
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool get _sending => ref.read(_provider).isLoading;
  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final sent = await _action.send(_titleCtrl.text, _messageCtrl.text);
    if (!mounted) return;
    if (sent == true) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Message sent')));
    } else if (sent == false) {
      final failure = _action.failureMessage;
      if (failure != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(_provider);
    return AlertDialog(
      title: const Text('Send Message'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageCtrl,
              decoration: const InputDecoration(labelText: 'Message'),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _sending ? null : _send,
          child: _sending
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                )
              : const Text('Send'),
        ),
      ],
    );
  }
}
