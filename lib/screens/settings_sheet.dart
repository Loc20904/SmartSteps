import 'package:flutter/material.dart';
import 'app_feedback_dialog.dart';

import '../models/guide.dart';
import '../services/app_settings.dart';
import '../services/app_audio_controller.dart';
import '../theme/duo_theme.dart';
import '../widgets/duo_components.dart';

Future<void> showSettingsSheet(
  BuildContext context,
  AppSettings settings,
) => showModalBottomSheet<void>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: DuoColors.background,
  constraints: const BoxConstraints(maxWidth: 540),
  builder: (context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Cài đặt',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DuoCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Column(
                children: [
                  _VolumeRow(
                    icon: Icons.music_note_rounded,
                    label: 'Nhạc nền',
                    value: settings.music,
                    onChanged: (value) => settings.update(music: value),
                  ),
                  const Divider(height: 1),
                  _VolumeRow(
                    icon: Icons.volume_up_rounded,
                    label: 'Âm thanh hiệu ứng',
                    value: settings.effects,
                    onChanged: (value) {
                      settings.update(effects: value);
                      if (value.enabled) {
                        SmartStepsAudioScope.maybeOf(context)?.playButtonTap();
                      }
                    },
                  ),
                  const Divider(height: 1),
                  _VolumeRow(
                    icon: Icons.videocam_rounded,
                    label: 'Video bài học',
                    value: settings.video,
                    onChanged: (value) => settings.update(video: value),
                  ),
                  const Divider(height: 1),
                  _VolumeRow(
                    icon: Icons.record_voice_over_rounded,
                    label: 'Giọng Miu và bài học',
                    value: settings.voice,
                    onChanged: (value) => settings.update(voice: value),
                  ),
                  const _GuideCredit(),
                  const Divider(height: 1),
                  _SettingSwitch(
                    icon: Icons.motion_photos_off_rounded,
                    label: 'Giảm chuyển động',
                    description: 'Giảm hiệu ứng của linh vật và các nút.',
                    value: settings.reduceMotion,
                    onChanged: (value) => settings.update(reduceMotion: value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              settings.storageError
                  ? 'Chưa lưu được cài đặt. Thay đổi chỉ áp dụng trong lần mở này.'
                  : 'Cài đặt tự lưu trên thiết bị này.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: settings.storageError
                    ? const Color(0xffab2735)
                    : DuoColors.textSecondary,
              ),
            ),
            TextButton.icon(
              onPressed: () => openMailbox(context, 'settings'),
              icon: const Icon(Icons.mark_email_unread_outlined),
              label: const Text('Hộp thư của Miu'),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xff4b368b),
              ),
              onPressed: settings.isDefault && !settings.storageError
                  ? null
                  : settings.reset,
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Khôi phục cài đặt mặc định'),
            ),
            const SizedBox(height: 6),
            DuoPrimaryButton(
              label: 'Xong',
              icon: Icons.check_rounded,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    ),
  ),
);

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.icon,
    required this.label,
    required this.description,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String label, description;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    activeTrackColor: const Color(0xff08765b),
    activeThumbColor: Colors.white,
    secondary: Icon(icon, color: const Color(0xff4b368b)),
    title: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
    ),
    subtitle: Text(
      description,
      style: const TextStyle(color: DuoColors.textSecondary, fontSize: 14),
    ),
    value: value,
    onChanged: onChanged,
  );
}

class _VolumeRow extends StatelessWidget {
  const _VolumeRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String label;
  final VolumeLevel value;
  final ValueChanged<VolumeLevel> onChanged;

  static const _labels = {
    VolumeLevel.muted: 'Tắt',
    VolumeLevel.low: 'Nhỏ',
    VolumeLevel.medium: 'Vừa',
    VolumeLevel.high: 'Lớn',
  };

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xff4b368b)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xffedf2f5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                for (final level in VolumeLevel.values)
                  Expanded(
                    child: Semantics(
                      selected: value == level,
                      inMutuallyExclusiveGroup: true,
                      label: label,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: value == level
                              ? const Color(0xff08765b)
                              : Colors.transparent,
                          foregroundColor: value == level
                              ? Colors.white
                              : DuoColors.textPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        onPressed: () => onChanged(level),
                        child: Text(_labels[level]!),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _GuideCredit extends StatelessWidget {
  const _GuideCredit();
  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextButton.icon(
        onPressed: SmartStepsAudioScope.voiceVolume(context) > 0
            ? () => SmartStepsAudioScope.maybeOf(context)?.miu.say(Guide.hello)
            : null,
        icon: const Icon(Icons.volume_up_rounded, size: 18),
        label: const Text('Nghe thử Miu · Trúc Ly · VieNeu'),
      ),
      const Text(
        'Bài học · Nguyệt Nga Podcast · Vbee.vn',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12),
      ),
    ],
  );
}
