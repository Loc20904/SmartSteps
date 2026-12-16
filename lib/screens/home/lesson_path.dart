import 'package:smartsteps/widgets/dressed_mascot.dart';
import 'package:smartsteps/widgets/video_notice.dart';
import 'package:smartsteps/models/lesson_journey.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartsteps/widgets/idle_motion.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/models/situation.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class IslandLessonPathOverlay extends StatelessWidget {
  const IslandLessonPathOverlay({
    super.key,
    required this.islandId,
    required this.situations,
    required this.activeLessonId,
    required this.loadingSituationId,
    required this.journey,
    required this.onSelected,
    required this.onStartLesson,
  });

  final int islandId;
  final List<SituationSummary> situations;
  final String? activeLessonId;
  final int? loadingSituationId;
  final LessonJourney journey;
  final ValueChanged<SituationSummary> onSelected;
  final VoidCallback onStartLesson;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760 && situations.length <= 4;
        final pathPoints = wide
            ? List<Offset>.generate(
                situations.length,
                (i) => Offset(
                  (i + .5) / situations.length,
                  situations.length == 1
                      ? .42
                      : i.isEven
                      ? .55
                      : .3,
                ),
              )
            : _lessonPathPoints(islandId: islandId, count: situations.length);
        final stageSize = Size(
          math.min(wide ? 1180.0 : 680.0, constraints.maxWidth),
          math.max(
            constraints.maxHeight,
            wide ? 315.0 : situations.length * 158.0 + 32,
          ),
        );

        return SingleChildScrollView(
          reverse: true,
          child: Center(
            child: SizedBox.fromSize(
              size: stageSize,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: JourneyPathPainter(
                        points: pathPoints,
                        horizontal: wide,
                      ),
                    ),
                  ),
                  for (var index = 0; index < situations.length; index++)
                    _IslandLessonPathNodePositioner(
                      stageSize: stageSize,
                      point: pathPoints[index],
                      child: _IslandLessonPathNode(
                        situation: situations[index],
                        missingVideo: !journey.hasVideo(
                          situations[index].situationId,
                        ),
                        isCurrent:
                            activeLessonId == null &&
                            journey.next?.situationId ==
                                situations[index].situationId,
                        isSelected:
                            activeLessonId ==
                            'situation-${situations[index].situationId}',
                        isCompleted: journey.done.contains(
                          situations[index].situationId,
                        ),
                        isLoading:
                            loadingSituationId == situations[index].situationId,
                        isUnlocked: journey.canPlay(
                          situations[index].situationId,
                        ),
                        onTap: () {
                          if (journey.canPlay(situations[index].situationId)) {
                            final isCurrentSelected =
                                activeLessonId ==
                                'situation-${situations[index].situationId}';
                            if (isCurrentSelected) {
                              onStartLesson();
                            } else {
                              onSelected(situations[index]);
                            }
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _IslandLessonPathNodePositioner extends StatelessWidget {
  const _IslandLessonPathNodePositioner({
    required this.stageSize,
    required this.point,
    required this.child,
  });

  final Size stageSize;
  final Offset point;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const nodeWidth = 184.0;
    const nodeHeight = 150.0;
    final left = (stageSize.width * point.dx - nodeWidth / 2)
        .clamp(8.0, math.max(8.0, stageSize.width - nodeWidth - 8))
        .toDouble();
    final top = (stageSize.height * point.dy - 35)
        .clamp(8.0, math.max(8.0, stageSize.height - nodeHeight - 8))
        .toDouble();

    return Positioned(left: left, top: top, width: nodeWidth, child: child);
  }
}

class _IslandLessonPathNode extends StatelessWidget {
  const _IslandLessonPathNode({
    required this.situation,
    required this.isCurrent,
    required this.missingVideo,
    required this.isSelected,
    required this.isCompleted,
    required this.isLoading,
    required this.isUnlocked,
    required this.onTap,
  });

  final SituationSummary situation;
  final bool isCurrent;
  final bool missingVideo;
  final bool isSelected;
  final bool isCompleted;
  final bool isLoading;
  final bool isUnlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = isUnlocked && !isLoading;
    final duration = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 240,
    );
    final color = isSelected
        ? const Color(0xff16a56f)
        : isUnlocked
        ? DuoColors.primaryYellow
        : Colors.blueGrey.shade200;
    return GestureDetector(
      onTap: missingVideo
          ? () => showVideoNotice(context, situation.title)
          : null,
      child: SmartStepsPressEffect(
        enabled: enabled,
        pressedScale: .91,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey('situation-${situation.situationId}'),
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 78,
                  width: 184,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedScale(
                        duration: duration,
                        curve: Curves.easeOutBack,
                        scale: isSelected ? 1 : .88,
                        child: AnimatedContainer(
                          duration: duration,
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color.lerp(color, Colors.white, .36)!,
                                color,
                              ],
                            ),
                            border: Border.all(color: Colors.white, width: 5),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? const Color(0xff076249)
                                    : const Color(0xffbb6a17),
                                offset: const Offset(0, 5),
                              ),
                              BoxShadow(
                                color: isSelected
                                    ? const Color(0xafffffff)
                                    : Colors.black38,
                                blurRadius: 16,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: Center(
                            child: isLoading
                                ? const CircularProgressIndicator()
                                : Icon(
                                    !isUnlocked
                                        ? Icons.lock_rounded
                                        : isSelected
                                        ? Icons.play_arrow_rounded
                                        : _situationIcon(situation),
                                    size: isSelected ? 46 : 32,
                                    color: isSelected
                                        ? Colors.white
                                        : GameColors.ink,
                                  ),
                          ),
                        ),
                      ),
                      if (isCompleted)
                        const Positioned(
                          top: -2,
                          right: 47,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.emoji_events_rounded,
                              color: Color(0xffda8500),
                              size: 23,
                            ),
                          ),
                        ),
                      Positioned(
                        left: -4,
                        bottom: 0,
                        child: AnimatedScale(
                          scale: isSelected || isCurrent ? 1 : 0,
                          duration: duration,
                          curve: Curves.easeOutBack,
                          alignment: Alignment.bottomRight,
                          child: IdleMotion(
                            active: isSelected || isCurrent,
                            child: MascotImage(
                              LessonAssets.mascotConfident,
                              width: 68,
                              height: 68,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: duration,
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xff074936)
                        : const Color(0xfffffae9),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xffffdb60)
                          : Colors.white,
                      width: 2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55003749),
                        offset: Offset(0, 4),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        situation.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? Colors.white : GameColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          height: 1.18,
                        ),
                      ),
                      if (missingVideo)
                        const Text(
                          'Chưa có video',
                          style: TextStyle(
                            color: Color(0xff804213),
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      else if (isSelected || isCurrent)
                        Text(
                          isSelected ? 'Chạm để chơi' : 'Đến lượt con!',

                          style: TextStyle(
                            color: isSelected
                                ? const Color(0xffffdb60)
                                : GameColors.safe,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class JourneyPathPainter extends CustomPainter {
  const JourneyPathPainter({required this.points, this.horizontal = false});
  final bool horizontal;

  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) {
      return;
    }

    final path = Path()
      ..moveTo(points.first.dx * size.width, points.first.dy * size.height);
    for (var index = 1; index < points.length; index++) {
      final a = points[index - 1], b = points[index];
      final middle = horizontal
          ? (a.dx + b.dx) * size.width / 2
          : (a.dy + b.dy) * size.height / 2;
      path.cubicTo(
        horizontal ? middle : a.dx * size.width,
        horizontal ? a.dy * size.height : middle,
        horizontal ? middle : b.dx * size.width,
        horizontal ? b.dy * size.height : middle,
        b.dx * size.width,
        b.dy * size.height,
      );
    }
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      path,
      pen
        ..color = const Color(0x6603364b)
        ..strokeWidth = 21,
    );
    canvas.drawPath(
      path,
      pen
        ..color = const Color(0xfffff6cf)
        ..strokeWidth = 15,
    );
    final gold = Paint()..color = const Color(0xffee9624);
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 15) {
        canvas.drawCircle(metric.getTangentForOffset(d)!.position, 4, gold);
      }
    }
  }

  @override
  bool shouldRepaint(covariant JourneyPathPainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.horizontal != horizontal;
  }
}

