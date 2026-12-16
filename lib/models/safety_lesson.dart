import 'package:smartsteps/models/situation.dart';

enum LessonPhase {
  introVideo,
  opening,
  inspectObject,
  miniChallenge,
  correctVideo,
  wrongVideo,
  wrong,
  parent,
}

enum ChoiceTone { safe, danger }

class SafetyLesson {
  const SafetyLesson({
    required this.id,
    required this.situationId,
    required this.lessonType,
    required this.activity,
    required this.islandId,
    required this.islandName,
    required this.title,
    required this.topic,
    required this.ageRange,
    required this.sceneTitle,
    required this.mission,
    required this.openingHint,
    required this.inspectQuestion,
    required this.questionVoice,
    this.openingNarration,
    required this.videoIntro,
    required this.videoCorrect,
    required this.videoWrong,
    required this.wrongTitle,
    required this.wrongExplanation,
    required this.correctTitle,
    required this.correctExplanation,
    required this.learningGoals,
    required this.choices,
    required this.parentNotes,
  });

  final String id;
  final LessonType lessonType;
  final LessonActivity activity;
  final int situationId;
  final int islandId;
  final String islandName;
  final String title;
  final String topic;
  final String ageRange;
  final String sceneTitle;
  final String mission;
  final String openingHint;
  final String inspectQuestion;
  final LessonVoice questionVoice;
  final LessonOpeningNarration? openingNarration;
  final LessonVideoCopy videoIntro;
  final LessonVideoCopy videoCorrect;
  final LessonVideoCopy videoWrong;
  final String wrongTitle;
  final String wrongExplanation;
  final String correctTitle;
  final String correctExplanation;
  final List<String> learningGoals;
  final List<LessonChoice> choices;
  final ParentNotes parentNotes;
}

class LessonVideoCopy {
  const LessonVideoCopy({
    this.asset,
    required this.title,
    required this.caption,
    required this.actionLabel,
    required this.skipLabel,
  });

  final String? asset;
  final String title;
  final String caption;
  final String actionLabel;
  final String skipLabel;
}

class LessonVoice {
  const LessonVoice({required this.asset, required this.text});

  final String asset;
  final String text;
}

class LessonOpeningNarration {
  const LessonOpeningNarration({required this.asset, required this.cues});

  final String asset;
  final List<LessonNarrationCue> cues;
}

class LessonNarrationCue {
  const LessonNarrationCue({required this.id, required this.duration});

  final String id;
  final Duration duration;
}

class LessonChoice {
  const LessonChoice({
    required this.id,
    required this.label,
    required this.helper,
    required this.accessibilityLabel,
    required this.imageAsset,
    required this.voice,
    required this.tone,
    required this.isCorrect,
  });

  final String id;
  final String label;
  final String helper;
  final String accessibilityLabel;
  final String imageAsset;
  final LessonVoice voice;
  final ChoiceTone tone;
  final bool isCorrect;
}

class ParentNotes {
  const ParentNotes({
    required this.skill,
    required this.practice,
    required this.risk,
  });

  final String skill;
  final String practice;
  final String risk;
}
