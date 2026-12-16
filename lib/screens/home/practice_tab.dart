import '../app_feedback_dialog.dart';
import 'package:smartsteps/widgets/tab_columns.dart';
import 'package:smartsteps/widgets/dressed_mascot.dart';
import 'package:smartsteps/widgets/miu_companion.dart';
import 'package:smartsteps/models/guide.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/screens/quick_review_screen.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/widgets/duo_components.dart';

import '../../models/lesson_journey.dart';
import '../../models/practice_round.dart';
import '../../widgets/tab_banner.dart';
import '../practice_quiz.dart';
import '../games/game_shelf.dart';

class PracticeTabPage extends StatelessWidget {
  const PracticeTabPage({
    super.key,
    required this.journey,
    required this.onStart,
  });
  final LessonJourney journey;
  final void Function(int, int) onStart;

  @override
  Widget build(BuildContext context) {
    final cards = practiceCards(journey.done);
    final next = journey.next;
    final ready = cards.isNotEmpty;
    return ColoredBox(
      color: DuoColors.background,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            TabColumns(
              leading: [
                TabBanner(
                  colors: const [Color(0xff0d4271), Color(0xff00736c)],
                  art: MiuSlot(
                    size: 68,
                    cues: const {Guide.practice},
                    child: MascotImage(LessonAssets.mascotSinging),
                  ),
                  title: 'Bé luyện tập',
                  subtitle: ready
                      ? '${cards.length} câu hỏi từ các màn đã qua'
                      : 'Qua màn đầu tiên để mở câu hỏi ôn tập nhé!',
                  action: DuoPrimaryButton(
                    icon: ready ? Icons.bolt_rounded : Icons.play_arrow_rounded,
                    label: ready ? 'Thử sức ngay' : 'Vào màn đầu tiên',
                    onPressed: ready
                        ? () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => PracticeQuiz(cards: cards),
                            ),
                          )
                        : next == null
                        ? null
                        : () => onStart(next.situationId, next.islandId),
                  ),
                ),
                const SizedBox(height: 18),
                DuoAchievementCard(
                  icon: Icons.forum_rounded,
                  title: 'Cùng bố mẹ',
                  subtitle: ready
                      ? 'Kể cách con xử lý tình huống'
                      : 'Mở sau màn đầu tiên',
                  isUnlocked: ready,
                  onTap: !ready
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                QuickReviewScreen(completed: journey.done),
                          ),
                        ),
                ),
                const SizedBox(height: 12),
                const MailboxButton('family'),
                const SizedBox(height: 22),
              ],
              details: [GameShelf(done: journey.done)],
              trailing: [
                Text(
                  ready ? 'Chơi lại từng màn' : 'Mình sẽ luyện gì?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (!ready)
                  const DuoAchievementCard(
                    icon: Icons.lock_rounded,
                    title: 'Chọn cách an toàn',
                    subtitle: 'Nhìn tranh, chọn đáp án và thử lại nếu cần.',
                    isUnlocked: false,
                  ),
                for (final step in journey.steps.where(
                  (s) => journey.done.contains(s.situationId),
                ))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DuoAchievementCard(
                      icon: Icons.replay_rounded,
                      title: step.title,
                      subtitle: step.islandName,
                      onTap: () => onStart(step.situationId, step.islandId),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
