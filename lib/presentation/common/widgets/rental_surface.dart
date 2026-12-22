import 'package:flutter/material.dart';
import '../rental_design.dart';

/// Shared clean rounded panel. Card retains Material ink and semantics.
class RentalSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  const RentalSurface(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(12),
      this.color = RentalDesign.surface,
      this.borderColor,
      this.radius = 16,
      this.onTap});
  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        color: color,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: borderColor == null
                ? BorderSide.none
                : BorderSide(color: borderColor!)),
        child: InkWell(
            onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}
