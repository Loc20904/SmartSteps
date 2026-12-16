import 'lesson_path.dart';
import 'package:smartsteps/models/lesson_journey.dart';
import 'package:smartsteps/widgets/idle_motion.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/island_catalog.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/screens/app_feedback_dialog.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';
import 'package:smartsteps/screens/home/audio_toggle.dart';
import 'package:smartsteps/screens/home/island_action_panel.dart';
import 'package:smartsteps/screens/home/island_labels.dart';
import 'package:smartsteps/screens/home/island_map_layout.dart';
import 'package:smartsteps/screens/home/island_node.dart';
import 'package:smartsteps/screens/home/profile_avatar.dart';
import 'package:smartsteps/services/app_audio_controller.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/theme/game_colors.dart';

class IslandHomeMapTab extends StatelessWidget {
  const IslandHomeMapTab({
    super.key,
    required this.profile,
    required this.audioController,
    required this.islands,
    required this.journey,
    required this.onResume,
    required this.isLoading,
    required this.error,
    required this.onSelected,
  });

  final ChildProfile? profile;
  final SmartStepsAudioController? audioController;
  final List<IslandCatalogEntry> islands;
  final LessonJourney journey;
  final VoidCallback onResume;
  final bool isLoading;
  final String? error;
  final ValueChanged<IslandCatalogEntry> onSelected;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: DuoColors.primaryYellow,
      child: Stack(
        children: [
          Positioned.fill(
            child: _IslandMapStage(
              profile: profile,
              islands: islands,
              journey: journey,
              onResume: onResume,
              isLoading: isLoading,
              error: error,
              onSelected: onSelected,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _IslandHomeHeader(
              profile: profile,
              audioController: audioController,
              journey: journey,
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 92,
            left: MediaQuery.paddingOf(context).left + 16,
            child: const _HomeFeedbackButton(),
          ),
        ],
      ),
    );
  }
}

class _HomeFeedbackButton extends StatelessWidget {
  const _HomeFeedbackButton();

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Hộp thư của Miu dành cho bố mẹ',
    child: SmartStepsPressEffect(
      child: FilledButton.icon(
        key: const ValueKey('home-feedback'),
        onPressed: () => openMailbox(context, 'island'),
        style: FilledButton.styleFrom(
          foregroundColor: const Color(0xff453386),
          backgroundColor: const Color(0xfffffbef),
          elevation: 3,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          side: const BorderSide(color: DuoColors.primaryYellow, width: 2),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        icon: const Icon(Icons.mark_email_unread_rounded, size: 20),
        label: const Text('Góp ý'),
      ),
    ),
  );
}

class _IslandHomeHeader extends StatelessWidget {
  final LessonJourney journey;
  const _IslandHomeHeader({
    required this.journey,
    required this.profile,
    required this.audioController,
  });

  final ChildProfile? profile;
  final SmartStepsAudioController? audioController;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showAudioControls = audioController != null;

