import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/services/local_profile_storage.dart';

enum CompletionStatus { idle, saving, saved, failed }

/// Keep a separate receipt per playthrough, including retries after a write error.
class LessonCompletion {
  CompletionStatus _status = CompletionStatus.idle;
  CompletionStatus get status => _status;

  Future<ChildProfile?> save(
    SafetyLesson lesson,
    LocalProfileStorage profileStorage,
  ) async {
    if (_status == CompletionStatus.saving ||
        _status == CompletionStatus.saved) {
      return null;
    }
    _status = CompletionStatus.saving;
    try {
      final profile = await profileStorage.recordLessonCompletion(
        situationId: lesson.situationId,
        islandId: lesson.islandId,
        islandName: lesson.islandName,
        lessonTitle: lesson.title,
        skillName: lesson.topic,
        skillDescription: lesson.parentNotes.skill,
        practicePrompt: lesson.parentNotes.practice,
        riskAlert: lesson.parentNotes.risk,
      );

      _status = CompletionStatus.saved;
      return profile;
    } catch (_) {
      _status = CompletionStatus.failed;
      rethrow;
    }
  }
}
