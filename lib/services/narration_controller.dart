import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:smartsteps/services/local_audio_source.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/services/voice_audio_context.dart';
import 'package:smartsteps/utils/platform_environment.dart';

const _voicePlaybackRate = 0.82;
const _voicePlaybackTimeout = Duration(seconds: 12);
const _voiceStartTimeout = Duration(milliseconds: 4000);
const _voiceSequenceGap = Duration(milliseconds: 360);
const _questionFallbackDuration = Duration(milliseconds: 3600);
const _choiceFallbackDuration = Duration(milliseconds: 2300);
const _voiceCompletionGrace = Duration(milliseconds: 420);
const _iosWebVoiceSequenceGap = Duration(milliseconds: 760);
const _iosWebChoiceFallbackDuration = Duration(milliseconds: 3400);
String _voiceAssetPath(String asset) {
  const assetsPrefix = 'assets/';
  return asset.startsWith(assetsPrefix)
      ? asset.substring(assetsPrefix.length)
      : asset;
}

class NarrationController extends ChangeNotifier {
  NarrationController(
    this.lesson,
    this.onSelectChoice, {
    required this.volume,
  }) {
    if (volume == 0) {
      _activeNarrationId = null;
      return;
    }
    _voicePlayer = _createVoicePlayer();
    unawaited(_prepareVoicePlayer());
  }

  final double volume;
  final SafetyLesson lesson;
  final ValueChanged<String> onSelectChoice;
  bool _disposed = false;
  String? get focusedChoiceId => _focusedChoiceId;
  String? get activeNarrationId => _activeNarrationId;

  void _update(VoidCallback change) {
    if (_disposed) return;
    change();
    notifyListeners();
  }

  late AudioPlayer _voicePlayer;
  String? _activeNarrationId = 'question';
  String? _focusedChoiceId;
  bool _hasPlayedOpeningNarration = false;
  int _openingSequenceId = 0;
  int _voiceRequestId = 0;
  static int _voicePlayerGeneration = 0;

  List<({String id, String asset})> get _narrationQueue {
    return [
      (id: 'question', asset: lesson.questionVoice.asset),
      ...lesson.choices.map(
        (choice) => (id: choice.id, asset: choice.voice.asset),
      ),
    ];
  }

  Duration _fallbackDurationFor(String id) {
    if (id == 'question') {
      return _questionFallbackDuration;
    }

    return smartStepsIsIosWeb
        ? _iosWebChoiceFallbackDuration
        : _choiceFallbackDuration;
  }

  Duration get _sequenceGap =>
      smartStepsIsIosWeb ? _iosWebVoiceSequenceGap : _voiceSequenceGap;

  @override
  void dispose() {
    _disposed = true;
    _openingSequenceId++;
    _voiceRequestId++;
    if (volume > 0) unawaited(_stopAndDisposeVoicePlayer());
    super.dispose();
  }

  Future<void> _stopAndDisposeVoicePlayer() async {
    try {
      await _voicePlayer.stop();
    } catch (_) {
      // Audio plugin calls can fail on test/desktop hosts.
    }

    try {
      await _voicePlayer.dispose();
    } catch (_) {
      // Keep teardown best-effort on hosts without audio support.
    }
  }

