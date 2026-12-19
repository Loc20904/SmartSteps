import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/models/situation.dart';

SafetyLesson lessonFromSituation(SituationDetail situation) {
  final introStep = _stepByType(situation, 'Intro');
  final flashcardStep = _stepByType(situation, 'Flashcard');
  final wrongStep = _stepByType(situation, 'Story');
  final correctStep = _stepByType(situation, 'Result');
  final flashcard = situation.flashcard;
  final question =
      flashcard?.question ??
      flashcardStep?.content ??
      situation.intro ??
      situation.title;
  final correctAnswer = flashcard?.correctAnswer.toUpperCase() ?? 'B';
  final choiceAId = correctAnswer == 'A' ? correctChoiceId : 'option-a';
  final choiceBId = correctAnswer == 'B' ? correctChoiceId : 'option-b';
  final skill = situation.skills.isNotEmpty ? situation.skills.first : null;
  final parentReview = situation.parentReview;

  return SafetyLesson(
    lessonType: situation.lessonType,
    activity: situation.activity,
    id: 'situation-${situation.situationId}',
    situationId: situation.situationId,
    islandId: situation.islandId,
    islandName: situation.islandName,
    title: situation.title,
    topic: skill?.name ?? situation.islandName,
    ageRange: '4-9 tuổi',
    sceneTitle: situation.islandName,
    mission:
        situation.intro ?? _shortCopy(introStep?.content) ?? situation.title,
    openingHint: 'Bấm vào tình huống',
    inspectQuestion: question,
    questionVoice: LessonVoice(
      asset: flashcard?.questionVoiceUrl ?? '',
      text: question,
    ),
    openingNarration: _openingNarrationFor(
      questionVoice: flashcard?.questionVoiceUrl,
      optionAVoice: flashcard?.optionAVoiceUrl,
      optionBVoice: flashcard?.optionBVoiceUrl,
      choiceAId: choiceAId,
      choiceBId: choiceBId,
    ),
    videoIntro: _videoCopyFromStep(
      step: introStep,
      title: 'Cùng xem tình huống',
      caption: introStep?.content ?? situation.intro ?? situation.title,
      actionLabel: 'Bắt đầu intro',
      skipLabel: 'Bỏ qua intro',
    ),
    videoCorrect: _videoCopyFromStep(
      step: correctStep,
      title: 'Cách xử lý an toàn',
      caption: correctStep?.content ?? flashcard?.correctFeedback ?? '',
      actionLabel: 'Xem kết quả đúng',
      skipLabel: 'Bỏ qua clip',
    ),
    videoWrong: _videoCopyFromStep(
      step: wrongStep,
      title: 'Dừng lại và sửa lựa chọn',
      caption: wrongStep?.content ?? flashcard?.wrongFeedback ?? '',
      actionLabel: 'Xem kết quả sai',
      skipLabel: 'Bỏ qua clip',
    ),
    wrongTitle: 'Chưa an toàn!',
    wrongExplanation:
        _kidWarningCopy(flashcard?.wrongFeedback ?? wrongStep?.content) ??
        'Dừng lại. Chọn cách an toàn hơn.',
    correctTitle: 'Con làm đúng rồi!',
    correctExplanation:
        flashcard?.correctFeedback ?? _shortCopy(correctStep?.content) ?? '',
    learningGoals: _learningGoalsFor(situation),
    choices: [
      _choiceFromFlashcard(
        id: choiceAId,
        label: flashcard?.optionA ?? 'Lựa chọn A',
        voiceUrl: flashcard?.optionAVoiceUrl,
        imageAsset: flashcard?.optionAImageUrl,
        isCorrect: correctAnswer == 'A',
      ),
      _choiceFromFlashcard(
        id: choiceBId,
        label: flashcard?.optionB ?? 'Lựa chọn B',
        voiceUrl: flashcard?.optionBVoiceUrl,
        imageAsset: flashcard?.optionBImageUrl,
        isCorrect: correctAnswer == 'B',
      ),
    ],
    parentNotes: ParentNotes(
      skill: skill?.description ?? situation.intro ?? situation.title,
      practice:
          parentReview?.questionText ??
          'Cùng bé nhắc lại lựa chọn an toàn trong tình huống này.',
      risk:
          parentReview?.suggestedActivity ??
          'Quan sát phản ứng của bé và luyện tập lại khi bé còn phân vân.',
    ),
  );
}

SituationStep? _stepByType(SituationDetail situation, String stepType) {
  for (final step in situation.steps) {
    if (step.stepType.toLowerCase() == stepType.toLowerCase()) {
      return step;
    }
  }

  return null;
}

LessonVideoCopy _videoCopyFromStep({
  required SituationStep? step,
  required String title,
  required String caption,
  required String actionLabel,
  required String skipLabel,
}) {
  return LessonVideoCopy(
    asset: step?.mediaUrl,
    title: title,
    caption: caption,
    actionLabel: actionLabel,
    skipLabel: skipLabel,
  );
}

