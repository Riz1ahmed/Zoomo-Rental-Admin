import 'package:flutter/material.dart';

import '../rental_design.dart';

ButtonStyle rentalDialogPrimaryStyle({bool destructive = false}) =>
    FilledButton.styleFrom(
      backgroundColor: destructive ? RentalDesign.danger : RentalDesign.lime,
      foregroundColor: destructive ? Colors.white : RentalDesign.ink,
      disabledBackgroundColor: RentalDesign.border,
      disabledForegroundColor: RentalDesign.muted,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
    );

ButtonStyle rentalDialogSecondaryStyle() => OutlinedButton.styleFrom(
  backgroundColor: RentalDesign.surface,
  foregroundColor: RentalDesign.ink,
  disabledForegroundColor: RentalDesign.muted,
  side: const BorderSide(color: RentalDesign.border),
  minimumSize: const Size(0, 48),
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
);

/// Common app card design, explicit typography and full-width button layout.
/// The caller owns its fields, state, and actions.
class RentalDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget> actions;
  final Widget? icon;

  const RentalDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      filledButtonTheme: FilledButtonThemeData(
        style: rentalDialogPrimaryStyle(),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: rentalDialogSecondaryStyle(),
      ),
    ),
    child: AlertDialog(
      backgroundColor: RentalDesign.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: RentalDesign.border),
      ),
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      titlePadding: EdgeInsets.fromLTRB(18, icon == null ? 20 : 8, 18, 10),
      titleTextStyle: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: RentalDesign.ink,
        height: 1.15,
      ),
      contentPadding: const EdgeInsets.fromLTRB(18, 2, 18, 18),
      contentTextStyle: const TextStyle(
        fontSize: 14,
        height: 1.4,
        color: RentalDesign.muted,
        fontWeight: FontWeight.w400,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      actionsOverflowButtonSpacing: 8,
      scrollable: true,
      icon: icon,
      title: Text(
        title,
        textAlign: icon == null ? TextAlign.start : TextAlign.center,
      ),
      content: SizedBox(width: 420, child: content),
      actions: [
        Row(
          children: [
            for (final (index, action) in actions.indexed) ...[
              if (index > 0) const SizedBox(width: 10),
              Expanded(child: action),
            ],
          ],
        ),
      ],
    ),
  );
}
