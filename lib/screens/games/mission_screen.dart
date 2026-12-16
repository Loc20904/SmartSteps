import '../../widgets/idle_motion.dart';
import '../../models/lesson_assets.dart';
import 'package:smartsteps/widgets/miu_companion.dart';
import 'package:smartsteps/widgets/game_feedback.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game_guide.dart';
import '../../widgets/dressed_mascot.dart';
import '../../models/mission.dart';
import '../../services/app_audio_controller.dart';
import '../../widgets/duo_components.dart';

import '../../widgets/smartsteps_press_effect.dart';
import '../lesson/lesson_exit_button.dart';
import 'crossing.dart';
import 'picture_play.dart';
import 'discover.dart';
import 'conversation.dart';

typedef Report = void Function(bool success, String message);

class MissionScreen extends StatefulWidget {
  const MissionScreen({
    super.key,
    required this.game,
    required this.onBack,
    this.onWin,
  });
  final Mission game;
  final VoidCallback onBack;
  final VoidCallback? onWin;
  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen>
    with GameGuide<MissionScreen> {
  @override
  void initState() {
    super.initState();
    guide(Guide.step(widget.game, 0));
  }

  int count = 0;
  int round = 0;
  int attempt = 0;
  String? feedback;
  bool good = false;
  Timer? timer;
  bool get done => count == total;
  int get total => switch (widget.game) {
    Mission.crossing => CrossingRound.steps.length,
    Mission.tidy => 4,
    Mission.robot || Mission.heat => 3,
    _ => decisions[widget.game]!.length,
  };
  void report(bool success, String message) {
    if (done) return;
    timer?.cancel();
    setState(() {
      if (!success) attempt++;
      good = success;
      feedback = message;
      if (success) count++;
    });
    final audio = SmartStepsAudioScope.maybeOf(context);
    audio?.playGameCue(success, complete: done);
    if (done) {
      guide(widget.onWin == null ? Guide.done : Guide.reward);
    } else if (success &&
        widget.game != Mission.robot &&
        widget.game != Mission.heat &&
        widget.game != Mission.tidy) {
      guide(Guide.step(widget.game, count));
    }
    if (!done) {
      timer = Timer(Duration(milliseconds: success ? 850 : 2100), () {
        if (mounted) setState(() => feedback = null);
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final board = switch (game) {
      Mission.crossing => CrossingGame(
        report: report,
        onClear: () => guide(Guide.left),
      ),
      Mission.tidy ||
      Mission.robot ||
      Mission.heat => DiscoveryGame(game: game, report: report),
      _ => ConversationGame(game: game, report: report),
    };
    final screen = Scaffold(
      backgroundColor: const Color(0xffdcf6fa),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 800;
            final pictures =
                game == Mission.robot ||
                game == Mission.heat ||
                game == Mission.tidy;
            final width = wide && pictures && !done
                ? math.min(box.maxWidth, game == Mission.tidy ? 940.0 : 850.0)
                : math.min(
                    520.0,
                    math.min(
                      box.maxWidth,
                      math.max(340.0, box.maxHeight * (wide ? .77 : .62)),
                    ),
                  );
            return SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: width,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            LessonExitButton(onPressed: widget.onBack),
                            const SizedBox(width: 10),
                            Expanded(
                              child: MiuSlot(
                                game: true,
                                size: 60,
                                child: Text(
                                  game.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    height: 1.1,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xff13375b),
                                  ),
                                ),
                              ),
                            ),
                            replayButton(),
                            const SizedBox(width: 6),
                            Text(
                              '$count/$total',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: Color(0xff086858),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (int i = 0; i < total; i++)
                              Expanded(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 240),
                                  height: 9,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: i < count
                                        ? const Color(0xff15b995)
                                        : const Color(0xffc8e0eb),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (done) ...[
                          const SizedBox(height: 20),
                          Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                IdleMotion(
                                  child: MascotImage(
                                    LessonAssets.mascotSinging,
                                    width: width * .53,
                                    height: width * .53,
                                  ),
                                ),
                                const Positioned.fill(child: Burst()),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            captions ? feedback! : "Giỏi lắm!",
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          DuoPrimaryButton(
                            label: widget.onWin == null
                                ? 'Về Luyện tập'
                                : 'Nhận thưởng',
                            icon: Icons.stars_rounded,
                            onPressed: widget.onWin ?? widget.onBack,
                          ),
                          if (widget.onWin == null)
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xff124372),
                              ),
                              onPressed: () => setState(() {
                                round++;
                                resetReminder();
                                guide(Guide.step(widget.game, 0));
                                count = 0;
                                feedback = null;
                              }),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Chơi lại'),
                            ),
                        ] else ...[
                          Stack(
                            children: [
                              GameCaptions(
                                visible: captions,
                                child: KeyedSubtree(
                                  key: ValueKey(round),
                                  child: board,
                                ),
                              ),
                              if (feedback != null && good)
                                Positioned.fill(
                                  child: Burst(key: ValueKey(count)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Semantics(
                            liveRegion: true,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 160),
                              child:
                                  !captions ||
                                      feedback == null ||
                                      good ||
                                      game == Mission.tidy ||
                                      game == Mission.heat ||
                                      game == Mission.robot
                                  ? const SizedBox.shrink()
                                  : Container(
                                      key: ValueKey(feedback),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: good
                                            ? const Color(0xffd4f7ed)
                                            : const Color(0xffffe6cf),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            good
                                                ? Icons.check_circle
                                                : Icons.lightbulb,
                                            color: good
                                                ? Colors.teal
                                                : Colors.deepOrange,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              feedback!,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    return GameFeedback(
      won: done,
      retry: feedback != null && !good,
      attempt: attempt,
      child: Listener(
        onPointerDown: done ? null : (_) => noteActivity(),
        child: screen,
      ),
    );
  }
}

class Prompt extends StatelessWidget {
  const Prompt(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xff123353),
          fontSize: 19,
          height: 1.22,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
  );
}

class GameButton extends StatelessWidget {
  const GameButton(
    this.label,
    this.icon,
    this.onTap, {
    super.key,
    this.active = false,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool active;
  @override
  Widget build(BuildContext context) => SmartStepsPressEffect(
    enabled: onTap != null,
    hoverBorderRadius: 18,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: active ? const Color(0xffffe483) : Colors.white,
        foregroundColor: const Color(0xff15375b),
        side: BorderSide(
          width: 2,
          color: active ? const Color(0xffdb9700) : const Color(0xffb5d8eb),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        minimumSize: const Size(0, 60),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
      onPressed: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 34,
            semanticLabel: GameCaptions.show(context) ? null : label,
          ),
          if (GameCaptions.show(context)) const SizedBox(width: 5),
          if (GameCaptions.show(context))
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
