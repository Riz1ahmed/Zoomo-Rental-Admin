import 'package:flutter/material.dart';

import '../rental_design.dart';

class RentalStatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color background;
  const RentalStatusChip({
    super.key,
    required this.label,
    this.color = RentalDesign.green,
    this.background = RentalDesign.greenTint,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}
