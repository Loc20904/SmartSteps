import '../../models/lesson_assets.dart';
import '../app_feedback_dialog.dart';
import 'package:smartsteps/widgets/dressed_mascot.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartsteps/models/island_catalog.dart';
import 'package:smartsteps/screens/lesson/fireworks.dart';
import 'package:smartsteps/widgets/game_feedback.dart';
import 'package:smartsteps/widgets/duo_components.dart';

class IslandCompletionDialog extends StatefulWidget {
  const IslandCompletionDialog({
    super.key,
    required this.completedIsland,
    required this.completedCount,
    this.nextIsland,
    required this.allLessonsCompleted,
    required this.onExploreNext,
    required this.onBackHome,
  });

  final IslandCatalogEntry completedIsland;
  final int completedCount;
  final IslandCatalogEntry? nextIsland;
  final bool allLessonsCompleted;
  final VoidCallback onExploreNext;
  final VoidCallback onBackHome;

  @override
  State<IslandCompletionDialog> createState() => _IslandCompletionDialogState();
}

class _IslandCompletionDialogState extends State<IslandCompletionDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final next = widget.allLessonsCompleted ? null : widget.nextIsland;
    final still = MediaQuery.disableAnimationsOf(context);
    final island = widget.completedIsland;
    return Material(
      color: const Color(0xff111346),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -.25),
                radius: .98,
                colors: [
                  Color(0xff3fc9f8),
                  Color(0xff3555bc),
                  Color(0xff201653),
                  Color(0xff111346),
                ],
              ),
            ),
          ),
          RepaintBoundary(
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, _) => CustomPaint(
                  painter: SideFireworksPainter(_controller.value),
                ),
              ),
            ),
          ),
          const ConfettiShower(),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xe0111346),
                  Color(0xbc111346),
                  Color(0x00111346),
                  Color(0x00111346),
                  Color(0xb0111346),
                ],
                stops: [0, .14, .26, .61, .76],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final height = math.max(480.0, box.maxHeight);
                    return SingleChildScrollView(
                      child: SizedBox(
                        height: height,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                          child: Column(
                            children: [
                              const Spacer(),
                              _headline(
                                widget.allLessonsCompleted
                                    ? 'Hoàn thành mọi đảo!'
                                    : 'Bé đã chinh phục',
                                24,
                                Colors.white,
                              ),
                              _headline(
                                island.name,
                                38,
                                const Color(0xffffdf55),
                              ),
                              Expanded(
                                flex: 14,
                                child: FittedBox(
                                  child: SizedBox.square(
                                    dimension: 340,
                                    child: _Trophy(
                                      clock: _controller,
                                      still: still,
                                      count: widget.completedCount,
                                    ),
                                  ),
                                ),
                              ),
                              if (next != null) ...[
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.lock_open_rounded,
                                      color: Color(0xff82ffe0),
                                      size: 20,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Đã mở khóa',
                                      style: TextStyle(
                                        color: Color(0xff82ffe0),
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                _headline(next.name, 28, Colors.white),
                                const SizedBox(height: 14),
                              ],
                              SizedBox(
                                width: double.infinity,
                                child: DuoPrimaryButton(
                                  label: next == null
                                      ? 'Về trang chủ'
                                      : 'Khám phá ngay',
                                  icon: next == null
                                      ? Icons.home_rounded
                                      : Icons.rocket_launch_rounded,
                                  onPressed: next == null
                                      ? widget.onBackHome
                                      : widget.onExploreNext,
                                ),
                              ),
                              if (next != null)
                                TextButton.icon(
                                  onPressed: widget.onBackHome,
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.home_rounded),
                                  label: const Text('Về trang chủ'),
                                ),
                              const Spacer(),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 6,
            child: SafeArea(
              child: IconButton(
                tooltip: 'Hộp thư của Miu dành cho bố mẹ',
                color: Colors.white,
                icon: const Icon(Icons.mail_outline_rounded),
                onPressed: () => openMailbox(context, 'island'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headline(String text, double size, Color color) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      style: TextStyle(
        fontWeight: FontWeight.w900,
        fontSize: size,
        color: color,
        shadows: const [Shadow(offset: Offset(0, 3), color: Color(0xff211655))],
      ),
    ),
  );
}

class _Trophy extends StatelessWidget {
  const _Trophy({
    required this.clock,
    required this.still,
    required this.count,
  });
  final Animation<double> clock;
  final bool still;
  final int count;

  @override
  Widget build(BuildContext context) {
    final item = MascotScope.wearing(context);
    final headwear = item == 'cap' || item == 'crown';
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: still ? 0 : 1550),
      tween: Tween(begin: 0, end: 1),
      builder: (_, t, child) {
        double pop(double start) =>
            Curves.easeOutBack.transform(((t - start) / .36).clamp(0.0, 1.0));
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(scale: pop(0), child: child),
            for (var i = 0; i < 3; i++)
              Positioned(
                left: 34 + i * 91,
                top: i == 1 ? (headwear ? -12 : 0) : 39,
                child: Transform.scale(
                  scale: pop(.26 + i * .18) * (i == 1 ? 1.22 : 1),
                  child: const Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 90,
                        color: Color(0xffbe570a),
                        shadows: [
                          Shadow(color: Color(0xffffbd22), blurRadius: 16),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Icon(
                          Icons.star_rounded,
                          size: 87,
                          color: Color(0xfffff3a4),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Icon(
                          Icons.star_rounded,
                          size: 71,
                          color: Color(0xffffc400),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
      child: AnimatedBuilder(
        animation: clock,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, 6 * math.sin(clock.value * math.pi * 4)),
          child: child,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: item == 'bow'
                  ? 55
                  : headwear
                  ? 71
                  : 61,
              width: 196,
              height: item.isEmpty ? 196 : 184,
              child: MascotImage(LessonAssets.mascot, fit: BoxFit.contain),
            ),
            const Positioned.fill(child: CustomPaint(painter: _CupPainter())),
            Positioned(
              top: 217,
              child: Semantics(
                label: 'Hoàn thành $count bài',
                excludeSemantics: true,
                child: Text(
                  '$count/$count',
                  style: const TextStyle(
                    color: Color(0xff823709),
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Fixed 340-unit artboard scaled with the mascot and stars.
class _CupPainter extends CustomPainter {
  const _CupPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xffef7900),
          Color(0xfffff49a),
          Color(0xffffc317),
          Color(0xffffe568),
          Color(0xffe87700),
        ],
      ).createShader(const Rect.fromLTRB(68, 0, 272, 340));
    final bronze = Paint()..color = const Color(0xffad4609);
    void cast(Path path) {
      canvas.drawPath(path.shift(const Offset(0, 5)), bronze);
      canvas.drawPath(path, gold);
    }

    void bar(double x, double y, double w, double h) => cast(
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          const Radius.circular(8),
        ),
      ),
    );
    for (final x in [98.0, 242.0]) {
      final ring = Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(
          Rect.fromCenter(center: Offset(x, 233), width: 98, height: 60),
        )
        ..addOval(
          Rect.fromCenter(center: Offset(x, 233), width: 72, height: 37),
        );
      cast(ring);
    }
    bar(154, 264, 32, 45);
    bar(119, 297, 102, 14);
    bar(105, 308, 130, 15);
    cast(
      Path()
        ..moveTo(84, 203)
        ..cubicTo(91, 308, 249, 308, 256, 203)
        ..close(),
    );
    bar(76, 193, 188, 17);
    canvas.drawLine(
      const Offset(86, 196),
      const Offset(249, 196),
      Paint()
        ..color = const Color(0xfffffbd2)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CupPainter oldDelegate) => false;
}
