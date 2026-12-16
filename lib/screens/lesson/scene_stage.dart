import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/screens/lesson/lesson_decorations.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/game_components.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class SceneStage extends StatelessWidget {
  const SceneStage({
    super.key,
    required this.lesson,
    required this.phase,
    required this.onInspectObject,
  });

  final SafetyLesson lesson;
  final LessonPhase phase;
  final VoidCallback onInspectObject;

  bool get _isObjectActive => phase == LessonPhase.opening;
  bool get _isWrong => phase == LessonPhase.wrong;
  bool get _showMother {
    return phase == LessonPhase.parent;
  }

  String get _characterAsset {
    switch (phase) {
      case LessonPhase.wrong:
      case LessonPhase.wrongVideo:
        return LessonAssets.childChoking;
      case LessonPhase.correctVideo:
      case LessonPhase.miniChallenge:
      case LessonPhase.parent:
        return LessonAssets.childHappy;
      case LessonPhase.introVideo:
      case LessonPhase.opening:
      case LessonPhase.inspectObject:
        return LessonAssets.kid;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StageFrame(
      semanticLabel: lesson.sceneTitle,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final compact = width < 430;

          return _WrongScreenShake(
            isActive: _isWrong,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Image.asset(
                    LessonAssets.livingRoom,
                    fit: BoxFit.cover,
                    alignment: compact
                        ? Alignment.center
                        : Alignment.centerRight,
                  ),
                ),
                const Positioned.fill(child: WarmSceneOverlay()),
                Positioned(
                  left: compact ? 20 : width * 0.12,
                  bottom: compact ? 26 : 58,
                  child: _HazardSpot(
                    isActive: _isObjectActive,
                    hint: lesson.openingHint,
                    onTap: onInspectObject,
                  ),
                ),
                Positioned(
                  right: compact ? -10 : width * 0.06,
                  bottom: compact ? 2 : 18,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 360),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position:
                              Tween<Offset>(
                                begin: const Offset(0.08, 0.04),
                                end: Offset.zero,
                              ).animate(
                                CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutBack,
                                ),
                              ),
                          child: child,
                        ),
                      );
                    },
                    child: Image.asset(
                      _characterAsset,
                      key: ValueKey(_characterAsset),
                      width: compact ? width * 0.48 : width * 0.36,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                if (_showMother)
                  Positioned(
                    right: compact ? width * 0.32 : width * 0.33,
                    bottom: compact ? 10 : 28,
                    child: FloatingImage(
                      asset: LessonAssets.mother,
                      width: compact ? width * 0.27 : width * 0.22,
                      delay: const Duration(milliseconds: 220),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WrongScreenShake extends StatefulWidget {
  const _WrongScreenShake({required this.isActive, required this.child});

  final bool isActive;
  final Widget child;

  @override
  State<_WrongScreenShake> createState() => _WrongScreenShakeState();
}

class _WrongScreenShakeState extends State<_WrongScreenShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    if (widget.isActive) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _WrongScreenShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _controller.forward(from: 0);
    }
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
      child: widget.child,
      builder: (context, child) {
        if (!widget.isActive) {
          return child!;
        }

        final fade = 1 - Curves.easeOutCubic.transform(_controller.value);
        final dx = math.sin(_controller.value * math.pi * 8) * 5 * fade;
        final dy = math.cos(_controller.value * math.pi * 6) * 2 * fade;

        return Transform.translate(offset: Offset(dx, dy), child: child);
      },
    );
  }
}

class _HazardSpot extends StatefulWidget {
  const _HazardSpot({
    required this.isActive,
    required this.hint,
    required this.onTap,
  });

  final bool isActive;
  final String hint;
  final VoidCallback onTap;

  @override
  State<_HazardSpot> createState() => _HazardSpotState();
}

class _HazardSpotState extends State<_HazardSpot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.isActive,
      label: widget.hint,
      child: SmartStepsPressEffect(
        enabled: widget.isActive,
        child: GestureDetector(
          key: const ValueKey('hazard-spot'),
          onTap: widget.isActive ? widget.onTap : null,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final pulse =
                  1 + math.sin(_controller.value * math.pi * 2) * 0.06;
              final lift = math.sin(_controller.value * math.pi * 2) * -5;

              return Transform.translate(
                offset: Offset(0, widget.isActive ? lift : 0),
                child: Transform.scale(
                  scale: widget.isActive ? pulse : 1,
                  child: child,
                ),
              );
            },
            child: SizedBox(
              width: 118,
              height: 132,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  if (widget.isActive)
                    Positioned(
                      bottom: 82,
                      child: _HintBubble(label: widget.hint),
                    ),
                  Positioned(
                    bottom: 0,
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: GameColors.banana.withValues(alpha: 0.26),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.72),
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: GameColors.banana.withValues(alpha: 0.32),
                            blurRadius: widget.isActive ? 28 : 12,
                            spreadRadius: widget.isActive ? 8 : 0,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    child: Image.asset(
                      LessonAssets.ball,
                      width: 65,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const Positioned(
                    right: 18,
                    bottom: 54,
                    child: Sparkle(size: 11),
                  ),
                  const Positioned(
                    left: 18,
                    bottom: 22,
                    child: Sparkle(size: 8),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HintBubble extends StatelessWidget {
  const _HintBubble({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2425324B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: GameColors.ink,
          fontSize: 14,
          fontWeight: FontWeight.w900,
          height: 1.1,
        ),
      ),
    );
  }
}