List<Offset> _lessonPathPoints({required int islandId, required int count}) {
  return List.generate(count, (index) {
    final side = (index + islandId).isEven ? .28 : .72;
    return Offset(count == 1 ? .5 : side, 1 - (index + .73) / count);
  });
}

IconData _situationIcon(SituationSummary situation) {
  final text = '${situation.title} ${situation.intro ?? ''}'.toLowerCase();
  if (text.contains('đường') || text.contains('giao thông')) {
    return Icons.traffic_rounded;
  }
  if (text.contains('siêu thị') || text.contains('bị lạc')) {
    return Icons.storefront_rounded;
  }
  if (text.contains('người lạ') || text.contains('cảnh giác')) {
    return Icons.person_off_rounded;
  }
  if (text.contains('bạn bè') || text.contains('thách đố')) {
    return Icons.groups_rounded;
  }
  if (text.contains('ví') || text.contains('nhặt được')) {
    return Icons.account_balance_wallet_rounded;
  }
  if (text.contains('vật') || text.contains('miệng')) {
    return Icons.radio_button_checked_rounded;
  }
  if (text.contains('điện') || text.contains('ổ cắm')) {
    return Icons.bolt_rounded;
  }
  if (text.contains('nước nóng') || text.contains('bỏng')) {
    return Icons.local_fire_department_rounded;
  }
  if (text.contains('nước') || text.contains('hồ')) {
    return Icons.water_drop_rounded;
  }

  return Icons.shield_rounded;
}
