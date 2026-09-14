import 'dart:math';

import 'package:flutter/material.dart';
import 'package:template/core/theme/app_theme.dart';

/// Draws the ornamental Islamic frame around the counter value.
///
/// The frame is built from concentric layers: a gold main ring, a band of
/// eight-pointed star motifs and guiding circles, and four larger star
/// "bosses" at the cardinal points echoing mosque doorway decoration.
class IslamicFramePainter extends CustomPainter {
  const IslamicFramePainter({
    this.gold = AppTheme.secondaryColor,
    this.green = AppTheme.primaryColor,
    this.accent = AppTheme.tertiaryColor,
  });

  final Color gold;
  final Color green;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final center = size.center(Offset.zero);
    final outer = side / 2;
    final mainRingWidth = side * 0.06;

    final goldFill = Paint()..color = gold;

    // 1. Main gold ring with a subtle gradient.
    final mainRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = mainRingWidth
      ..shader = LinearGradient(
        colors: [accent, gold, accent],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: outer));
    canvas.drawCircle(center, outer - mainRingWidth / 2, mainRing);

    final darkTrim = Paint()
      ..color = green.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * 0.008;
    canvas.drawCircle(center, outer - mainRingWidth - side * 0.014, darkTrim);

    // 2. Ornament band with star motifs.
    final rOuter = outer - mainRingWidth * 1.9;
    final rInner = outer - mainRingWidth * 3.2;
    final rStar = (rOuter + rInner) / 2;

    final bandRing = Paint()
      ..color = gold.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * 0.007;
    canvas.drawCircle(center, rOuter, bandRing);
    canvas.drawCircle(center, rInner, bandRing);

    const starCount = 16;
    for (var i = 0; i < starCount; i++) {
      final angle = -pi / 2 + i * 2 * pi / starCount;
      final position = center + Offset(rStar * cos(angle), rStar * sin(angle));
      canvas.drawPath(_starPath(position, outerR: side * 0.027, innerR: side * 0.013), goldFill);
    }

    // 3. Larger star bosses at the four cardinal points on the main ring.
    const bossCount = 4;
    final bossRingRadius = outer - mainRingWidth / 2;
    for (var i = 0; i < bossCount; i++) {
      final angle = -pi / 2 + i * 2 * pi / bossCount;
      final position = center + Offset(bossRingRadius * cos(angle), bossRingRadius * sin(angle));
      canvas.drawPath(
        _starPath(position, outerR: side * 0.04, innerR: side * 0.02),
        Paint()..color = accent,
      );
      canvas.drawPath(
        _starPath(position, outerR: side * 0.04, innerR: side * 0.02),
        Paint()
          ..color = gold.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = side * 0.004,
      );
    }

    // 4. Innermost thin accent ring marking the number area.
    final innerRing = Paint()
      ..color = gold.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * 0.005;
    canvas.drawCircle(center, rInner - side * 0.02, innerRing);
  }

  Path _starPath(Offset center, {required double outerR, required double innerR}) {
    const points = 4;
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerR : innerR;
      final angle = -pi / 2 + i * pi / points;
      final point = center + Offset(radius * cos(angle), radius * sin(angle));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant IslamicFramePainter oldDelegate) =>
      oldDelegate.gold != gold || oldDelegate.green != green || oldDelegate.accent != accent;
}
