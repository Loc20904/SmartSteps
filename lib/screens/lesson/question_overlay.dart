import 'package:flutter/material.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/screens/lesson/question_panel.dart';
import 'package:smartsteps/services/narration_controller.dart';
import 'package:smartsteps/services/app_audio_controller.dart';
import 'package:smartsteps/theme/game_colors.dart';

class QuestionOverlay extends StatefulWidget {
  const QuestionOverlay({
    super.key,
    required this.lesson,
    required this.selectedChoice,
    required this.onSelectChoice,
  });

  final SafetyLesson lesson;
  final LessonChoice? selectedChoice;
  final ValueChanged<String> onSelectChoice;

  @override
  State<QuestionOverlay> createState() => _QuestionOverlayState();
}

class _QuestionOverlayState extends State<QuestionOverlay> {
  late final _narration = NarrationController(
    widget.lesson,
    widget.onSelectChoice,
    volume: SmartStepsAudioScope.voiceVolume(context),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _narration.playOpening();
    });
  }

  @override
  void dispose() {
    _narration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;

          return AnimatedOpacity(
            opacity: 1,
            duration: const Duration(milliseconds: 200),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                isLandscape ? 68 : 16,
                isLandscape ? 8 : 62,
                16,
                isLandscape ? 12 : 16,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFFFF2B7),
                    GameColors.cream,
                    GameColors.sky.withValues(alpha: 0.82),
                  ],
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1100,
                    maxHeight: 820,
                  ),
                  child: ListenableBuilder(
                    listenable: _narration,
                    builder: (_, _) => QuestionPanel(
                      lesson: widget.lesson,
                      selectedChoice: widget.selectedChoice,
                      focusedChoiceId: _narration.focusedChoiceId,
                      activeNarrationId: _narration.activeNarrationId,
                      isLandscape: isLandscape,
                      onQuestionTap: _narration.replayQuestion,
                      onChoiceTap: _narration.previewOrSelectChoice,
                      onClearFocus: _narration.clearFocus,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
