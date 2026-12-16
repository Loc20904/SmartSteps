import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

void main() {
  const key = ValueKey('target');
  final target = find.byKey(key);
  Widget sample({
    bool enabled = true,
    bool still = false,
    VoidCallback? onTap,
  }) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Center(
        child: SmartStepsPressEffect(
          enabled: enabled,
          hoverBorderRadius: 20,
          child: GestureDetector(
            onTap: enabled ? onTap : null,
            child: const ColoredBox(
              key: key,
              color: Colors.white,
              child: SizedBox(width: 120, height: 80),
            ),
          ),
        ),
      ),
    ),
  );

  Future<TestGesture> mouseOver(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(target));
    await tester.pumpAndSettle();
    return mouse;
  }

  testWidgets('Hover lifts without activating and restores on exit', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(sample(onTap: () => taps++));
    final origin = tester.getCenter(target);
    final mouse = await mouseOver(tester);
    expect(tester.getCenter(target).dy, closeTo(origin.dy - 3, .01));
    expect(taps, 0);
    await mouse.down(origin);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(tester.getCenter(target).dy, greaterThan(origin.dy));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(tester.getCenter(target), origin);
  });

  testWidgets('Locked controls stay still under the pointer', (tester) async {
    await tester.pumpWidget(sample(enabled: false));
    final origin = tester.getCenter(target);
    await mouseOver(tester);
    expect(tester.getCenter(target), origin);
    await tester.pumpWidget(sample());
    await tester.pumpAndSettle();
    expect(tester.getCenter(target).dy, lessThan(origin.dy));
    await tester.pumpWidget(sample(enabled: false));
    await tester.pumpAndSettle();
    expect(tester.getCenter(target), origin);
  });

  testWidgets('Reduced motion changes opacity only', (tester) async {
    await tester.pumpWidget(sample(still: true));
    final origin = tester.getCenter(target);
    await mouseOver(tester);
    expect(tester.getCenter(target), origin);
    final opacity = find.descendant(
      of: find.byType(SmartStepsPressEffect),
      matching: find.byType(Opacity),
    );
    expect(tester.widget<Opacity>(opacity).opacity, lessThan(1));
  });

  testWidgets('Touch leaves no hover after release', (tester) async {
    var taps = 0;
    await tester.pumpWidget(sample(onTap: () => taps++));
    final origin = tester.getCenter(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.getCenter(target), origin);
  });
}
