import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:smartsteps/theme/game_colors.dart';

class SideFireworksPainter extends CustomPainter {
  const SideFireworksPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    _paintFirework(
      canvas,
      size,
      fromLeft: true,
      delay: 0.00,
      color: GameColors.banana,
      endY: 0.28,
    );
    _paintFirework(
      canvas,
      size,
      fromLeft: false,
      delay: 0.16,
      color: GameColors.safe,
      endY: 0.24,
    );
    _paintFirework(
      canvas,
      size,
      fromLeft: true,
      delay: 0.38,
      color: GameColors.coral,
      endY: 0.44,
    );
    _paintFirework(
      canvas,
      size,
      fromLeft: false,
      delay: 0.54,
      color: GameColors.sky,
      endY: 0.42,
    );
    _paintFirework(
      canvas,
      size,
      fromLeft: true,
      delay: 0.68,
      color: GameColors.mint,
      endY: 0.18,
    );
    _paintFirework(
      canvas,
      size,
      fromLeft: false,
      delay: 0.76,
      color: GameColors.coral,
      endY: 0.20,
    );
    _paintFirework(
      canvas,
      size,
      fromLeft: true,
      delay: 0.86,
      color: GameColors.safe,
      endY: 0.56,
    );
    _paintFirework(
      canvas,
      size,
      fromLeft: false,
      delay: 0.94,
      color: GameColors.banana,
      endY: 0.58,
    );
  }

  void _paintFirework(
    Canvas canvas,
    Size size, {
    required bool fromLeft,
    required double delay,
    required Color color,
    required double endY,
  }) {
    final local = (progress + delay) % 1.0;
    final launchProgress = (local / 0.34).clamp(0.0, 1.0).toDouble();
    final burstProgress = ((local - 0.30) / 0.70).clamp(0.0, 1.0).toDouble();
    final start = Offset(
      fromLeft ? -18 : size.width + 18,
      size.height * (fromLeft ? 0.76 : 0.72),
    );
    final end = Offset(
      size.width * (fromLeft ? 0.30 : 0.70),
      size.height * endY,
    );
    final rocketPosition = Offset.lerp(
      start,
      end,
      Curves.easeOutCubic.transform(launchProgress),
    )!;

    if (local < 0.36) {
      final trailPaint = Paint()
        ..color = color.withValues(alpha: 0.48)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(start, rocketPosition, trailPaint);
      canvas.drawCircle(
        rocketPosition,
        7 + math.sin(local * math.pi * 9).abs() * 4,
        Paint()..color = Colors.white.withValues(alpha: 0.86),
      );
      canvas.drawCircle(
        rocketPosition,
        16,
        Paint()..color = color.withValues(alpha: 0.34),
      );
      return;
    }

    if (burstProgress <= 0) {
      return;
    }

    final fade = 1 - Curves.easeInCubic.transform(burstProgress);
    final radius = 24 + Curves.easeOutCubic.transform(burstProgress) * 104;
    final linePaint = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < 24; i++) {
      final angle = (math.pi * 2 / 24) * i + delay * math.pi * 2;
      final distance = radius * (0.70 + (i % 5) * 0.09);
      final particle =
          end + Offset(math.cos(angle), math.sin(angle)) * distance;
      final accent = i.isEven ? color : GameColors.banana;
      linePaint.color = accent.withValues(alpha: 0.44 * fade);
      dotPaint.color = accent.withValues(alpha: 0.90 * fade);

      canvas.drawLine(end, Offset.lerp(end, particle, 0.82)!, linePaint);
      canvas.drawCircle(particle, 4.2 + (i % 4), dotPaint);
    }

    canvas.drawCircle(
      end,
      12 + burstProgress * 16,
      Paint()..color = Colors.white.withValues(alpha: 0.70 * fade),
    );
  }

  @override
  bool shouldRepaint(covariant SideFireworksPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class CenterBurstPainter extends CustomPainter {
  const CenterBurstPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.47, size.height * 0.45);
    final shortestSide = math.min(size.width, size.height);
    final colors = <Color>[
      GameColors.banana,
      GameColors.safe,
      GameColors.sky,
      GameColors.coral,
    ];

    for (var ring = 0; ring < 3; ring++) {
      final local = (progress + ring * 0.24) % 1.0;
      final eased = Curves.easeOutCubic.transform(local);
      final fade = 1 - Curves.easeInCubic.transform(local);
      final radius = shortestSide * (0.12 + eased * (0.28 + ring * 0.035));
      final stroke = Paint()
        ..strokeWidth = 2.8 - ring * 0.35
        ..strokeCap = StrokeCap.round;
      final dot = Paint()..style = PaintingStyle.fill;

      for (var i = 0; i < 28; i++) {
        final angle =
            (math.pi * 2 / 28) * i + progress * math.pi * (1.2 + ring * 0.25);
        final outer =
            center + Offset(math.cos(angle), math.sin(angle)) * radius;
        final inner =
            center + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.54);
        final accent = colors[(i + ring) % colors.length];
        stroke.color = accent.withValues(alpha: 0.46 * fade);
        dot.color = accent.withValues(alpha: 0.88 * fade);

        canvas.drawLine(inner, outer, stroke);
        canvas.drawCircle(outer, 2.8 + (i % 4) * 0.8, dot);
      }

      canvas.drawCircle(
        center,
        radius * 0.36,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..color = Colors.white.withValues(alpha: 0.30 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CenterBurstPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class CelebrationRaysPainter extends CustomPainter {
  const CelebrationRaysPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.48, size.height * 0.53);
    final maxRadius = math.sqrt(
      size.width * size.width + size.height * size.height,
    );
    final rayPaint = Paint()..style = PaintingStyle.fill;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          maxRadius * 0.48,
          [
            GameColors.banana.withValues(alpha: 0.24),
            GameColors.safe.withValues(alpha: 0.10),
            Colors.transparent,
          ],
          [0, 0.56, 1],
        ),
    );

    for (var i = 0; i < 24; i++) {
      final angle = (math.pi * 2 / 24) * i + progress * math.pi * 0.42;
      final spread = math.pi / 30;
      final opacity = i.isEven ? 0.20 : 0.12;
      rayPaint.color = (i.isEven ? GameColors.banana : GameColors.mint)
          .withValues(alpha: opacity);

      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(angle - spread) * maxRadius,
          center.dy + math.sin(angle - spread) * maxRadius,
        )
        ..lineTo(
          center.dx + math.cos(angle + spread) * maxRadius,
          center.dy + math.sin(angle + spread) * maxRadius,
        )
        ..close();
      canvas.drawPath(path, rayPaint);
    }

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = Colors.white.withValues(alpha: 0.34);
    final ringPulse = 0.48 + progress * 0.56;
    canvas.drawCircle(center, maxRadius * 0.16 * ringPulse, ringPaint);
    canvas.drawCircle(
      center,
      maxRadius * 0.25 * ((progress + 0.42) % 1),
      ringPaint..color = GameColors.banana.withValues(alpha: 0.26),
    );
    canvas.drawCircle(
      center,
      maxRadius * 0.32 * ((progress + 0.72) % 1),
      ringPaint..color = GameColors.safe.withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(covariant CelebrationRaysPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
