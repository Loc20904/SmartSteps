import 'package:smartsteps/widgets/dressed_mascot.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game_guide.dart';
import '../../models/lesson_assets.dart';
import '../../models/mission.dart';
import '../../widgets/idle_motion.dart';
import 'mission_screen.dart';

class CrossingGame extends StatefulWidget {
  const CrossingGame({super.key, required this.report, required this.onClear});
  final VoidCallback onClear;
  final Report report;
  @override
  State<CrossingGame> createState() => _CrossingGameState();
}

class _CrossingGameState extends State<CrossingGame>
    with TickerProviderStateMixin {
  final round = CrossingRound();
  late final traffic = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );
  late final walk = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  bool get still => MediaQuery.disableAnimationsOf(context);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (round.step == 0) {
      if (still) {
        traffic.stop();
      } else if (!traffic.isAnimating) {
        traffic.repeat();
      }
    }
  }

  @override
  void dispose() {
    traffic.dispose();
    walk.dispose();
    super.dispose();
  }

  Future<void> choose(String action) async {
    if (round.arrived) return;
    if (!round.choose(action)) {
      widget.report(false, round.prompt);
      return;
    }
    setState(() {});
    if (round.step == 1) {
      widget.report(true, 'Mẹ đã nắm tay con.');
      if (!still) {
        await traffic.animateTo(
          1,
          duration: Duration(
            milliseconds: math.max(1400, ((1 - traffic.value) * 2500).round()),
          ),
        );
      }
      if (mounted) {
        setState(() => round.clear = true);
        widget.onClear();
      }
    } else if (round.arrived) {
      if (!still) await walk.forward();
      if (mounted) widget.report(true, 'Hai mẹ con đã đến trường an toàn!');
    } else {
      widget.report(true, 'Con quan sát rất kỹ!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = round.clear;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: AspectRatio(
            aspectRatio: 1.04,
            child: LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth, h = box.maxHeight;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _Road(traffic, still, ready)),
                    ),
                    Positioned(
                      left: w * .05,
                      top: h * .1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xff172943),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            ready
                                ? Icons.directions_walk
                                : Icons.front_hand_rounded,
                            color: ready
                                ? const Color(0xff73ffad)
                                : const Color(0xffff867c),
                            size: 32,
                            semanticLabel: ready
                                ? 'Đèn xanh cho người đi bộ'
                                : 'Đèn đỏ',
                          ),
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: walk,
                      builder: (_, child) {
                        final y = walk.value;
                        return Positioned(
                          top:
                              h * (.742 - .59 * y) +
                              math.sin(y * math.pi * 14) * 2,
                          left: w * .36,
                          child: child!,
                        );
                      },
                      child: IdleMotion(
                        active: !round.arrived,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            MascotImage(
                              LessonAssets.mascotConfident,
                              width: w * .17,
                            ),
                            if (round.step > 0)
                              CustomPaint(
                                size: Size(w * .14, w * .213),
                                painter: _Mother(walk, holding: true),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (round.step == 0)
                      Positioned(
                        right: w * .13,
                        bottom: h * .035,
                        child: IconButton(
                          tooltip: 'Nắm tay mẹ',
                          onPressed: () => choose('Nắm tay mẹ'),
                          icon: CustomPaint(
                            size: Size(w * .14, w * .213),
                            painter: _Mother(walk, holding: false),
                          ),
                        ),
                      ),
                    if (ready && round.step >= 1 && round.step <= 3)
                      Positioned(
                        bottom: h * .06,
                        left: round.step == 2 ? null : w * .09,
                        right: round.step == 2 ? w * .09 : null,
                        child: IdleMotion(
                          child: Icon(
                            round.step == 2
                                ? Icons.arrow_forward_rounded
                                : Icons.arrow_back_rounded,
                            size: 38,
                            color: const Color(0xff19659b),
                          ),
                        ),
                      ),
                    Positioned(
                      left: w * .36,
                      width: w * .28,
                      top: h * .3,
                      height: h * .42,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => choose('Qua đường'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        if (GameCaptions.show(context))
          Prompt(round.prompt)
        else
          const SizedBox(height: 14),
        if (round.step == 0)
          GameButton(
            'Nắm tay mẹ',
            Icons.family_restroom,
            () => choose('Nắm tay mẹ'),
          )
        else if (!ready)
          const Center(child: LinearProgressIndicator())
        else if (round.step < 4)
          Row(
            children: [
              Expanded(
                child: GameButton(
                  'Nhìn trái',
                  Icons.arrow_back_rounded,
                  () => choose('Nhìn trái'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GameButton(
                  'Nhìn phải',
                  Icons.arrow_forward_rounded,
                  () => choose('Nhìn phải'),
                ),
              ),
            ],
          )
        else
          GameButton(
            round.arrived ? 'Đang sang đường…' : 'Qua đường',
            Icons.directions_walk,
            round.arrived ? null : () => choose('Qua đường'),
            active: true,
          ),
      ],
    );
  }
}

class _Road extends CustomPainter {
  _Road(this.traffic, this.still, this.ready) : super(repaint: traffic);
  final Animation<double> traffic;
  final bool still, ready;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 360, size.height / 350);
    final brush = Paint();
    void rect(
      double x,
      double y,
      double w,
      double h,
      int color, [
      double radius = 0,
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(radius),
        ),
        brush..color = Color(color),
      );
    }

    void dot(double x, double y, double r, int color) =>
        canvas.drawCircle(Offset(x, y), r, brush..color = Color(color));
    rect(0, 0, 360, 350, 0xffa8df91);
    rect(122, 0, 116, 350, 0xffffe8bd);
    for (final x in [23.0, 82.0, 272.0, 337.0]) {
      rect(x - 5, 28, 10, 39, 0xff946338);
      dot(x, 28, 26, 0xff368969);
      dot(x - 6, 21, 21, 0xff5bc176);
      dot(x - 10, 15, 12, 0xff92d96c);
    }
    rect(127, 17, 106, 50, 0xffffbe68, 5);
    rect(120, 12, 120, 14, 0xffdc574a, 6);
    rect(122, 11, 116, 5, 0xffff9070, 3);
    for (final x in [134.0, 207.0]) {
      rect(x, 33, 19, 22, 0xfffff4d7, 2);
      rect(x + 3, 36, 13, 16, 0xff398fbd, 1);
      rect(x + 8, 36, 3, 16, 0xfffff4d7);
    }
    rect(163, 19, 34, 48, 0xfffdf3ce, 3);
    rect(168, 42, 24, 25, 0xff434377, 3);
    rect(179, 42, 2, 25, 0xff989cd9);
    dot(180, 23, 13, 0xffbb493b);
    dot(180, 23, 10, 0xfffff7e8);
    rect(179, 16, 2, 8, 0xff413158);
    rect(179, 22, 7, 2, 0xff413158);
    for (final x in [27.0, 61.0, 92.0, 273.0, 320.0, 342.0]) {
      final y = 305 + (x % 3) * 12;
      dot(x, y, 5, 0xfffff5d0);
      dot(x, y, 2, 0xffff9823);
    }
    rect(0, 74, 360, 206, 0xfff3d6af);
    for (double x = 0; x < 360; x += 36) {
      rect(x, 74, 2, 23, 0xffd9b894);
      rect(x, 256, 2, 24, 0xffd9b894);
    }
    rect(0, 98, 360, 158, 0xff526079);
    for (double x = 0; x < 360; x += 34) {
      if (x < 105 || x > 225) rect(x, 175, 19, 4, 0xffffdf76, 2);
    }
    for (double y = 105; y < 250; y += 19) {
      rect(139, y, 82, 11, 0xfff3f7f9, 2);
    }
    void car(double x, double y, int color) {
      rect(x, y + 3, 85, 43, 0x440b1936, 14);
      for (final dx in [14.0, 57.0]) {
        rect(x + dx, y - 3, 15, 49, 0xff25304a, 5);
      }
      rect(x, y, 85, 43, color, 13);
      rect(x + 14, y + 3, 56, 37, 0xff213754, 9);
      rect(x + 24, y + 2, 32, 39, color, 7);
      rect(x + 28, y + 5, 23, 4, 0x88ffffff, 2);
      for (final dy in [6.0, 29.0]) {
        rect(x + 77, y + dy, 6, 9, 0xfffff3bb, 3);
      }
    }

    final x = ready
        ? 25.0
        : still
        ? 78.0
        : -100 + 570 * traffic.value;
    car(x, 194, 0xffffad35);
    canvas.save();
    canvas.translate(360, 0);
    canvas.scale(-1, 1);
    car(x, 119, 0xff57c9ef);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Road old) =>
      old.ready != ready || old.still != still || old.traffic != traffic;
}

