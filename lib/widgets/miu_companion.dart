import 'tab_columns.dart';
import 'package:smartsteps/widgets/dressed_mascot.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/guide.dart';
import '../models/lesson_assets.dart';
import '../services/miu_voice.dart';

enum _Mood { wave, curious, speak, cheer, careful }

extension on Guide {
  _Mood get mood => switch (this) {
    Guide.hello ||
    Guide.home ||
    Guide.profile ||
    Guide.askName ||
    Guide.avatar => _Mood.wave,
    Guide.pair ||
    Guide.great ||
    Guide.allPairs ||
    Guide.progress ||
    Guide.practice ||
    Guide.lesson ||
    Guide.unlock ||
    Guide.finish ||
    Guide.done ||
    Guide.reward => _Mood.cheer,
    Guide.waitRed ||
    Guide.retry ||
    Guide.pond1 ||
    Guide.stranger1 ||
    Guide.stranger2 => _Mood.careful,
    Guide.memory ||
    Guide.hint ||
    Guide.island ||
    Guide.goals ||
    Guide.age ||
    Guide.sort => _Mood.curious,
    _ => _Mood.speak,
  };

  bool get floating => const {
    Guide.hello,
    Guide.home,
    Guide.profile,
    Guide.island,
  }.contains(this);
  bool get hasStage => const {
    Guide.lesson,
    Guide.retry,
    Guide.finish,
    Guide.unlock,
    Guide.done,
    Guide.reward,
  }.contains(this);
}

/// Only the relevant mascot slot rebuilds when the voice changes.
class MiuStage extends InheritedWidget {
  const MiuStage({
    super.key,
    required this.voice,
    required this.cue,
    required super.child,
  });
  final MiuVoice voice;
  final Guide? cue;
  static MiuStage? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MiuStage>();
  @override
  bool updateShouldNotify(MiuStage oldWidget) =>
      oldWidget.cue != cue || oldWidget.voice != voice;

