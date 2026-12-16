import 'package:flutter/foundation.dart';
import 'package:smartsteps/data/lesson_mapper.dart';
import 'package:smartsteps/models/island_catalog.dart';
import 'package:smartsteps/models/lesson_journey.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/models/situation.dart';
import 'package:smartsteps/services/situation_service.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._catalog);
  final SituationService _catalog;
  List<IslandCatalogEntry> _islands = fallbackIslandEntries;
  List<IslandCatalogEntry> get islands => _islands;
  List<SituationSummary> _situations = const [];
  List<SituationSummary> get situations => _situations;
  IslandCatalogEntry? _selectedIsland;
  IslandCatalogEntry? get selectedIsland => _selectedIsland;
  SafetyLesson? _activeLesson;
  SafetyLesson? get activeLesson => _activeLesson;
  int? _loadingId;
  int? get loadingId => _loadingId;
  bool _loadingCatalog = false;
  bool get loadingCatalog => _loadingCatalog;

  String? _error;
  String? get error => _error;
  bool get canStart =>
      _activeLesson != null &&
      journey.canPlay(_activeLesson!.situationId) &&
      _loadingId == null;
  Set<int> _completed = const {};
  LessonJourney _journey = LessonJourney(const [], const {}, const {});
  LessonJourney get journey => _journey;

  void setCompleted(Set<int> ids) {
    if (_closed) return;
    _completed = Set.unmodifiable(ids);
    _journey = _journey.withCompleted(_completed);
    notifyListeners();
  }

  // Discard late results even when the user leaves and reopens the same island.

  int _lessonRequest = 0;
  bool _closed = false;

  Future<void> loadCatalog() async {
    if (_loadingCatalog || _closed) return;
    _loadingCatalog = true;
    notifyListeners();
    try {
      final data = await _catalog.getIslands();
      if (!_closed && data.isNotEmpty) {
        final ordered = data.map(IslandCatalogEntry.fromSummary).toList()
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        final groups = await Future.wait(
          ordered.map((island) async {
            final items = await _catalog.getIslandSituations(island.islandId);
            return items.where(isSituationPublished).toList()
              ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
          }),
        );
        final videos = await _catalog.videoLessonIds();
        if (_closed) return;
        _islands = List.unmodifiable([
          for (final (i, island) in ordered.indexed)
            if (groups[i].isNotEmpty)
              IslandCatalogEntry(
                islandId: island.islandId,
                name: island.name,
                orderIndex: island.orderIndex,
                imageUrl: island.imageUrl,
                lessonCount: groups[i]
                    .where((s) => videos.contains(s.situationId))
                    .length,
              ),
        ]);
        _journey = LessonJourney(groups.expand((g) => g), _completed, videos);
      }
    } catch (error) {
      _error = 'Không tải được hành trình.';
      debugPrint('SmartSteps catalog: $error');
    } finally {
      _loadingCatalog = false;
      if (!_closed) notifyListeners();
    }
  }

  void showIslands() => _reset(null);

  void _reset(IslandCatalogEntry? island) {
    _lessonRequest++;
    _selectedIsland = island;
    _activeLesson = null;
    _situations = island == null
        ? const []
        : List.unmodifiable(
            journey.catalog.where((s) => s.islandId == island.islandId),
          );
    _loadingId = null;

    _error = null;
    notifyListeners();
  }

  Future<bool> selectIsland(IslandCatalogEntry island) async {
    if (_closed || !journey.canVisit(island.islandId)) return false;
    _reset(island);

    return true;
  }

  Future<bool> selectLesson(SituationSummary summary) async {
    if (_closed ||
        _selectedIsland?.islandId != summary.islandId ||
        _loadingId == summary.situationId ||
        !journey.canPlay(summary.situationId) ||
        !_situations.any((s) => s.situationId == summary.situationId) ||
        !isSituationPublished(summary)) {
      return false;
    }
    final request = ++_lessonRequest;
    _loadingId = summary.situationId;
    _activeLesson = null;
    _error = null;
    notifyListeners();
    try {
      final detail = await _catalog.getSituationDetail(summary.situationId);
      if (request != _lessonRequest) return false;
      _activeLesson = lessonFromSituation(detail);
      return true;
    } catch (error) {
      if (request == _lessonRequest) _error = 'Không tải được bài học';
      return false;
    } finally {
      if (request == _lessonRequest) {
        _loadingId = null;
        notifyListeners();
      }
    }
  }

  Future<bool> selectSuggestion(int situationId, int islandId) async {
    if (!journey.canPlay(situationId)) return false;
    final island = islandById(islands, islandId);
    if (island == null ||
        !await selectIsland(island) ||
        _selectedIsland != island) {
      return false;
    }
    for (final summary in situations) {
      if (summary.situationId == situationId) return selectLesson(summary);
    }
    return false;
  }

  @override
  void dispose() {
    _closed = true;

    _lessonRequest++;
    super.dispose();
  }
}
