import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/services/situation_service.dart';
import 'package:smartsteps/data/lesson_mapper.dart';

void main() {
  test('Only the two pending lessons lack local video branches', () async {
    final catalog = SituationService();
    final lessons = await catalog.getSituations();
    expect(lessons, hasLength(9));
    final videos = <String>{};
    for (final summary in lessons) {
      expect(summary.status, 'Published');
      final lesson = await catalog.getSituationDetail(summary.situationId);
      final pending = const {202, 203}.contains(summary.situationId);
      expect(
        lesson.steps
            .where((step) => step.mediaUrl != null)
            .map((step) => step.stepType),
        pending ? isEmpty : unorderedEquals(['Intro', 'Story', 'Result']),
        reason: summary.title,
      );
      for (final step in lesson.steps) {
        final path = step.mediaUrl;
        if (path == null || path.isEmpty) continue;
        expect(path, startsWith('assets/videos/'));
        videos.add(path);
      }
    }
    expect(videos, hasLength(21));
    for (final path in videos) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: path);
      final header = String.fromCharCodes(await file.openRead(0, 32).first);
      expect(header, contains('ftyp'), reason: path);
    }
  });

  test('Portrait video branches match the topic and answer', () async {
    final catalog = SituationService();
    const topics = {
      102: 'outlet',
      103: 'hot-water',
      201: 'stranger',
      301: 'crossroad',
      302: 'supermarket',
      303: 'pond',
    };
    for (final entry in topics.entries) {
      final lesson = await catalog.getSituationDetail(entry.key);
      final prefix = 'assets/videos/${entry.value}';
      expect(
        {
          for (final step in lesson.steps)
            if (step.mediaUrl != null) step.stepType: step.mediaUrl,
        },
        {
          'Intro': '$prefix-intro.mp4',
          'Story': '$prefix-wrong.mp4',
          'Result': '$prefix-correct.mp4',
        },
      );
      final card = lesson.flashcard!;
      expect(card.correctAnswer, 'B');
    }
  });

  test(
    'Every playable lesson has both images and all four audio tracks',
    () async {
      final catalog = SituationService();
      for (final id in [101, 102, 103, 201, 301, 302, 303]) {
        final detail = await catalog.getSituationDetail(id);
        final card = detail.flashcard!;
        final narration = lessonFromSituation(detail).openingNarration!;
        expect(File(narration.asset).lengthSync(), greaterThan(0));
        for (final path in [
          card.questionVoiceUrl,
          card.optionAVoiceUrl,
          card.optionBVoiceUrl,
        ]) {
          expect(File(path!).lengthSync(), greaterThan(0), reason: path);
        }
        for (final image in [card.optionAImageUrl, card.optionBImageUrl]) {
          expect(File(image!).existsSync(), isTrue, reason: image);
        }
      }
    },
  );
}