        return SafeArea(
          bottom: false,
          child: Container(
            height: 72,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E6).withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.70),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7B5C18).withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 10, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1B8),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFFF3D46A)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.emoji_events_rounded,
                          color: Color(0xFF8A5A00),
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${journey.done.length}/${journey.steps.length} bài',
                          style: TextStyle(
                            color: Color(0xFF8A5A00),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showAudioControls) ...[
                          AudioToggleCluster(controller: audioController!),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            constraints.maxWidth < 410
                                ? catalogChildName(profile)
                                : 'Chào ${catalogChildName(profile)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: GameColors.ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Tooltip(
                          message: catalogChildName(profile),
                          child: KidProfileAvatar(size: 40, profile: profile),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _IslandMapStage extends StatefulWidget {
  const _IslandMapStage({
    required this.profile,
    required this.islands,
    required this.journey,
    required this.onResume,
    required this.isLoading,
    required this.error,
    required this.onSelected,
  });

  final ChildProfile? profile;
  final List<IslandCatalogEntry> islands;
  final LessonJourney journey;
  final VoidCallback onResume;
  final bool isLoading;
  final String? error;
  final ValueChanged<IslandCatalogEntry> onSelected;

  @override
  State<_IslandMapStage> createState() => _IslandMapStageState();
}

class _IslandMapStageState extends State<_IslandMapStage> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        final wide =
            viewport.width >= 760 && viewport.width > viewport.height * .86;
        final mapHeight = wide
            ? math.max(524.0, viewport.height)
            : math.max(viewport.height + 60, 940.0);
        final panelMargin = wide
            ? math.max(20.0, (viewport.width - 560) / 2)
            : 14.0;
        final orderedIslands = [...widget.islands]
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        final visibleIslandCount = math.min(orderedIslands.length, 3);
        final anchors = List<Offset>.generate(
          visibleIslandCount,
          (i) => Offset(
            .04 + .92 * (i + .5) / visibleIslandCount,
            visibleIslandCount == 1 || mapHeight < 590
                ? .51
                : i.isEven
                ? .575
                : .415,
          ),
        );
        final journey = widget.journey;
        final currentId =
            journey.next?.islandId ?? orderedIslands.firstOrNull?.islandId;
        final current = orderedIslands.indexWhere(
          (item) => item.islandId == currentId,
        );
        final showActionPanel =
            current >= 0 &&
            journey.steps.isNotEmpty &&
            !widget.isLoading &&
            widget.error == null &&
            visibleIslandCount > 0;

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _IslandMapParallaxBackground(
                controller: _scrollController,
                viewportWidth: viewport.width,
                viewportHeight: viewport.height,
                mapHeight: mapHeight,
                bottomPadding: showActionPanel && !wide ? 96 : 0,
              ),
              SingleChildScrollView(
                controller: _scrollController,
                padding: EdgeInsets.only(
                  bottom: showActionPanel && !wide ? 96 : 0,
                ),
                child: SizedBox(
                  height: mapHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.05),
                              Colors.white.withValues(alpha: 0.0),
                              const Color(0xFF5D8F5A).withValues(alpha: 0.20),
                            ],
                          ),
                        ),
                      ),
                      if (wide)
                        CustomPaint(
                          painter: JourneyPathPainter(
                            points: anchors,
                            horizontal: true,
                          ),
                        ),
                      for (var index = 0; index < visibleIslandCount; index++)
                        IslandMapNodePositioner(
                          viewport: viewport,
                          wideAnchor: wide ? anchors[index] : null,
                          mapHeight: mapHeight,
                          slot: islandMapSlots[index],
                          child:
                              !journey.canVisit(orderedIslands[index].islandId)
                              ? HiddenIslandMapNode(
                                  key: ValueKey(
                                    'island-${orderedIslands[index].islandId}',
                                  ),
                                  title: islandMapTitle(
                                    orderedIslands[index],
                                    index,
                                  ),
                                  slot: islandMapSlots[index],
                                )
                              : IdleMotion(
                                  active: index == current,
                                  child: IslandMapNode(
                                    key: ValueKey(
                                      'island-${orderedIslands[index].islandId}',
                                    ),
                                    title: islandMapTitle(
                                      orderedIslands[index],
                                      index,
                                    ),
                                    lessonCount:
                                        orderedIslands[index].lessonCount,
                                    slot: islandMapSlots[index],
                                    onTap: () => widget.onSelected(
                                      orderedIslands[index],
                                    ),
                                  ),
                                ),
                        ),
                    ],
                  ),
                ),
              ),
              if (showActionPanel)
                Positioned(
                  left: panelMargin,
                  right: panelMargin,
                  bottom: wide ? 22 : 10,
                  child: IslandHomeActionPanel(
                    profile: widget.profile,
                    journey: journey,
                    islandTitle: islandMapTitle(
                      orderedIslands[current],
                      current,
                    ),
                    onPressed: widget.onResume,
                  ),
                ),
              if (widget.isLoading)
                const IslandMapStatusOverlay(
                  icon: Icons.sync_rounded,
                  title: 'Đang tải dữ liệu',
                  body: 'SmartSteps đang mở bản đồ đảo.',
                )
              else if (widget.error != null)
                IslandMapStatusOverlay(
                  icon: Icons.cloud_off_rounded,
                  title: 'Không tải được dữ liệu',
                  body: widget.error!,
                )
              else if (orderedIslands.isEmpty)
                const IslandMapStatusOverlay(
                  icon: Icons.map_outlined,
                  title: 'Chưa có đảo',
                  body: 'Chưa có bài học đã xuất bản.',
                ),
            ],
          ),
        );
      },
    );
  }
}

class _IslandMapParallaxBackground extends StatelessWidget {
  const _IslandMapParallaxBackground({
    required this.controller,
    required this.viewportWidth,
    required this.viewportHeight,
    required this.mapHeight,
    required this.bottomPadding,
  });

  final ScrollController controller;
  final double viewportWidth;
  final double viewportHeight;
  final double mapHeight;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final scrollRange = math.max(
      0.0,
      mapHeight + bottomPadding - viewportHeight,
    );
    final parallaxExtent = scrollRange == 0
        ? 0.0
        : math.min(260.0, math.max(80.0, scrollRange * 0.22));

    return Positioned.fill(
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: viewportHeight + parallaxExtent,
          maxHeight: viewportHeight + parallaxExtent,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final offset = controller.hasClients ? controller.offset : 0.0;
              final dy = -math.min(parallaxExtent, offset * 0.28);

              return Transform.translate(offset: Offset(0, dy), child: child);
            },
            child: SizedBox(
              height: viewportHeight + parallaxExtent,
              width: viewportWidth,
              child: Image.asset(
                LessonAssets.rootMapBackground,
                fit: BoxFit.cover,
                alignment: viewportWidth >= 760
                    ? Alignment.center
                    : Alignment.topCenter,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
