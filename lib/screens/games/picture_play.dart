import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game_guide.dart';
import '../../widgets/idle_motion.dart';
import '../../widgets/smartsteps_press_effect.dart';

/// Each sheet is a four-by-four grid in reading order.
enum Picture {
  marble,
  battery,
  bear,
  ball,
  socket,
  strip,
  cable,
  book,
  pillow,
  kettle,
  tea,
  soup,
  shirt,
  toys,
  adult,
  robot,
  back,
  approach,
  stop,
  agree,
  teacher,
  driver,
  stay,
  exit,
  staff,
  customer,
  ask,
  search,
  chase,
  grass,
  edge,
  reach;

  Widget show() {
    final cell = index % 16;
    return FittedBox(
      fit: BoxFit.contain,
      child: ClipRect(
        child: Align(
          widthFactor: .245,
          heightFactor: .245,
          alignment: FractionalOffset(
            (cell % 4 * .25 + .0025) / .755,
            (cell ~/ 4 * .25 + .0025) / .755,
          ),
          child: Image.asset(
            index < 16
                ? 'assets/images/objects.webp'
                : 'assets/images/actions.webp',
            width: 1024,
            height: 1024,
          ),
        ),
      ),
    );
  }
}

class PictureTile extends StatelessWidget {
  const PictureTile({
    super.key,
    required this.image,
    required this.label,
    this.onTap,
    this.focus = false,
    this.hint = false,
    this.marked = false,
    this.wrong = false,
    this.attempt = 0,
    this.photo = false,
    this.tapSound = false,
  });
  final Widget image;
  final String label;
  final VoidCallback? onTap;
  final bool focus, hint, marked, wrong, photo, tapSound;
  final int attempt;

  @override
  Widget build(BuildContext context) {
    final color = marked
        ? const Color(0xff008764)
        : wrong
        ? const Color(0xffeb7843)
        : focus || hint
        ? const Color(0xffffb51a)
        : Colors.white;
    return SmartStepsPressEffect(
      enabled: onTap != null,
      playSound: tapSound,
      hoverBorderRadius: 22,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          key: ValueKey((wrong ? attempt : 0, marked)),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 420,
          ),
          builder: (_, t, child) => Transform.translate(
            offset: Offset(
              wrong ? math.sin(t * math.pi * 6) * (1 - t) * 10 : 0,
              0,
            ),
            child: child,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: color, width: 4),
              boxShadow: [
                BoxShadow(
                  color: focus || hint
                      ? const Color(0x66f9b21c)
                      : const Color(0x26095870),
                  offset: const Offset(0, 4),
                  blurRadius: focus || hint ? 12 : 4,
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Column(
                  children: [
                    Expanded(
                      child: SizedBox.expand(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: image,
                        ),
                      ),
                    ),
                    if (!GameCaptions.show(context))
                      Semantics(label: label, child: const SizedBox.shrink())
                    else
                      Padding(
                        padding: const EdgeInsets.fromLTRB(5, 2, 5, 3),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: photo ? 16 : 14,
                            height: 1.1,
                            color: const Color(0xff163651),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                if (marked || wrong || focus || hint)
                  Positioned(
                    top: 3,
                    right: 3,
                    child: IdleMotion(
                      active: hint,
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor: color,
                        child: Icon(
                          marked
                              ? Icons.check_rounded
                              : wrong
                              ? Icons.replay_rounded
                              : hint
                              ? Icons.touch_app_rounded
                              : Icons.arrow_downward_rounded,
                          color: marked || wrong
                              ? Colors.white
                              : const Color(0xff173455),
                        ),
                      ),
                    ),
                  ),
                if (marked) const Burst(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Burst extends StatelessWidget {
  const Burst({super.key});
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 720),
        builder: (_, t, _) => t == 1
            ? const SizedBox.shrink()
            : CustomPaint(painter: _Sparkles(t)),
      ),
    );
  }
}

class _Sparkles extends CustomPainter {
  const _Sparkles(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = Curves.easeOut.transform(t) * .48;
    final paint = Paint();
    for (int i = 0; i < 14; i++) {
      final angle = math.pi * i / 7;
      final p =
          center +
          Offset(
            math.cos(angle) * size.width * r,
            math.sin(angle) * size.height * r,
          );
      paint.color = [
        Colors.amber,
        Colors.tealAccent,
        Colors.orangeAccent,
        Colors.pinkAccent,
      ][i % 4].withValues(alpha: 1 - t * t);
      final radius =
          (size.shortestSide * .095).clamp(5, 16) * math.sin(math.pi * t);
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - radius)
          ..lineTo(p.dx + radius * .45, p.dy)
          ..lineTo(p.dx, p.dy + radius)
          ..lineTo(p.dx - radius * .45, p.dy)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Sparkles old) => old.t != t;
}
