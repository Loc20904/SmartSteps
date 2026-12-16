import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class KidChoiceCard extends StatelessWidget {
  const KidChoiceCard({
    super.key,
    required this.choice,
    required this.letter,
    required this.isSelected,
    required this.isHighlighted,
    required this.isNarrating,
    required this.isCompact,
    required this.onTap,
  });

  final LessonChoice choice;
  final String letter;
  final bool isSelected;
  final bool isHighlighted;
  final bool isNarrating;
  final bool isCompact;
  final VoidCallback onTap;

  Widget _choiceImage() {
    // Keep the object in the child's hands above the caption on short cards.
    const outlet = 'assets/images/flashCard/outlet/a.webp';
    final alignment = switch (choice.imageAsset) {
      outlet => Alignment.bottomCenter,
      'assets/images/supermarket-staff.webp' ||
      'assets/images/pond-guard.webp' => const Alignment(0, -.30),
      _ => Alignment.center,
    };
    final image = Image.asset(
      choice.imageAsset,
      fit: BoxFit.cover,
      alignment: alignment,
    );
    if (choice.imageAsset != outlet) return image;
    return ColoredBox(
      color: const Color(0xffe7bc91),
      child: Padding(
        padding: EdgeInsets.only(bottom: isCompact ? 32 : 44),
        child: image,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDanger = choice.tone == ChoiceTone.danger;
    final accent = isDanger ? GameColors.danger : GameColors.safe;
    final isEmphasized = isHighlighted || isSelected;
    final highlightColor = isHighlighted ? GameColors.banana : accent;

    return Semantics(
      button: true,
      selected: isSelected,
      label: choice.accessibilityLabel,
      child: AnimatedScale(
        scale: isHighlighted ? 1.09 : (isSelected ? 1.04 : 1),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: Material(
          color: Colors.transparent,
          child: SmartStepsPressEffect(
            playSound: false,
            hoverBorderRadius: 30,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(30),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isEmphasized ? highlightColor : Colors.white,
                    width: isHighlighted ? 8 : (isSelected ? 6 : 5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: highlightColor.withValues(
                        alpha: isHighlighted ? 0.42 : 0.18,
                      ),
                      blurRadius: isHighlighted ? 34 : 18,
                      spreadRadius: isHighlighted ? 4 : 0,
                      offset: const Offset(0, 12),
                    ),
                    if (isHighlighted)
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.82),
                        blurRadius: 0,
                        spreadRadius: 3,
                      ),
                    const BoxShadow(
                      color: Color(0x2425324B),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (choice.imageAsset.isEmpty)
                      ColoredBox(
                        color: letter == 'A'
                            ? const Color(0xffa7e5ff)
                            : const Color(0xffffda8d),
                        child: Align(
                          alignment: const Alignment(0, -.52),
                          child: FractionallySizedBox(
                            heightFactor: .43,
                            child: FittedBox(
                              child: Text(
                                letter,
                                style: const TextStyle(
                                  fontSize: 68,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Color(0x50213755),
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      _choiceImage(),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.10),
                            Colors.black.withValues(alpha: 0.34),
                          ],
                        ),
                      ),
                    ),
                    if (isHighlighted)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: GameColors.banana.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.94),
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: isCompact ? 8 : 12,
                      right: isCompact ? 8 : 12,
                      bottom: isCompact ? 8 : 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.28),
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x3325324B),
                              blurRadius: 14,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 10 : 14,
                            vertical: isCompact ? 8 : 10,
                          ),
                          child: Text(
                            choice.label,
                            maxLines: isCompact ? 4 : 3,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: GameColors.ink,
                              fontSize: isCompact ? 17 : 22,
                              fontWeight: FontWeight.w900,
                              height: 1.08,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isNarrating)
                      Positioned(
                        left: isCompact ? 8 : 12,
                        top: isCompact ? 8 : 12,
                        child: _ListeningIndicator(color: GameColors.banana),
                      ),
                    if (isHighlighted)
                      const Positioned(
                        right: 12,
                        top: 12,
                        child: _CardTapSelectHint(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ListeningIndicator extends StatefulWidget {
  const _ListeningIndicator({required this.color});

  final Color color;

  @override
  State<_ListeningIndicator> createState() => _ListeningIndicatorState();
}

class _ListeningIndicatorState extends State<_ListeningIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.color.withValues(alpha: 0.78),
              width: 4,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2025324B),
                blurRadius: 16,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              final phase = (_controller.value + index * 0.18) % 1.0;
              final height = 10 + Curves.easeInOutSine.transform(phase) * 17;

              return Container(
                width: 5,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: GameColors.ink,
                  borderRadius: BorderRadius.circular(999),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _CardTapSelectHint extends StatefulWidget {
  const _CardTapSelectHint();

  @override
  State<_CardTapSelectHint> createState() => _CardTapSelectHintState();
}

class _CardTapSelectHintState extends State<_CardTapSelectHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Nhấn lại để chọn đáp án',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final pulse = Curves.easeInOutSine.transform(_controller.value);

          return Transform.scale(
            scale: 1 + pulse * 0.12,
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: GameColors.banana,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.92),
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: GameColors.banana.withValues(alpha: 0.32),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.touch_app_rounded,
                color: GameColors.ink,
                size: 31,
              ),
            ),
          );
        },
      ),
    );
  }
}

class TapActionPill extends StatelessWidget {
  const TapActionPill({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.progress,
  });

  final String label;
  final IconData icon;
  final Color color;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final pulse = 1 + math.sin(progress * math.pi * 2) * 0.08;

    return Semantics(
      label: label,
      child: Transform.scale(
        scale: pulse,
        child: Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.72), width: 4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x3325324B),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Icon(icon, color: GameColors.ink, size: 38),
        ),
      ),
    );
  }
}
