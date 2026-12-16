import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smartsteps/app/app.dart';
import 'package:smartsteps/services/voice_audio_context.dart';
import 'package:smartsteps/services/app_settings.dart';
import 'package:smartsteps/utils/display_modes.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(outsidePortraitOrientations);
  await _configureGlobalAudio();
  _configureImageCache();
  final settings = AppSettings();
  await settings.load();
  runApp(SmartStepsApp(enableAudio: true, settings: settings));
}

Future<void> _configureGlobalAudio() async {
  try {
    await AudioPlayer.global.setAudioContext(voiceAudioContext);
  } catch (error, stackTrace) {
    debugPrint('SmartSteps voice global audio context failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

void _configureImageCache() {
  final imageCache = PaintingBinding.instance.imageCache;
  imageCache.maximumSize = math.max(imageCache.maximumSize, 180);
  imageCache.maximumSizeBytes = math.max(
    imageCache.maximumSizeBytes,
    128 * 1024 * 1024,
  );
}
