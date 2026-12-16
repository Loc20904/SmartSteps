import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Keep the game mounted across attempts. Only the paint layer animates.
class GameFeedback extends StatelessWidget {
  const GameFeedback({
    super.key,
    required this.child,
    this.won = false,
    this.retry = false,
    this.attempt = 0,
  });
  final Widget child;
  final bool won, retry;
  final int attempt;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      if (won)
        const ConfettiShower()
      else if (retry)
        RetryGlow(key: ValueKey(attempt)),
    ],
  );
}

class RetryGlow extends StatelessWidget {
  const RetryGlow({super.key, this.hold = false});
  final bool hold;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          duration: Duration(milliseconds: still ? 0 : 1250),
          tween: Tween(begin: 0, end: 1),
          builder: (_, t, _) {
            final rest = hold ? 0.44 : 0.0;
            final intensity = still
                ? 0.55
                : t < .16
                ? Curves.easeOut.transform(t / .16)
                : rest + (1 - rest) * Curves.easeInOut.transform((1 - t) / .84);
            if (intensity == 0) return const SizedBox.shrink();
            return CustomPaint(painter: _EdgePainter(intensity));
          },
        ),
      ),
    );
  }
}

class _EdgePainter extends CustomPainter {
  const _EdgePainter(this.intensity);
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final depth = (size.shortestSide * .085).clamp(16.0, 45.0);
    final red = const Color(0xffff3737).withValues(alpha: intensity);
    final paint = Paint();
    // Paint just the four edges, leaving the pictures untouched.
    for (var side = 0; side < 4; side++) {
      final width = side.isEven ? size.width : size.height;
      final strip = Rect.fromLTWH(0, 0, width, depth);
      paint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          red,
          red.withValues(alpha: .44 * intensity),
          red.withValues(alpha: 0),
        ],
        stops: const [0, .12, 1],
      ).createShader(strip);
      canvas.drawRect(strip, paint);
      canvas.translate(width, 0);
      canvas.rotate(math.pi / 2);
    }
  }

  @override
  bool shouldRepaint(_EdgePainter old) => old.intensity != intensity;
}

class ConfettiShower extends StatefulWidget {
  const ConfettiShower({super.key});
  @override
  State<ConfettiShower> createState() => _ConfettiShowerState();
}

class _ConfettiShowerState extends State<ConfettiShower>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      clock.stop();
      clock.value = .32;
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: ClipRect(child: CustomPaint(painter: _PaperPainter(clock))),
    ),
  );
}

class _PaperPainter extends CustomPainter {
  _PaperPainter(this.clock) : super(repaint: clock);
  final Animation<double> clock;
  static const colors = [
    Color(0xffffcb22),
    Color(0xffff598b),
    Color(0xff39eec1),
    Color(0xff58c6ff),
    Color(0xffad79ff),
    Color(0xffff813d),
  ];
  static final star = Path()
    ..moveTo(0, -1)
    ..lineTo(.32, -.32)
    ..lineTo(1, -.23)
    ..lineTo(.48, .25)
    ..lineTo(.62, .98)
    ..lineTo(0, .62)
    ..lineTo(-.62, .98)
    ..lineTo(-.48, .25)
    ..lineTo(-1, -.23)
    ..lineTo(-.32, -.32)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final paint = Paint();
    final scale = (size.shortestSide / 380).clamp(.8, 1.55);
    // Deterministic spreads keep the same paper trajectories after rebuilds.
    final count = size.width > 640 ? 204 : 156;
    for (var i = 0; i < count; i++) {
      final a = (i * .618034) % 1, b = (i * .414214) % 1;
      final side = i.isEven ? 1 : -1;
      final phase = i * 2.39;
      final double x, y, spin, fade;
      if (i < count * 2 ~/ 3) {
        // Stagger the two launchers. Gravity takes over as the paper slows.
        final u = (t - .055 * b - (side < 0 ? 0.045 : 0)) / .68;
        if (u <= 0 || u >= 1) continue;
        final reach = (.07 + .62 * a) * (1 - math.pow(1 - u, 3));
        x = (side > 0 ? reach : 1 - reach) + .021 * math.sin(phase + u * 15);
        y = .66 - (2.9 + 1.35 * b) * u + 4.8 * u * u;
        spin = u * 11;
        fade = math.min(1.0, (1 - u) * 5);
      } else {
        // A slower, continuous shower fills the gap between bursts.
        final u = (t + a) % 1;
        x = b + .044 * math.sin(phase + u * 10);
        y = u * 1.1 - .05;
        spin = u * 9;
        fade = math.min(1.0, (1 - u) * 7);
      }
      if (y < -.04 || y > 1.04) continue;
      final edge = math.min(x, 1 - x);
      final clear = (1 - (edge - .035) * 9).clamp(0.0, 1.0);
      final top = (1 - (y - .09) * 6).clamp(0.0, 1.0);
      final sides =
          (1 - (edge - .12) * 8).clamp(0.0, 1.0) *
          (1 - (y - .36) * 10).clamp(0.0, 1.0);
      final opacity = fade * math.max(sides, math.max(clear, top));
      if (opacity < .04) continue;
      paint.color = colors[i % colors.length].withValues(alpha: opacity);
      final r = scale * (4.2 + 4 * b);
      canvas.save();
      canvas.translate(size.width * x, size.height * y);
      canvas.rotate(phase + spin);
      canvas.scale(r, r * (.35 + .65 * math.cos(phase + spin * 1.7).abs()));
      if (i % 7 == 0) {
        canvas.drawPath(star, paint);
      } else if (i % 5 == 0) {
        canvas.drawCircle(Offset.zero, .63, paint);
      } else {
        canvas.drawRect(const Rect.fromLTWH(-1, -.46, 2, .92), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.clock != clock;
}
