import 'package:flutter/material.dart';

import '../common/rental_design.dart';
import '../common/widgets/cycle_admin_logo.dart';

class LoginHero extends StatelessWidget {
  const LoginHero({super.key, this.roominess = 1});

  /// The ratio of the actual app window to our regular phone layout.
  final double roominess;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = roominess.clamp(0.0, 1.0).toDouble();
      double space(double small, double regular) =>
          small + (regular - small) * scale;
      final height = (184 * scale).clamp(0.0, constraints.maxHeight).toDouble();
      // A decorative panel must never force the actual form to scroll.
      // Collapse it entirely if a recognizable compact greeting won't fit.
      if (height < 48) return const SizedBox.shrink();

      final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final showFull = height >= 118 * textScale && constraints.maxWidth >= 260;
      final horizontal = space(12, 24);
      final vertical = showFull ? space(6, 14) : 6.0;
      final brand = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CycleAdminLogo(size: space(22, 32)),
          SizedBox(width: space(6, 10)),
          Flexible(
            child: Text(
              'Cycle Admin',
              style: TextStyle(
                color: Colors.white,
                fontSize: space(13, 17),
                fontWeight: FontWeight.w800,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
      final badge = Container(
        padding: EdgeInsets.symmetric(
          horizontal: space(8, 18),
          vertical: space(3, 6),
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF30332D),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'ADMIN',
          style: TextStyle(
            color: RentalDesign.lime,
            fontSize: space(9, 11),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      return ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(
          color: RentalDesign.ink,
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _RoadLines()),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontal,
                      vertical: vertical,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: (constraints.maxWidth - 2 * horizontal).clamp(
                          0.0,
                          double.infinity,
                        ),
                        child: showFull
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [brand, badge],
                                  ),
                                  SizedBox(height: space(4, 10)),
                                  Text(
                                    'Admin',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: space(20, 28),
                                      fontWeight: FontWeight.w800,
                                      height: 1.12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Manage your fleet with confidence.',
                                    style: TextStyle(
                                      color: const Color(0xFFC7CBC2),
                                      fontSize: space(12, 15),
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  CycleAdminLogo(size: space(22, 32)),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Cycle Admin',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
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
