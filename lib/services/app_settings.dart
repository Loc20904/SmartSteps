import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'platform_storage.dart';

enum VolumeLevel {
  muted(0),
  low(0.25),
  medium(0.6),
  high(1);

  const VolumeLevel(this.gain);
  final double gain;
  bool get enabled => this != muted;

  // Earlier versions stored only on/off switches.
  static VolumeLevel parse(Object? value, {VolumeLevel fallback = medium}) =>
      value == false
      ? muted
      : values.where((level) => level.name == value).firstOrNull ?? fallback;
}

class AppSettings extends ChangeNotifier {
  AppSettings({PlatformStorage? storage})
    : _storage = storage ?? createPlatformStorage(null);

  static const _key = 'smartsteps_settings';
  final PlatformStorage _storage;
  static const defaultMusic = VolumeLevel.low;
  VolumeLevel _music = defaultMusic;
  VolumeLevel _lastMusic = defaultMusic;
  VolumeLevel _effects = VolumeLevel.medium;
  VolumeLevel _voice = VolumeLevel.medium;
  VolumeLevel _video = VolumeLevel.medium;
  bool _reduceMotion = false;
  bool _storageError = false;
  bool _closed = false;
  Future<void> _pending = Future.value();

  VolumeLevel get music => _music;
  VolumeLevel get effects => _effects;
  VolumeLevel get voice => _voice;
  VolumeLevel get video => _video;
  bool get reduceMotion => _reduceMotion;
  bool get storageError => _storageError;

  Future<void> load() async {
    try {
      final raw = await _storage.readString(_key);
      if (raw == null) return;
      final values = jsonDecode(raw) as Map<String, dynamic>;
      _music = VolumeLevel.parse(values['music'], fallback: defaultMusic);
      _effects = VolumeLevel.parse(values['effects']);
      _voice = VolumeLevel.parse(values['voice']);
      _video = VolumeLevel.parse(values['video']);
      final previous = VolumeLevel.parse(
        values['lastMusic'],
        fallback: defaultMusic,
      );
      _lastMusic = previous.enabled ? previous : defaultMusic;
      _reduceMotion = values['reduceMotion'] == true;
    } catch (_) {
      _storageError = true;
    }
  }

  Future<void> toggleMusic() =>
      update(music: _music.enabled ? VolumeLevel.muted : _lastMusic);

  Future<void> update({
    VolumeLevel? music,
    VolumeLevel? effects,
    VolumeLevel? voice,
    VolumeLevel? video,
    bool? reduceMotion,
  }) {
    if (_music.enabled && music == VolumeLevel.muted) _lastMusic = _music;
    _music = music ?? _music;
    _effects = effects ?? _effects;
    _voice = voice ?? _voice;
    _video = video ?? _video;
    _reduceMotion = reduceMotion ?? _reduceMotion;
    notifyListeners();
    final data = jsonEncode({
      'music': _music.name,
      'lastMusic': _lastMusic.name,
      'effects': _effects.name,
      'voice': _voice.name,
      'video': _video.name,
      'reduceMotion': _reduceMotion,
    });
    // Keep rapid changes in order on platforms with asynchronous file writes.
    return _pending = _pending.then((_) async {
      var failed = false;
      try {
        await _storage.writeString(_key, data);
      } catch (_) {
        failed = true;
      }
      if (!_closed && _storageError != failed) {
        _storageError = failed;
        notifyListeners();
      }
    });
  }

  bool get isDefault =>
      music == defaultMusic &&
      effects == VolumeLevel.medium &&
      voice == VolumeLevel.medium &&
      video == VolumeLevel.medium &&
      !reduceMotion;

  Future<void> reset() {
    _lastMusic = defaultMusic;
    return update(
      music: defaultMusic,
      effects: VolumeLevel.medium,
      voice: VolumeLevel.medium,
      video: VolumeLevel.medium,
      reduceMotion: false,
    );
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
