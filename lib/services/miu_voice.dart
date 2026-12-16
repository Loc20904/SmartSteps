import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import '../models/guide.dart';
import 'local_audio_source.dart';
import 'voice_audio_context.dart';

/// Only the latest prompt owns the voice channel and the music duck.
class MiuVoice extends NavigatorObserver {
  MiuVoice(this.volume, this.duck, this.restore);
  final double Function() volume;
  final VoidCallback duck, restore;
  AudioPlayer? _player;
  Completer<bool>? _active;
  StreamSubscription<void>? _end;
  Timer? _timer;
  Future<void> _queue = Future.value();
  bool _disposed = false;
  bool paused = false;
  final current = ValueNotifier<Guide?>(null);
  Completer<void>? _ready;

  // The speaking widget signals its first decoded frame. Never block audio
  // indefinitely on slow image loads or screens with a built-in celebration.
  void visible(Guide cue) {
    final ready = _ready;
    if (current.value == cue && ready != null && !ready.isCompleted) {
      ready.complete();
    }
  }

  void _hide() {
    final ready = _ready;
    if (ready != null && !ready.isCompleted) ready.complete();
    _ready = null;
    scheduleMicrotask(() {
      if (!_disposed && _active == null) current.value = null;
    });
  }

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    stop();
  }

  Future<bool> say(Guide cue) {
    stop();
    if (_disposed || paused || volume() == 0) return Future.value(false);
    final request = Completer<bool>();
    _active = request;
    duck();
    _queue = _queue.then((_) async {
      if (request != _active) return;
      try {
        final ready = _ready = Completer<void>();
        if (current.value == cue) {
          ready.complete();
        } else {
          current.value = cue;
        }
        final player = _player ??= AudioPlayer();
        await ready.future.timeout(
          const Duration(milliseconds: 1800),
          onTimeout: () {},
        );
        if (request != _active) return;
        await Future<void>.delayed(const Duration(milliseconds: 170));
        if (request != _active) return;
        _end = player.onPlayerComplete.listen((_) {
          if (request == _active) _finish(true);
        });
        _timer = Timer(const Duration(seconds: 8), () {
          if (request == _active) stop(failed: true);
        });
        await player
            .play(
              localAudioSource(cue.path),
              volume: volume(),
              ctx: voiceAudioContext,
            )
            .timeout(const Duration(seconds: 4));
      } catch (e) {
        debugPrint('Miu ${cue.name}: $e');
        if (request == _active) stop(failed: true);
      }
    });
    return request.future;
  }

  void _finish(bool ok) {
    _hide();
    _timer?.cancel();
    _end?.cancel();
    _end = null;
    _active!.complete(ok);
    _active = null;
    restore();
  }

  void stop({bool failed = false}) {
    if (_active == null) return;
    _finish(!failed);
    final player = _player;
    if (player == null) return;
    _queue = _queue.then((_) async {
      try {
        await player.stop().timeout(const Duration(seconds: 2));
      } catch (e) {
        debugPrint('Miu stop: $e');
      }
    });
  }

  void dispose() {
    _disposed = true;
    current.dispose();
    stop();
    unawaited(
      _queue.then((_) async {
        await _player?.dispose();
      }),
    );
  }
}
