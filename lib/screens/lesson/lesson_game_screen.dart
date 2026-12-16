import 'package:smartsteps/models/guide.dart';
import 'package:smartsteps/widgets/game_feedback.dart';
import 'dart:async';
import '../../models/mission.dart';
import '../games/mission_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smartsteps/data/lesson_completion.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/lesson_journey.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/screens/lesson/lesson_exit_button.dart';
import 'package:smartsteps/screens/lesson/mini_challenge.dart';
import 'package:smartsteps/screens/lesson/observe_screen.dart';
import 'package:smartsteps/screens/lesson/question_overlay.dart';
import 'package:smartsteps/screens/lesson/reward_screen.dart';
import 'package:smartsteps/screens/lesson/scene_stage.dart';
import 'package:smartsteps/screens/lesson/video_stage.dart';
import 'package:smartsteps/screens/lesson/wrong_feedback.dart';
import 'package:smartsteps/services/app_audio_controller.dart';
import 'package:smartsteps/services/local_profile_storage.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/utils/display_modes.dart';
import 'package:smartsteps/view_models/lesson_flow.dart';

class LessonGameScreen extends StatefulWidget {
  const LessonGameScreen({
    super.key,
    required this.lesson,
    this.profileStorage,
    this.onLessonCompleted,
    required this.journey,
    required this.onAdvance,
  });

  final SafetyLesson lesson;
  final LocalProfileStorage? profileStorage;
  final ValueChanged<ChildProfile>? onLessonCompleted;
  final LessonJourney journey;
  final VoidCallback onAdvance;

  @override
  State<LessonGameScreen> createState() => _LessonGameScreenState();
}

class _LessonGameScreenState extends State<LessonGameScreen> {
  late final _flow = LessonFlow(widget.lesson);
  LessonCompletion _completion = LessonCompletion();
  SmartStepsAudioController? _audioController;
  LessonPhase get _phase => _flow.phase;

  @override
  void initState() {
    super.initState();
    unawaited(_enterLessonViewingMode());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextAudioController = SmartStepsAudioScope.maybeOf(context);
    if (_audioController == nextAudioController) {
      return;
    }

    _audioController?.restoreMusic();
    _audioController = nextAudioController;
    _audioController?.duckMusic();
  }

  @override
  void dispose() {
    // Advance already stopped our loop. The island ceremony may now own it.
    if (!_leaving) _audioController?.stopCelebration();
    _audioController?.restoreMusic();

    super.dispose();
  }

  Future<void> _enterLessonViewingMode() async {
    try {
      if (_flow.hasObservation ||
          Mission.find(widget.lesson.situationId) != null) {
        await SystemChrome.setPreferredOrientations(
          outsidePortraitOrientations,
        );
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      } else {
        await SystemChrome.setPreferredOrientations(
          lessonLandscapeOrientations,
        );
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      }
    } catch (_) {
      // Orientation and fullscreen APIs are unavailable on some test/desktop hosts.
    }
  }

  void _restartLesson() {
    _audioController?.stopCelebration();
    _completion = LessonCompletion();
    _audioController?.miu.stop();
    setState(_flow.restart);
  }

  bool _leaving = false;

  void _continueLesson() {
    if (_leaving) return;
    _leaving = true;
    _audioController?.stopCelebration();
    widget.onAdvance();
  }

  void _exitLesson() {
    _audioController?.stopCelebration();
    Navigator.of(context).maybePop();
  }

  void _completeVideo() {
    if (!mounted || !_flow.finishVideo()) return;
    setState(() {});
    _handleOutcome();
  }

  void _handleOutcome() {
    if (_phase == LessonPhase.wrong) {
      _audioController?.playWarning();
      _audioController?.miu.say(Guide.retry);
    }
    if (_phase == LessonPhase.parent) _showReward();
  }

