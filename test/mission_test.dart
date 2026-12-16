import 'dart:io';
import 'package:smartsteps/screens/games/game_guide.dart';
import 'package:smartsteps/screens/games/picture_play.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/mission.dart';
import 'package:smartsteps/screens/games/mission_screen.dart';
import 'package:smartsteps/screens/games/game_shelf.dart';

void main() {
  test('Every playable mini game has local narration for its prompts', () {
    for (final cue in Guide.values) {
      expect(File('assets/${cue.path}').lengthSync(), greaterThan(4096));
    }
    for (final m in [
      Mission.heat,
      Mission.robot,
      Mission.tidy,
      Mission.stranger,
      Mission.pond,
      Mission.market,
      Mission.crossing,
    ]) {
      final steps = m == Mission.crossing
          ? CrossingRound.steps.length
          : decisions[m]?.length ?? 1;
      for (int i = 0; i < steps; i++) {
        expect(Guide.step(m, i), isNotNull);
      }
    }
    expect(
      [for (int i = 0; i < 5; i++) Guide.step(Mission.crossing, i)],
      [Guide.hold, Guide.waitRed, Guide.right, Guide.leftAgain, Guide.walk],
    );
  });
  testWidgets('Voice mode hides the caption but keeps the accessible name', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameCaptions(
            visible: false,
            child: PictureTile(
              image: Picture.battery.show(),
              label: 'Pin cúc áo',
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('Pin cúc áo'), findsNothing);
    expect(find.bySemanticsLabel('Pin cúc áo'), findsOneWidget);
  });

  testWidgets('A missed object gets a visual retry and a target hint', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MissionScreen(game: Mission.heat, onBack: () {}),
      ),
    );
    await tester.tap(find.text('Sách'));
    await tester.pump();
    expect(find.byIcon(Icons.replay_rounded), findsOneWidget);
    expect(find.byIcon(Icons.touch_app_rounded), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);
    await tester.tap(find.text('Trà nóng'));
    await tester.pump();
    expect(find.byIcon(Icons.replay_rounded), findsNothing);
    expect(find.text('Trà nóng'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Street cues point left, right, left in sync with the prompt', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MissionScreen(game: Mission.crossing, onBack: () {}),
        ),
      ),
    );
    for (final (label, arrow) in [
      ('Nắm tay mẹ', Icons.arrow_back_rounded),
      ('Nhìn trái', Icons.arrow_forward_rounded),
      ('Nhìn phải', Icons.arrow_back_rounded),
    ]) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
      expect(find.byIcon(arrow), findsNWidgets(2));
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('Crosswalk requires adult, stopped traffic and both directions', () {
    final round = CrossingRound();
    expect(round.choose('Qua đường'), isFalse);
    expect(round.choose('Nắm tay mẹ'), isTrue);
    expect(round.choose('Nhìn trái'), isFalse);
    round.clear = true;
    expect(round.choose('Nhìn phải'), isFalse);
    for (final action in CrossingRound.steps.skip(1)) {
      expect(round.choose(action), isTrue);
    }
    expect(round.arrived, isTrue);
    expect(round.choose('Qua đường'), isFalse);
  });
  test('Accessories survive reload, no overdrafts and no repeat charges', () {
    final profile = ChildProfile.fromJson({
      'skillProgress': [
        {'situationId': 101, 'points': 2, 'completedCount': 2},
      ],
    });
    expect(profile.coins, 40);
    expect(profile.equip('crown'), same(profile));
    final saved = ChildProfile.fromJson(profile.equip('cap').toJson());
    expect(saved.equipped, 'cap');
    expect(saved.coins, 0);
    expect(saved.equip('').equip('cap').coins, 0);
    expect(saved.totalSkillPoints, 2);
  });
  testWidgets('Drag pictures, reject wrong destinations and keep credit once', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MissionScreen(game: Mission.tidy, onBack: () {}),
      ),
    );
    Future<void> drag(String bucket) async {
      final source = find.text('Viên bi');
      final target = find.text(bucket);
      await tester.ensureVisible(target);
      final from = tester.getCenter(source);
      await tester.dragFrom(from, tester.getCenter(target) - from);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    await drag('Đồ chơi lớn');
    expect(find.text('0/4'), findsOneWidget);
    await drag('Báo người lớn');
    expect(find.text('1/4'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  for (final game in Mission.values) {
    testWidgets('${game.name} needs every action before giving a reward', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(340, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      int wins = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(340, 700),
              disableAnimations: true,
            ),
            child: MissionScreen(
              game: game,
              onBack: () {},
              onWin: () => wins++,
            ),
          ),
        ),
      );
      Future<void> tap(String label) async {
        final button = find.text(label).first;
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
      }

      expect(find.text('Nhận thưởng'), findsNothing);
      switch (game) {
        case Mission.tidy:
          for (final item in [
            'Viên bi',
            'Pin cúc áo',
            'Gấu bông',
            'Bóng lớn',
          ]) {
            await tap(item);
            await tap(
              ['Viên bi', 'Pin cúc áo'].contains(item)
                  ? 'Báo người lớn'
                  : 'Đồ chơi lớn',
            );
          }
        case Mission.robot:
          for (final item in ['Ổ điện', 'Ổ nối', 'Dây điện']) {
            await tap(item);
          }
        case Mission.heat:
          for (final item in ['Canh nóng', 'Trà nóng', 'Ấm nóng']) {
            await tap(item);
          }
        case Mission.crossing:
          for (final action in CrossingRound.steps) {
            await tap(action);
          }
        default:
          for (final scene in decisions[game]!) {
            await tap(scene.other);
            expect(find.text(scene.hint), findsOneWidget);
            await tap(scene.safe);
          }
      }
      expect(wins, 0);
      await tap('Nhận thưởng');
      expect(wins, 1);
    });
  }
  testWidgets(
    'Memory game handles a mismatch and locks the pair during feedback',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MemoryGame(games: [Mission.robot, Mission.heat]),
        ),
      );
      await tester.tap(find.byIcon(Icons.pets_rounded).first);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byIcon(Icons.pets_rounded), findsNWidgets(3));
      await tester.tap(find.byIcon(Icons.pets_rounded).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    },
  );
}
