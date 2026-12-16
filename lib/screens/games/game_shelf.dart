import 'package:smartsteps/widgets/miu_companion.dart';
import 'package:smartsteps/widgets/game_feedback.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game_guide.dart';
import '../../models/mission.dart';
import '../../services/app_audio_controller.dart';
import '../../widgets/duo_components.dart';
import '../../widgets/idle_motion.dart';
import '../../widgets/smartsteps_press_effect.dart';
import 'mission_screen.dart';
import 'picture_play.dart';

extension MissionBadge on Mission {
  Widget illustration(bool question) {
    final pair = switch (this) {
      Mission.tidy => (Picture.battery, Picture.adult),
      Mission.robot => (Picture.socket, Picture.stop),
      Mission.heat => (Picture.kettle, Picture.adult),
      Mission.stranger => (Picture.driver, Picture.teacher),
      Mission.market => (Picture.stay, Picture.ask),
      Mission.pond => (Picture.chase, Picture.grass),
      _ => null,
    };
    if (this == Mission.crossing) {
      return Image.asset(
        question
            ? 'assets/images/traffic_stop.webp'
            : 'assets/images/traffic_hold_hand.webp',
      );
    }
    if (pair == null) return Icon(badge, size: 40);
    if (this == Mission.heat && !question) {
      return Image.asset('assets/images/flashCard/hot-water/b.webp');
    }
    return (question ? pair.$1 : pair.$2).show();
  }

  IconData get badge => switch (this) {
    Mission.tidy => Icons.auto_awesome_rounded,
    Mission.heat => Icons.local_fire_department_rounded,
    Mission.robot => Icons.smart_toy_rounded,
    Mission.crossing => Icons.traffic_rounded,
    Mission.pond => Icons.waves_rounded,
    Mission.stranger => Icons.shield_rounded,
    Mission.market => Icons.shopping_cart_rounded,
    Mission.dare => Icons.front_hand_rounded,
    Mission.wallet => Icons.wallet_rounded,
  };
}

