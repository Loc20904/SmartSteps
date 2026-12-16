import 'package:smartsteps/widgets/dressed_mascot.dart';
import '../../widgets/miu_companion.dart';
import 'package:flutter/material.dart';
import 'game_guide.dart';
import '../../models/mission.dart';
import '../../models/lesson_assets.dart';
import '../../widgets/idle_motion.dart';
import 'mission_screen.dart';
import 'picture_play.dart';

class ConversationGame extends StatefulWidget {
  const ConversationGame({super.key, required this.game, required this.report});
  final Mission game;
  final Report report;
  @override
  State<ConversationGame> createState() => _ConversationGameState();
}

class _ConversationGameState extends State<ConversationGame> {
  late final scenes = decisions[widget.game]!;
  late final options = [
    for (final scene in scenes) [scene.safe, scene.other]..shuffle(),
  ];
  int step = 0;
  bool wrong = false;
  int attempts = 0;
  static const illustrations = {
    Mission.stranger: [
      (Picture.back, Picture.approach),
      (Picture.stop, Picture.agree),
      (Picture.teacher, Picture.driver),
    ],
    Mission.market: [
      (Picture.stay, Picture.exit),
      (Picture.staff, Picture.customer),
      (Picture.ask, Picture.search),
    ],
    Mission.pond: [
      (Picture.stop, Picture.chase),
      (Picture.grass, Picture.edge),
      (Picture.adult, Picture.reach),
    ],
  };
  bool leaving = false;
  Future<void> choose(String action) async {
    if (leaving) return;
    final scene = scenes[step];
    if (action != scene.safe) {
      setState(() {
        wrong = true;
        attempts++;
      });
      widget.report(false, scene.hint);
      return;
    }
    final last = step == scenes.length - 1;
    setState(() {
      wrong = false;
      if (last) {
        leaving = true;
      } else {
        step++;
      }
    });
    if (last) {
      if (!MediaQuery.disableAnimationsOf(context)) {
        await Future<void>.delayed(const Duration(milliseconds: 700));
      }
      if (mounted) {
        widget.report(true, 'Giỏi lắm! ${widget.game.action} là cách an toàn.');
      }
    } else {
      widget.report(true, scene.safe);
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final market = game == Mission.market;
    final pair = illustrations[game]?[step];
    final duration = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 560,
    );
    final image = switch (game) {
      Mission.stranger =>
        'assets/images/flashCard/Safety_stranger/step-one.webp',
      Mission.market =>
        step == 2
            ? 'assets/images/supermarket-staff.webp'
            : 'assets/images/supermarket-run.webp',
      Mission.pond => 'assets/images/pond-scene.webp',
      _ => LessonAssets.livingRoom,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: MediaQuery.sizeOf(context).height < 690 ? 1.68 : 1.32,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: duration,
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.expand,
                    children: [...previous, ?current],
                  ),
                  child: Image.asset(
                    image,
                    key: ValueKey(image),
                    fit: BoxFit.cover,
                    alignment: market
                        ? Alignment(0, step == 2 ? -0.42 : -0.26)
                        : Alignment.center,
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x10000000), Color(0x60052d53)],
                    ),
                  ),
                ),
                if (MiuStage.of(context)?.cue == null)
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: IdleMotion(
                      child: CircleAvatar(
                        radius: 32,
                        backgroundColor: const Color(0xfffff4cd),
                        child: MascotImage(
                          wrong
                              ? LessonAssets.mascotSad
                              : leaving
                              ? LessonAssets.mascotSinging
                              : LessonAssets.mascotConfident,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (pair == null || GameCaptions.show(context))
          Prompt(scenes[step].prompt)
        else
          const SizedBox(height: 18),
        if (pair != null)
          SizedBox(
            height: !GameCaptions.show(context)
                ? (MediaQuery.sizeOf(context).width / 2 - 22).clamp(
                    128.0,
                    238.0,
                  )
                : (MediaQuery.sizeOf(context).height * .29).clamp(165.0, 265.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final option in options[step])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Builder(
                        builder: (_) {
                          final safe = option == scenes[step].safe;
                          return PictureTile(
                            key: ValueKey(option),
                            image: (safe ? pair.$1 : pair.$2).show(),
                            label: option,
                            photo: true,
                            hint: wrong && safe,
                            wrong: wrong && !safe,
                            attempt: attempts,
                            marked: leaving && safe,
                            onTap: leaving ? null : () => choose(option),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          )
        else
          for (final option in options[step])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GameButton(
                option,
                Icons.chat_bubble_outline_rounded,
                leaving ? null : () => choose(option),
              ),
            ),
      ],
    );
  }
}
