import 'package:flutter/material.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/services/registration_avatar_service.dart';

typedef ProfileEdit = ({String name, String? avatar});

class ProfileEditor extends StatefulWidget {
  const ProfileEditor({super.key, required this.profile});
  final ChildProfile profile;
  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  late String name = widget.profile.childName;
  late String? avatar = widget.profile.avatarStoragePath;
  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    title: const Text('Đổi tên và ảnh'),
    content: SizedBox(
      width: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            initialValue: name,
            decoration: const InputDecoration(
              labelText: 'Tên của bé',
              helperText: 'Ít nhất 2 ký tự',
            ),
            onChanged: (value) => setState(() => name = value),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in RegistrationAvatarService.registrationAvatars)
                Semantics(
                  selected: item.storagePath == avatar,
                  child: IconButton(
                    tooltip: item.label,
                    style: IconButton.styleFrom(
                      backgroundColor: item.color,
                      side: BorderSide(
                        color: item.storagePath == avatar
                            ? const Color(0xff5824ac)
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    icon: ClipOval(
                      child: Image.asset(item.assetPath, width: 48, height: 48),
                    ),
                    onPressed: () => setState(() => avatar = item.storagePath),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        style: TextButton.styleFrom(foregroundColor: const Color(0xff482779)),
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xff482779),
          foregroundColor: Colors.white,
        ),
        onPressed: name.trim().characters.length < 2
            ? null
            : () => Navigator.pop(context, (name: name.trim(), avatar: avatar)),
        child: const Text('Lưu'),
      ),
    ],
  );
}
