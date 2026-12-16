import 'package:flutter/material.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class RewardActions extends StatelessWidget {
  const RewardActions({
    super.key,
    required this.onContinue,
    required this.onHome,
    required this.onReplay,
    required this.onClose,
    required this.isLastLesson,
  });

  final VoidCallback? onContinue;
  final VoidCallback onHome;
  final VoidCallback onReplay;
  final VoidCallback onClose;
  final bool isLastLesson;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SmartStepsPressEffect(
          enabled: onContinue != null,
          child: FilledButton.icon(
            key: const ValueKey('lesson-reward-continue-button'),
            onPressed: onContinue,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 30),
            label: Text(
              isLastLesson ? 'Hoàn thành đảo' : 'Màn tiếp theo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(62),
              backgroundColor: GameColors.banana,
              foregroundColor: GameColors.ink,
              elevation: 0,
              textStyle: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
                side: const BorderSide(color: Colors.white, width: 4),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _RewardActionButton(
                label: 'Về nhà',
                icon: Icons.home_rounded,
                onPressed: onHome,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: _RewardActionButton(
                label: 'Chơi lại',
                icon: Icons.refresh_rounded,
                onPressed: onReplay,
                showLabel: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _RewardActionButton(
                label: 'Đóng',
                icon: Icons.close_rounded,
                onPressed: onClose,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RewardActionButton extends StatelessWidget {
  const _RewardActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.showLabel = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: SmartStepsPressEffect(
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 26),
          label: showLabel
              ? Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)
              : const SizedBox.shrink(),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 54),
            padding: EdgeInsets.symmetric(horizontal: showLabel ? 16 : 0),
            backgroundColor: Colors.white.withValues(alpha: 0.92),
            foregroundColor: GameColors.ink,
            elevation: 0,
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
              side: BorderSide(
                color: GameColors.banana.withValues(alpha: 0.50),
                width: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