  void _selectChoice(String choiceId) {
    if (_phase != LessonPhase.inspectObject) return;
    setState(() => _flow.choose(choiceId));
    _handleOutcome();
    if (_phase == LessonPhase.wrongVideo) {
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  void _completeMiniChallenge() {
    if (!_flow.finishChallenge()) return;
    setState(() {});
    _showReward();
  }

  void _retryChoice() {
    _audioController?.stopCelebration();
    _audioController?.miu.stop();
    setState(_flow.retry);
  }

  void _showReward() {
    _saved = false;
    _audioController?.stopCelebration();
    unawaited(_recordLessonCompletion());
    _audioController?.playSuccess();
    _audioController?.playCelebration();
    _audioController?.miu.say(Guide.lesson);
  }

  Future<void> _recordLessonCompletion() async {
    final profileStorage = widget.profileStorage;
    if (profileStorage == null) {
      return;
    }

    final receipt = _completion;
    final notify = widget.onLessonCompleted;
    final lesson = widget.lesson;
    final ChildProfile? profile;
    try {
      profile = await receipt.save(lesson, profileStorage);
    } catch (error, stackTrace) {
      debugPrint('SmartSteps lesson completion save failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted || receipt != _completion) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Chưa lưu được tiến độ bài học.'),
          action: SnackBarAction(
            label: 'Lưu lại',
            onPressed: () {
              if (mounted && receipt == _completion) {
                unawaited(_recordLessonCompletion());
              }
            },
          ),
        ),
      );
      return;
    }
    if (profile == null) return;
    notify?.call(profile);
    if (mounted && receipt == _completion) setState(() => _saved = true);
  }

  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final isFlashcardPhase = _phase == LessonPhase.inspectObject;
    if (_phase == LessonPhase.opening) {
      return TemplateObserveScreen(
        lesson: lesson,
        onBack: _exitLesson,
        onContinue: () => setState(_flow.finishObservation),
      );
    }

    if (_phase == LessonPhase.miniChallenge) {
      final game = Mission.find(lesson.situationId);
      if (game != null) {
        return MissionScreen(
          game: game,
          onBack: _exitLesson,
          onWin: _completeMiniChallenge,
        );
      }
      return TemplateMiniChallengeScreen(
        lesson: lesson,
        onBack: _exitLesson,
        onContinue: _completeMiniChallenge,
      );
    }

    if (_flow.playingVideo) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(child: _buildStage(lesson)),
            if (_phase == LessonPhase.wrongVideo)
              const Positioned.fill(child: RetryGlow()),
            Positioned(
              left: 14,
              top: 14,
              child: SafeArea(child: LessonExitButton(onPressed: _exitLesson)),
            ),
          ],
        ),
      );
    }

    if (_phase == LessonPhase.wrong) {
      return Scaffold(
        body: WrongFeedbackOverlay(
          hint: lesson.choices
              .where((choice) => choice.isCorrect)
              .firstOrNull
              ?.label,
          body: lesson.wrongExplanation,
          actionLabel: 'Thử lại',
          onAction: _retryChoice,
          onClose: _exitLesson,
        ),
      );
    }

    if (_phase == LessonPhase.parent) {
      return Scaffold(
        body: LessonRewardCelebration(
          saved: _saved,
          lesson: lesson,
          onContinue: _saved || widget.profileStorage == null
              ? _continueLesson
              : null,
          onHome: _exitLesson,
          onReplay: _restartLesson,
          onClose: _exitLesson,
          journey: _saved
              ? widget.journey.after(lesson.situationId)
              : widget.journey,
        ),
      );
    }

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF1B5), GameColors.cream, Color(0xFFE4F7FF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (!isFlashcardPhase)
                        Positioned.fill(child: _buildStage(lesson)),

                      if (_phase == LessonPhase.inspectObject)
                        QuestionOverlay(
                          lesson: lesson,
                          selectedChoice: _flow.selected,
                          onSelectChoice: _selectChoice,
                        ),
                      if (isFlashcardPhase)
                        Positioned(
                          left: 0,
                          top: 0,
                          child: LessonExitButton(onPressed: _exitLesson),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStage(SafetyLesson lesson) {
    switch (_phase) {
      case LessonPhase.introVideo:
        return StoryClipStage(
          key: const ValueKey('intro-video'),
          copy: lesson.videoIntro,
          variant: LessonPhase.introVideo,
          onFinished: _completeVideo,
        );
      case LessonPhase.correctVideo:
        return StoryClipStage(
          key: const ValueKey('correct-video'),
          copy: lesson.videoCorrect,
          variant: LessonPhase.correctVideo,
          onFinished: _completeVideo,
        );
      case LessonPhase.wrongVideo:
        return StoryClipStage(
          key: const ValueKey('wrong-video'),
          copy: lesson.videoWrong,
          variant: LessonPhase.wrongVideo,
          onFinished: _completeVideo,
        );
      case LessonPhase.opening:
      case LessonPhase.inspectObject:
      case LessonPhase.miniChallenge:
      case LessonPhase.wrong:
      case LessonPhase.parent:
        return SceneStage(
          lesson: lesson,
          phase: _phase,
          onInspectObject: () => setState(_flow.finishObservation),
        );
    }
  }
}
