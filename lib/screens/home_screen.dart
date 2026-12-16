import '../widgets/tab_columns.dart';
import '../models/mascot_profile.dart';
import 'package:smartsteps/models/guide.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/island_catalog.dart';
import 'package:smartsteps/screens/home/bottom_navigation.dart';
import 'package:smartsteps/screens/home/island_completion_dialog.dart';
import 'package:smartsteps/screens/home/island_map.dart';
import 'package:smartsteps/screens/home/lesson_map.dart';
import 'package:smartsteps/screens/home/practice_tab.dart';
import 'package:smartsteps/screens/learn_screen.dart';
import 'package:smartsteps/screens/lesson/lesson_game_screen.dart';
import 'package:smartsteps/screens/profile_screen.dart';
import 'package:smartsteps/services/app_audio_controller.dart';
import 'package:smartsteps/services/local_profile_storage.dart';
import 'package:smartsteps/services/situation_service.dart';
import 'package:smartsteps/utils/display_modes.dart';
import 'package:smartsteps/view_models/home_view_model.dart';

class SmartStepsCatalogPage extends StatefulWidget {
  const SmartStepsCatalogPage({
    super.key,
    required this.situationService,
    required this.profileStorage,
    required this.onProfileCleared,
    this.onMascotChanged,
  });

  final ValueChanged<MascotProfile>? onMascotChanged;
  final SituationService situationService;
  final LocalProfileStorage profileStorage;
  final void Function(BuildContext context) onProfileCleared;

  @override
  State<SmartStepsCatalogPage> createState() => _SmartStepsCatalogPageState();
}

class _SmartStepsCatalogPageState extends State<SmartStepsCatalogPage> {
  late final _home = HomeViewModel(widget.situationService);
  bool _heardHome = false;
  int _selectedTabIndex = 0;
  // Mount each tab on first visit, then retain its state in the IndexedStack.
  final _visitedTabs = <int>{0};

  ChildProfile? _profile;

