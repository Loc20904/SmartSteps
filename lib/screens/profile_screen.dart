import 'package:smartsteps/widgets/tab_columns.dart';
import 'profile/mascot_card.dart';
import 'package:flutter/material.dart';

import '../models/child_profile.dart';
import '../models/lesson_journey.dart';
import 'profile/collection.dart';
import '../services/local_profile_storage.dart';
import '../services/app_audio_controller.dart';
import 'settings_sheet.dart';
import 'app_feedback_dialog.dart';
import '../theme/duo_theme.dart';
import 'profile/profile_editor.dart';
import 'profile/profile_info_section.dart';
import 'profile/profile_summary.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.profileStorage,
    required this.profile,
    required this.journey,
    required this.onChanged,
    required this.onRefresh,
    required this.onProfileCleared,
  });

  final ChildProfile? profile;
  final LessonJourney journey;
  final ValueChanged<ChildProfile> onChanged;
  final Future<void> Function() onRefresh;
  final LocalProfileStorage profileStorage;
  final void Function(BuildContext context) onProfileCleared;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;
  Future<void> _edit() async {
    final profile = widget.profile;
    if (profile == null || _busy) return;
    final edit = await showDialog<ProfileEdit>(
      context: context,
      builder: (_) => ProfileEditor(profile: profile),
    );
    if (edit == null || !mounted) return;
    await _change(
      (latest) =>
          latest.copyWith(childName: edit.name, avatarStoragePath: edit.avatar),
    );
  }

  Future<void> _change(
    ChildProfile Function(ChildProfile) change, {
    bool outfit = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final latest = await widget.profileStorage.readProfile();
      if (latest == null) throw StateError('Missing profile');
      final updated = change(latest);
      if (identical(updated, latest)) {
        if (mounted) _notice('Chưa đủ xu để đổi món này.');
        return;
      }
      await widget.profileStorage.saveProfile(updated);
      if (!mounted) return;
      widget.onChanged(updated);
      _notice(
        outfit
            ? updated.equipped.isEmpty
                  ? 'Miu đã tháo phụ kiện.'
                  : 'Miu đã thay phụ kiện!'
            : 'Đã lưu hồ sơ của bé.',
      );
    } catch (_) {
      if (mounted) _notice('Chưa lưu được hồ sơ. Hãy thử lại nhé.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _notice(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final settings = SmartStepsAudioScope.maybeOf(context)?.settings;
    return ColoredBox(
      key: const ValueKey('profile-screen'),
      color: DuoColors.background,
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: widget.onRefresh,
          child: ListView(
            key: const ValueKey('basic-info-page'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 26),
            children: [
              TabColumns(
                leading: [
                  ChildSummaryCard(
                    profile: profile,
                    onEdit: _busy ? null : _edit,
                  ),
                  const SizedBox(height: 16),
                  if (settings != null) ...[
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: DuoColors.textPrimary,
                        minimumSize: const Size.fromHeight(50),
                        side: const BorderSide(color: Color(0xffcdc3e3)),
                      ),
                      onPressed: () => showSettingsSheet(context, settings),
                      icon: const Icon(Icons.settings_rounded),
                      label: const Text('Cài đặt'),
                    ),
                    const SizedBox(height: 14),
                  ],
                  const MailboxButton('profile'),
                  const SizedBox(height: 14),
                  if (profile != null) ...[
                    MascotCard(
                      profile: profile,
                      onEquip: _busy
                          ? null
                          : (key) => _change(
                              (latest) => latest.equip(key),
                              outfit: true,
                            ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
                details: [
                  ProfileInfoSection(
                    title: 'Hồ sơ của bé',
                    icon: Icons.face_rounded,
                    rows: [
                      ProfileInfoRowData(
                        'Độ tuổi',
                        profile?.displayAge ?? 'Chưa cập nhật',
                      ),
                      ProfileInfoRowData(
                        'Giới tính',
                        profileValue(profile?.gender, 'Chưa cập nhật'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  LearningGoalsSection(profile: profile),
                  if (profile != null) ...[
                    const SizedBox(height: 14),
                    CollectionCard(journey: widget.journey),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        color: DuoColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Hồ sơ và tiến độ chỉ lưu trên thiết bị này. Xóa dữ liệu trình duyệt sẽ làm mất tiến độ.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _busy ? null : _handleClearProfile,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Xóa hồ sơ'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xffab2735),
                      minimumSize: const Size(48, 48),
                    ),
                  ),
                ],
              ),
              const _Credits(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleClearProfile() async {
    final shouldClearProfile = await _showClearProfileConfirmation(context);
    if (shouldClearProfile != true || !mounted) {
      return;
    }

    await widget.profileStorage.clearProfile();
    if (!mounted) {
      return;
    }

    widget.onProfileCleared(context);
  }
}

class _Credits extends StatelessWidget {
  const _Credits();

  static const _contributors = [
    'Trương Tâm Như',
    'Vương Thuỳ Dung',
    'Từ Phương Huyền',
    'Bùi Nam Quốc Khánh',
    'Nguyễn Minh Tuấn',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Column(
          children: [
            const Divider(height: 40, color: DuoColors.lockedGray),
            const Icon(Icons.pets_rounded, color: DuoColors.darkYellow),
            const SizedBox(height: 6),
            Text('Loc20904', style: theme.titleMedium),
            const SizedBox(height: 12),
            Text('Đồng phát triển', style: theme.labelLarge),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (context, box) => Wrap(
                alignment: WrapAlignment.center,
                spacing: 20,
                runSpacing: 5,
                children: [
                  for (final name in _contributors)
                    SizedBox(
                      width: box.maxWidth < 600 ? box.maxWidth : null,
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: theme.bodyMedium?.copyWith(
                          color: DuoColors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool?> _showClearProfileConfirmation(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Xóa hồ sơ trên thiết bị này?'),
        content: const Text(
          'Ứng dụng sẽ xóa hồ sơ và tiến độ đã lưu trên thiết bị này.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa hồ sơ'),
          ),
        ],
      );
    },
  );
}
