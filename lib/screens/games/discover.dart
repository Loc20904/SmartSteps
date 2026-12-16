import 'dart:async';
import 'package:flutter/material.dart';
import 'game_guide.dart';
import 'picture_play.dart';
import '../../services/app_audio_controller.dart';
import '../../models/mission.dart';
import '../../widgets/idle_motion.dart';
import 'mission_screen.dart';

typedef _Item = ({String label, Picture picture, bool danger});
const _items = <Mission, List<_Item>>{
  Mission.tidy: [
    (label: 'Viên bi', picture: Picture.marble, danger: true),
    (label: 'Pin cúc áo', picture: Picture.battery, danger: true),
    (label: 'Gấu bông', picture: Picture.bear, danger: false),
    (label: 'Bóng lớn', picture: Picture.ball, danger: false),
  ],
  Mission.robot: [
    (label: 'Ổ điện', picture: Picture.socket, danger: true),
    (label: 'Ổ nối', picture: Picture.strip, danger: true),
    (label: 'Dây điện', picture: Picture.cable, danger: true),
    (label: 'Sách', picture: Picture.book, danger: false),
    (label: 'Gối', picture: Picture.pillow, danger: false),
    (label: 'Gấu bông', picture: Picture.bear, danger: false),
  ],
  Mission.heat: [
    (label: 'Ấm nóng', picture: Picture.kettle, danger: true),
    (label: 'Trà nóng', picture: Picture.tea, danger: true),
    (label: 'Canh nóng', picture: Picture.soup, danger: true),
    (label: 'Bóng', picture: Picture.ball, danger: false),
    (label: 'Sách', picture: Picture.book, danger: false),
    (label: 'Áo', picture: Picture.shirt, danger: false),
  ],
};

class DiscoveryGame extends StatefulWidget {
  const DiscoveryGame({super.key, required this.game, required this.report});
  final Mission game;
  final Report report;
  @override
  State<DiscoveryGame> createState() => _DiscoveryGameState();
}

class _DiscoveryGameState extends State<DiscoveryGame> {
  late final items = List.of(_items[widget.game]!)..shuffle();
  final found = <_Item>{};
  _Item? selected, missed;
  int attempts = 0;
  bool get sort => widget.game == Mission.tidy;
  bool get heat => widget.game == Mission.heat;
  Timer? hint;
  _Item? suggested;
  @override
  void initState() {
    super.initState();
    startHint();
  }

