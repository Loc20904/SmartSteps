import 'package:flutter/material.dart';
import '../../models/child_profile.dart';
import '../../models/lesson_assets.dart';
import '../../models/mascot_profile.dart';
import '../../widgets/dressed_mascot.dart';
import '../../widgets/duo_components.dart';
import '../../widgets/idle_motion.dart';

class MascotCard extends StatefulWidget {
  const MascotCard({super.key, required this.profile, required this.onEquip});
  final ChildProfile profile;
  final ValueChanged<String>? onEquip;
  @override
  State<MascotCard> createState() => _MascotCardState();
}

class _MascotCardState extends State<MascotCard> {
  static const poses = [
    LessonAssets.mascotHappyWave,
    LessonAssets.mascotConfident,
    LessonAssets.mascotSinging,
    LessonAssets.mascotSad,
    LessonAssets.mascotSpeaking,
    LessonAssets.mascot,
  ];
  int pose = 0;
  String? preview;

  @override
  void didUpdateWidget(MascotCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile.equipped != oldWidget.profile.equipped) preview = null;
  }

  void turn(int step) => setState(() => pose = (pose + step) % poses.length);

  @override
  Widget build(BuildContext context) {
    final mascot = widget.profile.mascot;
    final item = preview ?? mascot.wearing;
    final active = item == mascot.wearing;
    final price = mascot.owned.contains(item)
        ? 0
        : MascotProfile.prices[item] ?? 0;
    final missing = price - widget.profile.coins;
    final label = MascotProfile.names[item] ?? 'Không phụ kiện';
    return DuoCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Hồ sơ ${MascotProfile.name}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xffffefbb),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    '${widget.profile.coins} xu',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xff874508),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const RadialGradient(
                radius: .9,
                colors: [
                  Color(0xfffffcda),
                  Color(0xffbaf4eb),
                  Color(0xff88dfea),
                ],
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Dáng trước',
                      onPressed: () => turn(-1),
                      icon: const Icon(Icons.chevron_left_rounded, size: 30),
                    ),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            bottom: 5,
                            child: Container(
                              width: 100,
                              height: 13,
                              decoration: const BoxDecoration(
                                color: Color(0x25156c74),
                                borderRadius: BorderRadius.all(
                                  Radius.elliptical(50, 6.5),
                                ),
                              ),
                            ),
                          ),
                          IdleMotion(
                            child: AnimatedSwitcher(
                              duration: Duration(
                                milliseconds:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? 0
                                    : 190,
                              ),
                              child: MascotImage(
                                poses[pose],
                                key: ValueKey(pose),
                                width: 156,
                                height: 158,
                                cacheWidth: 440,
                                item: item,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Dáng tiếp theo',
                      onPressed: () => turn(1),
                      icon: const Icon(Icons.chevron_right_rounded, size: 30),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    active
                        ? item.isEmpty
                              ? 'Miu của bé'
                              : 'Đang đeo ${label.toLowerCase()}'
                        : 'Thử ${label.toLowerCase()}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xff11485a),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final key in MascotProfile.names.keys)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _ItemTile(
                      item: key,
                      selected: item == key,
                      worn: mascot.wearing == key,
                      owned: mascot.owned.contains(key),
                      onTap: widget.onEquip == null
                          ? null
                          : () => setState(
                              () => preview = preview == key ? null : key,
                            ),
                    ),
                  ),
                ),
            ],
          ),
          if (!active || item.isNotEmpty) ...[
            const SizedBox(height: 12),
            if (active)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xff183956),
                  minimumSize: const Size.fromHeight(48),
                  side: const BorderSide(color: Color(0xffaac5d8)),
                ),
                onPressed: widget.onEquip == null
                    ? null
                    : () => widget.onEquip!(''),
                icon: const Icon(Icons.remove_circle_outline),
                label: const Text('Tháo phụ kiện'),
              )
            else
              DuoPrimaryButton(
                label: missing > 0
                    ? 'Cần thêm $missing xu'
                    : price > 0
                    ? 'Đổi $price xu và đeo'
                    : 'Đeo cho Miu',
                icon: missing > 0 ? Icons.lock_outline : Icons.check_rounded,
                onPressed: missing > 0 || widget.onEquip == null
                    ? null
                    : () => widget.onEquip!(item),
              ),
          ],
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.selected,
    required this.worn,
    required this.owned,
    required this.onTap,
  });
  final String item;
  final bool selected, worn, owned;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? const Color(0xfffff1b6) : const Color(0xfff6f9fd),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? const Color(0xffedab17) : const Color(0xffdbe5ef),
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Column(
              children: [
                AccessoryIcon(item),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    MascotProfile.names[item]!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    worn
                        ? 'Đang đeo'
                        : owned
                        ? 'Đã có'
                        : '${MascotProfile.prices[item]} xu',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: owned
                          ? const Color(0xff08704f)
                          : const Color(0xff914a00),
                    ),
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