  static Widget wrap(MiuVoice voice, Widget child) =>
      ValueListenableBuilder<Guide?>(
        valueListenable: voice.current,
        child: child,
        builder: (context, cue, content) {
          if (cue != null && cue.hasStage) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              voice.visible(cue);
            });
          }
          final viewport = MediaQuery.sizeOf(context);
          final dock = usesCatalogRail(viewport);
          return MiuStage(
            voice: voice,
            cue: cue,
            child: Stack(
              fit: StackFit.expand,
              children: [
                content!,
                if (cue != null && cue.floating)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: SafeArea(
                        child: Align(
                          alignment: dock
                              ? Alignment.bottomLeft
                              : const Alignment(.86, .38),
                          child: SizedBox(
                            width: dock ? catalogRailWidth : null,
                            height: dock
                                ? (viewport.height - 380).clamp(90.0, 220.0)
                                : null,
                            child: Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: _SpeakingMiu(
                                key: ValueKey(cue),
                                cue: cue,
                                size: dock
                                    ? (viewport.height - 400).clamp(72.0, 116.0)
                                    : MediaQuery.sizeOf(
                                            context,
                                          ).shortestSide.clamp(300, 510) *
                                          .32,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
}

/// In games the voice borrows the title slot, leaving cards and controls free.
class MiuSlot extends StatefulWidget {
  const MiuSlot({
    super.key,
    required this.child,
    required this.size,
    this.game = false,
    this.cues = const {},
  });
  final Widget child;
  final double size;
  final bool game;
  final Set<Guide> cues;
  @override
  State<MiuSlot> createState() => _MiuSlotState();
}

class _MiuSlotState extends State<MiuSlot> {
  Guide? shown;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MiuStage.of(context)?.cue != shown) shown = null;
  }

  @override
  Widget build(BuildContext context) {
    final cue = MiuStage.of(context)?.cue;
    final MiuSlot(:game, :size, :cues, :child) = widget;
    if (cue == null ||
        (game ? cue.hasStage || cue.floating : !cues.contains(cue))) {
      return child;
    }
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Visibility(
          visible: shown != cue,
          maintainSize: true,
          maintainState: true,
          maintainAnimation: true,
          child: child,
        ),
        Positioned.fill(
          child: OverflowBox(
            maxWidth: size * 1.55,
            maxHeight: size,
            minWidth: 0,
            minHeight: 0,
            child: _SpeakingMiu(
              key: ValueKey(cue),
              cue: cue,
              size: size,
              onShown: () => setState(() => shown = cue),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpeakingMiu extends StatefulWidget {
  const _SpeakingMiu({
    super.key,
    required this.cue,
    required this.size,
    this.onShown,
  });
  final VoidCallback? onShown;
  final Guide cue;
  final double size;
  @override
  State<_SpeakingMiu> createState() => _SpeakingMiuState();
}

class _SpeakingMiuState extends State<_SpeakingMiu>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  bool shown = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      clock.stop();
      clock.value = 0;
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
  Widget build(BuildContext context) {
    final cue = widget.cue;
    final mood = cue.mood;
    final size = widget.size;
    final voice = MiuStage.of(context)!.voice;
    final still = MediaQuery.disableAnimationsOf(context);
    final asset = switch (mood) {
      _Mood.wave => LessonAssets.mascotHappyWave,
      _Mood.curious => LessonAssets.mascotConfident,
      _Mood.cheer => LessonAssets.mascotSinging,
      _Mood.careful => LessonAssets.mascotSad,
      _Mood.speak => LessonAssets.mascotSpeaking,
    };
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: size * 1.55,
          height: size,
          child: MascotImage(
            asset,
            cacheWidth: 360,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
            frameBuilder: (context, image, frame, sync) {
              if (frame == null) return const SizedBox.shrink();
              if (!shown) {
                shown = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    widget.onShown?.call();
                    voice.visible(cue);
                  }
                });
              }
              return TweenAnimationBuilder<double>(
                duration: Duration(milliseconds: still ? 0 : 260),
                tween: Tween(begin: 0, end: 1),
                curve: Curves.easeOutBack,
                builder: (_, t, child) =>
                    Transform.scale(scale: t, child: child),
                child: AnimatedBuilder(
                  animation: clock,
                  child: image,
                  builder: (_, cat) {
                    final wave = math.sin(clock.value * 2 * math.pi);
                    final bounce = math.sin(clock.value * 4 * math.pi);
                    final lift = mood == _Mood.cheer
                        ? -bounce.abs() * .115
                        : -.036 * bounce;
                    final angle = switch (mood) {
                      _Mood.wave => wave * .14,
                      _Mood.curious => wave * .17,
                      _Mood.careful => wave * .055,
                      _ => bounce * .055,
                    };
                    return Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: size * .93,
                          height: size * .93,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: [Color(0xfffffcde), Color(0xffffd357)],
                            ),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33103a69),
                                offset: Offset(0, 3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        for (final side in [-1, 1])
                          for (var i = 0; i < 3; i++)
                            Positioned(
                              left: size * (.75 + side * (.54 + i * .085)),
                              child: Container(
                                width: size * .058,
                                height:
                                    size *
                                    (.24 -
                                        .057 * i +
                                        .08 *
                                            math.sin(
                                              clock.value * 4 * math.pi - i,
                                            )),
                                decoration: BoxDecoration(
                                  color: const Color(0xff12b9aa),
                                  borderRadius: BorderRadius.circular(size),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                        Transform.translate(
                          offset: Offset(0, size * lift),
                          child: Transform.rotate(
                            angle: angle,
                            child: SizedBox.square(dimension: size, child: cat),
                          ),
                        ),
                        if (mood == _Mood.cheer || mood == _Mood.curious)
                          Positioned(
                            top: 0,
                            right: size * .15,
                            child: Icon(
                              mood == _Mood.cheer
                                  ? Icons.star_rounded
                                  : Icons.lightbulb_rounded,
                              color: const Color(0xffffb000),
                              size: size * .31,
                              shadows: const [
                                Shadow(color: Colors.white, blurRadius: 4),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
