import 'package:flutter/material.dart';

/// Subtle motion for a single point of interest, without moving its tap target.
class IdleMotion extends StatefulWidget {
  const IdleMotion({
    super.key,
    required this.child,
    this.active = true,
    this.travel = 4,
  });
  final Widget child;
  final bool active;
  final double travel;
  @override
  State<IdleMotion> createState() => _IdleMotionState();
}

class _IdleMotionState extends State<IdleMotion>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(IdleMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _sync();
  }

  void _sync() {
    if (widget.active && !MediaQuery.disableAnimationsOf(context)) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (_, child) => Transform.translate(
      transformHitTests: false,
      offset: Offset(
        0,
        -widget.travel * Curves.easeInOut.transform(_controller.value),
      ),
      child: child,
    ),
  );
}
