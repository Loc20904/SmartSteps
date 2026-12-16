import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:flutter/foundation.dart';
import 'package:smartsteps/models/app_feedback.dart';
import 'package:smartsteps/services/platform_storage.dart';

class FeedbackRepository {
  const FeedbackRepository(
    this._storage, {
    this.endpoint = const String.fromEnvironment(
      'FEEDBACK_URL',
      // Public, write-only Apps Script deployment. No credentials in Flutter.
      defaultValue:
          'https://script.google.com/macros/s/AKfycbzbSg7x_Y4zCL470Icz4Hb0oyGToNxdWfOEMzI8UDwcDoogLXYrGbd7kzMD8D9CQxQG/exec',
    ),
    this.client,
  });
  final String endpoint;
  final http.Client? client;
  bool get configured {
    final uri = Uri.tryParse(endpoint);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'script.google.com' &&
        RegExp(r'^/macros/s/[\w-]+/exec$').hasMatch(uri.path);
  }

  Future<void> send(Map<String, Object> letter) async {
    if (!configured) throw StateError('Missing feedback endpoint');
    final sender = client ?? http.Client();
    try {
      // A simple POST avoids an OPTIONS preflight on the Apps Script endpoint.
      final response = await sender
          .post(
            Uri.parse(endpoint),
            headers: {'Content-Type': 'text/plain;charset=utf-8'},
            body: jsonEncode(letter),
          )
          .timeout(const Duration(seconds: 18));
      final result = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode != 200 ||
          result is! Map ||
          result['ok'] != true ||
          result['id'] != letter['id']) {
        throw const FormatException('Missing feedback receipt');
      }
    } finally {
      if (client == null) sender.close();
    }
  }

  final PlatformStorage _storage;
  static const draftKey = 'miu_feedback_draft';
  Future<void> saveDraft(Map<String, Object> data) =>
      _storage.writeString(draftKey, jsonEncode(data));
  Future<void> discardDraft() => _storage.deleteKey(draftKey);
  Future<Map<String, dynamic>?> draft() async {
    final text = await _storage.readString(draftKey);
    return text == null ? null : jsonDecode(text) as Map<String, dynamic>;
  }

  Future<List<AppFeedbackEntry>> readAppFeedbackEntries() async {
    try {
      final content = await _storage.readString('app_feedback');
      if (content == null) {
        return const [];
      }

      final json = jsonDecode(content);
      if (json is! List) {
        return const [];
      }

      return json
          .whereType<Map<String, dynamic>>()
          .map(AppFeedbackEntry.fromJson)
          .toList(growable: false);
    } catch (error, stackTrace) {
      debugPrint('SmartSteps feedback read failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return const [];
    }
  }

  Future<void> saveAppFeedback(AppFeedbackEntry feedback) async {
    final entries = await readAppFeedbackEntries();
    final updatedEntries = [...entries, feedback];
    const encoder = JsonEncoder.withIndent('  ');
    await _storage.writeString(
      'app_feedback',
      encoder.convert(
        updatedEntries.map((entry) => entry.toJson()).toList(growable: false),
      ),
    );

    final promptState = await readFeedbackPromptState();
    await _saveFeedbackPromptState(
      promptState.copyWith(
        hasSubmittedFeedback: true,
        lastFeedbackAt: feedback.submittedAt,
      ),
    );
  }

  Future<AppFeedbackPromptState> readFeedbackPromptState() async {
    try {
      final content = await _storage.readString('feedback_prompt_state');
      if (content == null) {
        return const AppFeedbackPromptState();
      }

      final json = jsonDecode(content);
      if (json is! Map<String, dynamic>) {
        return const AppFeedbackPromptState();
      }

      return AppFeedbackPromptState.fromJson(json);
    } catch (error, stackTrace) {
      debugPrint('SmartSteps feedback state read failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return const AppFeedbackPromptState();
    }
  }

  Future<void> markFirstExitObserved() async {
    final promptState = await readFeedbackPromptState();
    if (promptState.hasObservedFirstExit) {
      return;
    }

    await _saveFeedbackPromptState(
      promptState.copyWith(
        hasObservedFirstExit: true,
        firstExitAt: DateTime.now(),
      ),
    );
  }

  Future<bool> shouldPromptFeedbackAfterFirstExit() async {
    final promptState = await readFeedbackPromptState();
    return promptState.hasObservedFirstExit &&
        !promptState.hasShownFirstExitPrompt &&
        !promptState.hasSubmittedFeedback;
  }

  Future<void> markFirstExitFeedbackPromptShown() async {
    final promptState = await readFeedbackPromptState();
    await _saveFeedbackPromptState(
      promptState.copyWith(
        hasShownFirstExitPrompt: true,
        firstPromptShownAt: DateTime.now(),
      ),
    );
  }

  Future<void> _saveFeedbackPromptState(
    AppFeedbackPromptState promptState,
  ) async {
    const encoder = JsonEncoder.withIndent('  ');
    await _storage.writeString(
      'feedback_prompt_state',
      encoder.convert(promptState.toJson()),
    );
  }
}
