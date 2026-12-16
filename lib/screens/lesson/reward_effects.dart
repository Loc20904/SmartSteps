import 'package:smartsteps/widgets/game_feedback.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/widgets/mascot_portal.dart';

class FeedbackStage extends StatelessWidget {
  const FeedbackStage({
    super.key,
    required this.scene,
    required this.title,
    required this.body,
    required this.actions,
  });
  final PortalScene scene;
  final String title, body;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final success = scene == PortalScene.reward;
    return ColoredBox(
      color: const Color(0xff163554),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            success
                ? LessonAssets.rewardBackground
                : LessonAssets.falseBackground,
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: success
                    ? const [
                        Color(0x69352181),
                        Color(0xf4212460),
                        Color(0xff141c49),
                      ]
                    : const [
                        Color(0x33693223),
                        Color(0xf415495b),
                        Color(0xff123647),
                      ],
                stops: const [0, .48, 1],
              ),
            ),
          ),
          if (success) const ConfettiShower() else const RetryGlow(hold: true),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final wide =
                    box.maxWidth >= 640 && box.maxWidth > box.maxHeight;
                final size = (wide ? box.maxWidth * .4 : box.maxHeight * .38)
                    .clamp(148.0, wide ? 390.0 : 320.0);
                final hero = SizedBox.square(
                  dimension: size,
                  child: MascotPortal(scene: scene),
                );
                final content = ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 410),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(blurRadius: 6, color: Colors.black54),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(blurRadius: 5, color: Colors.black54),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      actions,
                    ],
                  ),
                );
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
                    child: wide
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              hero,
                              const SizedBox(width: 18),
                              Flexible(child: content),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              hero,
                              const SizedBox(height: 12),
                              content,
                            ],
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
