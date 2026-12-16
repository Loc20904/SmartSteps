import 'package:flutter/services.dart';

import '../data/offline_situation_catalog.dart';
import '../models/situation.dart';

class SituationService {
  // Inspect the bundle index once, without downloading or decoding any video.
  static final videoPaths = AssetManifest.loadFromAssetBundle(rootBundle).then(
    (manifest) => manifest
        .listAssets()
        .where((path) => path.startsWith('assets/videos/'))
        .toSet(),
  );

  Future<Set<int>> videoLessonIds() async {
    final paths = await videoPaths;
    return {
      for (final lesson in offlineSituationDetails)
        if (const ['Intro', 'Story', 'Result'].every(
          (type) => lesson.steps.any(
            (step) =>
                step.stepType == type && paths.contains(step.mediaUrl?.trim()),
          ),
        ))
          lesson.situationId,
    };
  }

  Future<List<IslandSummary>> getIslands() async {
    return offlineIslandSummaries;
  }

  Future<List<SituationSummary>> getSituations() async {
    return offlineSituationSummaries();
  }

  Future<List<SituationSummary>> getIslandSituations(int islandId) async {
    return offlineSituationSummariesForIsland(islandId);
  }

  Future<SituationDetail> getSituationDetail(int situationId) async {
    final detail = offlineSituationDetailById(situationId);
    if (detail == null) {
      throw StateError('Offline lesson $situationId was not found.');
    }

    return detail;
  }
}
