import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/screens/lesson/observation_config.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class TemplateObserveScene extends StatelessWidget {
  const TemplateObserveScene({
    super.key,
    required this.lesson,
    required this.items,
    required this.foundIds,
    required this.showHint,
    required this.onFound,
  });

  final SafetyLesson lesson;
  final List<TemplateObserveItem> items;
  final Set<String> foundIds;
  final bool showHint;
  final ValueChanged<TemplateObserveItem> onFound;

  @override
  Widget build(BuildContext context) {
    final background = templateSceneBackgroundFor(lesson);

    return Container(
      constraints: const BoxConstraints(minHeight: 260),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF0EEE6),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE4E3DB), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A735C00),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            background,
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.08),
                  const Color(0xFF30240A).withValues(alpha: 0.18),
                ],
              ),
            ),
          ),
          for (final item in items)
            Align(
              alignment: item.alignment,
              child: _TemplateHotspot(
                item: item,
                isFound: foundIds.contains(item.id),
                isHinted: showHint && !foundIds.contains(item.id),
                onTap: () => onFound(item),
              ),
            ),
        ],
      ),
    );
  }
}

class _TemplateHotspot extends StatefulWidget {
  const _TemplateHotspot({
    required this.item,
    required this.isFound,
    required this.isHinted,
    required this.onTap,
  });

  final TemplateObserveItem item;
  final bool isFound;
  final bool isHinted;
  final VoidCallback onTap;

  @override
  State<_TemplateHotspot> createState() => _TemplateHotspotState();
}

class _TemplateHotspotState extends State<_TemplateHotspot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final found = widget.isFound;
    final color = found ? GameColors.safe : GameColors.banana;

    return Semantics(
      button: true,
      label: widget.item.label,
      child: SmartStepsPressEffect(
        enabled: !found,
        child: GestureDetector(
          onTap: found ? null : widget.onTap,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final pulse =
                  1 + math.sin(_controller.value * math.pi * 2) * 0.05;
              return Transform.scale(scale: found ? 1 : pulse, child: child);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: widget.isHinted ? 68 : 58,
                  height: widget.isHinted ? 68 : 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: found ? 0.24 : 0.28),
                    border: Border.all(
                      color: found ? GameColors.safe : Colors.white,
                      width: found ? 4 : 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(
                          alpha: widget.isHinted ? 0.38 : 0.20,
                        ),
                        blurRadius: widget.isHinted ? 22 : 14,
                        spreadRadius: widget.isHinted ? 5 : 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    found ? Icons.check_circle_rounded : widget.item.icon,
                    color: found ? GameColors.safe : GameColors.ink,
                    size: found ? 34 : 28,
                  ),
                ),
                if (found) ...[
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: GameColors.safe,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1F25324B),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      widget.item.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
