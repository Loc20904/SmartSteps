import 'package:flutter/material.dart';
import '../data/feedback_repository.dart';
import '../models/guide.dart';
import '../models/lesson_assets.dart';
import '../models/miu_letter.dart';
import '../services/app_audio_controller.dart';
import '../services/feedback_device.dart';
import '../services/local_profile_storage.dart';
import '../widgets/dressed_mascot.dart';
import '../widgets/game_feedback.dart';
import '../widgets/idle_motion.dart';
import 'feedback/letter_form.dart';

Future<void> openMailbox(BuildContext context, String source) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AppFeedbackDialog(
        repository: const LocalProfileStorage().feedback,
        source: source,
      ),
    );

class MailboxButton extends StatelessWidget {
  const MailboxButton(this.source, {super.key});
  final String source;
  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
    onPressed: () => openMailbox(context, source),
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    icon: const Icon(Icons.mark_email_unread_outlined),
    label: const Text('Hộp thư của Miu'),
  );
}

class AppFeedbackDialog extends StatefulWidget {
  const AppFeedbackDialog({
    super.key,
    required this.repository,
    required this.source,
  });
  final FeedbackRepository repository;
  final String source;
  @override
  State<AppFeedbackDialog> createState() => _MailboxState();
}

class _MailboxState extends State<AppFeedbackDialog> {
  MiuLetter? letter;
  bool sending = false, success = false, includeDevice = false, loading = true;
  String? warning;
  Map<String, String>? originalDevice;
  static const styles = {
    LetterKind.rating: (Icons.star_rounded, Color(0xffffe494)),
    LetterKind.idea: (Icons.lightbulb_rounded, Color(0xffa6efdc)),
    LetterKind.bug: (Icons.bug_report_rounded, Color(0xffc9dfff)),
    LetterKind.story: (Icons.favorite_rounded, Color(0xffffcedc)),
  };
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final draft = await widget.repository.draft();
      if (draft != null) {
        letter = MiuLetter.restore(draft);
        originalDevice = (draft['device'] as Map?)?.cast<String, String>();
        includeDevice = originalDevice != null;
        warning = 'Thư chưa được xác nhận. Bố mẹ có thể sửa hoặc gửi lại.';
      }
    } catch (_) {
      warning = 'Không đọc được thư nháp trên thiết bị.';
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _submit() async {
    if (sending || !letter!.ready) return;
    FocusScope.of(context).unfocus();
    final size = MediaQuery.sizeOf(context);
    final data = letter!.payload(
      device: !includeDevice
          ? null
          : originalDevice ??
                {
                  'version': const String.fromEnvironment(
                    'APP_VERSION',
                    defaultValue: '1.0.0+1',
                  ),
                  'os': Theme.of(context).platform.name,
                  'browser': browserFamily(),
                  'size': '${size.width.round()}×${size.height.round()}',
                },
    );
    setState(() {
      sending = true;
      warning = null;
    });
    try {
      await widget.repository.send(data);
    } catch (_) {
      var message = widget.repository.configured
          ? 'Chưa nhận được xác nhận. Vui lòng thử lại.'
          : 'Hộp thư chưa kết nối Google Sheets.';
      try {
        await widget.repository.saveDraft(data);
        message += ' Đã lưu nháp trên thiết bị.';
      } catch (_) {
        message += ' Không lưu được nháp. Hãy giữ cửa sổ này mở.';
      }
      if (mounted) {
        setState(() {
          sending = false;
          warning = message;
        });
      }
      return;
    }
    try {
      await widget.repository.discardDraft();
    } catch (_) {
      warning = 'Đã gửi nhưng chưa xóa được bản nháp trên thiết bị.';
    }
    if (!mounted) return;
    setState(() {
      sending = false;
      success = true;
    });
    final audio = SmartStepsAudioScope.maybeOf(context);
    audio?.playSuccess();
    audio?.miu.say(Guide.great);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) audio?.miu.visible(Guide.great);
    });
  }

  Future<void> _back() async {
    if (sending) return;
    if (letter == null || success) {
      Navigator.pop(context);
      return;
    }
    if (warning != null) {
      try {
        await widget.repository.discardDraft();
      } catch (_) {
        if (mounted) setState(() => warning = 'Không xóa được thư nháp.');
        return;
      }
    }
    if (mounted) {
      setState(() {
        letter = null;
        warning = null;
        includeDevice = false;
        originalDevice = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = letter;
    final mascot = success
        ? LessonAssets.mascotSinging
        : sending
        ? LessonAssets.mascotSpeaking
        : warning != null
        ? LessonAssets.mascotSad
        : item == null
        ? LessonAssets.mascotHappyWave
        : LessonAssets.mascotConfident;
    return PopScope(
      canPop: !sending,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        clipBehavior: Clip.antiAlias,
        backgroundColor: Colors.white,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Stack(
            children: [
              SingleChildScrollView(
                key: ValueKey(success ? 'sent' : item?.kind.name ?? 'menu'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: const Color(0xffe5f5ff),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              tooltip: 'Đóng',
                              onPressed: sending
                                  ? null
                                  : () => Navigator.pop(context),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ),
                          IdleMotion(
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 240),
                                  child: MascotImage(
                                    mascot,
                                    key: ValueKey(mascot),
                                    height: item == null || success ? 104 : 68,
                                    width: 116,
                                  ),
                                ),
                                Icon(
                                  success
                                      ? Icons.favorite_rounded
                                      : sending
                                      ? Icons.send_rounded
                                      : Icons.mark_email_unread_rounded,
                                  color: success
                                      ? Colors.pink
                                      : const Color(0xff30579c),
                                  size: 32,
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              success
                                  ? 'Miu cảm ơn bố mẹ!'
                                  : item?.kind.title ?? 'Hộp thư của Miu',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (loading)
                            const LinearProgressIndicator()
                          else if (success) ...[
                            const Text(
                              'Thư đã đến nhóm SmartSteps.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _back,
                              child: const Text('Hoàn tất'),
                            ),
                          ] else if (item == null) ...[
                            const Text(
                              'Dành cho bố mẹ',
                              textAlign: TextAlign.center,
                            ),
                            for (final entry in styles.entries)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  tileColor: entry.value.$2.withValues(
                                    alpha: .35,
                                  ),
                                  leading: CircleAvatar(
                                    backgroundColor: entry.value.$2,
                                    child: Icon(
                                      entry.value.$1,
                                      color: const Color(0xff193958),
                                    ),
                                  ),
                                  title: Text(
                                    entry.key.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  onTap: () => setState(() {
                                    letter = MiuLetter(
                                      entry.key,
                                      widget.source,
                                    );
                                    warning = null;
                                  }),
                                ),
                              ),
                          ] else ...[
                            IgnorePointer(
                              ignoring: sending,
                              child: LetterForm(
                                letter: item,
                                includeDevice: includeDevice,
                                changed: () => setState(() {}),
                                onDevice: (v) => setState(() {
                                  includeDevice = v;
                                  originalDevice = null;
                                }),
                              ),
                            ),
                            const Text(
                              'Chỉ nội dung thư và mục đã chọn được gửi tới Google Sheets của SmartSteps. Không ghi tên hay thông tin riêng của bé. Nếu gửi lỗi, thư nháp được giữ trên máy.',
                              style: TextStyle(fontSize: 13),
                            ),
                            const SizedBox(height: 12),
                            if (!widget.repository.configured)
                              const Text(
                                'Chưa kết nối Google Sheets. Hiện chỉ có thể lưu nháp.',
                              ),
                            FilledButton.icon(
                              onPressed: sending || !item.ready
                                  ? null
                                  : _submit,
                              icon: sending
                                  ? const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded),
                              label: Text(
                                sending
                                    ? 'Đang gửi…'
                                    : !widget.repository.configured
                                    ? 'Lưu nháp'
                                    : warning != null
                                    ? 'Gửi lại'
                                    : 'Gửi góp ý',
                              ),
                            ),
                            TextButton(
                              onPressed: sending ? null : _back,
                              child: Text(
                                warning == null
                                    ? 'Quay lại'
                                    : 'Xóa nháp và quay lại',
                              ),
                            ),
                          ],
                          if (warning != null)
                            Text(
                              warning!,
                              semanticsLabel: warning,
                              style: const TextStyle(color: Color(0xff943321)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (success)
                const Positioned.fill(
                  child: IgnorePointer(child: ConfettiShower()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
