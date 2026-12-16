import 'package:smartsteps/widgets/dressed_mascot.dart';
import 'package:smartsteps/widgets/miu_companion.dart';
import 'package:smartsteps/models/guide.dart';
import 'package:smartsteps/widgets/video_notice.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/models/lesson_journey.dart';
import 'package:smartsteps/widgets/idle_motion.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class JourneyHeader extends StatelessWidget {
  const JourneyHeader({
    super.key,
    required this.journey,
    required this.childName,
    this.points,
    required this.onStart,
  });
  final LessonJourney journey;
  final String childName;
  final int? points;
  final void Function(int, int)? onStart;

  @override
  Widget build(BuildContext context) {
    final next = journey.next;
    final target = next ?? journey.steps.firstOrNull;
    const gold = Color(0xffffd546);
    const mint = Color(0xff87f3d0);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff17345c), Color(0xff075a66)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hành trình của $childName',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 21,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${journey.done.length}/${journey.steps.length} màn đã qua',
                        style: const TextStyle(
                          color: mint,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                IdleMotion(
                  child: MiuSlot(
                    size: 70,
                    cues: const {Guide.progress},
                    child: MascotImage(
                      LessonAssets.mascotHappyWave,
                      width: 70,
                      height: 70,
                    ),
                  ),
                ),
              ],
            ),
            if (journey.steps.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final step in journey.steps)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        height: 9,
                        decoration: BoxDecoration(
                          color: journey.done.contains(step.situationId)
                              ? mint
                              : step == next
                              ? gold
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  if (points != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, size: 20, color: gold),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '$points điểm kỹ năng',
                            style: const TextStyle(
                              color: gold,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  Text(
                    journey.finished
                        ? 'Đã qua mọi màn có video'
                        : 'Còn ${journey.steps.length - journey.done.length} màn có video',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            for (final islandId
                in journey.catalog.map((s) => s.islandId).toSet())
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        journey.catalog
                            .firstWhere((s) => s.islandId == islandId)
                            .islandName,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    for (final step in journey.catalog.where(
                      (s) => s.islandId == islandId,
                    ))
                      if (!journey.hasVideo(step.situationId))
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => showVideoNotice(context, step.title),
                          child: IconButton(
                            key: ValueKey('journey-step-${step.situationId}'),
                            onPressed: null,
                            icon: const CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.white12,
                              child: Icon(
                                Icons.videocam_off_rounded,
                                color: Colors.white70,
                                size: 18,
                                semanticLabel: 'Chưa có video',
                              ),
                            ),
                          ),
                        )
                      else
                        SmartStepsPressEffect(
                          enabled:
                              onStart != null &&
                              journey.canPlay(step.situationId),
                          child: IconButton(
                            key: ValueKey('journey-step-${step.situationId}'),
                            tooltip: journey.canPlay(step.situationId)
                                ? step.title
                                : null,
                            padding: const EdgeInsets.all(4),
                            onPressed:
                                journey.canPlay(step.situationId) &&
                                    onStart != null
                                ? () =>
                                      onStart!(step.situationId, step.islandId)
                                : null,
                            icon: CircleAvatar(
                              radius: 16,
                              backgroundColor:
                                  journey.done.contains(step.situationId)
                                  ? mint
                                  : step == next
                                  ? gold
                                  : Colors.white12,
                              child: Icon(
                                journey.done.contains(step.situationId)
                                    ? Icons.check_rounded
                                    : step == next
                                    ? Icons.play_arrow_rounded
                                    : Icons.lock_rounded,
                                size: 18,
                                color: journey.canPlay(step.situationId)
                                    ? const Color(0xff103047)
                                    : Colors.white70,
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            if (journey.catalog.length > journey.steps.length)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.videocam_off_rounded,
                      color: Colors.white70,
                      size: 17,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Chưa có video',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            if (target != null) ...[
              const SizedBox(height: 12),
              SmartStepsPressEffect(
                enabled: onStart != null,
                child: FilledButton.icon(
                  key: const ValueKey('journey-continue'),
                  style: FilledButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: const Color(0xff103047),
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: Icon(
                    next == null
                        ? Icons.replay_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  onPressed: onStart == null
                      ? null
                      : () => onStart!(target.situationId, target.islandId),
                  label: Text(
                    next == null ? 'Chơi lại từ đầu' : target.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
