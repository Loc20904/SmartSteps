import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/models/island_catalog.dart';
import 'package:smartsteps/screens/home/island_completion_dialog.dart';

void main() {
  for (final finished in [false, true]) {
    testWidgets('Island ceremony navigation, finished=$finished', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = finished
          ? const Size(568, 320)
          : const Size(320, 568);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var home = false, explore = false;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: finished),
            child: IslandCompletionDialog(
              completedIsland: fallbackIslandEntries.first,
              completedCount: 2,
              nextIsland: fallbackIslandEntries[1],
              allLessonsCompleted: finished,
              onExploreNext: () => explore = true,
              onBackHome: () => home = true,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('2/2'), findsOneWidget);
      expect(
        find.text('Đảo Tình Bạn'),
        finished ? findsNothing : findsOneWidget,
      );
      final action = find.text(finished ? 'Về trang chủ' : 'Khám phá ngay');
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pump(const Duration(milliseconds: 400));
      expect(home, finished);
      expect(explore, !finished);
    });
  }
}
