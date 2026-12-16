import 'package:flutter/material.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/widgets/mascot_portal.dart';
import 'package:smartsteps/app/welcome_wordmark.dart';

class MagicIntro extends StatelessWidget {
  const MagicIntro({super.key, required this.onEnter});
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: const Color(0xff103657),
      body: InkWell(
        key: const ValueKey('start-learning'),
        onTap: onEnter,
        hoverColor: Colors.transparent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? 1 : 1.17, end: 1),
              duration: const Duration(milliseconds: 2400),
              curve: Curves.easeOutCubic,
              child: Image.asset(
                LessonAssets.rootMapBackground,
                fit: BoxFit.cover,
              ),
              builder: (_, scale, child) =>
                  Transform.scale(scale: scale, child: child),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xf2112757),
                    Color(0x40254475),
                    Color(0x22164c77),
                    Color(0xff103456),
                  ],
                  stops: [0, .39, .57, 1],
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, box) {
                  final wide =
                      box.maxWidth > 600 && box.maxWidth > box.maxHeight;
                  final size = (wide ? box.maxWidth * .43 : box.maxWidth * .94)
                      .clamp(
                        0.0,
                        (box.maxHeight * (wide ? .88 : .53)).clamp(
                          200.0,
                          440.0,
                        ),
                      );
                  final hero = SizedBox.square(
                    dimension: size,
                    child: const MascotPortal(scene: PortalScene.welcome),
                  );
                  const title = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      WelcomeWordmark(),
                      SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Thế giới kỳ diệu',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(
                                offset: Offset(0, 3),
                                color: Color(0xff173659),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                  const actions = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.touch_app_rounded,
                              size: 31,
                              color: Color(0xffffdb54),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Chạm bất kỳ để bắt đầu',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Color(0xff102b4c),
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Hồ sơ và tiến độ chỉ lưu trên thiết bị này.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(color: Colors.black87, blurRadius: 5),
                          ],
                        ),
                      ),
                    ],
                  );
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      child: wide
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                hero,
                                Flexible(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      title,
                                      const SizedBox(height: 32),
                                      actions,
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: (box.maxHeight - 40).clamp(
                                  0,
                                  double.infinity,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [title, hero, actions],
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
