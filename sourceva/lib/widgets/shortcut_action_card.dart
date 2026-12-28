import 'package:material_ui/material_ui.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';

/// Quick-action rounded shortcut card for Quiz and Reference navigation.
class ShortcutActionCard extends StatelessWidget {
  const ShortcutActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Color background =
        isPrimary ? colorScheme.primaryContainer : colorScheme.surface;
    final Color badgeColor =
        isPrimary ? AppColors.darkGreen : colorScheme.primaryContainer;
    final Color iconColor =
        isPrimary ? AppColors.lightGreen : colorScheme.onPrimaryContainer;
    final Color titleColor =
        isPrimary ? colorScheme.onPrimaryContainer : colorScheme.onSurface;
    final Color subtitleColor = isPrimary
        ? colorScheme.onPrimaryContainer.withValues(alpha: 0.78)
        : colorScheme.onSurfaceVariant;

    return Card(
      color: background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        side: BorderSide(
          color: isPrimary
              ? colorScheme.primary.withValues(alpha: 0.25)
              : colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: titleColor.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(color: titleColor),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.bodyMedium?.copyWith(color: subtitleColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
