import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsteps/main.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/situation.dart';
import 'package:smartsteps/services/local_profile_storage.dart';
import 'package:smartsteps/services/app_settings.dart';
import 'package:smartsteps/services/situation_service.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'memory_settings_storage.dart';

void main() {
  late _FakeVideoPlayerPlatform fakeVideoPlatform;
  late LocalProfileStorage profileStorage;

  setUp(() {
    fakeVideoPlatform = _FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = fakeVideoPlatform;
    profileStorage = _MemoryProfileStorage();
  });

  testWidgets('Home corner opens the mailbox on phone and laptop', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 760);
    addTearDown(tester.view.reset);
    await profileStorage.saveProfile(
      ChildProfile.fromJson({'childName': 'An'}),
    );
    await tester.pumpWidget(
      SmartStepsApp(
        situationService: _FakeSituationService(),
        profileStorage: profileStorage,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('start-learning')));
    await tester.pump();
    for (final size in [const Size(360, 760), const Size(1366, 768)]) {
      tester.view.physicalSize = size;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final button = find.byKey(const ValueKey('home-feedback'));
      expect(button.hitTestable(), findsOneWidget);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Hộp thư của Miu'), findsOneWidget);
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Hộp thư của Miu'), findsNothing);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Catalog reflows on laptop resize without losing the active tab',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1366, 768);
      addTearDown(tester.view.reset);
      await profileStorage.saveProfile(
        ChildProfile.fromJson({'childName': 'An'}),
      );
      await tester.pumpWidget(
        SmartStepsApp(
          situationService: _FakeSituationService(),
          profileStorage: profileStorage,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('start-learning')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final home = find.byKey(const ValueKey('home-tab-button'));
      final profile = find.byKey(const ValueKey('profile-tab-button'));
      expect(tester.getCenter(home).dx, tester.getCenter(profile).dx);
      for (final tab in ['learn', 'practice', 'profile']) {
        await tester.tap(find.byKey(ValueKey('$tab-tab-button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);
      }
      expect(
        tester.getCenter(find.text('Hồ sơ của bé')).dx,
        greaterThan(tester.getCenter(find.text('Hồ sơ Miu')).dx),
      );
      for (final size in [
        const Size(390, 844),
        const Size(1024, 600),
        const Size(1440, 900),
      ]) {
        tester.view.physicalSize = size;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byKey(const ValueKey('profile-screen')), findsOneWidget);
        expect(
          tester.getCenter(home).dy == tester.getCenter(profile).dy,
          size.width < 1000,
        );
        final list = find.byKey(const ValueKey('basic-info-page'));
        await tester.scrollUntilVisible(
          find.text('Nguyễn Minh Tuấn'),
          300,
          scrollable: find
              .descendant(of: list, matching: find.byType(Scrollable))
              .first,
        );
        await tester.pump();
        expect(find.text('Loc20904'), findsOneWidget);
        expect(find.text('Đồng phát triển'), findsOneWidget);
        expect(find.text('Nguyễn Minh Tuấn').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Missing video lessons stay locked and do not block the next island',
    (tester) async {
      _setPhoneViewport(tester);

      await profileStorage.saveProfile(
        ChildProfile.fromJson({'childName': 'Demo'}),
      );
      for (final id in [101, 102, 103]) {
        await profileStorage.recordLessonCompletion(
          situationId: id,
          islandId: 1,
          islandName: 'Đảo An Toàn',
          lessonTitle: 'Intro',
          skillName: 'Skill',
          skillDescription: '',
          practicePrompt: '',
          riskAlert: '',
        );
      }
      Future<void> tap(Finder item) async {
        await tester.ensureVisible(item);
        await tester.tap(item);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 650));
        await tester.pump();
      }

      await tester.pumpWidget(SmartStepsApp(profileStorage: profileStorage));
      await tap(find.byKey(const ValueKey('start-learning')));
      await tap(find.byKey(const ValueKey('island-2')));
      expect(find.text('Chưa có video'), findsNWidgets(2));
      await tap(find.byKey(const ValueKey('situation-202')));
      expect(find.textContaining('Màn này chưa có video'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      await tap(find.byKey(const ValueKey('learn-tab-button')));
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('journey-step-203')))
            .onPressed,
        isNull,
      );
      expect(find.text('3/7 màn đã qua'), findsOneWidget);
      await tap(find.byKey(const ValueKey('journey-step-203')));
      expect(find.textContaining('Màn này chưa có video'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      await tap(find.byKey(const ValueKey('home-tab-button')));
      expect(find.byKey(const ValueKey('situation-201')), findsOneWidget);
      expect(
        tester
            .widget<InkWell>(find.byKey(const ValueKey('situation-201')))
            .onTap,
        isNotNull,
      );
      expect(
        tester
            .widget<InkWell>(find.byKey(const ValueKey('situation-202')))
            .onTap,
        isNull,
      );
      await tester.pump(const Duration(seconds: 6));
    },
  );

  for (final id in [302, 303]) {
    testWidgets('Portrait lesson $id plays intro and both answers', (
      tester,
    ) async {
      _setPhoneViewport(tester);
      final catalog = SituationService();
      final lesson = await catalog.getSituationDetail(id);
      final card = lesson.flashcard!;
      fakeVideoPlatform.size = const Size(720, 1280);
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      // Resume a returning player with the prerequisites already saved.
      await profileStorage.saveProfile(
        ChildProfile.fromJson({'childName': 'Demo'}),
      );
      for (final entry in await catalog.getSituations()) {
        if (entry.situationId >= id) continue;
        await profileStorage.recordLessonCompletion(
          situationId: entry.situationId,
          islandId: entry.islandId,
          islandName: entry.islandName,
          lessonTitle: entry.title,
          skillName: 'Skill',
          skillDescription: '',
          practicePrompt: '',
          riskAlert: '',
        );
      }
      final settings = AppSettings(storage: MemorySettingsStorage());
      addTearDown(settings.dispose);
      final level = id == 302 ? VolumeLevel.muted : VolumeLevel.low;
      await settings.update(
        video: level,
        voice: id == 302 ? VolumeLevel.muted : VolumeLevel.high,
      );
      await tester.pumpWidget(
        SmartStepsApp(profileStorage: profileStorage, settings: settings),
      );
      await tap(find.byKey(const ValueKey('start-learning')));
      final island = find.byKey(const ValueKey('island-3'));
      await Scrollable.ensureVisible(tester.element(island), alignment: 0.5);
      await tester.pump();
      await tap(island);
      final node = find.byKey(ValueKey('situation-$id'));
      await tap(node);
      await tap(node);
      final items = id == 302
          ? ['Kệ hàng', 'Mẹ', 'Xe đẩy']
          : ['Mặt nước', 'Quả bóng', 'Bờ hồ'];
      for (final item in items) {
        await tap(find.bySemanticsLabel(item).first);
      }
      await tap(find.text('Tiếp tục →'));
      await tester.pump();
      expect(fakeVideoPlatform.playCalls, 1);
      final video = tester.getSize(find.byKey(const ValueKey('fake-video-1')));
      expect(video.aspectRatio, closeTo(9 / 16, 0.001));
      await tap(find.text('Bỏ qua intro'));
      expect(find.text(card.question), findsOneWidget);
      await tap(find.text(card.optionA));
      await tap(find.text(card.optionA));
      await tester.pump();
      expect(fakeVideoPlatform.playCalls, 2);
      await tap(find.text('Bỏ qua clip'));
      await tap(find.text('Thử lại'));
      await tap(find.text(card.optionB));
      await tap(find.text(card.optionB));
      await tester.pump();
      expect(fakeVideoPlatform.playCalls, 3);
      expect(fakeVideoPlatform.playVolumes, [
        level.gain,
        level.gain,
        level.gain,
      ]);
      await tap(find.text('Bỏ qua clip'));
      expect(
        find.text(id == 302 ? 'Trạm trợ giúp' : 'Người hùng nhí'),
        findsOneWidget,
      );
      // Let the fallback narration timers from the previous cards expire.
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('safe lesson flow uses injected lesson data', (tester) async {
    _setPhoneViewport(tester);
    final situationService = _FakeSituationService();
    expect(await profileStorage.hasProfile(), isFalse);

    await tester.pumpWidget(
      SmartStepsApp(
        situationService: situationService,
        profileStorage: profileStorage,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('start-learning')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await _completeRegistration(tester);

    expect(situationService.detailCalls, 0);
    expect(find.byKey(const ValueKey('island-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('island-2')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('island-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('situation-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('situation-2')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('situation-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(situationService.detailCalls, 1);
    expect(find.text(_fakeSummary.title), findsWidgets);

    // Tapping the selected node again starts the lesson.
    await tester.tap(find.byKey(const ValueKey('situation-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Bỏ qua intro'), findsNothing);
    expect(fakeVideoPlatform.playCalls, 0);
    expect(find.text(_fakeFlashcard.question), findsOneWidget);

    await tester.tap(find.text(_fakeFlashcard.optionB));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Bỏ qua clip'), findsNothing);

    await tester.tap(find.text(_fakeFlashcard.optionB));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Bỏ qua clip'), findsNothing);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Hoàn thành màn chơi!'), findsOneWidget);
    expect(find.text('Catalog Island · 1/2 màn'), findsOneWidget);
    expect(find.textContaining(_secondSummary.title), findsOneWidget);
    expect(
      find.byKey(const ValueKey('lesson-reward-continue-button')),
      findsOneWidget,
    );
    expect(find.text('Kid knows Catalog safety! +1 Safety Star'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    await tester.tap(
      find.byKey(const ValueKey('lesson-reward-continue-button')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(situationService.detailCalls, 2);
    expect(find.text(_fakeFlashcard.question), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('parent report shows skills and practice questions', (
    tester,
  ) async {
    _setPhoneViewport(tester);
    final situationService = _FakeSituationService();
    expect(await profileStorage.hasProfile(), isFalse);

    await tester.pumpWidget(
      SmartStepsApp(
        situationService: situationService,
        profileStorage: profileStorage,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('start-learning')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await _completeRegistration(tester);

    expect(situationService.detailCalls, 0);

    await tester.tap(find.byKey(const ValueKey('learn-tab-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('parent-report-page')), findsOneWidget);
    expect(situationService.detailCalls, 3);
    expect(find.textContaining('Catalog Skill'), findsWidgets);

    await tester.drag(
      find.byKey(const ValueKey('parent-report-page')),
      const Offset(0, -900),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('What should the kid do?'), findsWidgets);
    expect(
      find.textContaining('Practice from Catalog', findRichText: true),
      findsWidgets,
    );
    expect(
      find.textContaining('Risk from Catalog', findRichText: true),
      findsWidgets,
    );
  });

  testWidgets('profile screen is shown from child tab only', (tester) async {
    _setPhoneViewport(tester);
    final situationService = _FakeSituationService();
    expect(await profileStorage.hasProfile(), isFalse);

    await tester.pumpWidget(
      SmartStepsApp(
        situationService: situationService,
        profileStorage: profileStorage,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const ValueKey('start-learning')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await _completeRegistration(tester);

    await tester.tap(find.byKey(const ValueKey('learn-tab-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('parent-report-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-screen')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('profile-tab-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('profile-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('parent-report-page')), findsNothing);
    expect(find.text('Bé An'), findsWidgets);
    expect(find.text('6 tuổi'), findsWidgets);
    expect(find.text('Nam'), findsWidgets);
    expect(find.textContaining('Biết quan sát'), findsWidgets);
    expect(find.byKey(const ValueKey('profile-avatar-image')), findsOneWidget);
    await tester.tap(find.text('Đổi tên và ảnh'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(TextFormField), 'Bé Na');
    await tester.tap(find.byTooltip('Chó'));
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final saved = await profileStorage.readProfile();
    expect(saved!.childName, 'Bé Na');
    expect(saved.avatarStoragePath, 'avatars/dog.webp');
    expect(find.text('Bé Na'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('learn-tab-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Bé Na'), findsWidgets);
  });
}

void _setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _completeRegistration(WidgetTester tester) async {
  expect(find.byKey(const ValueKey('registration-wizard')), findsOneWidget);
  await tester.enterText(
    find.byKey(const ValueKey('registration-name-field')),
    'Bé An',
  );
  await _tapRegistrationPrimary(tester);
  await tester.tap(find.byKey(const ValueKey('registration-age-6')));
  await _tapRegistrationPrimary(tester);
  await tester.tap(find.byKey(const ValueKey('registration-gender-Nam')));
  await _tapRegistrationPrimary(tester);
  await tester.tap(
    find.byKey(
      const ValueKey('registration-goal-Biết quan sát và đặt câu hỏi'),
    ),
  );
  await _tapRegistrationPrimary(tester);
  await tester.tap(
    find.byKey(const ValueKey('registration-avatar-avatars/cat.webp')),
  );
  await _tapRegistrationPrimary(tester);
  final termsToggle = find.byKey(const ValueKey('registration-terms-toggle'));
  await tester.ensureVisible(termsToggle);
  await tester.pump();
  await tester.tap(termsToggle);
  await tester.tap(find.text('Hoàn tất').last);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> _tapRegistrationPrimary(WidgetTester tester) async {
  await tester.tap(find.text('Tiếp tục').last);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

final _fakeSummary = SituationSummary(
  situationId: 1,
  islandId: 1,
  islandName: 'Catalog Island',
  title: 'Catalog Lesson',
  intro: 'Loaded from catalog',
  orderIndex: 1,
  status: 'Published',
);

final _fakeIsland = IslandSummary(
  islandId: 1,
  name: 'Catalog Island',
  orderIndex: 1,
  status: 'Active',
  situationCount: 2,
);

final _otherIsland = IslandSummary(
  islandId: 2,
  name: 'Another Island',
  orderIndex: 2,
  status: 'Active',
  situationCount: 1,
);

final _secondSummary = SituationSummary(
  situationId: 2,
  islandId: 1,
  islandName: 'Catalog Island',
  title: 'Second Catalog Lesson',
  intro: 'Same island lesson',
  orderIndex: 2,
  status: 'Published',
);

final _otherIslandSummary = SituationSummary(
  situationId: 3,
  islandId: 2,
  islandName: 'Another Island',
  title: 'Other Island Lesson',
  intro: 'Another island lesson',
  orderIndex: 1,
  status: 'Published',
);

final _fakeFlashcard = Flashcard(
  flashcardId: 1,
  question: 'What should the kid do?',
  optionA: 'Unsafe choice',
  optionB: 'Ask an adult',
  correctAnswer: 'B',
  correctFeedback: 'Correct from Catalog',
  wrongFeedback: 'Wrong from Catalog',
);

final _fakeDetail = SituationDetail(
  situationId: _fakeSummary.situationId,
  islandId: _fakeSummary.islandId,
  islandName: _fakeSummary.islandName,
  title: _fakeSummary.title,
  intro: _fakeSummary.intro,
  orderIndex: _fakeSummary.orderIndex,
  status: _fakeSummary.status,
  steps: const [
    SituationStep(
      stepId: 1,
      stepType: 'Intro',
      orderIndex: 1,
      content: 'Intro content from Catalog.',
    ),
    SituationStep(
      stepId: 2,
      stepType: 'Flashcard',
      orderIndex: 2,
      content: 'Flashcard content from Catalog.',
    ),
    SituationStep(
      stepId: 3,
      stepType: 'Story',
      orderIndex: 3,
      content: 'Wrong content from Catalog.',
    ),
    SituationStep(
      stepId: 4,
      stepType: 'Result',
      orderIndex: 4,
      content:
          'Good outcome from Catalog. Reward: Kid knows Catalog safety! +1 Safety Star.',
    ),
  ],
  flashcard: _fakeFlashcard,
  skills: const [
    SituationSkill(
      skillId: 1,
      name: 'Catalog Skill',
      description: 'Catalog skill description',
    ),
  ],
  parentReview: const ParentReviewQuestion(
    questionId: 1,
    skillId: 1,
    questionText: 'Practice from Catalog',
    suggestedActivity: 'Risk from Catalog',
  ),
);

class _FakeSituationService extends SituationService {
  @override
  Future<Set<int>> videoLessonIds() async => {1, 2, 3};
  int detailCalls = 0;

  @override
  Future<List<IslandSummary>> getIslands() async => [_fakeIsland, _otherIsland];

  @override
  Future<List<SituationSummary>> getIslandSituations(int islandId) async {
    return switch (islandId) {
      1 => [_fakeSummary, _secondSummary],
      2 => [_otherIslandSummary],
      _ => const [],
    };
  }

  @override
  Future<SituationDetail> getSituationDetail(int situationId) async {
    detailCalls += 1;
    return _fakeDetail;
  }
}

class _FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  Size size = const Size(16, 9);
  int _nextPlayerId = 1;
  int playCalls = 0;
  final Map<int, StreamController<VideoEvent>> _eventControllers = {};
  final Map<int, Duration> _positions = {};

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final playerId = _nextPlayerId++;
    final controller = StreamController<VideoEvent>.broadcast();
    _eventControllers[playerId] = controller;
    _positions[playerId] = Duration.zero;

    return playerId;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    scheduleMicrotask(() {
      _eventControllers[playerId]?.add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: const Duration(seconds: 3),
          size: size,
        ),
      );
    });

    return _eventControllers[playerId]!.stream;
  }

  @override
  Future<void> dispose(int playerId) async {
    await _eventControllers.remove(playerId)?.close();
    _positions.remove(playerId);
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  final _volumes = <int, double>{};
  final playVolumes = <double?>[];
  @override
  Future<void> play(int playerId) async {
    playVolumes.add(_volumes[playerId]);
    playCalls += 1;
    _eventControllers[playerId]?.add(
      VideoEvent(
        eventType: VideoEventType.isPlayingStateUpdate,
        isPlaying: true,
      ),
    );
  }

  @override
  Future<void> pause(int playerId) async {
    _eventControllers[playerId]?.add(
      VideoEvent(
        eventType: VideoEventType.isPlayingStateUpdate,
        isPlaying: false,
      ),
    );
  }

  @override
  Future<void> setVolume(int playerId, double volume) async {
    _volumes[playerId] = volume;
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    _positions[playerId] = position;
  }

  @override
  Future<Duration> getPosition(int playerId) async {
    return _positions[playerId] ?? Duration.zero;
  }

  @override
  Widget buildViewWithOptions(VideoViewOptions options) {
    return ColoredBox(
      key: ValueKey('fake-video-${options.playerId}'),
      color: Colors.black,
    );
  }

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
}

class _MemoryProfileStorage extends LocalProfileStorage {
  ChildProfile? _profile;

  @override
  Future<bool> hasProfile() async => _profile != null;

  @override
  Future<ChildProfile?> readProfile() async => _profile;

  @override
  Future<void> saveProfile(ChildProfile profile) async {
    _profile = profile;
  }

  @override
  Future<bool> shouldPromptFeedbackAfterFirstExit() async => false;

  @override
  Future<void> markFirstExitObserved() async {}

  @override
  Future<void> markFirstExitFeedbackPromptShown() async {}

  @override
  Future<ChildProfile> recordLessonCompletion({
    required int situationId,
    required int islandId,
    required String islandName,
    required String lessonTitle,
    required String skillName,
    required String skillDescription,
    required String practicePrompt,
    required String riskAlert,
    int points = 1,
  }) async {
    final current = _profile;
    if (current == null) {
      throw const ProfileStorageException('Profile is required.');
    }

    final now = DateTime.now();
    final progress = SkillProgress(
      situationId: situationId,
      islandId: islandId,
      islandName: islandName,
      lessonTitle: lessonTitle,
      skillName: skillName,
      skillDescription: skillDescription,
      practicePrompt: practicePrompt,
      riskAlert: riskAlert,
      points: points,
      completedCount: 1,
      firstCompletedAt: now,
      lastCompletedAt: now,
    );
    _profile = current.copyWith(
      skillProgress: [...current.skillProgress, progress],
    );
    return _profile!;
  }
}
