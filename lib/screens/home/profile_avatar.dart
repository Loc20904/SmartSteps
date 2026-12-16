import 'package:flutter/material.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/lesson_assets.dart';
import 'package:smartsteps/services/registration_avatar_service.dart';

String catalogChildName(ChildProfile? profile) {
  final name = profile?.childName.trim();
  if (name == null || name.isEmpty) {
    return 'Bé SmartSteps';
  }

  return name;
}

class KidProfileAvatar extends StatelessWidget {
  const KidProfileAvatar({super.key, required this.size, this.profile});

  final double size;
  final ChildProfile? profile;

  @override
  Widget build(BuildContext context) {
    final avatar = RegistrationAvatarService.findByStoragePath(
      profile?.avatarStoragePath,
    );

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E785000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: ColoredBox(
          color: avatar?.color ?? const Color(0xFFBFE9FF),
          child: avatar == null
              ? Image.asset(
                  LessonAssets.kid,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.35),
                )
              : _RegistrationAvatarImage(avatar: avatar),
        ),
      ),
    );
  }
}

class _RegistrationAvatarImage extends StatelessWidget {
  const _RegistrationAvatarImage({required this.avatar});

  final RegistrationAvatar avatar;

  @override
  Widget build(BuildContext context) {
    return Image.asset(avatar.assetPath, fit: BoxFit.cover);
  }
}
