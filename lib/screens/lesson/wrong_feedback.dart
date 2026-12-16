import 'package:flutter/material.dart';
import 'package:smartsteps/screens/lesson/reward_effects.dart';
import 'package:smartsteps/screens/lesson/wrong_feedback_card.dart';
import 'package:smartsteps/widgets/mascot_portal.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class WrongFeedbackOverlay extends StatelessWidget {
  const WrongFeedbackOverlay({
    super.key,
    required this.hint,
    required this.body,
    required this.actionLabel,
    required this.onAction,
    required this.onClose,
  });
  final String? hint;
  final String body, actionLabel;
  final VoidCallback onAction, onClose;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        FeedbackStage(
          scene: PortalScene.retry,
          title: 'Mình thử lại nhé!',
          body: body,
          actions: WrongActions(
            label: actionLabel,
            onAction: onAction,
            hint: hint,
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SmartStepsPressEffect(
                child: IconButton.filled(
                  tooltip: 'Đóng',
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
