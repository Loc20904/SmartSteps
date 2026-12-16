import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/lesson_journey.dart';
import 'package:smartsteps/screens/home/profile_avatar.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/duo_components.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class IslandHomeActionPanel extends StatelessWidget {
  const IslandHomeActionPanel({
    super.key,
    required this.profile,
    required this.journey,
    required this.islandTitle,
    required this.onPressed,
  });

  final ChildProfile? profile;
  final LessonJourney journey;
  final String islandTitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final completedLessons = journey.done.length;
    final totalPoints = profile?.totalSkillPoints ?? 0;
    final progress = (completedLessons / journey.steps.length)
        .clamp(0, 1)
        .toDouble();

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.88),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF25324B).withValues(alpha: 0.14),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 370;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (!isCompact) ...[
                    KidProfileAvatar(size: 44, profile: profile),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          journey.next?.title ?? 'Đã hoàn thành mọi bài!',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: GameColors.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$islandTitle · $totalPoints điểm',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: DuoColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 7),
                        DuoProgressBar(value: progress, height: 7),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _CompactMapButton(onPressed: onPressed, compact: isCompact),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CompactMapButton extends StatelessWidget {
  const _CompactMapButton({required this.onPressed, this.compact = false});

  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = compact ? 'Chơi' : 'Vào chơi';

    return SmartStepsPressEffect(
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          fixedSize: Size(compact ? 88 : 120, 48),
          padding: EdgeInsets.zero,
          backgroundColor: GameColors.banana,
          foregroundColor: GameColors.ink,
          elevation: 0,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.play_arrow_rounded, size: 20),
              const SizedBox(width: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
