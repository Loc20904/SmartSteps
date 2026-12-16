import 'package:flutter/material.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class WrongActions extends StatefulWidget {
  const WrongActions({
    super.key,
    required this.label,
    required this.hint,
    required this.onAction,
  });
  final String label;
  final String? hint;
  final VoidCallback onAction;

  @override
  State<WrongActions> createState() => _WrongActionsState();
}

class _WrongActionsState extends State<WrongActions> {
  bool _visible = false;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SmartStepsPressEffect(
        child: FilledButton.icon(
          onPressed: widget.onAction,
          icon: const Icon(Icons.replay_rounded),
          label: Text(widget.label),
          style: FilledButton.styleFrom(
            backgroundColor: GameColors.banana,
            foregroundColor: GameColors.ink,
            minimumSize: const Size(double.infinity, 58),
            textStyle: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
            side: const BorderSide(color: Colors.white, width: 3),
          ),
        ),
      ),
      if (widget.hint != null) ...[
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 220,
          ),
          child: _visible
              ? Semantics(
                  liveRegion: true,
                  child: Text(
                    '💡  ${widget.hint}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xffffe287),
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                )
              : SmartStepsPressEffect(
                  child: TextButton.icon(
                    onPressed: () => setState(() => _visible = true),
                    icon: const Icon(Icons.lightbulb_outline_rounded),
                    label: const Text('Xem gợi ý'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      minimumSize: const Size(170, 48),
                    ),
                  ),
                ),
        ),
      ],
    ],
  );
}
