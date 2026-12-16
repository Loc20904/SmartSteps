import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Paths are relative to Flutter's assets/ directory. The browser resolves
/// the URL against the base href, including deployments under a subpath.
Source localAudioSource(String path, {bool web = kIsWeb}) {
  final mimeType = switch (path.split('.').last.toLowerCase()) {
    'm4a' => 'audio/mp4',
    'mp3' => 'audio/mpeg',
    'wav' => 'audio/wav',
    _ => null,
  };
  // AssetSource on web fetches the entire file before HTMLAudioElement
  // requests it again. Let the browser buffer and cache the stream directly.
  return web
      ? UrlSource('assets/assets/$path', mimeType: mimeType)
      : AssetSource(path, mimeType: mimeType);
}
