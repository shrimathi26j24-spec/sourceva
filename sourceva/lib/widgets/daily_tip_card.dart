import 'package:material_ui/material_ui.dart';

import '../models/dashboard_models.dart';
import '../utils/app_theme.dart';

/// Soft-mint interactive card displaying a rotating daily verification tip.
class DailyTipCard extends StatelessWidget {
  const DailyTipCard({
    super.key,
    required this.tip,
    required this.tipIndex,
    required this.totalTips,
    required this.onNextTip,
  });

  final DailyTip tip;
  final int tipIndex;
  final int totalTips;
  final VoidCallback onNextTip;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      color: colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.lightbulb_rounded,
                    size: 19,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip.label,
                        style: textTheme.titleSmall?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                      Text(
                        '${tipIndex + 1} of $totalTips',
                        style: textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: onNextTip,
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: const Text('Next tip'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: AppTheme.animationMedium,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.12),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Column(
                key: ValueKey<String>(tip.id),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tip.tip,
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tip.sourceNote,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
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
