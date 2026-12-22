import 'package:flutter/material.dart';

import '../rental_design.dart';
import 'rental_dialog.dart';

/// Dismissal or the cancel button never approves the action.
Future<bool> showConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) => showContentConfirmationDialog(
  context,
  title: title,
  content: Text(message),
  confirmLabel: confirmLabel,
  cancelLabel: cancelLabel,
  destructive: destructive,
);

/// Confirmation with optional review content/icon, sharing ordinary actions.
Future<bool> showContentConfirmationDialog(
  BuildContext context, {
  required String title,
  required Widget content,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
  Widget? icon,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => RentalDialog(
        title: title,
        content: content,
        icon: icon,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: RentalDesign.danger,
                    foregroundColor: Colors.white,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel, textAlign: TextAlign.center),
          ),
        ],
      ),
    ) ==
    true;
