import 'package:smartsteps/widgets/dressed_mascot.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/models/parent_report.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/widgets/duo_components.dart';

class MascotInsightCard extends StatelessWidget {
  const MascotInsightCard({super.key, required this.focusEntry});

  final ParentReportEntry focusEntry;

  @override
  Widget build(BuildContext context) {
    return DuoCard(
      color: const Color(0xFFFFFDF4),
      borderColor: DuoColors.border,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MascotImage(LessonAssets.mascotSpeaking, width: 84),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionLabel('Nhận xét'),
                const SizedBox(height: 8),
                Text(
                  focusEntry.points > 0
                      ? 'Kỹ năng vừa được cộng điểm'
                      : 'Chưa có điểm kỹ năng',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  focusEntry.points > 0
                      ? 'Bé đã có ${focusEntry.points} điểm ở ${lowerFirst(focusEntry.skillName)} sau ${focusEntry.completedCount} lần hoàn thành.'
                      : 'Khi bé hoàn thành bài học, điểm kỹ năng sẽ tự động được lưu vào báo cáo này.',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                _YellowReportRow(
                  icon: Icons.help_rounded,
                  text: focusEntry.realLifeQuestion,
                ),
                const SizedBox(height: 8),
                _YellowReportRow(
                  icon: Icons.lightbulb_rounded,
                  text: focusEntry.practicePrompt,
                ),
                const SizedBox(height: 8),
                _YellowReportRow(
                  icon: Icons.health_and_safety_rounded,
                  text: focusEntry.watchOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SkillScoreListCard extends StatelessWidget {
  const SkillScoreListCard({super.key, required this.entries});

  final List<ParentReportEntry> entries;

  @override
  Widget build(BuildContext context) {
    return DuoCard(
      padding: const EdgeInsets.all(16),
      borderColor: DuoColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_rounded,
                color: DuoColors.darkYellow,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Điểm kỹ năng',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final entry in entries) ...[
            _SkillScoreRow(entry: entry),
            if (entry != entries.last) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _SkillScoreRow extends StatelessWidget {
  const _SkillScoreRow({required this.entry});

  final ParentReportEntry entry;

  @override
  Widget build(BuildContext context) {
    final progress = (entry.points / 3).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: entry.points > 0
            ? const Color(0xFFF4FFE8)
            : DuoColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DuoColors.border.withValues(alpha: 0.72)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              entry.points > 0
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: entry.points > 0
                  ? DuoColors.success
                  : DuoColors.darkYellow,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.skillName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 5),
                Text(
                  entry.lessonTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                DuoProgressBar(value: progress, height: 9),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '+${entry.points}',
            style: const TextStyle(
              color: DuoColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class ForgottenFocusCard extends StatelessWidget {
  const ForgottenFocusCard({super.key, required this.focusEntry});

  final ParentReportEntry focusEntry;

  @override
  Widget build(BuildContext context) {
    final forgottenItems = forgottenItemsFor(focusEntry);

    return DuoCard(
      padding: const EdgeInsets.all(16),
      borderColor: DuoColors.border,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MascotImage(LessonAssets.mascotSulking, width: 70),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cần phụ huynh hỗ trợ',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                for (final item in forgottenItems) ...[
                  _YellowReportRow(icon: Icons.lightbulb_rounded, text: item),
                  const SizedBox(height: 8),
                ],
                Text(
                  focusEntry.realLifeQuestion,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NextLessonSuggestionCard extends StatelessWidget {
  const NextLessonSuggestionCard({
    super.key,

    required this.entries,
    required this.onStartLesson,
    required this.nextId,
  });

  final List<ParentReportEntry> entries;
  final int nextId;
  final void Function(int situationId, int islandId)? onStartLesson;

  @override
  Widget build(BuildContext context) {
    final nextEntry = entries
        .where((entry) => entry.situationId == nextId)
        .firstOrNull;
    if (nextEntry == null) return const SizedBox.shrink();
    final questions = reportQuestionsFor(entries, nextEntry);

    return DuoCard(
      color: const Color(0xFFF4FFE8),
      borderColor: DuoColors.success.withValues(alpha: 0.32),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MascotImage(LessonAssets.mascotConfident, width: 72),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionLabel('Đề xuất bài học tiếp theo'),
                const SizedBox(height: 9),
                Text(
                  nextEntry.lessonTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 9),
                Text(
                  questions.isEmpty
                      ? nextEntry.practicePrompt
                      : questions.first,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            color: DuoColors.textSecondary,
                            size: 18,
                          ),
                          SizedBox(width: 5),
                          Text(
                            '5 phút',
                            style: TextStyle(
                              color: DuoColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DuoPrimaryButton(
                        label: 'Bắt đầu ngay',
                        icon: Icons.play_arrow_rounded,
                        onPressed: onStartLesson != null
                            ? () => onStartLesson!(
                                nextEntry.situationId,
                                nextEntry.islandId,
                              )
                            : null,
                        backgroundColor: DuoColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  nextEntry.practicePrompt,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _YellowReportRow extends StatelessWidget {
  const _YellowReportRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: DuoColors.softYellow,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: DuoColors.darkYellow, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: DuoColors.darkYellow,
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 0,
      ),
    );
  }
}

class ReportNotice extends StatelessWidget {
  const ReportNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DuoColors.softYellow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: DuoColors.border, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_rounded, color: DuoColors.darkYellow),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
