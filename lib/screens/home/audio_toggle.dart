import 'package:flutter/material.dart';
import 'package:smartsteps/services/app_audio_controller.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import '../settings_sheet.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class AudioToggleCluster extends StatelessWidget {
  const AudioToggleCluster({super.key, required this.controller});

  final SmartStepsAudioController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _AudioToggleButton(
              tooltip: controller.isMusicEnabled
                  ? 'Tắt nhạc nền'
                  : 'Bật nhạc nền',
              icon: controller.isMusicEnabled
                  ? Icons.music_note_rounded
                  : Icons.music_off_rounded,
              isEnabled: controller.isMusicEnabled,
              playPressSound: controller.isSfxEnabled,
              onPressed: controller.settings.toggleMusic,
            ),
            const SizedBox(width: 8),
            _AudioToggleButton(
              tooltip: 'Cài đặt',
              icon: Icons.settings_rounded,
              isEnabled: true,
              playPressSound: controller.isSfxEnabled,
              onPressed: () => showSettingsSheet(context, controller.settings),
            ),
          ],
        );
      },
    );
  }
}

class _AudioToggleButton extends StatelessWidget {
  const _AudioToggleButton({
    required this.tooltip,
    required this.icon,
    required this.isEnabled,
    required this.playPressSound,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final bool isEnabled;
  final bool playPressSound;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final background = isEnabled ? Colors.white : DuoColors.softYellow;
    final foreground = isEnabled
        ? DuoColors.textPrimary
        : DuoColors.textSecondary;

    return Tooltip(
      message: tooltip,
      child: SmartStepsPressEffect(
        playSound: playPressSound,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size(44, 44),
            fixedSize: const Size(44, 44),
            padding: EdgeInsets.zero,
            elevation: 0,
            backgroundColor: background,
            foregroundColor: foreground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(
                color: isEnabled ? DuoColors.primaryYellow : DuoColors.border,
                width: 2,
              ),
            ),
          ),
          child: Icon(icon, size: 23),
        ),
      ),
    );
  }
}
