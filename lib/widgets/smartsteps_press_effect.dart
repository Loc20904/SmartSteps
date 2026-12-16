import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../services/app_audio_controller.dart';

class SmartStepsPressEffect extends StatefulWidget {
  const SmartStepsPressEffect({
    super.key,
    required this.child,
    this.enabled = true,
    this.playSound = true,
    this.pressedScale = 0.96,
    this.hoverBorderRadius,
  });

  final Widget child;
  final bool enabled;
  final bool playSound;
  final double pressedScale;

  /// Cards use a neutral outline so hovering cannot suggest a correct answer.
  final double? hoverBorderRadius;

  @override
  State<SmartStepsPressEffect> createState() => _SmartStepsPressEffectState();
}

class _SmartStepsPressEffectState extends State<SmartStepsPressEffect>
    with SingleTickerProviderStateMixin {
  late final _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 75),
    reverseDuration: const Duration(milliseconds: 175),
  );
  int? _pointer;
  bool _hovered = false;

  void _enter(PointerEnterEvent event) {
    if (event.kind == PointerDeviceKind.touch || event.buttons != 0) return;
    setState(() => _hovered = true);
  }

  void _exit(PointerExitEvent event) {
    if (_hovered) setState(() => _hovered = false);
  }

  void _down(PointerDownEvent event) {
    if (!widget.enabled || _pointer != null) return;
    _pointer = event.pointer;
    if (widget.playSound) {
      SmartStepsAudioScope.maybeOf(context)?.playButtonTap();
    }
    _press.forward();
  }

  Future<void> _release(PointerEvent event) async {
    if (event.pointer != _pointer) return;
    _pointer = null;
    // Finish the downstroke even when up and down arrive in one frame.
    if (event is PointerUpEvent) await _press.forward();
    if (mounted && _pointer == null) _press.reverse();
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.enabled;
    // Keep the hit area fixed as the visual lifts off the page.
    return MouseRegion(
      hitTestBehavior: HitTestBehavior.deferToChild,
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: _enter,
      onExit: _exit,
      child: Listener(
        onPointerDown: _down,
        onPointerUp: _release,
        onPointerCancel: _release,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: enabled && _hovered ? 1 : 0),
          duration: still || !enabled
              ? Duration.zero
              : const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: widget.child,
          builder: (context, hover, content) => AnimatedBuilder(
            animation: _press,
            child: content,
            builder: (context, child) {
              final t = _press.isForwardOrCompleted
                  ? Curves.easeOut.transform(_press.value)
                  : 1 - Curves.easeOutBack.transform(1 - _press.value);
              final emphasis = hover * (1 - _press.value);
              final radius = widget.hoverBorderRadius;
              if (still) {
                return Opacity(
                  opacity: 1 - .18 * _press.value - .12 * emphasis,
                  child: child,
                );
              }
              return Transform.translate(
                offset: Offset(0, 3 * t - 3 * emphasis),
                transformHitTests: false,
                child: Transform.scale(
                  scale:
                      1 -
                      (1 - widget.pressedScale) * t +
                      (radius == null ? .025 : .008) * emphasis,
                  transformHitTests: false,
                  child: radius == null
                      ? child
                      : DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(radius),
                            border: Border.all(
                              color: const Color(
                                0xff2075ce,
                              ).withValues(alpha: emphasis),
                              width: 3,
                            ),
                          ),
                          child: child,
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
