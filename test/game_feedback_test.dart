import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/widgets/game_feedback.dart';

void main() {
  testWidgets('Result layers never intercept taps and stop on replay', (
    tester,
  ) async {
    int taps = 0;
    Widget stage({bool won = false, bool retry = false, bool still = false}) =>
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: still),
            child: GameFeedback(
              won: won,
              retry: retry,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
    await tester.pumpWidget(stage(retry: true));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(RetryGlow), findsOneWidget);
    await tester.tapAt(const Offset(2, 120));
    await tester.pumpWidget(stage(won: true));
    await tester.pump(const Duration(milliseconds: 4500));
    expect(find.byType(ConfettiShower), findsOneWidget);
    expect(find.byType(RetryGlow), findsNothing);
    await tester.tapAt(const Offset(60, 160));
    expect(taps, 2);
    await tester.pumpWidget(stage(won: true, still: true));
    await tester.pumpAndSettle();
    await tester.pumpWidget(stage());
    expect(find.byType(ConfettiShower), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
