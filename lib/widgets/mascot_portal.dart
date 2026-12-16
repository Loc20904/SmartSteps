import 'package:smartsteps/widgets/dressed_mascot.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:smartsteps/models/lesson_assets.dart';

enum PortalScene { welcome, retry, reward }

class MascotPortal extends StatefulWidget {
  const MascotPortal({super.key, required this.scene});
  final PortalScene scene;

  @override
  State<MascotPortal> createState() => _MascotPortalState();
}

class _MascotPortalState extends State<MascotPortal>
    with SingleTickerProviderStateMixin {
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(MascotPortal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene != widget.scene) _syncMotion();
  }

  void _syncMotion() {
    if (!MediaQuery.disableAnimationsOf(context)) {
      if (!_idle.isAnimating) _idle.repeat();
    } else {
      _idle.reset();
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.scene;
    final still = MediaQuery.disableAnimationsOf(context);
    final pose = switch (scene) {
      PortalScene.welcome => LessonAssets.mascotHappyWave,
      PortalScene.retry => LessonAssets.mascotSad,
      PortalScene.reward => LessonAssets.mascotSinging,
    };
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        duration: Duration(
          milliseconds: still
              ? 0
              : scene == PortalScene.welcome
              ? 2400
              : 1550,
        ),
        tween: Tween(begin: still ? 1 : 0, end: 1),
        child: MascotImage(
          pose,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
        builder: (context, t, cat) {
          final open = Curves.easeOutCubic.transform((t * 2).clamp(0, 1));
          final jump = math.sin(math.pi * t * 3) * (1 - t);
          final retry = scene == PortalScene.retry;
          return AnimatedBuilder(
            animation: _idle,
            child: cat,
            builder: (context, cat) {
              // Whole cycles keep the stars and mascot continuous at wraparound.
              final phase = _idle.value * 2 * math.pi;
              final bob =
                  math.sin(phase * (scene == PortalScene.reward ? 6 : 4)) *
                  open;
              return CustomPaint(
                painter: _PortalPainter(scene, t, open, phase),
                child: Stack(
                  fit: StackFit.expand,
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Center(
                      child: FractionallySizedBox(
                        widthFactor: .69,
                        heightFactor: .69,
                        child: FractionalTranslation(
                          translation: Offset(
                            retry ? jump * .09 : 0,
                            .05 +
                                (1 - open) * .2 -
                                (retry ? 0 : jump * .21) -
                                bob * .038,
                          ),
                          child: Transform.rotate(
                            angle: jump * .13 + math.sin(phase * 2) * .045,
                            child: Transform.scale(
                              scale: .3 + open * .7,
                              child: cat,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (scene == PortalScene.reward)
                      for (var i = -1; i <= 1; i++)
                        Align(
                          alignment: Alignment(i * .68, i == 0 ? -1 : -.75),
                          child: Transform.scale(
                            scale: Curves.easeOutBack.transform(
                              ((t - .18 * (i + 1)) * 3).clamp(0, 1),
                            ),
                            child: FractionallySizedBox(
                              widthFactor: i == 0 ? .25 : .19,
                              child: Image.asset(
                                LessonAssets.rewardStar,
                                excludeFromSemantics: true,
                              ),
                            ),
                          ),
                        ),
                    if (retry)
                      Align(
                        alignment: const Alignment(.76, -.64),
                        child: Transform.scale(
                          scale: Curves.easeOutBack.transform(
                            ((t - .36) * 3).clamp(0, 1),
                          ),
                          child: const CircleAvatar(
                            radius: 28,
                            backgroundColor: Color(0xffffda57),
                            child: Icon(
                              Icons.lightbulb_rounded,
                              size: 36,
                              color: Color(0xff764006),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _PortalPainter extends CustomPainter {
  const _PortalPainter(this.scene, this.t, this.open, this.phase);
  final PortalScene scene;
  final double t, open, phase;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final unit = size.shortestSide;
    final r = unit * (.1 + .28 * open);
    final bounds = Rect.fromCircle(center: c, radius: r);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xffffe790)
      ..strokeWidth = unit * .012;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: scene == PortalScene.retry
              ? const [Color(0xffffffff), Color(0xffffdfa4)]
              : const [Color(0xfff5ffff), Color(0xff76edf6), Color(0xff398ad4)],
        ).createShader(bounds),
    );
    canvas.drawCircle(
      c,
      r,
      ring
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
        ..strokeWidth = unit * .045,
    );
    canvas.drawCircle(
      c,
      r,
      ring
        ..maskFilter = null
        ..strokeWidth = unit * .014,
    );
    canvas.drawArc(
      bounds.inflate(unit * .029),
      t * math.pi * 2 + .22 + phase,
      math.pi * 1.65,
      false,
      ring..strokeWidth = unit * .004,
    );
    final paint = Paint();
    for (var i = 0; i < 22; i++) {
      final angle =
          i * 2.4 -
          phase +
          (1 - t) * (scene == PortalScene.welcome ? 2.6 : .48);
      final distance =
          r + unit * (.02 + (i % 4) * .027 + .065 * math.sin(t * math.pi));
      final point = c + Offset.fromDirection(angle, distance);
      paint.color = i.isEven ? const Color(0xffffd449) : Colors.white;
      final a =
          unit *
          (.009 + .021 * (.5 + .5 * math.sin(i * 5 + t * 9 + phase * 5))) *
          open;
      if (scene == PortalScene.reward && i % 3 == 0) {
        canvas.save();
        canvas.translate(point.dx, point.dy);
        canvas.rotate(angle + t * 6);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: a, height: a * 2),
          paint..color = const Color(0xffed7091),
        );
        canvas.restore();
      } else {
        canvas.drawPath(
          Path()
            ..moveTo(point.dx, point.dy - a)
            ..relativeLineTo(a * .28, a * .72)
            ..relativeLineTo(a * .72, a * .28)
            ..relativeLineTo(-a * .72, a * .28)
            ..relativeLineTo(-a * .28, a * .72)
            ..relativeLineTo(-a * .28, -a * .72)
            ..relativeLineTo(-a * .72, -a * .28)
            ..relativeLineTo(a * .72, -a * .28)
            ..close(),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PortalPainter old) =>
      old.phase != phase || old.t != t || old.scene != scene;
}
