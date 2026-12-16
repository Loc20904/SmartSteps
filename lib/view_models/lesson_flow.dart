import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/models/mission.dart';
import 'package:smartsteps/models/situation.dart';

/// One playthrough. The screen handles platform effects after each transition.
class LessonFlow {
  LessonFlow(this.lesson) {
    restart();
  }

  final SafetyLesson lesson;
  late LessonPhase _phase;
  LessonPhase get phase => _phase;
  LessonChoice? _selected;
  LessonChoice? get selected => _selected;
  bool get hasObservation =>
      lesson.lessonType == LessonType.observationChallenge;
  bool get playingVideo => switch (_phase) {
    LessonPhase.introVideo ||
    LessonPhase.correctVideo ||
    LessonPhase.wrongVideo => true,
    _ => false,
  };

  LessonPhase get _intro => lesson.videoIntro.asset?.trim().isNotEmpty == true
      ? LessonPhase.introVideo
      : LessonPhase.inspectObject;

  void restart() {
    _selected = null;
    _phase = hasObservation ? LessonPhase.opening : _intro;
  }

  void finishObservation() {
    if (_phase == LessonPhase.opening) _phase = _intro;
  }

  bool finishVideo() {
    if (!playingVideo) return false;
    _phase = switch (_phase) {
      LessonPhase.introVideo => LessonPhase.inspectObject,
      LessonPhase.wrongVideo => LessonPhase.wrong,
      LessonPhase.correctVideo =>
        hasObservation || Mission.find(lesson.situationId) != null
            ? LessonPhase.miniChallenge
            : LessonPhase.parent,
      _ => _phase,
    };
    return true;
  }

  void choose(String id) {
    if (_phase != LessonPhase.inspectObject) return;
    for (final choice in lesson.choices) {
      if (choice.id != id) continue;
      _selected = choice;
      _phase = choice.isCorrect
          ? LessonPhase.correctVideo
          : LessonPhase.wrongVideo;
      final clip = choice.isCorrect ? lesson.videoCorrect : lesson.videoWrong;
      if (clip.asset?.trim().isNotEmpty != true) finishVideo();
      return;
    }
  }

  void retry() {
    if (_phase != LessonPhase.wrong) return;
    _selected = null;
    _phase = LessonPhase.inspectObject;
  }

  bool finishChallenge() {
    if (_phase != LessonPhase.miniChallenge) return false;
    _phase = LessonPhase.parent;
    return true;
  }
}
