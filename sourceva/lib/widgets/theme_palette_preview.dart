import 'package:material_ui/material_ui.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';

/// Compact visual preview of the Sourceva brand color palette.
class ThemePalettePreview extends StatelessWidget {
  const ThemePalettePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.color_lens_rounded,
                  size: 18,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text('Brand Palette', style: textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: const [
                Expanded(
                  child: _ColorSwatchTile(
                    label: 'Dark Green',
                    hex: '#1B4332',
                    color: AppColors.darkGreen,
                    textColor: AppColors.white,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _ColorSwatchTile(
                    label: 'Light Green',
                    hex: '#D8F3DC',
                    color: AppColors.lightGreen,
                    textColor: AppColors.deepGreen,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _ColorSwatchTile(
                    label: 'White',
                    hex: '#FFFFFF',
                    color: AppColors.white,
                    textColor: AppColors.textPrimary,
                    showBorder: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatchTile extends StatelessWidget {
  const _ColorSwatchTile({
    required this.label,
    required this.hex,
    required this.color,
    required this.textColor,
    this.showBorder = false,
  });

  final String label;
  final String hex;
  final Color color;
  final Color textColor;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: showBorder ? Border.all(color: AppColors.mintBorder) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelLarge?.copyWith(
              color: textColor,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hex,
            style: textTheme.labelMedium?.copyWith(
              color: textColor.withValues(alpha: 0.78),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
