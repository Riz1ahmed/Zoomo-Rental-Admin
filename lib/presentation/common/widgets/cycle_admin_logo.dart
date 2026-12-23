import 'package:flutter/material.dart';

/// Approved launcher artwork, also reused for compact in-app branding.
class CycleAdminLogo extends StatelessWidget {
  final double size;
  const CycleAdminLogo({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/image/logo/app_logo_round.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}
