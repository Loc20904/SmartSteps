import 'package:audioplayers/audioplayers.dart';
import 'package:smartsteps/services/local_audio_source.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/models/safety_lesson.dart';
import 'package:smartsteps/screens/lesson/observation_config.dart';
import 'package:smartsteps/screens/lesson/observation_controls.dart';
import 'package:smartsteps/screens/lesson/observation_scene.dart';
import 'package:smartsteps/theme/game_colors.dart';
import 'package:smartsteps/services/app_audio_controller.dart';

class TemplateObserveScreen extends StatefulWidget {
  const TemplateObserveScreen({
    super.key,
    required this.lesson,
    required this.onBack,
    required this.onContinue,
  });

  final SafetyLesson lesson;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  @override
  State<TemplateObserveScreen> createState() => _TemplateObserveScreenState();
}

class _TemplateObserveScreenState extends State<TemplateObserveScreen> {
  final Set<String> _foundIds = <String>{};
  bool _showHint = false;

  late final List<TemplateObserveItem> _items = templateObserveItemsFor(
    widget.lesson,
  );

  late final AudioPlayer _instructionPlayer;
  late final double _volume = SmartStepsAudioScope.voiceVolume(context);

  @override
  void initState() {
    super.initState();
    _instructionPlayer = AudioPlayer();
    if (_volume > 0) _playInstruction();
  }

  Future<void> _playInstruction() async {
    try {
      await _instructionPlayer.stop();
      if (!mounted) return;
      await _instructionPlayer.play(
        localAudioSource('voices/voice_intro_minigame_fidning.mp3'),
        volume: _volume,
      );
    } catch (e) {
      debugPrint('Error playing minigame finding instruction voice: $e');
    }
  }

  @override
  void dispose() {
    _instructionPlayer.dispose();
    super.dispose();
  }

  bool get _canContinue => _foundIds.length == _items.length;

  void _markFound(TemplateObserveItem item) {
    setState(() {
      _foundIds.add(item.id);
      _showHint = false;
    });
  }

  void _showNextHint() {
    setState(() {
      _showHint = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final foundCount = _foundIds.length;
    final remainingCount = (_items.length - foundCount).clamp(0, _items.length);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F4EA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 380;
            final horizontalPadding = compact ? 18.0 : 24.0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TemplateObserveHeader(
                  onReplay: _volume == 0 ? null : _playInstruction,
                  title: lesson.title,
                  onBack: widget.onBack,
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    10,
                    horizontalPadding,
                    0,
                  ),
                  child: TemplatePromptPill(text: observePromptFor(lesson)),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      16,
                      horizontalPadding,
                      10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: TemplateObserveScene(
                            lesson: lesson,
                            items: _items,
                            foundIds: _foundIds,
                            showHint: _showHint,
                            onFound: _markFound,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TemplateFoundItems(items: _items, foundIds: _foundIds),
                        const SizedBox(height: 6),
                        Text(
                          remainingCount == 0
                              ? 'Con đã tìm đủ rồi.'
                              : 'Còn $remainingCount điều nữa',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: GameColors.muted,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                TemplateObserveActions(
                  canContinue: _canContinue,
                  onContinue: widget.onContinue,
                  onHint: _showNextHint,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
