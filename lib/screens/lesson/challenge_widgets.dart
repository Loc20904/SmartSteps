import 'package:flutter/material.dart';
import 'package:smartsteps/screens/lesson/mini_challenge_step.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/duo_components.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class MiniChallengeStepButton extends StatelessWidget {
  const MiniChallengeStepButton({
    super.key,
    required this.step,
    required this.isSelected,
    required this.selectedIndex,
    required this.isCorrectPosition,
    required this.onPressed,
  });

  final MiniChallengeStep step;
  final bool isSelected;
  final int? selectedIndex;
  final bool? isCorrectPosition;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SmartStepsPressEffect(
          hoverBorderRadius: 20,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              backgroundColor: isCorrectPosition == true
                  ? const Color(0xFFE1F8DD)
                  : isCorrectPosition == false
                  ? const Color(0xFFFFDAD6)
                  : isSelected
                  ? step.background
                  : Colors.white,
              side: BorderSide(
                color: isCorrectPosition == true
                    ? const Color(0xFF006E1C)
                    : isCorrectPosition == false
                    ? const Color(0xFF93000A)
                    : isSelected
                    ? step.color
                    : step.color.withValues(alpha: 0.35),
                width: isSelected ? 3.5 : 2.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 128,
                    color: isSelected
                        ? const Color(0xFFDCDAD0)
                        : step.background,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (step.imagePath != null)
                          Image.asset(step.imagePath!, fit: BoxFit.cover)
                        else
                          Center(
                            child: Icon(step.icon, color: step.color, size: 40),
                          ),
                        if (isCorrectPosition == true)
                          Container(color: const Color(0x1A006E1C))
                        else if (isCorrectPosition == false)
                          Container(color: const Color(0x1A93000A)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 16,
                    ),
                    child: Text(
                      step.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isCorrectPosition == true
                            ? const Color(0xFF006E1C)
                            : isCorrectPosition == false
                            ? const Color(0xFF93000A)
                            : step.color,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (selectedIndex != null)
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCorrectPosition == true
                    ? const Color(0xFF006E1C)
                    : isCorrectPosition == false
                    ? const Color(0xFF93000A)
                    : step.color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$selectedIndex',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class MiniChallengeFeedback extends StatelessWidget {
  const MiniChallengeFeedback({
    super.key,
    required this.text,
    required this.color,
    required this.showRetry,
    required this.onRetry,
  });

  final String text;
  final Color color;
  final bool showRetry;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE4E3DB)),
      ),
      child: Row(
        children: [
          Icon(Icons.tips_and_updates_rounded, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                height: 1.18,
              ),
            ),
          ),
          if (showRetry) ...[
            const SizedBox(width: 8),
            TextButton(onPressed: onRetry, child: const Text('Làm lại')),
          ],
        ],
      ),
    );
  }
}

class MiniChallengeActions extends StatelessWidget {
  const MiniChallengeActions({
    super.key,
    required this.canCheck,
    required this.isCorrect,
    required this.showRetry,
    required this.onRetry,
    required this.onHint,
    required this.onCheck,
    required this.onContinue,
  });

  final bool canCheck;
  final bool isCorrect;
  final bool showRetry;
  final VoidCallback onRetry;
  final VoidCallback onHint;
  final VoidCallback onCheck;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
      decoration: const BoxDecoration(
        color: Color(0xFFF0EEE6),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A735C00),
            blurRadius: 20,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: showRetry
          ? DuoPrimaryButton(label: 'Thử lại', onPressed: onRetry)
          : Row(
              children: [
                SmartStepsPressEffect(
                  child: OutlinedButton.icon(
                    onPressed: onHint,
                    icon: const Icon(Icons.lightbulb_rounded, size: 20),
                    label: const Text('Gợi ý'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(112, 50),
                      foregroundColor: GameColors.ink,
                      side: BorderSide(
                        color: GameColors.banana.withValues(alpha: 0.45),
                        width: 2,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DuoPrimaryButton(
                    label: isCorrect ? 'Nhận thưởng' : 'Kiểm tra',
                    onPressed: isCorrect
                        ? onContinue
                        : (canCheck ? onCheck : null),
                  ),
                ),
              ],
            ),
    );
  }
}