LessonChoice _choiceFromFlashcard({
  required String id,
  required String label,
  required String? voiceUrl,
  required String? imageAsset,
  required bool isCorrect,
}) {
  return LessonChoice(
    id: id,
    label: label,
    helper: isCorrect ? 'An toàn' : 'Không an toàn',
    accessibilityLabel: '$label. ${isCorrect ? 'An toàn.' : 'Không an toàn.'}',
    imageAsset: imageAsset ?? '',
    voice: LessonVoice(asset: voiceUrl ?? '', text: label),
    tone: isCorrect ? ChoiceTone.safe : ChoiceTone.danger,
    isCorrect: isCorrect,
  );
}

LessonOpeningNarration? _openingNarrationFor({
  required String? questionVoice,
  required String? optionAVoice,
  required String? optionBVoice,
  required String choiceAId,
  required String choiceBId,
}) {
  final key = [questionVoice, optionAVoice, optionBVoice].join('|');
  final track = switch (key) {
    'assets/voices/Safety_smallitems/question.mp3|assets/voices/Safety_smallitems/choice-put-mouth.mp3|assets/voices/Safety_smallitems/choice-ask-adult.mp3' =>
      (
        asset: 'assets/voices/Safety_smallitems/opening-narration.m4a',
        question: 3240,
        a: 1370,
        b: 940,
      ),
    'assets/voices/Safety_stranger/question_l3.mp3|assets/voices/Safety_stranger/wrong_l3.mp3|assets/voices/Safety_stranger/correct_l3.mp3' =>
      (
        asset: 'assets/voices/Safety_stranger/opening-narration.m4a',
        question: 2660,
        a: 3070,
        b: 3580,
      ),
    'assets/voices/dare/question.mp3|assets/voices/dare/a.mp3|assets/voices/dare/b.mp3' =>
      (
        asset: 'assets/voices/dare/opening-narration.m4a',
        question: 3350,
        a: 1770,
        b: 4970,
      ),
    'assets/voices/wallet/question.mp3|assets/voices/wallet/a.mp3|assets/voices/wallet/b.mp3' =>
      (
        asset: 'assets/voices/wallet/opening-narration.m4a',
        question: 3250,
        a: 4250,
        b: 3600,
      ),
    'assets/voices/Crossroad/Question.mp3|assets/voices/Crossroad/wrong.mp3|assets/voices/Crossroad/correct.mp3' =>
      (
        asset: 'assets/voices/Crossroad/opening-narration.m4a',
        question: 2490,
        a: 1630,
        b: 1180,
      ),
    'assets/voices/outlet/question.mp3|assets/voices/outlet/a.mp3|assets/voices/outlet/b.mp3' =>
      (
        asset: 'assets/voices/outlet/opening-narration.m4a',
        question: 2235,
        a: 1480,
        b: 2080,
      ),
    'assets/voices/hot-water/question.mp3|assets/voices/hot-water/a.mp3|assets/voices/hot-water/b.mp3' =>
      (
        asset: 'assets/voices/hot-water/opening-narration.m4a',
        question: 3596,
        a: 1843,
        b: 2396,
      ),
    'assets/voices/supermarket/question.mp3|assets/voices/supermarket/a.mp3|assets/voices/supermarket/b.mp3' =>
      (
        asset: 'assets/voices/supermarket/opening-narration.m4a',
        question: 3060,
        a: 3000,
        b: 3177,
      ),
    'assets/voices/pond/question.mp3|assets/voices/pond/a.mp3|assets/voices/pond/b.mp3' =>
      (
        asset: 'assets/voices/pond/opening-narration.m4a',
        question: 4594,
        a: 2253,
        b: 1150,
      ),
    _ => null,
  };
  if (track == null) return null;
  return LessonOpeningNarration(
    asset: track.asset,
    cues: [
      LessonNarrationCue(
        id: 'question',
        duration: Duration(milliseconds: track.question),
      ),
      LessonNarrationCue(
        id: choiceAId,
        duration: Duration(milliseconds: track.a),
      ),
      LessonNarrationCue(
        id: choiceBId,
        duration: Duration(milliseconds: track.b),
      ),
    ],
  );
}

List<String> _learningGoalsFor(SituationDetail situation) {
  final goals = situation.skills
      .map((skill) => skill.description ?? skill.name)
      .where((goal) => goal.trim().isNotEmpty)
      .toList(growable: false);

  if (goals.isNotEmpty) {
    return goals;
  }

  return [situation.intro ?? situation.title];
}

String? _shortCopy(String? value) {
  final text = value?.trim();
  if (text == null || text.isEmpty) {
    return null;
  }

  return text.length <= 220 ? text : '${text.substring(0, 217)}...';
}

String? _kidWarningCopy(String? value) {
  final text = value?.trim();
  if (text == null || text.isEmpty) {
    return null;
  }

  return text.replaceAll(RegExp(r'\s+'), ' ');
}

const correctChoiceId = 'ask-adult';
