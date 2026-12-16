import 'package:flutter/material.dart';
import '../../models/lesson_journey.dart';
import '../../models/mission.dart';
import '../../widgets/duo_components.dart';
import '../games/game_shelf.dart';

class CollectionCard extends StatelessWidget {
  const CollectionCard({super.key, required this.journey});
  final LessonJourney journey;
  @override
  Widget build(BuildContext context) {
    final cleared = journey.steps
        .map((s) => s.islandId)
        .toSet()
        .where(journey.cleared)
        .length;
    return DuoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Bộ sưu tập của bé',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in Mission.values.where(
                (m) => journey.hasVideo(m.id),
              ))
                Tooltip(
                  message: journey.done.contains(m.id)
                      ? m.action
                      : 'Qua màn ${m.topic} để nhận',
                  triggerMode: TooltipTriggerMode.tap,
                  child: CircleAvatar(
                    backgroundColor: journey.done.contains(m.id)
                        ? const Color(0xffffe07e)
                        : const Color(0xffe7edf4),
                    child: Icon(
                      journey.done.contains(m.id)
                          ? m.badge
                          : Icons.lock_outline,
                      size: 23,
                      color: journey.done.contains(m.id)
                          ? const Color(0xff694310)
                          : Colors.blueGrey,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${journey.done.length} nhãn dán  ·  $cleared huy chương đảo',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          if (cleared > 0)
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xff513688),
              ),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Kho báu của bé'),
                  scrollable: true,
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final id
                          in journey.steps
                              .map((s) => s.islandId)
                              .toSet()
                              .where(journey.cleared))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.workspace_premium_rounded,
                            color: Color(0xffb17600),
                            size: 36,
                          ),
                          title: Text(
                            journey.steps
                                .firstWhere((s) => s.islandId == id)
                                .islandName,
                          ),
                          subtitle: const Text('Đã qua mọi màn có video'),
                        ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        'Đóng',
                        style: TextStyle(color: Color(0xff513688)),
                      ),
                    ),
                  ],
                ),
              ),
              icon: const Icon(Icons.redeem_rounded),
              label: const Text('Mở rương huy chương'),
            ),
        ],
      ),
    );
  }
}
