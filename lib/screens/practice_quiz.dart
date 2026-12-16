import 'package:smartsteps/widgets/dressed_mascot.dart';
import 'package:smartsteps/widgets/game_feedback.dart';
import 'package:flutter/material.dart';
import '../models/lesson_assets.dart';
import '../models/practice_round.dart';
import '../models/situation.dart';
import '../theme/duo_theme.dart';
import '../widgets/duo_components.dart';
import '../widgets/smartsteps_press_effect.dart';
import '../widgets/tab_banner.dart';

class PracticeQuiz extends StatefulWidget {
  const PracticeQuiz({super.key, required this.cards});
  final List<Flashcard> cards;
  @override
  State<PracticeQuiz> createState() => _PracticeQuizState();
}

class _PracticeQuizState extends State<PracticeQuiz> {
  late PracticeRound round = PracticeRound(widget.cards);

  @override
  Widget build(BuildContext context) {
    final card = round.card;
    final done = round.finished;
    final right = round.correct;
    final success = done || right == true;
    final screen = Scaffold(
      backgroundColor: DuoColors.background,
      appBar: AppBar(
        title: Text(
          done ? 'Luyện tập' : 'Câu ${round.number} / ${round.total}',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          key: ValueKey((round.number, right, done)),
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: TabBanner(
                      colors: success
                          ? const [Color(0xff095952), Color(0xff137543)]
                          : right == false
                          ? const [Color(0xff74396a), Color(0xff9a4032)]
                          : const [Color(0xff0d4271), Color(0xff00736c)],
                      art: MascotImage(
                        success
                            ? LessonAssets.mascotSinging
                            : LessonAssets.mascotSpeaking,
                      ),
                      title: done
                          ? 'Giỏi quá!'
                          : right == true
                          ? 'Đúng rồi!'
                          : right == false
                          ? 'Thử lại nhé!'
                          : 'Con chọn gì?',
                      subtitle: done
                          ? 'Con đã trả lời đúng cả ${round.total} câu.'
                          : right == null
                          ? card.question
                          : right
                          ? card.correctFeedback ?? 'Con đã chọn cách an toàn.'
                          : card.wrongFeedback ??
                                'Hãy chọn cách an toàn hơn nhé.',
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (done) ...[
                    DuoPrimaryButton(
                      label: 'Ôn lại',
                      icon: Icons.replay_rounded,
                      onPressed: () =>
                          setState(() => round = PracticeRound(widget.cards)),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: DuoColors.textPrimary,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Về Luyện tập'),
                    ),
                  ] else if (right != null)
                    DuoPrimaryButton(
                      label: !right
                          ? 'Chọn lại'
                          : round.last
                          ? 'Xem kết quả'
                          : 'Câu tiếp theo',
                      onPressed: () => setState(round.advance),
                    )
                  else
                    for (final choice in round.options)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _Answer(
                          label: choice == 'A' ? card.optionA : card.optionB,
                          image: choice == 'A'
                              ? card.optionAImageUrl
                              : card.optionBImageUrl,
                          onTap: () => setState(() => round.answer(choice)),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return GameFeedback(won: done, retry: right == false, child: screen);
  }
}

class _Answer extends StatelessWidget {
  const _Answer({
    required this.label,
    required this.image,
    required this.onTap,
  });
  final String label;
  final String? image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SmartStepsPressEffect(
    hoverBorderRadius: 22,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: DuoColors.textPrimary,
        side: const BorderSide(color: Color(0xffbedbe6), width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        padding: const EdgeInsets.all(12),
        minimumSize: const Size.fromHeight(84),
      ),
      child: Row(
        children: [
          if (image != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                image!,
                width: 84,
                height: 84,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
