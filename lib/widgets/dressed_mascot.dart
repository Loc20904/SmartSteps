import 'package:flutter/material.dart';
import '../models/lesson_assets.dart';
import '../models/mascot_profile.dart';

class MascotScope extends InheritedNotifier<ValueNotifier<MascotProfile>> {
  const MascotScope({super.key, required super.notifier, required super.child});
  static String wearing(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<MascotScope>()
          ?.notifier
          ?.value
          .wearing ??
      '';
}

/// Draw the outfit inside the same transform as the cat, including voice poses.
class MascotImage extends StatelessWidget {
  const MascotImage(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.item,
    this.cacheWidth,
    this.frameBuilder,
    this.filterQuality = FilterQuality.medium,
    this.excludeFromSemantics = true,
    this.fit = BoxFit.contain,
  });
  final String asset;
  final double? width, height;
  final int? cacheWidth;
  final String? item;
  final ImageFrameBuilder? frameBuilder;
  final FilterQuality filterQuality;
  final bool excludeFromSemantics;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final outfit = item ?? MascotScope.wearing(context);
    return Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: cacheWidth,
      filterQuality: filterQuality,
      excludeFromSemantics: excludeFromSemantics,
      frameBuilder: (context, image, frame, sync) {
        Widget cat = image;
        if (frame != null && MascotProfile.names.containsKey(outfit)) {
          cat = CustomPaint(
            foregroundPainter: _Outfit(asset, outfit),
            child: image,
          );
          if (outfit != 'bow') {
            cat = Transform.scale(
              alignment: Alignment.bottomCenter,
              scale: asset == LessonAssets.mascotSad ? .85 : .92,
              child: cat,
            );
          }
        }
        return frameBuilder?.call(context, cat, frame, sync) ?? cat;
      },
    );
  }
}

class AccessoryIcon extends StatelessWidget {
  const AccessoryIcon(this.item, {super.key, this.width = 44});
  final String item;
  final double width;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, width * .7), painter: _Accessory(item));
}

class _Outfit extends CustomPainter {
  const _Outfit(this.asset, this.item);
  final String asset, item;
  @override
  void paint(Canvas canvas, Size size) {
    // Head centre, brim height, neck centre and collar height on each source.
    final (x, y, nx, ny) = switch (asset) {
      LessonAssets.mascotHappyWave => (.55, .245, .60, .68),
      LessonAssets.mascotSpeaking => (.36, .245, .365, .62),
      LessonAssets.mascotSad => (.49, .15, .49, .74),
      LessonAssets.mascotSinging => (.47, .20, .47, .69),
      LessonAssets.mascotConfident => (.50, .23, .49, .74),
      LessonAssets.mascotSulking => (.51, .20, .51, .66),
      _ => (.48, .20, .48, .66),
    };
    final source = asset == LessonAssets.mascotSad
        ? const Size(512, 512)
        : const Size(2629, 2853);
    final bounds = Alignment.center.inscribe(
      applyBoxFit(BoxFit.contain, source, size).destination,
      Offset.zero & size,
    );
    final bow = item == 'bow';
    final width =
        bounds.width *
        (bow
            ? .27
            : item == 'cap'
            ? .49
            : .39) *
        (asset == LessonAssets.mascotSpeaking ? .8 : 1);
    canvas.save();
    canvas.translate(
      bounds.left + bounds.width * (bow ? nx : x) - width * .5,
      bounds.top +
          bounds.height * (bow ? ny : y) -
          width *
              (bow
                  ? .35
                  : item == 'cap'
                  ? .51
                  : .60),
    );
    _Accessory(item).paint(canvas, Size(width, width * .7));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Outfit old) => asset != old.asset || item != old.item;
}

class _Accessory extends CustomPainter {
  const _Accessory(this.item);
  final String item;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 70);
    final paint = Paint()..strokeJoin = StrokeJoin.round;
    void fill(Path path, int color) {
      canvas.drawPath(
        path,
        paint
          ..color = const Color(0xff452d54)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6,
      );
      canvas.drawPath(
        path,
        paint
          ..style = PaintingStyle.fill
          ..color = Color(color),
      );
    }

    if (item == 'bow') {
      fill(
        Path()
          ..moveTo(50, 32)
          ..quadraticBezierTo(0, -15, 6, 37)
          ..quadraticBezierTo(0, 80, 50, 40)
          ..quadraticBezierTo(99, 80, 94, 35)
          ..quadraticBezierTo(99, -10, 50, 32)
          ..close(),
        0xfff74977,
      );
      canvas.drawCircle(
        const Offset(50, 35),
        12,
        paint..color = const Color(0xffffda52),
      );
    } else if (item == 'cap') {
      fill(
        Path()
          ..moveTo(12, 51)
          ..cubicTo(12, -8, 80, -5, 82, 51)
          ..close(),
        0xff5485ff,
      );
      fill(
        Path()
          ..moveTo(11, 51)
          ..lineTo(95, 51)
          ..quadraticBezierTo(100, 68, 11, 51)
          ..close(),
        0xff71dfec,
      );
    } else {
      fill(
        Path()
          ..moveTo(12, 60)
          ..lineTo(3, 14)
          ..lineTo(29, 35)
          ..lineTo(50, 4)
          ..lineTo(71, 35)
          ..lineTo(97, 14)
          ..lineTo(88, 60)
          ..close(),
        0xffffcc28,
      );
      canvas.drawCircle(
        const Offset(50, 43),
        9,
        paint..color = const Color(0xfffc5573),
      );
    }
  }

  @override
  bool shouldRepaint(_Accessory old) => item != old.item;
}
