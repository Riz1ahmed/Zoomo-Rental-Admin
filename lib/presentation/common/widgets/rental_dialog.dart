import 'package:flutter/material.dart';

import '../rental_design.dart';

/// Shared modal surface. The caller owns its fields, state, and actions.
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
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: RentalDesign.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    constraints: const BoxConstraints(minWidth: 280, maxWidth: 420),
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    titlePadding: EdgeInsets.fromLTRB(18, icon == null ? 18 : 8, 18, 8),
    contentPadding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
    actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
    actionsOverflowButtonSpacing: 8,
    scrollable: true,
    icon: icon,
    title: Text(
      title,
      textAlign: icon == null ? TextAlign.start : TextAlign.center,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: RentalDesign.ink,
      ),
    ),
    content: content,
    actions: actions,
  );
}