  Future<void> _stopVoicePlayer() async {
    if (volume == 0) return;
    try {
      await _voicePlayer.stop();
    } catch (error, stackTrace) {
      debugPrint('SmartSteps voice stop failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _prepareVoicePlayer() async {
    try {
      await _voicePlayer.setAudioContext(voiceAudioContext);
    } catch (error, stackTrace) {
      debugPrint('SmartSteps voice audio context failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    try {
      await _voicePlayer.setPlayerMode(PlayerMode.mediaPlayer);
      await _voicePlayer.setReleaseMode(ReleaseMode.stop);
      await _voicePlayer.setVolume(volume);
    } catch (error, stackTrace) {
      debugPrint('SmartSteps voice player setup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  AudioPlayer _createVoicePlayer() {
    if (!smartStepsIsIosWeb) {
      return AudioPlayer();
    }

    _voicePlayerGeneration += 1;
    return AudioPlayer(
      playerId: 'smartsteps-ios-voice-$_voicePlayerGeneration',
    );
  }

  Future<void> _setVoicePlaybackRate() async {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _voicePlayer.setPlaybackRate(1.0);
      } catch (_) {}
      return;
    }

    try {
      await _voicePlayer.setPlaybackRate(_voicePlaybackRate);
    } catch (error, stackTrace) {
      debugPrint('SmartSteps voice playback rate failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _precacheNarrationAssets() async {
    for (final item in _narrationQueue) {
      if (_disposed) {
        return;
      }

      if (item.asset.trim().isEmpty) {
        continue;
      }

      final assetPath = _voiceAssetPath(item.asset);
      if (!item.asset.trim().startsWith('assets/')) {
        continue;
      }

      try {
        await rootBundle.load(item.asset);
        await _voicePlayer.audioCache.loadPath(assetPath);
        debugPrint('SmartSteps voice preloaded: $assetPath');
      } catch (error, stackTrace) {
        debugPrint('SmartSteps voice preload failed for $assetPath: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }

  Future<void> playOpening() async {
    if (volume == 0 ||
        _disposed ||
        _hasPlayedOpeningNarration ||
        _openingSequenceId != 0) {
      return;
    }

    _hasPlayedOpeningNarration = true;
    final sequenceId = ++_openingSequenceId;

    final openingNarration = lesson.openingNarration;
    // Safari may mute subsequent files. Manual replay remains available.
    if (smartStepsIsIosWeb) {
      if (openingNarration != null) {
        await _playCombinedOpeningNarration(openingNarration, sequenceId);
      }
      if (!_disposed && sequenceId == _openingSequenceId) {
        _update(() => _activeNarrationId = null);
      }
      return;
    }

    if (!kIsWeb) await _precacheNarrationAssets();

    for (final item in _narrationQueue) {
      if (_disposed || sequenceId != _openingSequenceId) {
        return;
      }

      final didStart = await _playNarrationAsset(
        item.id,
        item.asset,
        clearWhenFinished: false,
      );
      if (_disposed || sequenceId != _openingSequenceId) {
        return;
      }

      if (!didStart) {
        await Future<void>.delayed(_fallbackDurationFor(item.id));
      }

      if (_disposed || sequenceId != _openingSequenceId) {
        return;
      }
      await Future<void>.delayed(_sequenceGap);
    }

    if (!_disposed && sequenceId == _openingSequenceId) {
      _update(() {
        _activeNarrationId = null;
      });
    }
  }

  Future<void> _playNarration(String id, String asset) async {
    if (_disposed) {
      return;
    }

    _openingSequenceId++;
    await _playNarrationAsset(id, asset, clearWhenFinished: true);
  }

  Future<bool> _playCombinedOpeningNarration(
    LessonOpeningNarration narration,
    int sequenceId,
  ) async {
    if (narration.cues.isEmpty) {
      return false;
    }

    final requestId = ++_voiceRequestId;
    final assetPath = _voiceAssetPath(narration.asset);

    try {
      if (!kIsWeb) await rootBundle.load(narration.asset);
      if (_disposed ||
          sequenceId != _openingSequenceId ||
          requestId != _voiceRequestId) {
        return false;
      }

      _update(() {
        _focusedChoiceId = null;
        _activeNarrationId = narration.cues.first.id;
      });

      await _stopVoicePlayer();
      if (_disposed ||
          sequenceId != _openingSequenceId ||
          requestId != _voiceRequestId) {
        return false;
      }

      final didStart = await _startVoicePlayback(
        asset: narration.asset,
        assetPath: assetPath,
        requestId: requestId,
      );
      if (!didStart) {
        debugPrint('SmartSteps combined voice did not start: $assetPath');
        return false;
      }

      for (final cue in narration.cues) {
        if (_disposed ||
            sequenceId != _openingSequenceId ||
            requestId != _voiceRequestId) {
          return true;
        }

        _update(() {
          _activeNarrationId = cue.id;
        });

        await Future<void>.delayed(cue.duration);
      }

      if (!_disposed &&
          sequenceId == _openingSequenceId &&
          requestId == _voiceRequestId) {
        _update(() {
          _activeNarrationId = null;
        });
      }
      return true;
    } catch (error, stackTrace) {
      debugPrint('SmartSteps combined voice failed for $assetPath: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (requestId == _voiceRequestId) {
        await _stopVoicePlayer();
      }
      return false;
    }
  }

  void _focusNarration(String id, String asset) {
    if (volume == 0 || _disposed) return;
    unawaited(_playNarration(id, asset));
  }

  void replayQuestion() {
    if (_disposed) {
      return;
    }

    _update(() {
      _focusedChoiceId = null;
      _activeNarrationId = volume == 0 ? null : 'question';
    });
    _focusNarration('question', lesson.questionVoice.asset);
  }

  void previewOrSelectChoice(LessonChoice choice) {
    if (_focusedChoiceId == choice.id) {
      _openingSequenceId++;
      _voiceRequestId++;
      unawaited(_stopVoicePlayer());
      onSelectChoice(choice.id);
      return;
    }

    _update(() {
      _focusedChoiceId = choice.id;
      _activeNarrationId = volume == 0 ? null : choice.id;
    });
    _focusNarration(choice.id, choice.voice.asset);
  }

  void clearFocus() {
    if (_focusedChoiceId == null && _activeNarrationId == null) {
      return;
    }

    _openingSequenceId++;
    _voiceRequestId++;
    _update(() {
      _focusedChoiceId = null;
      _activeNarrationId = null;
    });
    unawaited(_stopVoicePlayer());
  }

  Future<bool> _playNarrationAsset(
    String id,
    String asset, {
    required bool clearWhenFinished,
  }) async {
    if (_disposed) {
      return false;
    }

    final requestId = ++_voiceRequestId;
    if (asset.trim().isEmpty) {
      _update(() {
        _activeNarrationId = id;
      });
      await Future<void>.delayed(_fallbackDurationFor(id));
      if (!_disposed && clearWhenFinished && requestId == _voiceRequestId) {
        _update(() {
          _activeNarrationId = null;
        });
      }
      return true;
    }

    final assetPath = _voiceAssetPath(asset);
    try {
      _update(() {
        _activeNarrationId = id;
      });

      await _stopVoicePlayer();
      if (_disposed || requestId != _voiceRequestId) {
        return false;
      }

      final didStart = await _startVoicePlayback(
        asset: asset,
        assetPath: assetPath,
        requestId: requestId,
      );
      if (!didStart) {
        debugPrint('SmartSteps voice did not enter playing state: $assetPath');
        return false;
      }
      debugPrint('SmartSteps voice playing: $assetPath');
      // Recorded cues already include the gap before the next card.
      final cue = lesson.openingNarration?.cues
          .where((c) => c.id == id)
          .firstOrNull;
      final minimumHold = cue == null
          ? _fallbackDurationFor(id)
          : Duration.zero;
      final timeout = cue == null
          ? minimumHold
          : kIsWeb || defaultTargetPlatform == TargetPlatform.android
          ? cue.duration
          : cue.duration * (1 / _voicePlaybackRate);
      final stopwatch = Stopwatch()..start();
      await Future.any<void>([
        // Confirming a choice can close the player before completion.
        _voicePlayer.onPlayerComplete.take(1).drain<void>(),
        Future<void>.delayed(timeout + _voiceCompletionGrace),
      ]).timeout(_voicePlaybackTimeout, onTimeout: () {});
      stopwatch.stop();
      if (stopwatch.elapsed < minimumHold &&
          !_disposed &&
          requestId == _voiceRequestId) {
        await Future<void>.delayed(minimumHold - stopwatch.elapsed);
      }
      if (smartStepsIsIosWeb && !_disposed && requestId == _voiceRequestId) {
        await _resetVoicePlayerForNextClip();
      }
      return true;
    } catch (error, stackTrace) {
      debugPrint('SmartSteps voice playback failed for $assetPath: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (requestId == _voiceRequestId) {
        await _stopVoicePlayer();
      }
      return false;
    } finally {
      if (!_disposed && requestId == _voiceRequestId) {
        _update(() {
          if (clearWhenFinished) {
            _activeNarrationId = null;
          }
        });
      }
    }
  }

  Future<bool> _startVoicePlayback({
    required String asset,
    required String assetPath,
    required int requestId,
  }) async {
    if (smartStepsIsIosWeb) {
      await _replaceVoicePlayerForNextClip();
      if (_disposed || requestId != _voiceRequestId) {
        return false;
      }

      final source = await _voiceSourceFor(asset: asset, assetPath: assetPath);
      if (source == null || _disposed || requestId != _voiceRequestId) {
        return false;
      }

      final startedFuture = _voicePlayer.onPlayerStateChanged
          .firstWhere(
            (state) => state == PlayerState.playing,
            orElse: () => PlayerState.stopped,
          )
          .timeout(_voiceStartTimeout, onTimeout: () => _voicePlayer.state);
      await _voicePlayer.play(
        source,
        volume: volume,
        ctx: voiceAudioContext,
        mode: PlayerMode.mediaPlayer,
      );
      final startState = await startedFuture;
      return startState == PlayerState.playing ||
          _voicePlayer.state == PlayerState.playing;
    }

    final source = await _voiceSourceFor(asset: asset, assetPath: assetPath);
    if (source == null || _disposed || requestId != _voiceRequestId) {
      return false;
    }

    await _voicePlayer.setSource(source);
    if (_disposed || requestId != _voiceRequestId) {
      return false;
    }
    await _setVoicePlaybackRate();
    if (_disposed || requestId != _voiceRequestId) {
      return false;
    }
    final startedFuture = _voicePlayer.onPlayerStateChanged
        .firstWhere(
          (state) => state == PlayerState.playing,
          orElse: () => PlayerState.stopped,
        )
        .timeout(_voiceStartTimeout, onTimeout: () => _voicePlayer.state);
    await _voicePlayer.resume();
    final startState = await startedFuture;
    return startState == PlayerState.playing ||
        _voicePlayer.state == PlayerState.playing;
  }

  Future<Source?> _voiceSourceFor({
    required String asset,
    required String assetPath,
  }) async {
    if (!asset.trim().startsWith('assets/')) {
      debugPrint('SmartSteps invalid voice asset: $assetPath');
      return null;
    }

    if (!kIsWeb) await rootBundle.load(asset);
    return localAudioSource(assetPath);
  }

  Future<void> _resetVoicePlayerForNextClip() async {
    try {
      await _voicePlayer.stop();
      await _voicePlayer.release();
      await _prepareVoicePlayer();
    } catch (error, stackTrace) {
      debugPrint('SmartSteps voice reset failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _replaceVoicePlayerForNextClip() async {
    try {
      await _voicePlayer.stop();
      await _voicePlayer.dispose();
    } catch (_) {
      // Keep replacement best-effort for Safari's stricter audio lifecycle.
    }

    if (_disposed) return;
    _voicePlayer = _createVoicePlayer();
    await _prepareVoicePlayer();
  }
}
