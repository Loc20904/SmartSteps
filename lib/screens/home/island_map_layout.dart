import 'package:flutter/material.dart';
import 'package:smartsteps/models/island_catalog.dart';
import 'package:smartsteps/models/lesson_assets.dart';

class IslandMapSlot {
  const IslandMapSlot({
    required this.anchor,
    required this.widthFactor,
    required this.minWidth,
    required this.maxWidth,
    required this.asset,
    required this.icon,
  });

  final Offset anchor;
  final double widthFactor;
  final double minWidth;
  final double maxWidth;
  final String asset;
  final IconData icon;
}

const islandMapSlots = [
  IslandMapSlot(
    anchor: Offset(0.62, 0.25),
    widthFactor: 0.62,
    minWidth: 205,
    maxWidth: 275,
    asset: LessonAssets.landIsland1,
    icon: Icons.card_giftcard_rounded,
  ),
  IslandMapSlot(
    anchor: Offset(0.32, 0.52),
    widthFactor: 0.66,
    minWidth: 215,
    maxWidth: 290,
    asset: LessonAssets.landIsland2,
    icon: Icons.star_rounded,
  ),
  IslandMapSlot(
    anchor: Offset(0.66, 0.79),
    widthFactor: 0.66,
    minWidth: 215,
    maxWidth: 290,
    asset: LessonAssets.landIsland3,
    icon: Icons.beach_access_rounded,
  ),
];

String islandMapTitle(IslandCatalogEntry island, int slotIndex) {
  return switch (slotIndex) {
    0 => 'Đảo An Toàn',
    1 => 'Đảo Tình Bạn',
    2 => 'Đảo Trường Học',
    _ => island.name,
  };
}
