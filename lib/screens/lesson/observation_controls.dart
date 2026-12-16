import 'package:smartsteps/widgets/idle_motion.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/screens/lesson/observation_config.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/duo_components.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class TemplateFoundItems extends StatelessWidget {
  const TemplateFoundItems({
    super.key,
    required this.items,
    required this.foundIds,
  });

  final List<TemplateObserveItem> items;
  final Set<String> foundIds;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: 'Đã tìm thấy: ',
            children: [
              TextSpan(
                text: '${foundIds.length}/${items.length}',
                style: const TextStyle(color: GameColors.safe),
              ),
            ],
          ),
          style: const TextStyle(
            color: GameColors.muted,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in items)
              _TemplateFoundChip(
                label: item.label,
                icon: item.icon,
                isFound: foundIds.contains(item.id),
              ),
          ],
        ),
      ],
    );
  }
}

class _TemplateFoundChip extends StatelessWidget {
  const _TemplateFoundChip({
    required this.label,
    required this.icon,
    required this.isFound,
  });

  final String label;
  final IconData icon;
  final bool isFound;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isFound ? const Color(0xFFE5FFE3) : const Color(0xFFE4E3DB),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isFound
              ? GameColors.safe.withValues(alpha: 0.28)
              : const Color(0xFFD0C6AE),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isFound ? Icons.check_rounded : icon,
            color: isFound ? GameColors.safe : GameColors.muted,
            size: 18,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: isFound ? const Color(0xFF005313) : GameColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class TemplateObserveActions extends StatelessWidget {
  const TemplateObserveActions({
    super.key,
    required this.canContinue,
    required this.onContinue,
    required this.onHint,
  });

  final bool canContinue;
  final VoidCallback onContinue;
  final VoidCallback onHint;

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DuoPrimaryButton(
            label: 'Tiếp tục →',
            onPressed: canContinue ? onContinue : null,
          ),
          const SizedBox(height: 9),
          SmartStepsPressEffect(
            child: OutlinedButton.icon(
              onPressed: onHint,
              icon: const Icon(Icons.lightbulb_rounded, size: 20),
              label: const Text('Gợi ý'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(42),
                foregroundColor: GameColors.ink,
                side: BorderSide(
                  color: GameColors.banana.withValues(alpha: 0.45),
                  width: 2,
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TemplateObserveHeader extends StatelessWidget {
  const TemplateObserveHeader({
    super.key,
    required this.title,
    required this.onBack,
    required this.onReplay,
    this.progressLabel = '1/5',
  });

  final String title;
  final VoidCallback onBack;
  final String progressLabel;
  final VoidCallback? onReplay;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: Color(0xFFF0EEE6),
        boxShadow: [
          BoxShadow(
            color: Color(0x1425324B),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _TemplateCircleButton(
            icon: Icons.arrow_back_rounded,
            label: 'Quay lại',
            onPressed: onBack,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: GameColors.ink,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE4E3DB),
              borderRadius: BorderRadius.circular(999),
            ),
            child: IdleMotion(
              travel: 3,
              child: Text(
                progressLabel,
                style: const TextStyle(
                  color: GameColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          if (onReplay != null) ...[
            const SizedBox(width: 8),
            _TemplateCircleButton(
              icon: Icons.volume_up_rounded,
              label: 'Nghe lại',
              onPressed: onReplay!,
            ),
          ],
        ],
      ),
    );
  }
}

class _TemplateCircleButton extends StatelessWidget {
  const _TemplateCircleButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: SmartStepsPressEffect(
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, size: 24),
          color: GameColors.muted,
          style: IconButton.styleFrom(
            fixedSize: const Size(40, 40),
            backgroundColor: Colors.white.withValues(alpha: 0.72),
            padding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}

class TemplatePromptPill extends StatelessWidget {
  const TemplatePromptPill({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE4E3DB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1225324B),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.play_circle_fill_rounded, color: GameColors.banana),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: GameColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                height: 1.18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
