import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class StageFrame extends StatelessWidget {
  const StageFrame({super.key, required this.child, this.semanticLabel});

  final Widget child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final frame = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: GameColors.sky,
        borderRadius: BorderRadius.circular(36),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.74),
          width: 7,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2425324B),
            blurRadius: 34,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );

    if (semanticLabel == null) {
      return frame;
    }

    return Semantics(label: semanticLabel, child: frame);
  }
}

class WarmSceneOverlay extends StatelessWidget {
  const WarmSceneOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            GameColors.cream.withValues(alpha: 0.60),
            Colors.white.withValues(alpha: 0.10),
          ],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.54, 0.7),
            radius: 0.55,
            colors: [
              GameColors.banana.withValues(alpha: 0.34),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, required this.padding});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.76),
              width: 4,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2425324B),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: SmartStepsPressEffect(
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(52, 52),
            fixedSize: const Size(52, 52),
            padding: EdgeInsets.zero,
            backgroundColor: Colors.white.withValues(alpha: 0.82),
            foregroundColor: GameColors.ink,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
              side: BorderSide(
                color: Colors.white.withValues(alpha: 0.82),
                width: 3,
              ),
            ),
          ),
          child: Icon(icon, size: 26),
        ),
      ),
    );
  }
}
