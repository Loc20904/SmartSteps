import 'package:flutter/material.dart';
import '../../models/miu_letter.dart';

class LetterForm extends StatelessWidget {
  const LetterForm({
    super.key,
    required this.letter,
    required this.includeDevice,
    required this.changed,
    required this.onDevice,
  });
  final MiuLetter letter;
  final bool includeDevice;
  final VoidCallback changed;
  final ValueChanged<bool> onDevice;

  void _choose(String key, Object value) {
    letter.answers[key] = value;
    changed();
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 6),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
  );
  Widget _options(String key, List<String> values) => Wrap(
    spacing: 6,
    children: [
      for (final value in values)
        ChoiceChip(
          label: Text(value),
          selected: letter.answers[key] == value,
          onSelected: (_) => _choose(key, value),
        ),
    ],
  );
  Widget _stars(String key) => Row(
    children: [
      for (var i = 1; i <= 5; i++)
        Expanded(
          child: IconButton(
            tooltip: '$i sao',
            onPressed: () => _choose(key, i),
            icon: AnimatedScale(
              duration: const Duration(milliseconds: 150),
              scale: letter.answers[key] == i ? 1.15 : 1,
              child: Icon(
                i <= ((letter.answers[key] as int?) ?? 0)
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: const Color(0xffbe7400),
                size: 30,
              ),
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (letter.kind == LetterKind.rating) ...[
        _label('Bố mẹ thấy ứng dụng dễ dùng không?'),
        _stars('ease'),
        _label('Bé có hào hứng khi học không?'),
        _stars('joy'),
        for (final q in MiuLetter.questions.entries) ...[
          _label(q.value.$1),
          _options(q.key, q.value.$2),
        ],
      ],
      if (letter.kind.topics.isNotEmpty) ...[
        _label(
          letter.kind == LetterKind.bug
              ? 'Bố mẹ gặp vấn đề gì?'
              : 'Bố mẹ muốn thêm hoặc cải thiện điều gì?',
        ),
        _options('topic', letter.kind.topics),
      ],
      if (letter.kind == LetterKind.bug) ...[
        const SizedBox(height: 12),
        TextFormField(
          initialValue: letter.area,
          maxLength: 80,
          onChanged: (value) => letter.area = value,
          decoration: const InputDecoration(
            labelText: 'Màn hình hoặc bài học (tùy chọn)',
            border: OutlineInputBorder(),
          ),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Gửi thông tin kỹ thuật'),
          subtitle: const Text(
            'Phiên bản, hệ điều hành, trình duyệt và kích thước cửa sổ',
          ),
          value: includeDevice,
          onChanged: (value) => onDevice(value == true),
        ),
      ],
      if (letter.kind == LetterKind.story)
        _label('Bé đã áp dụng bài học vào cuộc sống như thế nào?'),
      const SizedBox(height: 14),
      TextFormField(
        initialValue: letter.note,
        minLines: 3,
        maxLines: 6,
        maxLength: 1000,
        decoration: InputDecoration(
          labelText: letter.needsNote
              ? 'Nội dung (bắt buộc)'
              : 'Góp ý thêm (tùy chọn)',
          border: const OutlineInputBorder(),
        ),
        onChanged: (value) {
          letter.note = value;
          changed();
        },
      ),
    ],
  );
}
