import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:smartsteps/data/feedback_repository.dart';
import 'package:smartsteps/models/skill_progress_update.dart';

import '../models/child_profile.dart';
import 'platform_storage.dart';

class LocalProfileStorage {
  const LocalProfileStorage({Directory? directoryOverride})
    : _directoryOverride = directoryOverride;

  final Directory? _directoryOverride;

  PlatformStorage get _storage => createPlatformStorage(_directoryOverride);

  Future<bool> hasProfile() async {
    final profile = await readProfile();
    return profile != null;
  }

  Future<ChildProfile?> readProfile() async {
    try {
      final content = await _storage.readString('child_profile');
      if (content == null) {
        return null;
      }

      final json = jsonDecode(content);
      if (json is! Map<String, dynamic>) {
        return null;
      }

      return ChildProfile.fromJson(json);
    } catch (error, stackTrace) {
      debugPrint('SmartSteps profile read failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return null;
    }
  }

  Future<void> saveProfile(ChildProfile profile) async {
    const encoder = JsonEncoder.withIndent('  ');
    await _storage.writeString(
      'child_profile',
      encoder.convert(profile.toJson()),
    );
  }

  Future<void> clearProfile() async {
    await _storage.deleteKey('child_profile');
    await feedback.discardDraft();
  }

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
    final currentProfile = await readProfile();
    if (currentProfile == null) {
      throw const ProfileStorageException(
        'Cần hoàn tất khảo sát ban đầu trước khi lưu tiến độ.',
      );
    }

    final updatedProfile = withLessonCompletion(
      currentProfile,
      now: DateTime.now(),
      situationId: situationId,
      islandId: islandId,
      islandName: islandName,
      lessonTitle: lessonTitle,
      skillName: skillName,
      skillDescription: skillDescription,
      practicePrompt: practicePrompt,
      riskAlert: riskAlert,
      points: points,
    );
    await saveProfile(updatedProfile);
    return updatedProfile;
  }

  FeedbackRepository get feedback => FeedbackRepository(_storage);

  Future<void> markFirstExitObserved() => feedback.markFirstExitObserved();
  Future<bool> shouldPromptFeedbackAfterFirstExit() =>
      feedback.shouldPromptFeedbackAfterFirstExit();
  Future<void> markFirstExitFeedbackPromptShown() =>
      feedback.markFirstExitFeedbackPromptShown();
}

class ProfileStorageException implements Exception {
  const ProfileStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}
