import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/guide.dart';
import '../../services/app_audio_controller.dart';

export '../../models/guide.dart';

class GameCaptions extends InheritedWidget {
  const GameCaptions({super.key, required this.visible, required super.child});
  final bool visible;
  static bool show(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameCaptions>()?.visible ??
      true;
  @override
  bool updateShouldNotify(GameCaptions old) => visible != old.visible;
}

mixin GameGuide<T extends StatefulWidget> on State<T> {
  Guide? _current;
  int _request = 0;
  bool _failed = false;
  bool _playing = false;
  Timer? _idle;
  bool _reminded = false;

  bool get captions =>
      _failed ||
      _current == null ||
      SmartStepsAudioScope.maybeOf(context) == null ||
      SmartStepsAudioScope.voiceVolume(context) == 0;

  void resetReminder() {
    _reminded = false;
  }

  void rememberGuide(Guide cue) {
    _current = cue;
  }

  void noteActivity() {
    _idle?.cancel();
    if (_reminded ||
        _current == null ||
        _playing ||
        _failed ||
        SmartStepsAudioScope.maybeOf(context) == null ||
        SmartStepsAudioScope.voiceVolume(context) == 0) {
      return;
    }
    _idle = Timer(const Duration(seconds: 12), () {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true || _playing) {
        return;
      }
      _reminded = true;
      guide(_current == Guide.pick ? Guide.sort : Guide.hint, remember: false);
    });
  }

  Future<void> guide(Guide? cue, {bool remember = true}) async {
    if (remember) _current = cue;
    _idle?.cancel();
    final id = ++_request;
    final audio = SmartStepsAudioScope.maybeOf(context);
    if (cue == null ||
        audio == null ||
        SmartStepsAudioScope.voiceVolume(context) == 0) {
      return;
    }
    setState(() => _playing = true);
    final ok = await audio.miu.say(cue);
    if (!mounted || id != _request) return;
    setState(() {
      _playing = false;
      _failed = !ok;
    });
    if (!{Guide.done, Guide.reward, Guide.allPairs}.contains(_current)) {
      noteActivity();
    }
  }

  Widget replayButton() {
    if (_current == null) return const SizedBox.shrink();
    final muted = SmartStepsAudioScope.voiceVolume(context) == 0;
    return IconButton.filled(
      tooltip: muted ? 'Đã tắt giọng đọc' : 'Nghe lại hướng dẫn',
      style: IconButton.styleFrom(
        backgroundColor: _playing ? const Color(0xffffdc63) : Colors.white,
        foregroundColor: const Color(0xff145574),
      ),
      onPressed: muted ? null : () => guide(_current),
      icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
    );
  }

  @override
  void dispose() {
    _idle?.cancel();
    super.dispose();
  }
}
