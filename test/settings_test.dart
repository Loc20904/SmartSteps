import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/app/app.dart';
import 'package:smartsteps/screens/settings_sheet.dart';
import 'package:smartsteps/services/app_settings.dart';

import 'memory_settings_storage.dart';

void main() {
  test('Music starts low and preserves a saved level', () async {
    final storage = MemorySettingsStorage();
    final settings = AppSettings(storage: storage);
    expect(settings.music, VolumeLevel.low);
    expect(settings.isDefault, isTrue);
    storage.data['smartsteps_settings'] = '{"music":true}';
    await settings.load();
    expect(settings.music, VolumeLevel.low);
    await settings.update(music: VolumeLevel.medium);
    final restored = AppSettings(storage: storage);
    await restored.load();
    expect(restored.music, VolumeLevel.medium);
    expect(restored.isDefault, isFalse);
    await restored.reset();
    expect(restored.music, VolumeLevel.low);
  });

  test(
    'Legacy switches migrate and quick mute remembers the previous level',
    () async {
      final storage = MemorySettingsStorage();
      storage.data['smartsteps_settings'] = '{"music":false,"effects":true}';
      final settings = AppSettings(storage: storage);
      await settings.load();
      expect(settings.music, VolumeLevel.muted);
      expect(settings.effects, VolumeLevel.medium);
      await settings.update(music: VolumeLevel.low, effects: VolumeLevel.high);
      await settings.toggleMusic();
      final restored = AppSettings(storage: storage);
      await restored.load();
      expect(restored.music, VolumeLevel.muted);
      await restored.toggleMusic();
      expect(restored.music, VolumeLevel.low);
      expect(restored.effects, VolumeLevel.high);
      expect(restored.isDefault, isFalse);
      await restored.reset();
      expect(restored.isDefault, isTrue);
    },
  );

  test(
    'Rapid settings changes survive reload and reset preserves profile',
    () async {
      final storage = MemorySettingsStorage();
      final settings = AppSettings(storage: storage);
      settings.update(music: VolumeLevel.muted);
      settings.update(effects: VolumeLevel.muted);
      settings.update(video: VolumeLevel.low, voice: VolumeLevel.high);
      await settings.update(reduceMotion: true);
      final restored = AppSettings(storage: storage);
      await restored.load();
      expect(restored.music, VolumeLevel.muted);
      expect(restored.effects, VolumeLevel.muted);
      expect(restored.video, VolumeLevel.low);
      expect(restored.voice, VolumeLevel.high);
      expect(restored.reduceMotion, isTrue);
      await restored.reset();
      final defaults = AppSettings(storage: storage);
      await defaults.load();
      expect(defaults.music, VolumeLevel.low);
      expect(defaults.effects, VolumeLevel.medium);
      expect(defaults.video, VolumeLevel.medium);
      expect(defaults.voice, VolumeLevel.medium);
      expect(defaults.reduceMotion, isFalse);
      expect(storage.data['child_profile'], 'unchanged');
    },
  );

  test(
    'Invalid settings and blocked writes recover without losing current choices',
    () async {
      final storage = MemorySettingsStorage();
      storage.data['smartsteps_settings'] = 'not json';
      final settings = AppSettings(storage: storage);
      await settings.load();
      expect(settings.storageError, isTrue);
      storage.blocked = true;
      await settings.update(effects: VolumeLevel.muted);
      expect(settings.effects, VolumeLevel.muted);
      expect(settings.storageError, isTrue);
      storage.blocked = false;
      await settings.update(music: VolumeLevel.muted);
      expect(settings.storageError, isFalse);
    },
  );

  testWidgets('Motion setting affects the whole app', (tester) async {
    final settings = AppSettings(storage: MemorySettingsStorage());
    await tester.pumpWidget(SmartStepsApp(settings: settings));
    await settings.update(reduceMotion: true);
    await tester.pump();
    expect(
      MediaQuery.disableAnimationsOf(
        tester.element(find.byKey(const ValueKey('start-learning'))),
      ),
      isTrue,
    );
  });

  testWidgets('Settings sheet toggles independently at phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = AppSettings(storage: MemorySettingsStorage());
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSettingsSheet(context, settings),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    Future<void> tap(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Open');
    Future<void> volume(String label, int row) async {
      final button = find.text(label).at(row);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await volume('Nhỏ', 0);
    expect(settings.music, VolumeLevel.low);
    await volume('Lớn', 1);
    expect(settings.effects, VolumeLevel.high);
    await volume('Vừa', 1);
    await volume('Tắt', 0);
    expect(settings.music, VolumeLevel.muted);
    expect(settings.effects, VolumeLevel.medium);
    await volume('Tắt', 1);
    await volume('Nhỏ', 2);
    await volume('Lớn', 3);
    expect(settings.video, VolumeLevel.low);
    expect(settings.voice, VolumeLevel.high);
    await tap('Giảm chuyển động');
    expect(settings.effects, VolumeLevel.muted);
    expect(settings.reduceMotion, isTrue);
    await tap('Khôi phục cài đặt mặc định');
    expect(settings.music, VolumeLevel.low);
    expect(settings.effects, VolumeLevel.medium);
    expect(settings.reduceMotion, isFalse);
    await tap('Xong');
    expect(find.text('Cài đặt'), findsNothing);
  });
}