class _Mother extends CustomPainter {
  _Mother(this.walk, {required this.holding}) : super(repaint: walk);
  final bool holding;
  final Animation<double> walk;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 48, size.height / 73);
    final p = Paint();
    void dot(double x, double y, double r, int color) =>
        c.drawCircle(Offset(x, y), r, p..color = Color(color));
    void line(
      double x,
      double y,
      double a,
      double b,
      double width,
      int color,
    ) => c.drawLine(
      Offset(x, y),
      Offset(a, b),
      p
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..color = Color(color),
    );
    const hair = 0xff54354a, skin = 0xffffca90;
    final stride = math.sin(walk.value * math.pi * 14) * 4;
    c.drawOval(
      const Rect.fromLTWH(4, 65, 42, 7),
      p..color = const Color(0x33122255),
    );
    for (final side in [-1, 1]) {
      final x = 24.0 + side * 6;
      line(x, 53, x, 66 + side * stride, 6, skin);
      line(x, 67 + side * stride, x + 2, 67 + side * stride, 6, 0xff482f5d);
    }
    dot(24, 21, 19, hair);
    dot(38, 12, 9, hair);
    line(33, 35, 42, 46, 7, skin);
    line(14, 35, holding ? -10 : 6, holding ? 43 : 47, 7, skin);
    line(15, 34, holding ? 5 : 10, 40, 9, 0xff8150b8);
    line(32, 34, 38, 40, 9, 0xff8150b8);
    c.drawPath(
      Path()
        ..moveTo(16, 30)
        ..lineTo(32, 30)
        ..lineTo(40, 57)
        ..quadraticBezierTo(24, 62, 8, 57)
        ..close(),
      p..color = const Color(0xff8247ae),
    );
    line(14, 47, 34, 47, 3, 0xffffd552);
    dot(24, 21, 14, skin);
    line(11, 16, 23, 8, 7, hair);
    line(23, 8, 36, 14, 7, hair);
    dot(18, 22, 1.8, hair);
    dot(30, 22, 1.8, hair);
    dot(15, 26, 2, 0xfff38a76);
    dot(33, 26, 2, 0xfff38a76);
    c.drawArc(
      const Rect.fromLTWH(20, 23, 8, 6),
      .2,
      2.75,
      false,
      p
        ..color = const Color(0xffb14455)
        ..strokeWidth = 1.7
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_Mother old) => old.holding != holding || old.walk != walk;
}
