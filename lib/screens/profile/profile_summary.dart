import 'package:flutter/material.dart';

import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/services/registration_avatar_service.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/widgets/duo_components.dart';

import 'package:smartsteps/widgets/tab_banner.dart';

class ChildSummaryCard extends StatelessWidget {
  const ChildSummaryCard({
    super.key,
    required this.profile,
    required this.onEdit,
  });
  final ChildProfile? profile;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) => TabBanner(
    colors: const [Color(0xff392975), Color(0xff7442ac)],
    art: CircleAvatar(
      backgroundColor: Colors.white,
      child: ClipOval(
        child: SizedBox.square(
          dimension: 72,
          child: _ProfileAvatar(profile: profile),
        ),
      ),
    ),
    title: profileDisplayName(profile),
    subtitle:
        '${profile?.completedLessonCount ?? 0} màn đã qua\n${profile?.totalSkillPoints ?? 0} điểm kỹ năng',
    action: profile == null
        ? null
        : DuoPrimaryButton(
            label: 'Đổi tên và ảnh',
            icon: Icons.edit_rounded,
            onPressed: onEdit,
          ),
  );
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.profile});

  final ChildProfile? profile;

  @override
  Widget build(BuildContext context) {
    final avatar = RegistrationAvatarService.findByStoragePath(
      profile?.avatarStoragePath,
    );
    if (avatar == null) {
      return const ColoredBox(
        color: Colors.white,
        child: Icon(
          Icons.child_care_rounded,
          color: DuoColors.darkYellow,
          size: 44,
        ),
      );
    }

    return Image.asset(
      avatar.assetPath,
      key: const ValueKey('profile-avatar-image'),
      fit: BoxFit.cover,
    );
  }
}

class LearningGoalsSection extends StatelessWidget {
  const LearningGoalsSection({super.key, required this.profile});

  final ChildProfile? profile;

  @override
  Widget build(BuildContext context) {
    final goals = profile?.learningGoals ?? const <String>[];

    return DuoCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      borderColor: DuoColors.border.withValues(alpha: 0.72),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.flag_rounded,
                color: DuoColors.darkYellow,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Mục tiêu học đã chọn',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (goals.isEmpty)
            const _EmptyProfileNotice()
          else
            for (final goal in goals) ...[
              _GoalChip(label: goal),
              if (goal != goals.last) const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _EmptyProfileNotice extends StatelessWidget {
  const _EmptyProfileNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DuoColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DuoColors.border),
      ),
      child: Text(
        'Bé chưa chọn mục tiêu học.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

class _GoalChip extends StatelessWidget {
  const _GoalChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 38),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: DuoColors.softYellow,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: DuoColors.success,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: DuoColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String profileDisplayName(ChildProfile? profile) {
  return profileValue(profile?.childName, 'Chưa có tên bé');
}

String profileValue(String? value, String fallback) {
  final text = value?.trim();
  if (text == null || text.isEmpty) {
    return fallback;
  }

  return text;
}