  @override
  void initState() {
    super.initState();
    unawaited(_enterCatalogViewingMode());
    unawaited(_loadProfile());
    unawaited(_home.loadCatalog());
    SmartStepsAudioScope.maybeOf(context)?.miu.say(Guide.hello);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          SmartStepsAudioScope.maybeOf(context)?.ensureBackgroundMusicPlaying(),
        );
      }
    });
  }

  @override
  void dispose() {
    _home.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final profile = await widget.profileStorage.readProfile();
    if (!mounted) {
      return;
    }

    _applyProfile(profile);
  }

  void _applyProfile(ChildProfile? profile) {
    if (!mounted) return;
    _profile = profile;
    widget.onMascotChanged?.call(profile?.mascot ?? const MascotProfile());
    _home.setCompleted(
      profile?.skillProgress
              .where((p) => p.points > 0 || p.completedCount > 0)
              .map((p) => p.situationId)
              .toSet() ??
          const {},
    );
  }

  Future<void> _enterCatalogViewingMode() async {
    try {
      await SystemChrome.setPreferredOrientations(outsidePortraitOrientations);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } catch (_) {
      // Some desktop/test hosts do not expose system chrome controls.
    }
  }

  Future<void> _openLesson() async {
    final lesson = _home.activeLesson;
    if (!_home.canStart || lesson == null) {
      return;
    }

    final advance = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (lessonContext) => LessonGameScreen(
          lesson: lesson,
          profileStorage: widget.profileStorage,
          journey: _home.journey,
          onLessonCompleted: _applyProfile,
          onAdvance: () => Navigator.of(lessonContext).pop(true),
        ),
      ),
    );
    if (!mounted) return;
    unawaited(_enterCatalogViewingMode());
    if (advance == true && _home.journey.done.contains(lesson.situationId)) {
      final journey = _home.journey;
      final next = journey.following(lesson.situationId);
      if (journey.cleared(lesson.islandId) &&
          next?.islandId != lesson.islandId) {
        final island = islandById(_home.islands, lesson.islandId);
        if (island != null) {
          await _showIslandCompletionDialog(
            island,
            next == null ? null : islandById(_home.islands, next.islandId),
          );
        }
      } else if (next != null) {
        await _startSuggestedLesson(next.situationId, next.islandId);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _home,
    builder: (context, _) => _buildCatalog(context),
  );

  Widget _buildCatalog(BuildContext context) {
    final selectedIsland = _home.selectedIsland;
    final journey = _home.journey;

    final viewport = MediaQuery.sizeOf(context);
    final wide = usesCatalogRail(viewport);
    final navigation = SmartStepsBottomNavigation(
      vertical: wide,
      currentIndex: _selectedTabIndex,
      onSelected: (index) {
        if (index == _selectedTabIndex) return;
        final miu = SmartStepsAudioScope.maybeOf(context)?.miu;
        if (index == 0 && selectedIsland == null && !_heardHome ||
            !_visitedTabs.contains(index)) {
          if (index == 0) _heardHome = true;
          miu?.say(
            const [
              Guide.home,
              Guide.progress,
              Guide.practice,
              Guide.profile,
            ][index],
          );
        } else {
          miu?.stop();
        }
        setState(() {
          _visitedTabs.add(index);
          _selectedTabIndex = index;
        });
      },
    );
    return Scaffold(
      bottomNavigationBar: wide ? null : navigation,
      body: Row(
        children: [
          if (wide) navigation,
          Expanded(
            key: const ValueKey('catalog-content'),
            child: IndexedStack(
              index: _selectedTabIndex,
              children: [
                TickerMode(
                  enabled: _selectedTabIndex == 0,
                  child: selectedIsland == null
                      ? IslandHomeMapTab(
                          profile: _profile,
                          audioController: SmartStepsAudioScope.maybeOf(
                            context,
                          ),
                          islands: _home.islands,
                          journey: journey,
                          onResume: () {
                            final next =
                                journey.next ?? journey.steps.firstOrNull;
                            if (next != null) {
                              unawaited(
                                _startSuggestedLesson(
                                  next.situationId,
                                  next.islandId,
                                ),
                              );
                            }
                          },
                          isLoading: _home.loadingCatalog,
                          error: _home.error,
                          onSelected: (island) {
                            _home.selectIsland(island);
                            SmartStepsAudioScope.maybeOf(
                              context,
                            )?.miu.say(Guide.island);
                          },
                        )
                      : IslandLessonMapTab(
                          island: selectedIsland,
                          situations: _home.situations,
                          isLoadingSituations: _home.loadingCatalog,
                          activeLessonId: _home.activeLesson?.id,
                          loadingSituationId: _home.loadingId,
                          hasActiveLesson: _home.activeLesson != null,
                          canStartLesson: _home.canStart,
                          journey: journey,
                          onBack: () {
                            SmartStepsAudioScope.maybeOf(context)?.miu.stop();
                            _home.showIslands();
                          },
                          onSelected: (summary) {
                            unawaited(_home.selectLesson(summary));
                          },
                          onStartLesson: () {
                            unawaited(_openLesson());
                          },
                        ),
                ),
                if (!_visitedTabs.contains(1))
                  const SizedBox.shrink()
                else
                  TickerMode(
                    enabled: _selectedTabIndex == 1,
                    child: ParentReportPage(
                      key: ObjectKey(_profile),
                      situationService: widget.situationService,
                      profileStorage: widget.profileStorage,
                      isActive: _selectedTabIndex == 1,
                      journey: journey,
                      onStartLesson: (situationId, islandId) {
                        unawaited(_startSuggestedLesson(situationId, islandId));
                      },
                    ),
                  ),
                if (!_visitedTabs.contains(2))
                  const SizedBox.shrink()
                else
                  TickerMode(
                    enabled: _selectedTabIndex == 2,
                    child: PracticeTabPage(
                      journey: journey,
                      onStart: _startSuggestedLesson,
                    ),
                  ),
                if (!_visitedTabs.contains(3))
                  const SizedBox.shrink()
                else
                  TickerMode(
                    enabled: _selectedTabIndex == 3,
                    child: ProfileScreen(
                      journey: journey,
                      profile: _profile,
                      onChanged: _applyProfile,
                      onRefresh: _loadProfile,
                      profileStorage: widget.profileStorage,
                      onProfileCleared: widget.onProfileCleared,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startSuggestedLesson(int situationId, int islandId) async {
    if (!_home.journey.canPlay(situationId)) return;
    setState(() => _selectedTabIndex = 0);
    if (await _home.selectSuggestion(situationId, islandId) && mounted) {
      await _openLesson();
    }
  }

  Future<void> _showIslandCompletionDialog(
    IslandCatalogEntry completedIsland,
    IslandCatalogEntry? nextIsland,
  ) async {
    final allLessonsCompleted = _home.journey.finished;

    final audio = SmartStepsAudioScope.maybeOf(context);
    audio?.playCelebration();
    final ceremony = showDialog<void>(
      context: context,
      useSafeArea: false,
      barrierDismissible: false,
      builder: (context) {
        return IslandCompletionDialog(
          completedIsland: completedIsland,
          completedCount: _home.journey.steps
              .where((step) => step.islandId == completedIsland.islandId)
              .length,
          nextIsland: nextIsland,
          allLessonsCompleted: allLessonsCompleted,
          onExploreNext: () {
            Navigator.of(context).pop();
            if (nextIsland != null) {
              _home.selectIsland(nextIsland);
            }
          },
          onBackHome: () {
            Navigator.of(context).pop();
            _home.showIslands();
          },
        );
      },
    );
    audio?.miu.say(allLessonsCompleted ? Guide.finish : Guide.unlock);
    await ceremony.whenComplete(() => audio?.stopCelebration());
  }
}
