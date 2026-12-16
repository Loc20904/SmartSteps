import 'package:smartsteps/models/situation.dart';

class IslandCatalogEntry {
  const IslandCatalogEntry({
    required this.islandId,
    required this.name,
    required this.orderIndex,
    required this.lessonCount,
    this.imageUrl,
  });

  factory IslandCatalogEntry.fromSummary(IslandSummary summary) {
    return IslandCatalogEntry(
      islandId: summary.islandId,
      name: summary.name,
      orderIndex: summary.orderIndex,
      lessonCount: summary.situationCount,
      imageUrl: summary.imageUrl,
    );
  }

  final int islandId;
  final String name;
  final int orderIndex;
  final int lessonCount;
  final String? imageUrl;
}

IslandCatalogEntry? islandById(List<IslandCatalogEntry> islands, int islandId) {
  for (final island in islands) {
    if (island.islandId == islandId) {
      return island;
    }
  }

  return null;
}

bool isSituationPublished(SituationSummary situation) {
  return situation.status.toLowerCase() == 'published';
}

const fallbackIslandEntries = [
  IslandCatalogEntry(
    islandId: 1,
    name: 'Đảo An Toàn',
    orderIndex: 1,
    lessonCount: 3,
  ),
  IslandCatalogEntry(
    islandId: 2,
    name: 'Đảo Tình Bạn',
    orderIndex: 2,
    lessonCount: 3,
  ),
  IslandCatalogEntry(
    islandId: 3,
    name: 'Đảo Trường Học',
    orderIndex: 3,
    lessonCount: 3,
  ),
];
