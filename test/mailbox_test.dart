import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smartsteps/data/feedback_repository.dart';
import 'package:smartsteps/models/miu_letter.dart';
import 'package:smartsteps/screens/app_feedback_dialog.dart';
import 'package:smartsteps/services/platform_storage.dart';

class _Disk implements PlatformStorage {
  final values = <String, String>{
    'child_profile': 'private',
    'app_feedback': 'old',
  };
  @override
  Future<void> deleteKey(String key) async {
    values.remove(key);
  }

  @override
  Future<bool> hasKey(String key) async => values.containsKey(key);
  @override
  Future<String?> readString(String key) async => values[key];
  @override
  Future<void> writeString(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  const url = 'https://script.google.com/macros/s/TEST/exec';
  test('Ratings start empty and retries keep only the same letter id', () {
    final rating = MiuLetter(LetterKind.rating, 'profile');
    expect(rating.ready, isFalse);
    rating.answers.addAll({
      'ease': 2,
      'joy': 5,
      'fit': 'Dễ quá',
      'solo': 'Tự chơi',
      'recall': 'Chưa rõ',
    });
    final first = rating.payload(device: {'os': 'x'});
    expect(first.containsKey('device'), isFalse);
    final restored = MiuLetter.restore(jsonDecode(jsonEncode(first)));
    expect(restored.payload(), first);
    restored.note = 'Khác';
    expect(restored.payload()['id'], isNot(first['id']));
  });
  test(
    'Technical details require opt in and failed receipts never count',
    () async {
      final item = MiuLetter(LetterKind.bug, 'family')..note = 'Chậm';
      item.answers['topic'] = 'Video';
      expect(item.payload().containsKey('device'), false);
      final data = item.payload(device: {'browser': 'Safari'});
      expect(data['device'], {'browser': 'Safari'});
      for (final response in [
        '{"ok":true,"id":"wrong"}',
        '{"ok":false}',
        '<html>',
      ]) {
        final repo = FeedbackRepository(
          _Disk(),
          endpoint: url,
          client: MockClient((_) async => http.Response(response, 200)),
        );
        await expectLater(repo.send(data), throwsFormatException);
      }
    },
  );

  testWidgets(
    'Mobile form saves a failed draft and retries from laptop without including old data',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 720);
      addTearDown(tester.view.reset);
      final disk = _Disk();
      final receipts = <String>[];
      final repo = FeedbackRepository(
        disk,
        endpoint: url,
        client: MockClient((req) async {
          final data = jsonDecode(utf8.decode(req.bodyBytes));
          expect(data.keys, unorderedEquals(['kind', 'source', 'id', 'note']));
          expect(data['note'], 'Bé nhớ bài');
          receipts.add(data['id']);
          return http.Response(
            jsonEncode({'id': data['id'], 'ok': receipts.length > 1}),
            200,
          );
        }),
      );
      Future<void> open() async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AppFeedbackDialog(repository: repo, source: 'profile'),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }

      Future<void> tap(String label) async {
        final f = find.text(label);
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump();
      }

      await open();
      await tap('Chia sẻ câu chuyện');
      await tester.enterText(find.byType(TextFormField), 'Bé nhớ bài');
      await tester.pump();
      await tap('Gửi góp ý');
      expect(find.text('Gửi lại'), findsOneWidget);
      expect(await repo.draft(), isNotNull);
      await tester.pumpWidget(const SizedBox());
      tester.view.physicalSize = const Size(1366, 768);
      await open();
      expect(receipts.length, 1);
      await tap('Gửi lại');
      expect(receipts.last, receipts.first);
      expect(find.text('Miu cảm ơn bố mẹ!'), findsOneWidget);
      expect(disk.values, {'child_profile': 'private', 'app_feedback': 'old'});
      await tester.pumpWidget(const SizedBox());
    },
  );
}
