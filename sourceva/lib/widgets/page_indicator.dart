import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';

/// Animated pill-expanding page indicator for multi-step onboarding.
class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    this.onDotTap,
  });

  final int count;
  final int currentIndex;
  final ValueChanged<int>? onDotTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(count, (int index) {
        final bool isActive = index == currentIndex;

        return Semantics(
          button: onDotTap != null,
          selected: isActive,
          label: 'Page ${index + 1} of $count',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDotTap != null ? () => onDotTap!(index) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: AnimatedContainer(
                duration: AppTheme.animationMedium,
                curve: Curves.easeOutCubic,
                width: isActive ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isActive
                      ? colorScheme.primary
                      : colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