  void startHint() {
    hint?.cancel();
    suggested = null;
    hint = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(
          () => suggested = items
              .where((item) => !found.contains(item) && (sort || item.danger))
              .firstOrNull,
        );
      }
    });
  }

  @override
  void dispose() {
    hint?.cancel();
    super.dispose();
  }

  void judge(_Item item, bool danger) {
    if (found.contains(item)) return;
    if (item.danger != danger) {
      setState(() {
        missed = item;
        attempts++;
        if (sort) selected = item;
        suggested = sort
            ? item
            : items.firstWhere((i) => i.danger && !found.contains(i));
      });
      widget.report(
        false,
        !sort
            ? '${item.label} không phải vật cần đánh dấu.'
            : item.danger
            ? 'Vật nhỏ có thể gây hóc. Hãy báo người lớn.'
            : 'Đây là đồ chơi lớn. Thử ô bên kia nhé.',
      );
      return;
    }
    setState(() {
      startHint();
      found.add(item);
      missed = null;
      selected = null;
    });
    widget.report(
      true,
      found.length == (sort ? 4 : 3)
          ? switch (widget.game) {
              Mission.tidy => 'Con đã biết báo người lớn khi thấy vật nhỏ!',
              Mission.heat => 'Con đã nhận ra ba vật nóng. Nhớ tránh xa nhé!',
              _ => 'Robot đã đánh dấu đủ ba nơi cần tránh!',
            }
          : 'Đúng rồi! ${item.label} đã được đánh dấu.',
    );
  }

  void select(_Item item) {
    SmartStepsAudioScope.maybeOf(context)?.playButtonTap();
    setState(() {
      startHint();
      selected = item;
      missed = null;
    });
  }

  Widget card(_Item item, {bool interactive = false}) {
    final marked = found.contains(item);
    return PictureTile(
      image: item.picture.show(),
      label: item.label,
      marked: marked,
      hint: !marked && selected == null && suggested == item,
      focus: selected == item,
      wrong: missed == item,
      attempt: attempts,
      onTap: !interactive || marked
          ? null
          : () => sort ? select(item) : judge(item, true),
    );
  }

  Widget scanner() => Material(
    color: Colors.transparent,
    child: CircleAvatar(
      radius: 32,
      backgroundColor: Colors.white,
      child: heat
          ? const Icon(Icons.search_rounded, size: 46, color: Color(0xff147890))
          : ClipOval(child: Picture.robot.show()),
    ),
  );

  Widget tile(_Item item) {
    final child = card(item, interactive: true);
    if (found.contains(item)) return child;
    if (!sort) {
      return DragTarget<bool>(
        onAcceptWithDetails: (_) => judge(item, true),
        builder: (_, hover, _) => AnimatedScale(
          scale: hover.isEmpty ? 1 : 1.07,
          duration: const Duration(milliseconds: 130),
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              if (hover.isNotEmpty)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: item.danger
                          ? const Color(0x44ff7f46)
                          : const Color(0x4437ceff),
                      border: Border.all(
                        color: item.danger ? Colors.deepOrange : Colors.cyan,
                        width: 3,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return Draggable<_Item>(
      data: item,
      onDragStarted: () => select(item),
      maxSimultaneousDrags: 1,
      feedback: Material(
        type: MaterialType.transparency,
        child: SizedBox(width: 100, height: 90, child: card(item)),
      ),
      childWhenDragging: Opacity(opacity: .4, child: card(item)),
      child: child,
    );
  }

  Widget bucket(bool danger) => Expanded(
    child: DragTarget<_Item>(
      onAcceptWithDetails: (data) => judge(data.data, danger),
      builder: (_, candidates, _) => PictureTile(
        image: (danger ? Picture.adult : Picture.toys).show(),
        label: danger ? 'Báo người lớn' : 'Đồ chơi lớn',
        focus: candidates.isNotEmpty,
        hint: selected?.danger == danger && suggested != null,
        onTap: () {
          if (selected == null) {
            setState(
              () => suggested = items.firstWhere((i) => !found.contains(i)),
            );
          } else {
            judge(selected!, danger);
          }
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final h = wide
        ? ((height - 245) / 2).clamp(110.0, 225.0)
        : ((height - 235) / 3).clamp(102.0, 173.0);
    final targets = items.where((i) => i.danger).toList();
    return Column(
      children: [
        Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xff105574),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            children: [
              if (sort)
                const IdleMotion(
                  child: Icon(
                    Icons.touch_app_rounded,
                    size: 38,
                    color: Color(0xffffdf62),
                  ),
                )
              else
                Draggable<bool>(
                  data: true,
                  maxSimultaneousDrags: 1,
                  feedback: scanner(),
                  childWhenDragging: Opacity(opacity: .4, child: scanner()),
                  child: IdleMotion(child: scanner()),
                ),
              const SizedBox(width: 10),
              if (!GameCaptions.show(context))
                Expanded(
                  child: Icon(
                    sort && selected != null
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                )
              else
                Expanded(
                  child: Text(
                    sort
                        ? (selected == null
                              ? 'Chọn một hình'
                              : 'Chọn ô bên dưới')
                        : heat
                        ? 'Tìm đồ nóng'
                        : 'Tìm đồ điện',
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.1,
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              if (!sort)
                for (final target in targets)
                  Padding(
                    padding: const EdgeInsets.only(left: 3),
                    child: CircleAvatar(
                      radius: GameCaptions.show(context)
                          ? 18
                          : MediaQuery.sizeOf(context).width < 350
                          ? 21
                          : 25,
                      backgroundColor: Colors.white,
                      child: found.contains(target)
                          ? const Icon(Icons.check_circle, color: Colors.teal)
                          : ClipOval(child: target.picture.show()),
                    ),
                  )
              else if (GameCaptions.show(context))
                const Icon(Icons.south_rounded, color: Colors.amber, size: 34)
              else
                for (final image
                    in selected == null
                        ? const [Picture.bear, Picture.marble]
                        : const [Picture.toys, Picture.adult])
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.white,
                      child: ClipOval(child: image.show()),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: wide ? (sort ? 4 : 3) : 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: h,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => tile(items[i]),
        ),
        if (sort) ...[
          const SizedBox(height: 8),
          const Icon(
            Icons.keyboard_double_arrow_down_rounded,
            color: Color(0xff10657d),
            size: 26,
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: h * .86,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                bucket(false),
                const SizedBox(width: 12),
                bucket(true),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
