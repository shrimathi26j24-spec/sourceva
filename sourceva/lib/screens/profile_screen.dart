import 'package:material_ui/material_ui.dart';

import '../data/dashboard_data.dart';
import '../services/progress_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';

/// Profile tab summarizing learner progress, theme preference, and quick settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.progress,
    required this.onToggleTheme,
    required this.onReplayOnboarding,
  });

  final ProgressController progress;
  final VoidCallback onToggleTheme;
  final VoidCallback onReplayOnboarding;

  Future<void> _confirmReset(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Reset Learning Progress?'),
          content: const Text(
            'This clears completed lessons, saved reference bookmarks, and quiz scores stored on this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await progress.resetAllProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDarkMode = colorScheme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: progress,
      builder: (BuildContext context, _) {
        final int completedTopics = progress.completedTopicIds.length;
        final int totalTopics = DashboardData.featuredTopics.length;
        final int savedRefs = progress.bookmarkedReferenceIds.length;

        return SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                padding: Responsive.pagePadding(constraints.maxWidth),
                child: ResponsiveContainer(
                  maxWidth: 720,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profile', style: textTheme.headlineMedium),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppColors.heroGradient,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXLarge),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.lightGreen.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.lightGreen
                                      .withValues(alpha: 0.45),
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.person_rounded,
                                color: AppColors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sourceva Learner',
                                    style: textTheme.titleLarge?.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppConstants.appTagline,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.lightGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.menu_book_rounded,
                              value: '$completedTopics/$totalTopics',
                              label: 'Lessons',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.emoji_events_rounded,
                              value: '${progress.bestQuizScore}%',
                              label: 'Best Quiz',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.bookmark_rounded,
                              value: '$savedRefs',
                              label: 'Saved',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text('Preferences', style: textTheme.titleLarge),
                      const SizedBox(height: 10),
                      Card(
                        child: Column(
                          children: [
                            SwitchListTile(
                              secondary: Icon(
                                isDarkMode
                                    ? Icons.dark_mode_rounded
                                    : Icons.light_mode_rounded,
                                color: colorScheme.primary,
                              ),
                              title: const Text('Dark Theme'),
                              subtitle: Text(
                                isDarkMode
                                    ? 'Dark green mode enabled'
                                    : 'Light green & white mode enabled',
                              ),
                              value: isDarkMode,
                              onChanged: (_) => onToggleTheme(),
                            ),
                            const Divider(),
                            ListTile(
                              leading: Icon(
                                Icons.auto_stories_rounded,
                                color: colorScheme.primary,
                              ),
                              title: const Text('Replay Onboarding'),
                              subtitle: const Text(
                                'Review the 3-step Sourceva introduction',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: onReplayOnboarding,
                            ),
                            const Divider(),
                            ListTile(
                              leading: Icon(
                                Icons.restart_alt_rounded,
                                color: colorScheme.error,
                              ),
                              title: Text(
                                'Reset Progress',
                                style: TextStyle(color: colorScheme.error),
                              ),
                              subtitle: const Text(
                                'Clear saved lessons, bookmarks, and quiz scores',
                              ),
                              onTap: () => _confirmReset(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          '${AppConstants.appName} · ${AppConstants.packageName}',
                          style: textTheme.labelMedium,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        child: Column(
          children: [
            Icon(icon, size: 22, color: colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(label, style: textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
