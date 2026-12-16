import 'package:flutter/material.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/models/situation.dart';

class TemplateObserveItem {
  const TemplateObserveItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.alignment,
  });

  final String id;
  final String label;
  final IconData icon;
  final Alignment alignment;
}

class _TemplateObserveSceneConfig {
  const _TemplateObserveSceneConfig({
    required this.backgroundAsset,
    required this.items,
  });

  final String backgroundAsset;
  final List<TemplateObserveItem> items;
}

_TemplateObserveSceneConfig _templateObserveSceneConfigFor(
  SafetyLesson lesson,
) {
  if (lesson.activity == LessonActivity.stranger) {
    return const _TemplateObserveSceneConfig(
      backgroundAsset: 'assets/images/flashCard/Safety_stranger/step-one.webp',
      items: [
        TemplateObserveItem(
          id: 'gate',
          label: 'Cổng trường',
          icon: Icons.location_on_rounded,
          alignment: Alignment(-0.16, -0.56),
        ),
        TemplateObserveItem(
          id: 'safe-adult',
          label: 'Cô giáo',
          icon: Icons.school_rounded,
          alignment: Alignment(-0.08, 0.15),
        ),
        TemplateObserveItem(
          id: 'stranger',
          label: 'Người lạ',
          icon: Icons.person_search_rounded,
          alignment: Alignment(0.50, 0.15),
        ),
      ],
    );
  }

  if (lesson.activity == LessonActivity.crossroad) {
    return const _TemplateObserveSceneConfig(
      backgroundAsset: 'assets/images/flashCard/Crossroad/step-one.webp',
      items: [
        TemplateObserveItem(
          id: 'traffic-light',
          label: 'Đèn giao thông',
          icon: Icons.traffic_rounded,
          alignment: Alignment(-0.79, -0.58),
        ),
        TemplateObserveItem(
          id: 'car',
          label: 'Xe ô tô',
          icon: Icons.directions_car_rounded,
          alignment: Alignment(-0.20, 0.13),
        ),
        TemplateObserveItem(
          id: 'waiting-child',
          label: 'Bé đứng chờ',
          icon: Icons.accessibility_new_rounded,
          alignment: Alignment(0.53, 0.20),
        ),
      ],
    );
  }
  if (lesson.activity == LessonActivity.supermarket) {
    return const _TemplateObserveSceneConfig(
      backgroundAsset: 'assets/images/supermarket-scene.webp',
      items: [
        TemplateObserveItem(
          id: 'shelf',
          label: 'Kệ hàng',
          icon: Icons.storefront_rounded,
          alignment: Alignment(-0.85, -0.54),
        ),
        TemplateObserveItem(
          id: 'mother',
          label: 'Mẹ',
          icon: Icons.person_rounded,
          alignment: Alignment(0.42, -0.44),
        ),
        TemplateObserveItem(
          id: 'cart',
          label: 'Xe đẩy',
          icon: Icons.shopping_cart_rounded,
          alignment: Alignment(0.42, 0.34),
        ),
      ],
    );
  }

  if (lesson.activity == LessonActivity.pond) {
    return const _TemplateObserveSceneConfig(
      backgroundAsset: 'assets/images/pond-scene.webp',
      items: [
        TemplateObserveItem(
          id: 'water',
          label: 'Mặt nước',
          icon: Icons.water_rounded,
          alignment: Alignment(-0.5, -0.58),
        ),
        TemplateObserveItem(
          id: 'ball',
          label: 'Quả bóng',
          icon: Icons.sports_soccer_rounded,
          alignment: Alignment.center,
        ),
        TemplateObserveItem(
          id: 'bank',
          label: 'Bờ hồ',
          icon: Icons.grass_rounded,
          alignment: Alignment(0.5, 0.68),
        ),
      ],
    );
  }

  return _TemplateObserveSceneConfig(
    backgroundAsset: _defaultTemplateSceneBackgroundFor(lesson),
    items: _defaultTemplateObserveItemsFor(lesson),
  );
}

List<TemplateObserveItem> templateObserveItemsFor(SafetyLesson lesson) {
  return _templateObserveSceneConfigFor(lesson).items;
}

List<TemplateObserveItem> _defaultTemplateObserveItemsFor(SafetyLesson lesson) {
  if (lesson.activity == LessonActivity.peerPressure) {
    return const [
      TemplateObserveItem(
        id: 'friends',
        label: 'Nhóm bạn',
        icon: Icons.groups_rounded,
        alignment: Alignment(-0.52, -0.12),
      ),
      TemplateObserveItem(
        id: 'risk',
        label: 'Việc nguy hiểm',
        icon: Icons.warning_rounded,
        alignment: Alignment(0.48, 0.04),
      ),
      TemplateObserveItem(
        id: 'adult',
        label: 'Người lớn',
        icon: Icons.record_voice_over_rounded,
        alignment: Alignment(-0.06, 0.56),
      ),
    ];
  }

  if (lesson.activity == LessonActivity.lostWallet) {
    return const [
      TemplateObserveItem(
        id: 'item',
        label: 'Đồ bị rơi',
        icon: Icons.wallet_rounded,
        alignment: Alignment(-0.34, 0.38),
      ),
      TemplateObserveItem(
        id: 'owner',
        label: 'Người đánh rơi',
        icon: Icons.person_rounded,
        alignment: Alignment(0.46, -0.16),
      ),
      TemplateObserveItem(
        id: 'staff',
        label: 'Nhân viên',
        icon: Icons.support_agent_rounded,
        alignment: Alignment(-0.58, -0.22),
      ),
    ];
  }

  return const [
    TemplateObserveItem(
      id: 'danger',
      label: 'Điều nguy hiểm',
      icon: Icons.warning_rounded,
      alignment: Alignment(-0.48, -0.16),
    ),
    TemplateObserveItem(
      id: 'safe-adult',
      label: 'Người giúp con',
      icon: Icons.record_voice_over_rounded,
      alignment: Alignment(0.50, -0.04),
    ),
    TemplateObserveItem(
      id: 'place',
      label: 'Nơi đang đứng',
      icon: Icons.place_rounded,
      alignment: Alignment(-0.02, 0.52),
    ),
  ];
}

String observePromptFor(SafetyLesson lesson) {
  final count = templateObserveItemsFor(lesson).length;
  return 'Con tìm $count điều cần chú ý nhé!';
}

String templateSceneBackgroundFor(SafetyLesson lesson) {
  return _templateObserveSceneConfigFor(lesson).backgroundAsset;
}

String _defaultTemplateSceneBackgroundFor(SafetyLesson lesson) {
  return switch (lesson.islandId) {
    2 => LessonAssets.island2Background,
    3 => 'assets/images/flashCard/Crossroad/step-one.webp',
    _ => LessonAssets.island1Background,
  };
}
