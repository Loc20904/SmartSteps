import 'package:smartsteps/widgets/miu_companion.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/models/guide.dart';
import 'package:smartsteps/models/mission.dart';
import 'package:smartsteps/screens/games/game_shelf.dart';
import 'package:smartsteps/services/miu_voice.dart';
import 'package:smartsteps/services/app_audio_controller.dart';
import 'package:smartsteps/services/app_settings.dart';

class _RecordingMiu extends Fake implements MiuVoice {
  final cues = <Guide>[];
  @override
  final current = ValueNotifier<Guide?>(null);
  @override
  void visible(Guide cue) {}

  @override
  Future<bool> say(Guide cue) async {
    cues.add(cue);
    return true;
  }
}

class _Audio extends Fake implements SmartStepsAudioController {
  @override
  final _RecordingMiu miu = _RecordingMiu();
  @override
  void playButtonTap() {}
  @override
  void playGameCue(bool correct, {bool complete = false}) {}
}

void main() {
  testWidgets(
    'Miu changes poses without intercepting taps or displacing controls',
    (tester) async {
      final voice = _RecordingMiu();
      addTearDown(voice.current.dispose);
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: MiuStage.wrap(
            voice,
            Scaffold(
              body: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const Center(
                  child: MiuSlot(size: 54, game: true, child: Text('Game')),
                ),
              ),
            ),
          ),
        ),
      );
      final center = tester.getCenter(find.text('Game'));
      for (final cue in [Guide.memory, Guide.pair]) {
        voice.current.value = cue;
        await tester.pump();
        final img = tester.widget<Image>(find.byType(Image));
        final asset = (img.image as ResizeImage).imageProvider as AssetImage;
        expect(
          asset.assetName,
          cue == Guide.memory
              ? LessonAssets.mascotConfident
              : LessonAssets.mascotSinging,
        );
      }
      voice.current.value = Guide.hello;
      await tester.pump();
      await tester.tapAt(const Offset(672, 405));
      expect(taps, 1);
      voice.current.value = null;
      await tester.pump();
      expect(find.byType(Image), findsNothing);
      expect(tester.getCenter(find.text('Game')), center);
    },
  );

  test('Navigation cancels pending speech and balances ducking', () async {
    var depth = 0;
    var volume = .6;
    final miu = MiuVoice(() => volume, () => depth++, () => depth--);
    final pending = miu.say(Guide.hello);
    final next = miu.say(Guide.practice);
    expect(depth, 1);
    miu.didChangeTop(MaterialPageRoute(builder: (_) => const SizedBox()), null);
    await Future.wait([pending, next]);
    expect(depth, 0);
    volume = 0;
    expect(await miu.say(Guide.askName), isFalse);
    miu.dispose();
  });

  testWidgets(
    'Memory gives one idle hint and praises a match without narrating flips',
    (tester) async {
      final audio = _Audio();
      final settings = AppSettings();
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        SmartStepsAudioScope(
          settings: settings,
          controller: audio,
          child: const MaterialApp(home: MemoryGame(games: [Mission.robot])),
        ),
      );
      await tester.pump();
      expect(audio.miu.cues, [Guide.memory]);
      await tester.pump(const Duration(seconds: 13));
      await tester.pump(const Duration(seconds: 13));
      expect(audio.miu.cues, [Guide.memory, Guide.hint]);
      await tester.tap(find.byIcon(Icons.pets_rounded).first);
      await tester.pump(const Duration(milliseconds: 400));
      expect(audio.miu.cues, [Guide.memory, Guide.hint]);
      await tester.tap(find.byIcon(Icons.pets_rounded).last);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(seconds: 14));
      expect(audio.miu.cues, [Guide.memory, Guide.hint, Guide.allPairs]);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
