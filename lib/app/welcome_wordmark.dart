import 'package:flutter/material.dart';

class WelcomeWordmark extends StatefulWidget {
  const WelcomeWordmark({super.key});

  @override
  State<WelcomeWordmark> createState() => _WelcomeWordmarkState();
}

class _WelcomeWordmarkState extends State<WelcomeWordmark>
    with SingleTickerProviderStateMixin {
  late final _shine = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shine.reset();
    } else if (!_shine.isAnimating) {
      _shine.repeat();
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 62,
      height: 1.15,
      letterSpacing: -2,
      fontWeight: FontWeight.w900,
    );
    const ink = Color(0xff112f59);
    return RepaintBoundary(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: -.32,
              child: const Icon(
                Icons.pets_rounded,
                size: 48,
                color: Color(0xffffda43),
                shadows: [Shadow(color: ink, offset: Offset(0, 4))],
              ),
            ),
            const SizedBox(width: 10),
            Stack(
              children: [
                ExcludeSemantics(
                  child: Text(
                    'SmartSteps',
                    style: style.copyWith(
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeJoin = StrokeJoin.round
                        ..strokeWidth = 8
                        ..color = ink,
                      shadows: const [Shadow(color: ink, offset: Offset(0, 5))],
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _shine,
                  child: Text(
                    'SmartSteps',
                    style: style.copyWith(color: Colors.white),
                  ),
                  builder: (context, child) {
                    final x = (_shine.value * 3).clamp(0.0, 1.0) * 2.8 - 1.4;
                    return ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (bounds) => LinearGradient(
                        begin: Alignment(x - .3, -.2),
                        end: Alignment(x + .3, .2),
                        colors: const [
                          Color(0xffffd436),
                          Color(0xfffffbe0),
                          Color(0xffffd436),
                        ],
                      ).createShader(bounds),
                      child: child,
                    );
                  },
                ),
              ],
            ),
            const SizedBox(width: 5),
          ],
        ),
      ),
    );
  }
}
