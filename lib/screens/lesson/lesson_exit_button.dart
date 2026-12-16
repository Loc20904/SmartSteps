import 'package:flutter/material.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class LessonExitButton extends StatelessWidget {
  const LessonExitButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Thoát bài học',
      child: SmartStepsPressEffect(
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 48),
            fixedSize: const Size(48, 48),
            padding: EdgeInsets.zero,
            backgroundColor: Colors.white.withValues(alpha: 0.92),
            foregroundColor: GameColors.ink,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(
                color: Colors.white.withValues(alpha: 0.9),
                width: 3,
              ),
            ),
          ),
          child: const Icon(Icons.close_rounded, size: 26),
        ),
      ),
    );
  }
}
