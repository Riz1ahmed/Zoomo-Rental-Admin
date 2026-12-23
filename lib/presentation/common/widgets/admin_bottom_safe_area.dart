import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_admin/core/di/dependencies.dart';

import '../rental_design.dart';

// SessionRepository stores the sign-in state. The successful login/logout
// transitions invalidate this presentation value so only authenticated routes
// reserve the additional gesture-only inset.
final adminGestureProtectionProvider = Provider<bool>(
  (ref) => ref.watch(sessionRepositoryProvider).isLoggedIn,
);

/// Reserve the Android navigation/gesture area at the Navigator boundary, so
/// every route, persistent bottom bar and ScaffoldMessenger shares one safe
/// bottom edge. Descendant SafeAreas consume the remaining (zero) padding.
class AdminBottomSafeArea extends StatelessWidget {
  final Widget child;

  /// Reserve extra gesture-only space for authenticated navigation; the login
  /// footer follows the platform's actual visible safe area like Cycle Rider.
  final bool protectSystemGestures;

  /// Only the persistent tab shell draws behind the bottom system inset; its
  /// floating navigation reserves only a real visible inset internally.
  final bool extendShellBody;
  const AdminBottomSafeArea({
    super.key,
    required this.child,
    this.protectSystemGestures = true,
    this.extendShellBody = false,
  });

  static bool extendsBottomOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_AdminBottomInsetScope>()
          ?.extended ??
      false;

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
              protectSystemGestures ? media.systemGestureInsets.bottom : 0.0,
            ),
          );
    return ColoredBox(
      color: RentalDesign.background,
      child: _AdminBottomInsetScope(
        extended: extendShellBody,
        child: SafeArea(
          top: false,
          left: false,
          right: false,
          bottom: !extendShellBody,
          minimum: EdgeInsets.only(bottom: extendShellBody ? 0 : bottom),
          child: child,
        ),
      ),
    );
  }
}

class _AdminBottomInsetScope extends InheritedWidget {
  const _AdminBottomInsetScope({required this.extended, required super.child});
  final bool extended;
  @override
  bool updateShouldNotify(_AdminBottomInsetScope oldWidget) =>
      oldWidget.extended != extended;
}