class GameShelf extends StatelessWidget {
  const GameShelf({super.key, required this.done});
  final Set<int> done;
  @override
  Widget build(BuildContext context) {
    final games = Mission.values.where((m) => done.contains(m.id)).toList();
    if (games.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Góc trò chơi', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        DuoAchievementCard(
          icon: Icons.style_rounded,
          title: 'Lật thẻ trí nhớ',
          subtitle: games.length < 2
              ? 'Mở sau khi qua 2 màn'
              : 'Tìm hai thẻ cùng biểu tượng',
          isUnlocked: games.length >= 2,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => MemoryGame(games: games)),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          crossAxisCount: 3,
          childAspectRatio: .82,
          mainAxisSpacing: 12,
          crossAxisSpacing: 9,
          children: [
            for (final game in games)
              PictureTile(
                image: switch (game) {
                  Mission.tidy => Picture.toys.show(),
                  Mission.robot => Picture.robot.show(),
                  Mission.pond => Picture.chase.show(),
                  Mission.market => Picture.staff.show(),
                  Mission.stranger => Picture.teacher.show(),
                  _ => game.illustration(true),
                },
                label: game.topic,
                tapSound: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (ctx) => MissionScreen(
                      game: game,
                      onBack: () => Navigator.pop(ctx),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class MemoryGame extends StatefulWidget {
  const MemoryGame({super.key, required this.games});
  final List<Mission> games;
  @override
  State<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> with GameGuide<MemoryGame> {
  late List<({Mission game, bool question})> cards;
  final matched = <Mission>{};
  int? first, second;
  int combo = 0;
  int best = 0;
  @override
  void initState() {
    super.initState();
    deal();
  }

  void deal() {
    resetReminder();
    guide(Guide.memory);
    final pool = List.of(widget.games)..shuffle();
    cards = [
      for (final game in pool.take(4))
        for (final q in [true, false]) (game: game, question: q),
    ]..shuffle();
    matched.clear();
    first = second = null;
    combo = best = 0;
  }

  Future<void> flip(int index) async {
    if (second != null ||
        first == index ||
        matched.contains(cards[index].game)) {
      return;
    }
    final audio = SmartStepsAudioScope.maybeOf(context);
    if (first == null) {
      setState(() => first = index);
      audio?.playButtonTap();
      return;
    }
    final match = cards[first!].game == cards[index].game;
    setState(() {
      second = index;
      combo = match ? combo + 1 : 0;
      best = math.max(combo, best);
    });
    if (match) {
      final last = (matched.length + 1) * 2 == cards.length;
      guide(
        last
            ? Guide.allPairs
            : matched.length.isEven
            ? Guide.pair
            : Guide.great,
        remember: last,
      );
    }
    audio?.playGameCue(
      match,
      complete: match && (matched.length + 1) * 2 == cards.length,
    );
    await Future<void>.delayed(Duration(milliseconds: match ? 520 : 1500));
    if (!mounted) return;
    setState(() {
      if (match) matched.add(cards[index].game);
      first = second = null;
      rememberGuide(
        matched.length * 2 == cards.length ? Guide.allPairs : Guide.memory,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = matched.length * 2 == cards.length;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 800;
    final columns = wide && cards.length > 4 ? (cards.length ~/ 2) : 2;
    final screen = Scaffold(
      backgroundColor: const Color(0xffeff9ff),
      appBar: AppBar(
        centerTitle: true,
        title: MiuSlot(
          game: true,
          size: 54,
          child: const Text('Lật thẻ trí nhớ'),
        ),
        actions: [replayButton()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: wide ? math.min(1060.0, columns * 265.0) : 520,
              ),
              child: Column(
                children: [
                  if (!captions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (int i = 0; i < cards.length ~/ 2; i++)
                            Icon(
                              i < matched.length
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: const Color(0xffd38900),
                              size: 36,
                            ),
                        ],
                      ),
                    )
                  else
                    IdleMotion(
                      child: Prompt(
                        done
                            ? 'Tuyệt lắm! Kỷ lục $best cặp liên tiếp.'
                            : second == null
                            ? 'Tìm hai thẻ cùng biểu tượng'
                            : combo == 0
                            ? 'Chưa khớp. Nhớ vị trí nhé!'
                            : 'Đúng $combo cặp liên tiếp!',
                      ),
                    ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cards.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisExtent: wide
                          ? ((size.height - 215) / 2).clamp(112.0, 228.0)
                          : 108,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, i) {
                      final card = cards[i];
                      final solved = matched.contains(card.game);
                      final visible = solved || i == first || i == second;
                      final label = visible
                          ? (card.question ? card.game.topic : card.game.action)
                          : 'Thẻ ${i + 1}';
                      return SmartStepsPressEffect(
                        enabled: !visible && second == null,
                        child: Semantics(
                          label: label,
                          button: true,
                          excludeSemantics: true,
                          onTap: () => flip(i),
                          child: InkWell(
                            onTap: () => flip(i),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(end: visible ? 1.0 : 0.0),
                              duration: Duration(
                                milliseconds:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? 0
                                    : 320,
                              ),
                              builder: (context, t, _) {
                                final front = t >= .5;
                                return Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, .001)
                                    ..rotateY(math.pi * (front ? t - 1 : t)),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: front
                                          ? (solved
                                                ? const Color(0xffb3f2ca)
                                                : Colors.white)
                                          : const Color(0xff39579e),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: front
                                            ? Colors.teal
                                            : Colors.white,
                                        width: 3,
                                      ),
                                    ),
                                    child: Center(
                                      child: front
                                          ? Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  child: card.game.illustration(
                                                    card.question,
                                                  ),
                                                ),
                                                Positioned(
                                                  left: 0,
                                                  top: 0,
                                                  child: CircleAvatar(
                                                    radius: 14,
                                                    backgroundColor:
                                                        const Color(0xff155775),
                                                    child: Icon(
                                                      card.game.badge,
                                                      size: 18,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                                if (solved) ...[
                                                  const Align(
                                                    alignment:
                                                        Alignment.bottomRight,
                                                    child: Icon(
                                                      Icons.check_circle,
                                                      color: Colors.teal,
                                                    ),
                                                  ),
                                                  const Burst(),
                                                ],
                                              ],
                                            )
                                          : const Icon(
                                              Icons.pets_rounded,
                                              size: 38,
                                              color: Color(0xffffdf72),
                                            ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (done) ...[
                    const SizedBox(height: 16),
                    DuoPrimaryButton(
                      label: 'Chia lại thẻ',
                      icon: Icons.refresh,
                      onPressed: () => setState(deal),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return GameFeedback(
      won: done,
      retry: second != null && combo == 0,
      child: Listener(
        onPointerDown: done ? null : (_) => noteActivity(),
        child: screen,
      ),
    );
  }
}
