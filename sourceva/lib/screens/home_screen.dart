import 'package:material_ui/material_ui.dart';

import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/hero_banner.dart';
import '../widgets/section_card.dart';
import '../widgets/theme_palette_preview.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool effectiveDarkMode = colorScheme.brightness == Brightness.dark;

    final List<_OverviewItem> items = const [
      _OverviewItem(
        icon: Icons.android_rounded,
        title: 'Android Package',
        subtitle: AppConstants.packageName,
        trailingLabel: 'Ready',
      ),
      _OverviewItem(
        icon: Icons.palette_rounded,
        title: 'Design System',
        subtitle: 'Material Design 3 (Light & Dark themes)',
        trailingLabel: 'M3',
      ),
      _OverviewItem(
        icon: Icons.storage_rounded,
        title: 'Local Storage',
        subtitle: 'SQLite (${AppConstants.databaseName}) & Local JSON assets',
        trailingLabel: 'Offline',
      ),
      _OverviewItem(
        icon: Icons.folder_copy_rounded,
        title: 'Project Structure',
        subtitle: 'screens, widgets, models, services, data, utils',
      ),
      _OverviewItem(
        icon: Icons.devices_rounded,
        title: 'Responsive Layout',
        subtitle: 'Adapts cleanly across phones, tablets, and landscape',
      ),
      _OverviewItem(
        icon: Icons.auto_awesome_rounded,
        title: 'Smooth Animations',
        subtitle: 'Staggered entrances, tap feedback, and theme transitions',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.eco_rounded,
                size: 20,
                color: colorScheme.onPrimary,
              ),
            ),
            const SizedBox(width: 10),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filledTonal(
              tooltip: effectiveDarkMode
                  ? 'Switch to light theme'
                  : 'Switch to dark theme',
              onPressed: onToggleTheme,
              icon: AnimatedSwitcher(
                duration: AppTheme.animationFast,
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return RotationTransition(
                    turns: Tween<double>(begin: 0.75, end: 1).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Icon(
                  effectiveDarkMode
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  key: ValueKey<bool>(effectiveDarkMode),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth;
            final EdgeInsets padding = Responsive.pagePadding(width);
            final int columns = width >= Responsive.compactBreakpoint ? 2 : 1;

            return SingleChildScrollView(
              padding: padding,
              child: ResponsiveContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedEntrance(
                      child: HeroBanner(
                        badgeLabel: 'Theme Ready',
                        title: 'Welcome to ${AppConstants.appName}',
                        subtitle:
                            'Clean dark green, white, and light green UI built with Material Design 3.',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const AnimatedEntrance(
                      delay: Duration(milliseconds: 80),
                      child: ThemePalettePreview(),
                    ),
                    const SizedBox(height: 24),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 140),
                      child: Row(
                        children: [
                          Text(
                            'Architecture & Theme',
                            style: textTheme.titleLarge,
                          ),
                          const Spacer(),
                          Chip(
                            avatar: Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: colorScheme.primary,
                            ),
                            label: Text('${items.length} modules'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ResponsiveCardGrid(
                      columns: columns,
                      items: items,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ResponsiveCardGrid extends StatelessWidget {
  const _ResponsiveCardGrid({
    required this.columns,
    required this.items,
  });

  final int columns;
  final List<_OverviewItem> items;

  @override
  Widget build(BuildContext context) {
    if (columns == 1) {
      return Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            AnimatedEntrance(
              delay: Duration(milliseconds: 180 + (i * 55)),
              child: SectionCard(
                icon: items[i].icon,
                title: items[i].title,
                subtitle: items[i].subtitle,
                trailingLabel: items[i].trailingLabel,
                onTap: () {},
              ),
            ),
          ],
        ],
      );
    }

    final int rowCount = (items.length / columns).ceil();
    return Column(
      children: [
        for (int row = 0; row < rowCount; row++) ...[
          if (row > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int col = 0; col < columns; col++) ...[
                  if (col > 0) const SizedBox(width: 12),
                  Expanded(
                    child: (row * columns + col < items.length)
                        ? _buildGridItem(row * columns + col)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGridItem(int index) {
    final _OverviewItem item = items[index];
    return AnimatedEntrance(
      delay: Duration(milliseconds: 180 + (index * 55)),
      child: SectionCard(
        icon: item.icon,
        title: item.title,
        subtitle: item.subtitle,
        trailingLabel: item.trailingLabel,
        onTap: () {},
      ),
    );
  }
}

class _OverviewItem {
  const _OverviewItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailingLabel,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailingLabel;
}
