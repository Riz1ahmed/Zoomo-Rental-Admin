import 'package:flutter/material.dart';

import '../common/rental_design.dart';

class LoginHero extends StatelessWidget {
  const LoginHero({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: RentalDesign.ink,
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _RoadLines())),
            Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 230),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: RentalDesign.lime,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.pedal_bike,
                            size: 32,
                            color: RentalDesign.ink,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ZOOMO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'RENTAL',
                              style: TextStyle(
                                color: RentalDesign.lime,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF30332D),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'ADMIN',
                        style: TextStyle(
                          color: RentalDesign.lime,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Admin',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Manage your fleet with confidence.',
                      style: TextStyle(color: Color(0xFFC7CBC2), fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Decorative road motif, independent of the form and responsive to width.
class _RoadLines extends CustomPainter {
  const _RoadLines();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF363A33)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final offset in [0.0, 10.0]) {
      final y = size.height * .83 + offset;
      final path = Path()
        ..moveTo(size.width * .07, y)
        ..cubicTo(
          size.width * .24,
          y - 43,
          size.width * .34,
          y + 10,
          size.width * .52,
          y - 38,
        )
        ..cubicTo(
          size.width * .71,
          y - 98,
          size.width * .81,
          y - 82,
          size.width * .93,
          y - 32,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RoadLines oldDelegate) => false;
}
