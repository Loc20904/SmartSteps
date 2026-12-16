import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/app/boot_splash.dart';
import 'package:smartsteps/screens/lesson/wrong_feedback.dart';
import 'package:smartsteps/widgets/mascot_portal.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

void main() {
  testWidgets('Welcome accepts taps on the background, mascot and text', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(home: MagicIntro(onEnter: () => taps++)),
    );
    await tester.tapAt(const Offset(790, 590));
    await tester.tap(find.byType(MascotPortal));
    await tester.tap(find.text('Thế giới kỳ diệu'));
    expect(taps, 3);
  });

  for (final scene in PortalScene.values) {
    testWidgets(
      '$scene stays animated after entry and loops without restarting',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox.square(
                dimension: 300,
                child: MascotPortal(scene: scene),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 12));
        final cat = find.byType(Image).first;
        final initial = tester.getCenter(cat);
        await tester.pump(const Duration(milliseconds: 750));
        final lifted = tester.getCenter(cat);
        expect(lifted.dy, lessThan(initial.dy));
        await tester.pump(const Duration(seconds: 12));
        expect(tester.getCenter(cat).dy, closeTo(lifted.dy, .001));
        await tester.pumpWidget(const SizedBox.shrink());
        expect(tester.binding.transientCallbackCount, 0);
      },
    );
  }
  testWidgets('Quick tap gives feedback and does not defer the action', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SmartStepsPressEffect(
            child: GestureDetector(
              onTap: () => taps++,
              child: const Text('Tap'),
            ),
          ),
        ),
      ),
    );
    final label = find.text('Tap');
    final original = tester.getCenter(label);
    await tester.tap(label);
    expect(taps, 1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(tester.getCenter(label).dy, greaterThan(original.dy));
    await tester.pumpAndSettle();
    expect(tester.getCenter(label), original);
  });

  for (final size in [const Size(320, 568), const Size(740, 360)]) {
    testWidgets('Reduced motion intro and hint at $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Widget wrap(Widget child) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: size, disableAnimations: true),
          child: child,
        ),
      );
      var taps = 0;
      await tester.pumpWidget(wrap(MagicIntro(onEnter: () => taps++)));
      expect(find.byType(FilledButton), findsNothing);
      await tester.tapAt(const Offset(3, 3));
      expect(taps, 1);
      await tester.pumpWidget(
        wrap(
          Scaffold(
            body: Stack(
              children: [
                WrongFeedbackOverlay(
                  hint: 'Gọi người lớn',
                  body: 'Đồ vật nhỏ có thể làm con bị hóc.',
                  actionLabel: 'Thử lại',
                  onAction: () => taps++,
                  onClose: () {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Xem gợi ý'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Gọi người lớn'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      expect(taps, 2);
    });
  }
}
