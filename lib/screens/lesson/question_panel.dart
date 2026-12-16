import 'package:smartsteps/widgets/idle_motion.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/screens/lesson/choice_card.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class QuestionPanel extends StatelessWidget {
  const QuestionPanel({
    super.key,
    required this.lesson,
    required this.selectedChoice,
    required this.focusedChoiceId,
    required this.activeNarrationId,
    required this.isLandscape,
    required this.onQuestionTap,
    required this.onChoiceTap,
    required this.onClearFocus,
  });

  final SafetyLesson lesson;
  final LessonChoice? selectedChoice;
  final String? focusedChoiceId;
  final String? activeNarrationId;
  final bool isLandscape;
  final VoidCallback onQuestionTap;
  final ValueChanged<LessonChoice> onChoiceTap;
  final VoidCallback onClearFocus;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useHorizontalChoices = constraints.maxWidth >= 620;
        final compactCards =
            constraints.maxHeight < 430 || constraints.maxWidth < 430;
        final choices = lesson.choices.map((choice) {
          final isFocused = focusedChoiceId == choice.id;
          final isNarrating = activeNarrationId == choice.id;
          return KidChoiceCard(
            letter: choice == lesson.choices.first ? 'A' : 'B',
            choice: choice,
            isSelected: selectedChoice?.id == choice.id,
            isHighlighted: isFocused || isNarrating,
            isNarrating: isNarrating,
            isCompact: compactCards,
            onTap: () => onChoiceTap(choice),
          );
        }).toList();

        final prompt = _SimpleQuestionPrompt(
          lesson: lesson,
          isActive: activeNarrationId == 'question',
          isCompact: compactCards,
          onTap: onQuestionTap,
        );

        final choiceArea = useHorizontalChoices
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: choices.first),
                  const SizedBox(width: 16),
                  Expanded(child: choices.last),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: choices.first),
                  const SizedBox(height: 14),
                  Expanded(child: choices.last),
                ],
              );

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onClearFocus,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            padding: EdgeInsets.fromLTRB(
              isLandscape ? 16 : 18,
              isLandscape ? 12 : 16,
              isLandscape ? 16 : 18,
              isLandscape ? 16 : 18,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.84),
                width: 4,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2625324B),
                  blurRadius: 28,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: IdleMotion(travel: 3, child: prompt),
                  ),
                ),
                SizedBox(height: isLandscape ? 14 : 18),
                Expanded(child: choiceArea),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SimpleQuestionPrompt extends StatelessWidget {
  const _SimpleQuestionPrompt({
    required this.lesson,
    required this.isActive,
    required this.isCompact,
    required this.onTap,
  });

  final SafetyLesson lesson;
  final bool isActive;
  final bool isCompact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isActive ? 1.02 : 1,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Material(
        color: Colors.transparent,
        child: SmartStepsPressEffect(
          playSound: false,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(28),
            child: Container(
              padding: EdgeInsets.fromLTRB(
                isCompact ? 16 : 22,
                isCompact ? 12 : 16,
                isCompact ? 16 : 22,
                isCompact ? 12 : 16,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isActive ? GameColors.banana : Colors.white,
                  width: 4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F25324B),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Text(
                lesson.inspectQuestion,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: GameColors.ink,
                  fontSize: isCompact ? 19 : 26,
                  fontWeight: FontWeight.w900,
                  height: 1.08,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
