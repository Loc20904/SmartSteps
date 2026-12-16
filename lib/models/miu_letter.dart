import 'dart:math';
import 'dart:convert';

enum LetterKind {
  rating('Đánh giá trải nghiệm'),
  idea('Đề xuất ý tưởng'),
  bug('Báo lỗi ứng dụng'),
  story('Chia sẻ câu chuyện');

  const LetterKind(this.title);
  final String title;
  List<String> get topics => switch (this) {
    bug => const [
      "Video",
      "Âm thanh",
      "Chậm, giật lag",
      "Giao diện",
      "Mini game",
      "Tiến trình",
      "Lỗi khác",
    ],
    idea => const [
      "Bài học mới",
      "Mini game mới",
      "Trang phục Miu",
      "Giọng đọc",
      "Độ khó",
      "Chủ đề an toàn",
      "Ý tưởng khác",
    ],
    _ => const [],
  };
}

class MiuLetter {
  MiuLetter(this.kind, this.source);
  final LetterKind kind;
  final String source;
  static const questions = {
    'fit': ('Nội dung có vừa sức với bé?', ['Dễ quá', 'Vừa sức', 'Khó quá']),
    'solo': ('Bé có tự chơi được không?', ['Tự chơi', 'Cần giúp', 'Chưa rõ']),
    'recall': ('Bé có nhớ kỹ năng đã học?', ['Có', 'Chưa', 'Chưa rõ']),
  };
  final answers = <String, Object>{};
  String note = '', area = '';
  String? _lastContent;
  String? _id;

  bool get needsNote =>
      kind == LetterKind.story ||
      kind == LetterKind.bug ||
      answers['topic'] == 'Ý tưởng khác';
  bool get ready =>
      (!needsNote || note.trim().isNotEmpty) &&
      switch (kind) {
        LetterKind.rating => [
          'ease',
          'joy',
          ...questions.keys,
        ].every(answers.containsKey),
        LetterKind.story => true,
        _ => kind.topics.contains(answers['topic']),
      };

  Map<String, Object> payload({Map<String, String>? device}) {
    if (!ready) throw StateError('Incomplete feedback');
    final body = <String, Object>{
      'kind': kind.name,
      'source': source,
      'note': note.trim(),
      ...answers,
      if (kind == LetterKind.bug) 'area': area.trim(),
      if (kind == LetterKind.bug && device != null) 'device': device,
    };
    final content = jsonEncode(body);
    if (_lastContent != content) {
      final random = Random.secure();
      _id = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      _lastContent = content;
    }
    return {'id': _id!, ...body};
  }

  factory MiuLetter.restore(Map<String, dynamic> data) {
    final letter = MiuLetter(
      LetterKind.values.byName(data['kind']),
      data['source'],
    );
    letter.note = data['note'];
    letter.area = data['area'] ?? '';
    for (final key in ['ease', 'joy', ...questions.keys, 'topic']) {
      if (data[key] != null) letter.answers[key] = data[key];
    }
    letter._id = data['id'] as String;
    letter._lastContent = jsonEncode({...data}..remove('id'));
    return letter;
  }
}
