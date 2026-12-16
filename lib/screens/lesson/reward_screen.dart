import 'package:smartsteps/models/lesson_journey.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/widgets/mascot_portal.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/screens/lesson/reward_effects.dart';
import 'package:smartsteps/screens/lesson/reward_widgets.dart';
import 'package:smartsteps/theme/game_colors.dart';

class LessonRewardCelebration extends StatelessWidget {
  const LessonRewardCelebration({
    super.key,
    required this.lesson,
    required this.saved,
    required this.onContinue,
    required this.onHome,
    required this.onReplay,
    required this.onClose,
    required this.journey,
  });

  final SafetyLesson lesson;
  final bool saved;
  final VoidCallback? onContinue;
  final VoidCallback onHome;
  final VoidCallback onReplay;
  final VoidCallback onClose;
  final LessonJourney journey;

  @override
  Widget build(BuildContext context) {
    final next = journey.following(lesson.situationId);
    final endsIsland =
        journey.cleared(lesson.islandId) && next?.islandId != lesson.islandId;
    return FeedbackStage(
      scene: PortalScene.reward,
      title: 'Hoàn thành màn chơi!',
      body: lesson.correctExplanation.isEmpty
          ? lesson.correctTitle
          : lesson.correctExplanation,
      actions: Column(
        children: [
          Text(
            journey.islandProgress(lesson.islandId),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xffffda5a),
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (saved && next != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Tiếp theo · ${endsIsland ? next.islandName : next.title}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            saved ? '+20 xu · +1 điểm kỹ năng · ${lesson.topic}' : lesson.topic,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: GameColors.mint,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          RewardActions(
            onContinue: onContinue,
            onHome: onHome,
            onReplay: onReplay,
            onClose: onClose,
            isLastLesson: endsIsland,
          ),
        ],
      ),
    );
  }
}
