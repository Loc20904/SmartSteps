import 'package:smartsteps/models/lesson_journey.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/models/island_catalog.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/models/situation.dart';
import 'package:smartsteps/screens/home/island_labels.dart';
import 'package:smartsteps/screens/home/lesson_path.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/game_components.dart';

class IslandLessonMapTab extends StatelessWidget {
  const IslandLessonMapTab({
    super.key,
    required this.island,
    required this.situations,
    required this.isLoadingSituations,
    required this.activeLessonId,
    required this.loadingSituationId,
    required this.hasActiveLesson,
    required this.canStartLesson,
    required this.journey,
    required this.onBack,
    required this.onSelected,
    required this.onStartLesson,
  });

  final IslandCatalogEntry island;
  final List<SituationSummary> situations;
  final bool isLoadingSituations;
  final String? activeLessonId;
  final int? loadingSituationId;
  final bool hasActiveLesson;
  final bool canStartLesson;
  final LessonJourney journey;
  final VoidCallback onBack;
  final ValueChanged<SituationSummary> onSelected;
  final VoidCallback onStartLesson;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xff103e50),
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: _IslandLessonHeader(
              island: island,
              onBack: onBack,
              completed: situations
                  .where((s) => journey.done.contains(s.situationId))
                  .length,
            ),
          ),
          Expanded(
            child: _IslandLessonMapStage(
              island: island,
              situations: situations,
              isLoadingSituations: isLoadingSituations,
              activeLessonId: activeLessonId,
              loadingSituationId: loadingSituationId,
              hasActiveLesson: hasActiveLesson,
              canStartLesson: canStartLesson,
              journey: journey,
              onSelected: onSelected,
              onStartLesson: onStartLesson,
            ),
          ),
        ],
      ),
    );
  }
}

class _IslandLessonHeader extends StatelessWidget {
  const _IslandLessonHeader({
    required this.island,
    required this.onBack,
    required this.completed,
  });
  final int completed;

  final IslandCatalogEntry island;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 380;

        return Padding(
          padding: EdgeInsets.fromLTRB(
            isCompact ? 14 : 20,
            isCompact ? 8 : 12,
            isCompact ? 14 : 20,
            isCompact ? 10 : 14,
          ),
          child: SizedBox(
            height: isCompact ? 56 : 64,
            child: Row(
              children: [
                CircleIconButton(
                  label: 'Quay lại bản đồ đảo',
                  icon: Icons.arrow_back_rounded,
                  onPressed: onBack,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _islandLessonTitle(island),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isCompact ? 24 : 30,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                ),
                Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        color: DuoColors.darkYellow,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$completed/${island.lessonCount} bài',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: GameColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _IslandLessonMapStage extends StatelessWidget {
  const _IslandLessonMapStage({
    required this.island,
    required this.situations,
    required this.isLoadingSituations,
    required this.activeLessonId,
    required this.loadingSituationId,
    required this.hasActiveLesson,
    required this.canStartLesson,
    required this.journey,
    required this.onSelected,
    required this.onStartLesson,
  });

  final IslandCatalogEntry island;
  final List<SituationSummary> situations;
  final bool isLoadingSituations;
  final String? activeLessonId;
  final int? loadingSituationId;
  final bool hasActiveLesson;
  final bool canStartLesson;
  final LessonJourney journey;
  final ValueChanged<SituationSummary> onSelected;
  final VoidCallback onStartLesson;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _islandLessonBackgroundAsset(island.islandId),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF003848).withValues(alpha: 0.12),
                  Colors.transparent,
                  const Color(0xFF003848).withValues(alpha: 0.18),
                ],
              ),
            ),
          ),
          if (isLoadingSituations && situations.isEmpty)
            const IslandMapStatusOverlay(
              icon: Icons.sync_rounded,
              title: 'Đang tải',
              body: 'Đang mở bản đồ bài học.',
            )
          else if (situations.isEmpty)
            const IslandMapStatusOverlay(
              icon: Icons.auto_stories_outlined,
              title: 'Chưa có bài học',
              body: 'Đảo này chưa có bài học đã xuất bản.',
            )
          else
            IslandLessonPathOverlay(
              islandId: island.islandId,
              situations: situations,
              activeLessonId: activeLessonId,
              loadingSituationId: loadingSituationId,
              journey: journey,
              onSelected: onSelected,
              onStartLesson: onStartLesson,
            ),
        ],
      ),
    );
  }
}

String _islandLessonTitle(IslandCatalogEntry island) {
  return switch (island.islandId) {
    1 => 'Đảo An Toàn',
    2 => 'Đảo Tình Bạn',
    3 => 'Đảo Trường Học',
    _ => island.name,
  };
}

String _islandLessonBackgroundAsset(int islandId) {
  return switch (islandId) {
    1 => LessonAssets.island1Background,
    2 => LessonAssets.island2Background,
    3 => LessonAssets.island3Background,
    _ => LessonAssets.island1Background,
  };
}
