import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/data/lesson_completion.dart';
import 'package:smartsteps/data/lesson_mapper.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/models/situation.dart';
import 'package:smartsteps/services/local_profile_storage.dart';
import 'package:smartsteps/services/situation_service.dart';
import 'package:smartsteps/view_models/home_view_model.dart';
import 'package:smartsteps/view_models/lesson_flow.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalog = SituationService();
  Future<SafetyLesson> lesson(int id) async =>
      lessonFromSituation(await catalog.getSituationDetail(id));

  for (final id in [101, 102, 103, 201, 202, 203, 301, 302, 303]) {
    test('Lesson $id supports retry, completion and restart', () async {
      final data = await lesson(id);
      final flow = LessonFlow(data);
      final initial = id < 200 ? LessonPhase.introVideo : LessonPhase.opening;
      expect(flow.phase, initial);
      flow.finishObservation();
      expect(flow.phase, LessonPhase.introVideo);
      expect(flow.finishVideo(), isTrue);
      expect(flow.finishVideo(), isFalse);
      flow.choose('invalid');
      expect(flow.phase, LessonPhase.inspectObject);
      flow.choose(data.choices.firstWhere((c) => !c.isCorrect).id);
      expect(flow.phase, LessonPhase.wrongVideo);
      flow.finishVideo();
      expect(flow.phase, LessonPhase.wrong);
      flow.retry();
      expect(flow.selected, isNull);
      flow.choose(data.choices.firstWhere((c) => c.isCorrect).id);
      expect(flow.phase, LessonPhase.correctVideo);
      flow.finishVideo();
      expect(flow.phase, LessonPhase.miniChallenge);
      expect(flow.finishChallenge(), isTrue);
      expect(flow.phase, LessonPhase.parent);
      expect(flow.finishChallenge(), isFalse);
      flow.restart();
      expect(flow.phase, initial);
      expect(flow.selected, isNull);
    });
  }

  test(
    'Only the next published lesson and completed lessons can be played',
    () async {
      final model = HomeViewModel(catalog);
      addTearDown(model.dispose);
      await model.loadCatalog();
      expect(model.journey.next?.situationId, 101);
      expect(await model.selectIsland(model.islands[1]), isFalse);
      expect(await model.selectSuggestion(201, 2), isFalse);
      await model.selectIsland(model.islands.first);
      expect(await model.selectLesson(model.situations[1]), isFalse);
      expect(model.canStart, isFalse);
      model.setCompleted({101});
      expect(model.journey.next?.situationId, 102);
      expect(await model.selectLesson(model.situations[1]), isTrue);
      expect(model.journey.cleared(1), isFalse);
      model.setCompleted({101, 102, 103});
      expect(model.journey.done, {101, 102, 103});
      expect(model.journey.next?.situationId, 201);
      expect(model.journey.cleared(1), isTrue);
      expect(await model.selectLesson(model.situations.first), isTrue);
      for (final id in [202, 203]) {
        expect(await model.selectSuggestion(id, id ~/ 100), isFalse);
      }
      expect(await model.selectSuggestion(201, 2), isTrue);
      expect(await model.selectSuggestion(202, 2), isFalse);
      model.setCompleted({101, 102, 103, 201});
      expect(model.journey.next?.situationId, 202);
      expect(model.journey.cleared(2), isFalse);
      model.setCompleted({101, 102, 103, 201, 202});
      expect(model.journey.next?.situationId, 203);
      expect(model.journey.cleared(2), isFalse);
      model.setCompleted({101, 102, 103, 201, 202, 203});
      expect(model.journey.cleared(2), isTrue);
      expect(model.journey.next?.situationId, 301);
      model.setCompleted({303, 101, 999});
      expect(model.journey.done.length, 2);
      expect(await model.selectSuggestion(303, 3), isTrue);
      expect(model.journey.next?.situationId, 102);
      expect(await model.selectSuggestion(302, 3), isFalse);
      model.setCompleted(model.journey.steps.map((s) => s.situationId).toSet());
      expect(model.journey.finished, isTrue);
      expect(model.journey.next, isNull);
    },
  );

  test(
    'Completing all video lessons opens just one new step at a time',
    () async {
      final model = HomeViewModel(catalog);
      addTearDown(model.dispose);
      await model.loadCatalog();
      var journey = model.journey;
      expect(journey.catalog.length, 9);
      expect(journey.steps.map((s) => s.situationId), [
        101,
        102,
        103,
        201,
        202,
        203,
        301,
        302,
        303,
      ]);
      for (final step in journey.steps) {
        expect(journey.next, step);
        expect(
          journey.steps.where((s) => journey.canPlay(s.situationId)).length,
          journey.done.length + 1,
        );
        journey = journey.after(step.situationId);
        expect(journey.following(step.situationId), journey.next);
        expect(journey.after(step.situationId).done, journey.done);
      }
      expect(journey.finished, isTrue);
    },
  );
  test(
    'A failed write can be retried, duplicate events only count once',
    () async {
      final storage = _Storage();
      final data = await lesson(101);
      final completion = LessonCompletion();
      await expectLater(completion.save(data, storage), throwsStateError);
      expect(completion.status, CompletionStatus.failed);
      storage.fail = false;
      final pending = completion.save(data, storage);
      expect(completion.status, CompletionStatus.saving);
      expect(await completion.save(data, storage), isNull);
      expect((await pending)!.totalSkillPoints, 1);
      expect(completion.status, CompletionStatus.saved);
      expect(await completion.save(data, storage), isNull);
      await LessonCompletion().save(data, storage);
      expect(storage.profile.skillProgress.single.completedCount, 2);
      expect(storage.profile.totalSkillPoints, 2);
    },
  );

  test(
    'Late detail cannot overwrite a newer selection or reopen an island',
    () async {
      final service = _DelayedCatalog();
      final model = HomeViewModel(service);
      addTearDown(model.dispose);
      await model.loadCatalog();
      model.setCompleted({101, 102, 103, 201, 202, 203, 301, 302});
      await model.selectIsland(model.islands.last);
      final old = model.selectLesson(model.situations.first);
      expect(await model.selectLesson(model.situations[1]), isTrue);
      service.pending.complete(await catalog.getSituationDetail(301));
      expect(await old, isFalse);
      expect(model.activeLesson!.situationId, 302);
      final next = model.selectLesson(model.situations.last);
      model.showIslands();
      expect(await next, isFalse);
      expect(model.activeLesson, isNull);
    },
  );

  test(
    'Combined narration keeps the original question and choice cues',
    () async {
      for (final entry in const {
        101: [3240, 1370, 940],
        102: [2235, 1480, 2080],
        103: [3596, 1843, 2396],
        302: [3060, 3000, 3177],
        303: [4594, 2253, 1150],
        201: [2660, 3070, 3580],
        202: [3350, 1770, 4970],
        203: [3250, 4250, 3600],
        301: [2490, 1630, 1180],
      }.entries) {
        final data = await lesson(entry.key);
        final track = data.openingNarration!;
        expect(track.asset, endsWith('.m4a'));
        expect(track.cues.map((cue) => cue.id), [
          'question',
          ...data.choices.map((c) => c.id),
        ]);
        expect(
          track.cues.map((cue) => cue.duration.inMilliseconds),
          entry.value,
        );
      }
    },
  );
}

class _DelayedCatalog extends SituationService {
  final pending = Completer<SituationDetail>();
  @override
  Future<SituationDetail> getSituationDetail(int situationId) =>
      situationId == 301
      ? pending.future
      : super.getSituationDetail(situationId);
}

class _Storage extends LocalProfileStorage {
  bool fail = true;
  ChildProfile profile = ChildProfile.fromJson({});
  @override
  Future<ChildProfile?> readProfile() async => profile;
  @override
  Future<void> saveProfile(ChildProfile profile) async {
    if (fail) throw StateError('Simulated write failure');
    this.profile = profile;
  }
}
