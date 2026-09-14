import 'package:flutter/material.dart';
import 'package:template/core/theme/app_theme.dart';

/// Subtle geometric lattice used as a decorative background for the counter
/// screen. Draws a girih-like grid of interlocking circles and eight-pointed
/// stars at a low opacity so it never distracts from the counter itself.
class IslamicPatternPainter extends CustomPainter {
  const IslamicPatternPainter({this.color = AppTheme.secondaryColor, this.opacity = 0.1});

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final tile = size.shortestSide / 7;
    final circleRadius = tile * 0.55;
    final starHalf = tile * 0.2;

    for (double x = -tile; x <= size.width + tile; x += tile) {
      for (double y = -tile; y <= size.height + tile; y += tile) {
        final center = Offset(x, y);
        canvas.drawCircle(center, circleRadius, stroke);
        _drawEightPointedStar(canvas, center, starHalf, stroke);
      }
    }
  }

  void _drawEightPointedStar(Canvas canvas, Offset center, double half, Paint paint) {
    final square = Path()
      ..addRect(Rect.fromCenter(center: center, width: half * 2, height: half * 2));
    canvas.drawPath(square, paint);

    final diamond = Path();
    diamond.moveTo(center.dx, center.dy - half);
    diamond.lineTo(center.dx + half, center.dy);
    diamond.lineTo(center.dx, center.dy + half);
    diamond.lineTo(center.dx - half, center.dy);
    diamond.close();
    canvas.drawPath(diamond, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.opacity != opacity;
}
