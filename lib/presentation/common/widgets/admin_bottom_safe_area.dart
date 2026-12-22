import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../rental_design.dart';

/// Reserve the Android navigation/gesture area at the Navigator boundary, so
/// every route, persistent bottom bar and ScaffoldMessenger shares one safe
/// bottom edge. Descendant SafeAreas consume the remaining (zero) padding.
class AdminBottomSafeArea extends StatelessWidget {
  final Widget child;
  const AdminBottomSafeArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // The IME already owns the bottom region. Let each Scaffold handle its
    // normal keyboard insets instead of adding a second navigation gap.
    final bottom = media.viewInsets.bottom > 0
        ? 0.0
        : math.max(
            media.padding.bottom,
            math.max(
              media.viewPadding.bottom,
              media.systemGestureInsets.bottom,
            ),
          );
    return ColoredBox(
      color: RentalDesign.background,
      child: SafeArea(
        top: false,
        left: false,
        right: false,
        minimum: EdgeInsets.only(bottom: bottom),
        child: child,
      ),
    );
  }
}
