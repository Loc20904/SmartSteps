import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:smartsteps/services/local_audio_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/models/situation.dart';
import 'package:smartsteps/screens/lesson/challenge_widgets.dart';
import 'package:smartsteps/screens/lesson/mini_challenge_step.dart';
import 'package:smartsteps/screens/lesson/observation_controls.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/services/app_audio_controller.dart';

class TemplateMiniChallengeScreen extends StatefulWidget {
  const TemplateMiniChallengeScreen({
    super.key,
    required this.lesson,
    required this.onBack,
    required this.onContinue,
  });

  final SafetyLesson lesson;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  State<TemplateMiniChallengeScreen> createState() =>
      _TemplateMiniChallengeScreenState();
}

class _TemplateMiniChallengeScreenState
    extends State<TemplateMiniChallengeScreen> {
  late final List<MiniChallengeStep> _steps = _miniChallengeStepsFor(
    widget.lesson,
  );
  late final List<MiniChallengeStep> _options = _miniChallengeOptionsFor(
    _steps,
  );
  final List<String> _selectedIds = <String>[];
  bool _hasChecked = false;
  bool _showHint = false;

  late final AudioPlayer _instructionPlayer;
  late final double _volume = SmartStepsAudioScope.voiceVolume(context);

  @override
  void initState() {
    super.initState();
    _instructionPlayer = AudioPlayer();
    if (_volume > 0) _playInstruction();
  }

  Future<void> _playInstruction() async {
    try {
      await _instructionPlayer.stop();
      if (!mounted) return;
      await _instructionPlayer.play(
        localAudioSource('voices/voice_intro_minigame_arrange.mp3'),
        volume: _volume,
      );
    } catch (e) {
      debugPrint('Error playing minigame arrange instruction voice: $e');
    }
  }

  @override
  void dispose() {
    _instructionPlayer.dispose();
    super.dispose();
  }

  bool get _canCheck => _selectedIds.length == _steps.length;

  bool get _isCorrect {
    if (!_canCheck) {
      return false;
    }
    for (var index = 0; index < _steps.length; index += 1) {
      if (_selectedIds[index] != _steps[index].id) {
        return false;
      }
    }
    return true;
  }

  void _selectStep(MiniChallengeStep step) {
    setState(() {
      if (_selectedIds.contains(step.id)) {
        _selectedIds.remove(step.id);
      } else {
        if (_selectedIds.length < _steps.length) {
          _selectedIds.add(step.id);
        }
      }
      _hasChecked = false;
      _showHint = false;
    });
  }

  void _showHintMessage() {
    setState(() {
      _showHint = true;
    });
  }

  void _checkAnswer() {
    if (!_canCheck) {
      _showHintMessage();
      return;
    }
    setState(() {
      _hasChecked = true;
      _showHint = false;
    });
    if (_isCorrect) {
      unawaited(HapticFeedback.lightImpact());
      _playCorrectArrangeVoice();
    } else {
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  Future<void> _playCorrectArrangeVoice() async {
    if (_volume == 0) return;
    try {
      await _instructionPlayer.stop();
    } catch (_) {}

    String fileName;
    if (widget.lesson.activity == LessonActivity.stranger) {
      fileName = 'voice_correct_arrange_stranger.mp3';
    } else {
      fileName = 'voice_correct_arrange_default.mp3';
    }

    try {
      if (!mounted) return;
      await _instructionPlayer.play(
        localAudioSource('voices/$fileName'),
        volume: _volume,
      );
    } catch (e) {
      debugPrint('Error playing correct arrange voice summary: $e');
    }
  }

  void _tryAgain() {
    setState(() {
      _selectedIds.clear();
      _hasChecked = false;
      _showHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final feedbackText = _feedbackText;
    final feedbackColor = _hasChecked && !_isCorrect
        ? const Color(0xFF8B5000)
        : GameColors.ink;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F4EA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 380;
            final horizontalPadding = compact ? 18.0 : 24.0;
            final isWrong = _hasChecked && !_isCorrect;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TemplateObserveHeader(
                  onReplay: _volume == 0 ? null : _playInstruction,
                  title: widget.lesson.title,
                  onBack: widget.onBack,
                  progressLabel: '3/5',
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      18,
                      horizontalPadding,
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Sắp xếp 3 bước an toàn',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: GameColors.ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const SizedBox(height: 18),
                        for (final step in _options) ...[
                          Builder(
                            builder: (context) {
                              final selIndex = _selectedIds.indexOf(step.id);
                              final selectedNumber = selIndex != -1
                                  ? selIndex + 1
                                  : null;

                              final correctIndex = _steps.indexWhere(
                                (item) => item.id == step.id,
                              );
                              final isCorrectPosition =
                                  _hasChecked && selectedNumber != null
                                  ? selIndex == correctIndex
                                  : null;

                              return MiniChallengeStepButton(
                                step: step,
                                isSelected: selectedNumber != null,
                                selectedIndex: selectedNumber,
                                isCorrectPosition: isCorrectPosition,
                                onPressed: () => _selectStep(step),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (!isWrong)
                          MiniChallengeFeedback(
                            text: feedbackText,
                            color: feedbackColor,
                            showRetry: false,
                            onRetry: _tryAgain,
                          ),
                      ],
                    ),
                  ),
                ),
                MiniChallengeActions(
                  canCheck: _canCheck,
                  isCorrect: _hasChecked && _isCorrect,
                  showRetry: isWrong,
                  onRetry: _tryAgain,
                  onHint: _showHintMessage,
                  onCheck: _checkAnswer,
                  onContinue: widget.onContinue,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String get _feedbackText {
    if (_showHint) {
      return 'Gợi ý: bắt đầu bằng việc dừng lại và nhìn cho kỹ.';
    }
    if (!_hasChecked) {
      return _selectedIds.isEmpty
          ? 'Con chọn bước đầu tiên nhé.'
          : 'Tốt rồi, chọn tiếp bước sau.';
    }
    if (_isCorrect) {
      return 'Đúng thứ tự rồi. Con đã sẵn sàng nhận thưởng.';
    }
    return 'Gần đúng rồi. Mình thử sắp xếp lại nhé.';
  }
}

List<MiniChallengeStep> _miniChallengeStepsFor(SafetyLesson lesson) {
  if (lesson.activity == LessonActivity.stranger) {
    return const [
      MiniChallengeStep(
        id: 'step-back',
        label: 'Lùi lại',
        icon: Icons.keyboard_backspace_rounded,
        color: Color(0xFF8B5000),
        background: Color(0xFFFFF0D9),
        imagePath: 'assets/images/stranger_step_back.webp',
      ),
      MiniChallengeStep(
        id: 'say-no',
        label: 'Nói không',
        icon: Icons.record_voice_over_rounded,
        color: Color(0xFF93000A),
        background: Color(0xFFFFDAD6),
        imagePath: 'assets/images/stranger_say_no.webp',
      ),
      MiniChallengeStep(
        id: 'tell-teacher',
        label: 'Báo cô giáo',
        icon: Icons.school_rounded,
        color: Color(0xFF006E1C),
        background: Color(0xFFE1F8DD),
        imagePath: 'assets/images/stranger_tell_teacher.webp',
      ),
    ];
  }

  if (lesson.activity == LessonActivity.crossroad) {
    return const [
      MiniChallengeStep(
        id: 'stop',
        label: 'Dừng lại',
        icon: Icons.pan_tool_alt_rounded,
        color: Color(0xFF93000A),
        background: Color(0xFFFFDAD6),
        imagePath: 'assets/images/traffic_stop.webp',
      ),
      MiniChallengeStep(
        id: 'hold-hand',
        label: 'Nắm tay người lớn',
        icon: Icons.handshake_rounded,
        color: Color(0xFF8B5000),
        background: Color(0xFFFFF0D9),
        imagePath: 'assets/images/traffic_hold_hand.webp',
      ),
      MiniChallengeStep(
        id: 'wait-safe',
        label: 'Chờ an toàn rồi đi',
        icon: Icons.traffic_rounded,
        color: Color(0xFF006E1C),
        background: Color(0xFFE1F8DD),
        imagePath: 'assets/images/traffic_wait_safe.webp',
      ),
    ];
  }

  return const [
    MiniChallengeStep(
      id: 'pause',
      label: 'Dừng lại',
      icon: Icons.pause_circle_filled_rounded,
      color: Color(0xFF93000A),
      background: Color(0xFFFFDAD6),
      imagePath: 'assets/images/default_pause.webp',
    ),
    MiniChallengeStep(
      id: 'safe-choice',
      label: 'Chọn cách an toàn',
      icon: Icons.verified_rounded,
      color: Color(0xFF8B5000),
      background: Color(0xFFFFF0D9),
      imagePath: 'assets/images/default_safe_choice.webp',
    ),
    MiniChallengeStep(
      id: 'ask-adult',
      label: 'Tìm người lớn',
      icon: Icons.supervisor_account_rounded,
      color: Color(0xFF006E1C),
      background: Color(0xFFE1F8DD),
      imagePath: 'assets/images/default_ask_adult.webp',
    ),
  ];
}

List<MiniChallengeStep> _miniChallengeOptionsFor(
  List<MiniChallengeStep> steps,
) {
  if (steps.length < 3) {
    return steps;
  }
  return [steps[1], steps[2], steps[0]];
}
