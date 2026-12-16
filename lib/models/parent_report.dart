import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/situation.dart';

class ParentReportEntry {
  const ParentReportEntry({
    required this.situationId,
    required this.islandId,
    required this.situationOrder,
    required this.islandName,
    required this.lessonTitle,
    required this.skillName,
    required this.skillDescription,
    required this.realLifeQuestion,
    required this.practicePrompt,
    required this.watchOut,
    this.points = 0,
    this.completedCount = 0,
    this.lastCompletedAt,
  });

  factory ParentReportEntry.fromDetail(SituationDetail detail) {
    final skill = detail.skills.isNotEmpty ? detail.skills.first : null;
    final parentReview = detail.parentReview;

    return ParentReportEntry(
      situationId: detail.situationId,
      islandId: detail.islandId,
      situationOrder: detail.orderIndex,
      islandName: detail.islandName,
      lessonTitle: detail.title,
      skillName: _firstNonEmpty([skill?.name, detail.title]),
      skillDescription: _firstNonEmpty([
        skill?.description,
        detail.intro,
        detail.title,
      ]),
      realLifeQuestion: _firstNonEmpty([
        detail.flashcard?.question,
        parentReview?.questionText,
        detail.intro,
      ]),
      practicePrompt: _firstNonEmpty([
        parentReview?.questionText,
        detail.flashcard?.correctFeedback,
        detail.intro,
      ]),
      watchOut: _firstNonEmpty([
        parentReview?.suggestedActivity,
        detail.flashcard?.wrongFeedback,
        detail.intro,
      ]),
    );
  }

  ParentReportEntry withProgress(SkillProgress? progress) {
    if (progress == null) {
      return this;
    }

    return ParentReportEntry(
      situationId: situationId,
      islandId: islandId,
      situationOrder: situationOrder,
      islandName: _firstNonEmpty([progress.islandName, islandName]),
      lessonTitle: _firstNonEmpty([progress.lessonTitle, lessonTitle]),
      skillName: _firstNonEmpty([progress.skillName, skillName]),
      skillDescription: _firstNonEmpty([
        progress.skillDescription,
        skillDescription,
      ]),
      realLifeQuestion: realLifeQuestion,
      practicePrompt: _firstNonEmpty([progress.practicePrompt, practicePrompt]),
      watchOut: _firstNonEmpty([progress.riskAlert, watchOut]),
      points: progress.points,
      completedCount: progress.completedCount,
      lastCompletedAt: progress.lastCompletedAt,
    );
  }

  final int situationId;
  final int islandId;
  final int situationOrder;
  final String islandName;
  final String lessonTitle;
  final String skillName;
  final String skillDescription;
  final String realLifeQuestion;
  final String practicePrompt;
  final String watchOut;
  final int points;
  final int completedCount;
  final DateTime? lastCompletedAt;
}

String _firstNonEmpty(Iterable<String?> values) {
  for (final value in values) {
    final text = value?.trim();
    if (text != null && text.isNotEmpty) {
      return text;
    }
  }

  return '';
}

ParentReportEntry preferredFocusEntry(List<ParentReportEntry> entries) {
  final completed = entries.where((entry) => entry.points > 0).toList()
    ..sort((a, b) {
      final aTime = a.lastCompletedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.lastCompletedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });

  if (completed.isNotEmpty) {
    return completed.first;
  }

  return entries.first;
}

List<String> reportQuestionsFor(
  List<ParentReportEntry> entries,
  ParentReportEntry focusEntry,
) {
  final questions = <String>[];
  void add(String value) {
    final text = value.trim();
    if (text.isNotEmpty && !questions.contains(text)) {
      questions.add(text);
    }
  }

  add(focusEntry.realLifeQuestion);
  add(focusEntry.practicePrompt);
  for (final entry in entries) {
    if (entry.islandId == focusEntry.islandId) {
      add(entry.realLifeQuestion);
    }
  }
  for (final entry in entries) {
    add(entry.realLifeQuestion);
  }

  return questions.take(3).toList(growable: false);
}

List<String> forgottenItemsFor(ParentReportEntry entry) {
  return [
    _compactReportText(entry.watchOut),
    _compactReportText('Ôn lại ${entry.lessonTitle}'),
  ];
}

String lowerFirst(String value) {
  final text = value.trim();
  if (text.isEmpty) {
    return text;
  }

  return '${text[0].toLowerCase()}${text.substring(1)}';
}

String _compactReportText(String value) {
  final text = value.trim();
  if (text.length <= 78) {
    return text;
  }

  return '${text.substring(0, 75)}...';
}

String displayChildName(ChildProfile? profile) {
  final name = profile?.childName.trim();
  if (name == null || name.isEmpty) {
    return 'Bé';
  }

  return name;
}
