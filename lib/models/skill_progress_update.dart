import 'package:smartsteps/models/child_profile.dart';

ChildProfile withLessonCompletion(
  ChildProfile currentProfile, {
  required DateTime now,
  required int situationId,
  required int islandId,
  required String islandName,
  required String lessonTitle,
  required String skillName,
  required String skillDescription,
  required String practicePrompt,
  required String riskAlert,
  int points = 1,
}) {
  final progress = currentProfile.skillProgress.toList(growable: true);
  final existingIndex = progress.indexWhere(
    (item) => item.situationId == situationId,
  );

  if (existingIndex >= 0) {
    final existing = progress[existingIndex];
    progress[existingIndex] = existing.copyWith(
      islandName: islandName,
      lessonTitle: lessonTitle,
      skillName: skillName,
      skillDescription: skillDescription,
      practicePrompt: practicePrompt,
      riskAlert: riskAlert,
      points: existing.points + points,
      completedCount: existing.completedCount + 1,
      lastCompletedAt: now,
    );
  } else {
    progress.add(
      SkillProgress(
        situationId: situationId,
        islandId: islandId,
        islandName: islandName,
        lessonTitle: lessonTitle,
        skillName: skillName,
        skillDescription: skillDescription,
        practicePrompt: practicePrompt,
        riskAlert: riskAlert,
        points: points,
        completedCount: 1,
        firstCompletedAt: now,
        lastCompletedAt: now,
      ),
    );
  }

  progress.sort((a, b) {
    final islandCompare = a.islandId.compareTo(b.islandId);
    if (islandCompare != 0) {
      return islandCompare;
    }

    return a.situationId.compareTo(b.situationId);
  });

  return currentProfile.copyWith(skillProgress: List.unmodifiable(progress));
}
