import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smartsteps/services/situation_service.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/screens/lesson/video_controls.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/services/app_audio_controller.dart';
import 'package:video_player/video_player.dart';

class StoryClipStage extends StatefulWidget {
  const StoryClipStage({
    super.key,
    required this.copy,
    required this.variant,
    required this.onFinished,
  });

  final LessonVideoCopy copy;
  final LessonPhase variant;
  final VoidCallback onFinished;

  @override
  State<StoryClipStage> createState() => _StoryClipStageState();
}

class _StoryClipStageState extends State<StoryClipStage> {
  VideoPlayerController? _videoController;
  bool _hasStartedPlayback = false;
  bool _hasFinishedVideo = false;
  bool _hasVideoLoadFailed = false;
  String? _videoLoadErrorMessage;

  bool get _isWrong => widget.variant == LessonPhase.wrongVideo;
  bool get _isReady => _videoController?.value.isInitialized ?? false;
  bool get _isPlaying => _videoController?.value.isPlaying ?? false;

  double get _progress {
    final controller = _videoController;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.duration.inMilliseconds == 0) {
      return 0;
    }

    final position = controller.value.position.inMilliseconds;
    final duration = controller.value.duration.inMilliseconds;
    return (position / duration).clamp(0.0, 1.0).toDouble();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_initializeVideoController());
  }

  Future<void> _initializeVideoController() async {
    VideoPlayerController? controller;
    final mediaAsset = widget.copy.asset?.trim();

    if (mediaAsset == null || mediaAsset.isEmpty) {
      if (mounted) {
        setState(() {
          _hasVideoLoadFailed = true;
          _videoLoadErrorMessage =
              'Bài học này chưa có video. Bấm bỏ qua để học phần câu hỏi.';
        });
      }
      return;
    }

    try {
      if (!mediaAsset.startsWith('assets/') ||
          !(await SituationService.videoPaths).contains(mediaAsset)) {
        if (mounted) {
          setState(() {
            _hasVideoLoadFailed = true;
            _videoLoadErrorMessage =
                'Video của bài học chưa có trong assets. Bấm bỏ qua để tiếp tục.';
          });
        }
        return;
      }

      if (!mounted || _hasFinishedVideo) return;
      controller = VideoPlayerController.asset(
        mediaAsset,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
      );

      controller
        ..addListener(_handleVideoTick)
        ..setLooping(false);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      _videoController = controller;
      await controller.initialize();

      if (!mounted) {
        return;
      }

      setState(() {});
      await _autoplayClip();

      if (mounted) {
        setState(() {});
      }
    } catch (error, stackTrace) {
      debugPrint('SmartSteps video load failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (controller != null && controller == _videoController) {
        _videoController = null;
        controller.removeListener(_handleVideoTick);
        await controller.dispose();
      }
      if (mounted) {
        setState(() {
          _hasVideoLoadFailed = true;
          _videoLoadErrorMessage =
              'Video chưa phát được trên thiết bị này. Bấm bỏ qua để tiếp tục.';
        });
      }
    }
  }

  @override
  void dispose() {
    final controller = _videoController;
    _videoController = null;
    if (controller != null) {
      controller.removeListener(_handleVideoTick);
      controller.dispose();
    }
    super.dispose();
  }

  void _handleVideoTick() {
    if (!mounted || _hasFinishedVideo) return;
    final controller = _videoController;
    if (controller == null) {
      return;
    }

    final value = controller.value;
    if (value.isInitialized && !_hasStartedPlayback) {
      unawaited(_autoplayClip());
    }

    final isAtEnd =
        value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration - const Duration(milliseconds: 160);

    var shouldFinish = false;
    setState(() {
      shouldFinish = !_hasFinishedVideo && isAtEnd;
      if (shouldFinish) {
        _hasFinishedVideo = true;
      }
    });

    if (shouldFinish) {
      widget.onFinished();
    }
  }

  Future<void> _startClipFromBeginning() async {
    final controller = _videoController;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (_hasFinishedVideo) return;

    try {
      await controller.setVolume(SmartStepsAudioScope.videoVolume(context));
    } catch (_) {
      // Keep playback usable on platforms that do not expose volume control.
    }

    if (!mounted || _hasFinishedVideo) return;
    try {
      await controller.setPlaybackSpeed(1.0);
    } catch (_) {
      // Keep the clip usable even if a platform cannot apply playback speed.
    }

    if (!mounted || _hasFinishedVideo) return;
    try {
      await controller.play();
    } catch (_) {
      // Autoplay can be blocked on some hosts; the clip remains visible.
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _autoplayClip() async {
    if (_hasStartedPlayback || !_isReady) {
      return;
    }

    _hasStartedPlayback = true;
    await _startClipFromBeginning();
  }

  Future<void> _skipClip() async {
    if (_hasFinishedVideo) return;
    _hasFinishedVideo = true;
    final controller = _videoController;
    if (controller != null &&
        controller.value.isInitialized &&
        controller.value.isPlaying) {
      try {
        await controller.pause();
      } catch (error) {
        debugPrint('Unable to pause clip: $error');
      }
    }
    if (mounted) widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _isWrong ? GameColors.danger : GameColors.safe;
    final controller = _videoController;
    final aspectRatio = _isReady && controller != null
        ? controller.value.aspectRatio
        : 16 / 9;

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: ColoredBox(
                color: Colors.black,
                child: _isReady
                    ? VideoPlayer(controller!)
                    : Center(
                        child: _hasVideoLoadFailed
                            ? VideoLoadErrorBadge(
                                message: _videoLoadErrorMessage,
                              )
                            : const VideoLoadingBadge(),
                      ),
              ),
            ),
          ),
          FullscreenClipControls(
            copy: widget.copy,
            isReady: _isReady,
            isPlaying: _isPlaying,
            progress: _progress,
            accent: accent,
            onSkip: _skipClip,
          ),
        ],
      ),
    );
  }
}
