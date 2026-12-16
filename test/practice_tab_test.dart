import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/data/offline_situation_catalog.dart';
import 'package:smartsteps/models/lesson_journey.dart';
import 'package:smartsteps/models/practice_round.dart';
import 'package:smartsteps/screens/home/practice_tab.dart';

void main() {
  testWidgets('First practice leads to first playable lesson', (tester) async {
    int? started;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PracticeTabPage(
            journey: LessonJourney(offlineSituationDetails, {102}, {101}),
            onStart: (id, _) => started = id,
          ),
        ),
      ),
    );
    expect(find.text('Thử sức ngay'), findsNothing);
    await tester.tap(find.text('Vào màn đầu tiên'));
    await tester.pump();
    expect(started, 101);
  });

  testWidgets('Review only completed videos, retry and finish without credit', (
    tester,
  ) async {
    final journey = LessonJourney(
      offlineSituationDetails,
      {101, 102},
      {101, 201},
    );
    final card = practiceCards(journey.done).single;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PracticeTabPage(
            journey: journey,
            onStart: (_, _) => fail('Unexpected lesson'),
          ),
        ),
      ),
    );
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 550));
    }

    await tap('Thử sức ngay');
    await tap(card.optionA);
    expect(find.text(card.wrongFeedback!), findsOneWidget);
    await tap('Chọn lại');
    await tap(card.optionB);
    expect(find.text(card.correctFeedback!), findsOneWidget);
    await tap('Xem kết quả');
    expect(find.text('Giỏi quá!'), findsOneWidget);
    await tap('Ôn lại');
    expect(find.text(card.question), findsOneWidget);
    expect(journey.done, {101});
  });
}
