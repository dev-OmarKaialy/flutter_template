import 'dart:math';

import 'package:flutter/material.dart';
import 'package:template/core/theme/app_theme.dart';

/// Draws the counter's prayer beads arranged in a circle around the display.
///
/// Beads already counted in the current round are filled with the themed
/// green gradient, the remaining ones stay muted, and the next bead to be
/// tapped pulses with a soft glow driven by [pulse] (0..1).
class TasbihBeadsPainter extends CustomPainter {
  const TasbihBeadsPainter({
    required this.beadsPerRound,
    required this.activeCount,
    required this.pulse,
    this.inactiveColor = const Color(0xff8b7355),
  });

  /// Total number of beads in one round.
  final int beadsPerRound;

  /// How many beads are already counted in the current round.
  final int activeCount;

  /// Animation value in the range 0..1 controlling the glow of the next bead.
  final double pulse;

  /// Color of the beads that are not counted yet.
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final center = size.center(Offset.zero);
    final beadRadius = side * 0.021;
    final ringRadius = side / 2 - beadRadius - side * 0.012;

    final thread = Paint()
      ..color = AppTheme.secondaryColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = side * 0.004;
    canvas.drawCircle(center, ringRadius, thread);

    for (var i = 0; i < beadsPerRound; i++) {
      final angle = -pi / 2 + i * 2 * pi / beadsPerRound;
      final position = center + Offset(ringRadius * cos(angle), ringRadius * sin(angle));

      final isActive = i < activeCount;
      final isCurrent = i == activeCount;

      _drawBead(canvas, position, beadRadius, isActive);
      if (isCurrent) _drawGlow(canvas, position, beadRadius, i);
    }
  }

  void _drawBead(Canvas canvas, Offset position, double radius, bool isActive) {
    final base = isActive
        ? Color.lerp(AppTheme.primaryColor, AppTheme.tertiaryColor, 0.35)!
        : inactiveColor;

    final rect = Rect.fromCircle(center: position, radius: radius);
    final bead = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.45),
        radius: 1.1,
        colors: [Color.lerp(base, Colors.white, isActive ? 0.45 : 0.25)!, base],
      ).createShader(rect);
    canvas.drawCircle(position, radius, bead);

    final rim = Paint()
      ..color = isActive
          ? AppTheme.secondaryColor.withValues(alpha: 0.8)
          : inactiveColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.18;
    canvas.drawCircle(position, radius, rim);

    final highlight = Paint()..color = Colors.white.withValues(alpha: isActive ? 0.8 : 0.3);
    canvas.drawCircle(position + Offset(-radius * 0.32, -radius * 0.32), radius * 0.17, highlight);
  }

  void _drawGlow(Canvas canvas, Offset position, double radius, int index) {
    final glowColor = index.isEven ? AppTheme.tertiaryColor : AppTheme.secondaryColor;
    canvas.drawCircle(
      position,
      radius * (1 + pulse * 2.6),
      Paint()..color = glowColor.withValues(alpha: 0.34 * (1 - pulse)),
    );
    canvas.drawCircle(
      position,
      radius * (1 + pulse * 4.2),
      Paint()..color = glowColor.withValues(alpha: 0.16 * (1 - pulse)),
    );
  }

  @override
  bool shouldRepaint(covariant TasbihBeadsPainter oldDelegate) =>
      oldDelegate.beadsPerRound != beadsPerRound ||
      oldDelegate.activeCount != activeCount ||
      oldDelegate.pulse != pulse ||
      oldDelegate.inactiveColor != inactiveColor;
}
