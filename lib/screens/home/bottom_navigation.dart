import '../../widgets/tab_columns.dart';
import 'package:smartsteps/widgets/idle_motion.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/widgets/smartsteps_press_effect.dart';

class SmartStepsBottomNavigation extends StatelessWidget {
  const SmartStepsBottomNavigation({
    super.key,
    this.vertical = false,
    required this.currentIndex,
    required this.onSelected,
  });

  final bool vertical;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      _SmartStepsBottomNavigationItem(
        vertical: vertical,
        key: const ValueKey('home-tab-button'),
        icon: Icons.home_rounded,
        label: 'Trang chủ',
        isSelected: currentIndex == 0,
        onTap: () => onSelected(0),
      ),
      _SmartStepsBottomNavigationItem(
        vertical: vertical,
        key: const ValueKey('learn-tab-button'),
        icon: Icons.map_rounded,
        label: 'Tiến bộ',
        isSelected: currentIndex == 1,
        onTap: () {
          onSelected(1);
        },
      ),
      _SmartStepsBottomNavigationItem(
        vertical: vertical,
        key: const ValueKey('practice-tab-button'),
        icon: Icons.bolt_rounded,
        label: 'Luyện tập',
        isSelected: currentIndex == 2,
        onTap: () => onSelected(2),
      ),
      _SmartStepsBottomNavigationItem(
        vertical: vertical,
        key: const ValueKey('profile-tab-button'),
        icon: Icons.face_rounded,
        label: 'Bé',
        isSelected: currentIndex == 3,
        onTap: () => onSelected(3),
      ),
    ];
    if (vertical) {
      return Material(
        color: const Color(0xfffffef8),
        child: SafeArea(
          child: SizedBox(
            width: catalogRailWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.pets_rounded,
                          color: Color(0xffe99a00),
                          size: 26,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'SmartSteps',
                          style: TextStyle(
                            color: DuoColors.textPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 38),
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SizedBox(height: 60, child: item),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Material(
      color: const Color(0xFFFFFEF8),
      elevation: 0,
      child: SafeArea(
        top: false,
        child: Container(
          height: 72,
          padding: const EdgeInsets.fromLTRB(8, 5, 8, 7),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFEF8),
            border: const Border(
              top: BorderSide(color: Color(0xFFEEE4C7), width: 1),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF25324B).withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: Row(children: items),
        ),
      ),
    );
  }
}

class _SmartStepsBottomNavigationItem extends StatelessWidget {
  const _SmartStepsBottomNavigationItem({
    super.key,
    required this.vertical,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final bool vertical;
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      selected: isSelected,
      button: true,
      label: label,
      child: SmartStepsPressEffect(
        child: InkResponse(
          onTap: onTap,
          containedInkWell: true,
          highlightShape: BoxShape.rectangle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFFFF0B8) : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFECC55A)
                    : Colors.transparent,
                width: 1.2,
              ),
            ),
            child: Flex(
              direction: vertical ? Axis.horizontal : Axis.vertical,
              mainAxisAlignment: vertical
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                if (vertical) const SizedBox(width: 18),
                IdleMotion(
                  active: isSelected,
                  travel: 3,
                  child: Icon(
                    icon,
                    color: isSelected
                        ? const Color(0xFFC88A00)
                        : DuoColors.textSecondary,
                    size: 24,
                  ),
                ),
                SizedBox(height: 2, width: vertical ? 12 : 0),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isSelected
                            ? DuoColors.textPrimary
                            : DuoColors.textSecondary,
                        fontSize: vertical ? 16 : 12,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return vertical ? button : Expanded(child: button);
  }
}
