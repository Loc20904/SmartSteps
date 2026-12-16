import 'package:flutter/material.dart';

class MiniChallengeStep {
  const MiniChallengeStep({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
    this.imagePath,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final Color background;
  final String? imagePath;
}
