import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/services/local_audio_source.dart';

void main() {
  test('Web streams bundled audio under the current deployment base', () {
    for (final (path, mime) in [
      ('voices/games/heat.m4a', 'audio/mp4'),
      ('voices/outlet/question.mp3', 'audio/mpeg'),
      ('audio/collect.wav', 'audio/wav'),
    ]) {
      final source = localAudioSource(path, web: true) as UrlSource;
      expect(source.mimeType, mime);
      expect(
        Uri.parse('https://example.org/play/').resolve(source.url).path,
        '/play/assets/assets/$path',
      );
    }
  });

  test('Native players still resolve the original asset path', () {
    const path = 'voices/pond/opening-narration.m4a';
    final source = localAudioSource(path, web: false) as AssetSource;
    expect(source.path, path);
    expect(source.mimeType, 'audio/mp4');
  });
}
