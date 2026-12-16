import 'package:smartsteps/models/situation.dart';

/// A replay never substitutes for a missing step, even for older profiles.
class LessonJourney {
  LessonJourney(
    Iterable<SituationSummary> lessons,
    Set<int> completed,
    Set<int> videos,
  ) : catalog = List.unmodifiable(lessons),
      _videos = Set.unmodifiable(videos),
      done = Set.unmodifiable(
        lessons
            .map((s) => s.situationId)
            .where((id) => videos.contains(id) && completed.contains(id)),
      );

  final List<SituationSummary> catalog;
  final Set<int> _videos;
  final Set<int> done;
  late final List<SituationSummary> steps = List.unmodifiable(
    catalog.where((s) => hasVideo(s.situationId)),
  );
  bool hasVideo(int id) => _videos.contains(id);
  LessonJourney withCompleted(Set<int> ids) =>
      LessonJourney(catalog, ids, _videos);
  late final next = steps
      .where((s) => !done.contains(s.situationId))
      .firstOrNull;
  bool get finished => steps.isNotEmpty && next == null;
  bool canPlay(int id) => done.contains(id) || next?.situationId == id;
  bool canVisit(int islandId) =>
      steps.any((s) => s.islandId == islandId && canPlay(s.situationId));
  bool cleared(int islandId) {
    final island = steps.where((s) => s.islandId == islandId);
    return island.isNotEmpty &&
        island.every((s) => done.contains(s.situationId));
  }

  LessonJourney after(int id) => withCompleted({...done, id});

  SituationSummary? following(int id) {
    final index = steps.indexWhere((s) => s.situationId == id);
    if (index < 0 || index + 1 >= steps.length) return next;
    final candidate = steps[index + 1];
    return canPlay(candidate.situationId) ? candidate : next;
  }

  String islandProgress(int islandId) {
    final island = steps.where((s) => s.islandId == islandId);
    final count = island.where((s) => done.contains(s.situationId)).length;
    return '${island.first.islandName} · $count/${island.length} màn';
  }
}
