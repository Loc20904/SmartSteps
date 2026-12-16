import 'package:smartsteps/widgets/idle_motion.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class FullscreenClipControls extends StatelessWidget {
  const FullscreenClipControls({
    super.key,
    required this.copy,
    required this.isReady,
    required this.isPlaying,
    required this.progress,
    required this.accent,
    required this.onSkip,
  });

  final LessonVideoCopy copy;
  final bool isReady;
  final bool isPlaying;
  final double progress;
  final Color accent;
  final Future<void> Function() onSkip;

  @override
  Widget build(BuildContext context) {
    final statusLabel = isPlaying
        ? 'Đang chiếu'
        : isReady
        ? 'Sẵn sàng'
        : 'Đang chuẩn bị';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SizedBox(width: 56),
                IdleMotion(
                  active: !isPlaying,
                  travel: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.52),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      statusLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: SmartStepsPressEffect(
                      child: TextButton(
                        onPressed: () {
                          unawaited(onSkip());
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.52),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        child: Text(
                          copy.skipLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 6,
                value: progress,
                backgroundColor: Colors.white.withValues(alpha: 0.22),
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoLoadingBadge extends StatelessWidget {
  const VideoLoadingBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Text(
        'Đang chuẩn bị video...',
        style: TextStyle(
          color: GameColors.ink,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class VideoLoadErrorBadge extends StatelessWidget {
  const VideoLoadErrorBadge({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      constraints: const BoxConstraints(maxWidth: 320),
      child: Text(
        message == null || message!.isEmpty ? 'Không tải được video' : message!,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: GameColors.ink,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
