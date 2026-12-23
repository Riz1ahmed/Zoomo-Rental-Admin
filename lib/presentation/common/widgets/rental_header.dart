import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../rental_design.dart';

class RentalIconAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  const RentalIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      backgroundColor: RentalDesign.surface,
      foregroundColor: RentalDesign.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    ),
    icon: Icon(icon, size: 24),
  );
}

/// Adaptive three-part header (optional back button, title/subtitle, action).
class RentalHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final Widget? titleLeading;
  final bool showBack;
  final Widget? action;
  const RentalHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.titleLeading,
    this.showBack = false,
    this.action,
  });
  @override
  Size get preferredSize => Size.fromHeight(subtitle == null ? 56 : 68);
  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: RentalDesign.background,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        child: Row(
          children: [
            if (showBack) ...[
              RentalIconAction(
                icon: Icons.arrow_back_ios_new_rounded,
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 10),
            ],
            if (titleLeading != null) ...[
              titleLeading!,
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.12,
                      color: RentalDesign.ink,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: RentalDesign.muted,
                      ),
                    ),
                ],
              ),
            ),
            if (action != null) ...[const SizedBox(width: 8), action!],
          ],
        ),
      ),
    ),
  );
}
