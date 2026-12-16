import '../models/mascot_profile.dart';
import '../widgets/dressed_mascot.dart';
import '../widgets/miu_companion.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smartsteps/app/boot_splash.dart';
import 'package:smartsteps/screens/home_screen.dart';
import 'package:smartsteps/screens/register_screen.dart';
import 'package:smartsteps/services/app_audio_controller.dart';
import 'package:smartsteps/services/app_settings.dart';
import 'package:smartsteps/services/local_profile_storage.dart';
import 'package:smartsteps/services/situation_service.dart';
import 'package:smartsteps/theme/duo_theme.dart';

class SmartStepsApp extends StatefulWidget {
  SmartStepsApp({
    super.key,
    SituationService? situationService,
    LocalProfileStorage? profileStorage,
    this.enableAudio = false,
    this.settings,
  }) : situationService = situationService ?? SituationService(),
       profileStorage = profileStorage ?? const LocalProfileStorage();

  final SituationService situationService;
  final LocalProfileStorage profileStorage;
  final bool enableAudio;
  final AppSettings? settings;

  @override
  State<SmartStepsApp> createState() => _SmartStepsAppState();
}

class _SmartStepsAppState extends State<SmartStepsApp> {
  late final _settings = widget.settings ?? AppSettings();
  late final _audioController = SmartStepsAudioController(_settings);

  final _mascot = ValueNotifier(const MascotProfile());
  bool _entering = false;

  Future<void> _restoreOutfit() async {
    final child = await widget.profileStorage.readProfile();
    if (mounted && !_entering && child != null) _mascot.value = child.mascot;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_restoreOutfit());
    if (widget.enableAudio) {
      unawaited(_audioController.startBackgroundMusic());
    }
  }

  @override
  void dispose() {
    _mascot.dispose();
    if (widget.enableAudio) _audioController.dispose();
    if (widget.settings == null) _settings.dispose();
    super.dispose();
  }

  void _openCatalog(NavigatorState navigator) {
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SmartStepsCatalogPage(
          situationService: widget.situationService,
          profileStorage: widget.profileStorage,
          onProfileCleared: _resetProfile,
          onMascotChanged: (mascot) => _mascot.value = mascot,
        ),
      ),
    );
  }

  void _startLearning(BuildContext context) {
    if (_entering) return;
    _entering = true;
    if (widget.enableAudio) {
      // Browsers may defer playback until the first user gesture.
      _audioController.playButtonTap();
      unawaited(_audioController.ensureBackgroundMusicPlaying());
    }
    unawaited(_startLearningAsync(Navigator.of(context)));
  }

  Future<void> _startLearningAsync(NavigatorState navigator) async {
    final hasProfile = await widget.profileStorage.hasProfile();
    if (!mounted) {
      return;
    }

    if (hasProfile) {
      _openCatalog(navigator);
      return;
    }

    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (registrationContext) => RegisterScreen(
          profileStorage: widget.profileStorage,
          onRegistrationCompleted: (context) {
            _openCatalog(Navigator.of(registrationContext));
          },
        ),
      ),
    );
  }

  void _resetProfile(BuildContext context) {
    _mascot.value = const MascotProfile();
    _entering = false;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => _welcomeScreen()),
      (route) => false,
    );
  }

  Widget _welcomeScreen() => Builder(
    builder: (context) => MagicIntro(onEnter: () => _startLearning(context)),
  );

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      navigatorObservers: [if (widget.enableAudio) _audioController.miu],
      debugShowCheckedModeBanner: false,
      title: 'SmartSteps – Trò chơi học kỹ năng an toàn cho bé',
      theme: DuoTheme.light,
      home: _welcomeScreen(),
      builder: (context, child) => ListenableBuilder(
        listenable: _settings,
        child: child,
        builder: (context, content) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              disableAnimations:
                  media.disableAnimations || _settings.reduceMotion,
            ),
            child: widget.enableAudio
                ? MiuStage.wrap(_audioController.miu, content!)
                : content!,
          );
        },
      ),
    );

    return SmartStepsAudioScope(
      settings: _settings,
      controller: widget.enableAudio ? _audioController : null,
      child: MascotScope(notifier: _mascot, child: app),
    );
  }
}
