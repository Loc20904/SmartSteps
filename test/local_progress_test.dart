import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/data/lesson_completion.dart';
import 'package:smartsteps/data/lesson_mapper.dart';
import 'package:smartsteps/models/app_feedback.dart';
import 'package:smartsteps/services/local_profile_storage.dart';
import 'package:smartsteps/services/situation_service.dart';
import 'package:smartsteps/view_models/parent_report_view_model.dart';

void main() {
  test('Local profile, progress and feedback survive a fresh read', () async {
    final directory = await Directory.systemTemp.createTemp('smartsteps-test-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/child_profile.json');
    await file.writeAsString('{"childName":"An","age":"6","isPremium":true}');
    final storage = LocalProfileStorage(directoryOverride: directory);
    final catalog = SituationService();
    for (final id in [303, 101, 303]) {
      final data = await catalog.getSituationDetail(id);
      await LessonCompletion().save(lessonFromSituation(data), storage);
    }
    await storage.markFirstExitObserved();
    expect(await storage.shouldPromptFeedbackAfterFirstExit(), isTrue);
    await storage.feedback.saveAppFeedback(
      AppFeedbackEntry(
        id: 'test',
        source: 'after_first_exit',
        submittedAt: DateTime.utc(2026),
        experienceRating: 5,
        childEngagementRating: 4,
        effectivenessRating: 4,
        ageFit: 'yes',
        improvementNote: 'Test',
      ),
    );

    final reopened = LocalProfileStorage(directoryOverride: directory);
    final report = ParentReportViewModel(catalog, reopened);
    addTearDown(report.dispose);
    await report.load([101, 303]);
    expect(report.entries.map((e) => e.situationId), [101, 303]);
    expect(report.error, isNull);
    expect(report.profile!.childName, 'An');
    expect(report.profile!.totalSkillPoints, 3);
    expect(report.profile!.completedLessonCount, 2);
    expect(report.entries.singleWhere((e) => e.situationId == 303).points, 2);
    expect(await reopened.shouldPromptFeedbackAfterFirstExit(), isFalse);
    final feedback = await reopened.feedback.readAppFeedbackEntries();
    expect(feedback.single.improvementNote, 'Test');
  });
}
