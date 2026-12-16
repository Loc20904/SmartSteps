import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartsteps/screens/home/island_labels.dart';
import 'package:smartsteps/screens/home/island_map_layout.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class IslandMapNodePositioner extends StatelessWidget {
  const IslandMapNodePositioner({
    super.key,
    required this.viewport,
    this.wideAnchor,
    required this.mapHeight,
    required this.slot,
    required this.child,
  });

  final Size viewport;
  final Offset? wideAnchor;
  final double mapHeight;
  final IslandMapSlot slot;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final anchor = wideAnchor ?? slot.anchor;
    final nodeWidth = wideAnchor != null
        ? math.min(
            354.0,
            math.min(viewport.width * .30, (mapHeight - 200) * .90),
          )
        : (viewport.width * slot.widthFactor)
              .clamp(slot.minWidth, slot.maxWidth)
              .toDouble();
    final nodeHeight = nodeWidth * 0.74 + 44;
    final left = (viewport.width * anchor.dx - nodeWidth / 2)
        .clamp(10.0, math.max(10.0, viewport.width - nodeWidth - 10))
        .toDouble();
    final top = (mapHeight * anchor.dy - nodeHeight / 2)
        .clamp(12.0, math.max(12.0, mapHeight - nodeHeight - 12))
        .toDouble();

    return Positioned(left: left, top: top, width: nodeWidth, child: child);
  }
}

class IslandMapNode extends StatelessWidget {
  const IslandMapNode({
    super.key,
    required this.title,
    required this.lessonCount,
    required this.slot,
    required this.onTap,
  });

  final String title;
  final int lessonCount;
  final IslandMapSlot slot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: SmartStepsPressEffect(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            splashColor: DuoColors.primaryYellow.withValues(alpha: 0.18),
            highlightColor: DuoColors.primaryYellow.withValues(alpha: 0.10),
            onTap: onTap,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: _IslandMapArt(asset: slot.asset, isLocked: false),
                ),
                Positioned(
                  left: 18,
                  bottom: 34,
                  child: IslandMapLabel(title: title, lessonCount: lessonCount),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HiddenIslandMapNode extends StatelessWidget {
  const HiddenIslandMapNode({
    super.key,
    required this.title,
    required this.slot,
  });

  final String title;
  final IslandMapSlot slot;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: _IslandMapArt(asset: slot.asset, isLocked: true),
          ),
          Positioned(
            left: 18,
            bottom: 34,
            child: IslandMapLockedLabel(title: title),
          ),
        ],
      ),
    );
  }
}

class _IslandMapArt extends StatelessWidget {
  const _IslandMapArt({required this.asset, required this.isLocked});

  final String asset;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(asset, fit: BoxFit.cover);

    return AspectRatio(
      aspectRatio: 1.36,
      child: CustomPaint(
        painter: const _IslandMapBlobShadowPainter(),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: ClipPath(
            clipper: const _IslandMapBlobClipper(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                isLocked
                    ? ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          Colors.white.withValues(alpha: 0.48),
                          BlendMode.srcATop,
                        ),
                        child: image,
                      )
                    : image,
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.25, -0.28),
                      radius: 0.95,
                      colors: [
                        Colors.white.withValues(alpha: isLocked ? 0.24 : 0.14),
                        Colors.transparent,
                        const Color(
                          0xFF58CC02,
                        ).withValues(alpha: isLocked ? 0.10 : 0.18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IslandMapBlobClipper extends CustomClipper<Path> {
  const _IslandMapBlobClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.13, h * 0.58)
      ..cubicTo(w * 0.02, h * 0.37, w * 0.12, h * 0.14, w * 0.34, h * 0.10)
      ..cubicTo(w * 0.48, h * 0.00, w * 0.72, h * 0.07, w * 0.86, h * 0.24)
      ..cubicTo(w * 1.02, h * 0.42, w * 0.91, h * 0.73, w * 0.70, h * 0.83)
      ..cubicTo(w * 0.49, h * 0.99, w * 0.24, h * 0.86, w * 0.13, h * 0.58)
      ..close();
  }

  @override
  bool shouldReclip(covariant _IslandMapBlobClipper oldClipper) => false;
}

class _IslandMapBlobShadowPainter extends CustomPainter {
  const _IslandMapBlobShadowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final clipper = const _IslandMapBlobClipper();
    final inset = 7.0;
    final innerSize = Size(size.width - inset * 2, size.height - inset * 2);
    final path = clipper.getClip(innerSize).shift(Offset(inset, inset));
    canvas.drawShadow(path, const Color(0x6625324B), 14, true);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = Colors.white.withValues(alpha: 0.82);
    canvas.drawPath(path, borderPaint);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..color = const Color(0x6658CC02);
    canvas.drawPath(path, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _IslandMapBlobShadowPainter oldDelegate) {
    return false;
  }
}
