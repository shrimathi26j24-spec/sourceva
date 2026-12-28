import 'package:material_ui/material_ui.dart';

import '../data/learning_topics_data.dart';
import '../data/reference_data.dart';
import '../models/learning_topic.dart';
import '../models/quiz_attempt.dart';
import '../services/link_launcher_service.dart';
import '../services/progress_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import 'topic_detail_screen.dart';

/// User profile screen without mandatory registration.
/// Allows editing display name, reviewing stats/bookmarks/completed topics,
/// viewing recent quiz attempts, and resetting local progress.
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

  Future<void> _editNameDialog(BuildContext context) async {
    final TextEditingController controller =
        TextEditingController(text: progress.userName);

    final String? savedName = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Edit Display Name'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 32,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Your name',
              hintText: 'Enter display name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (savedName != null && savedName.isNotEmpty) {
      await progress.updateUserName(savedName);
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Reset Learning Progress?'),
          content: const Text(
            'This clears completed lessons, bookmarked topics, verification checklist ticks, and quiz history saved on this device.',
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
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local learning progress reset.')),
        );
      }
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
        final List<LearningTopic> allTopics = LearningTopicsData.topics;
        final List<LearningTopic> bookmarkedTopics = allTopics
            .where((t) => progress.isTopicBookmarked(t.id))
            .toList();
        final List<OfficialLink> savedLinks = ReferenceData.officialLinks
            .where((l) => progress.isReferenceBookmarked(l.id))
            .toList();
        final List<DefinitionItem> savedDefinitions = ReferenceData.definitions
            .where((d) => progress.isReferenceBookmarked('def:${d.term}'))
            .toList();
        final int totalSavedRefs = savedLinks.length + savedDefinitions.length;
        final List<LearningTopic> completedTopics = allTopics
            .where((t) => progress.isTopicCompleted(t.id))
            .toList();
        final double learningRatio = allTopics.isEmpty
            ? 0
            : completedTopics.length / allTopics.length;
        final int learningPercent = (learningRatio * 100).round();
        final int averageQuiz = progress.averageQuizScore.round();

        return SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                padding: Responsive.pagePadding(constraints.maxWidth),
                child: ResponsiveContainer(
                  maxWidth: 740,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profile', style: textTheme.headlineMedium),
                      const SizedBox(height: 16),

                      // User card with editable display name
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
                                    progress.userName,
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
                            IconButton.filledTonal(
                              tooltip: 'Edit name',
                              onPressed: () => _editNameDialog(context),
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    AppColors.lightGreen.withValues(alpha: 0.22),
                                foregroundColor: AppColors.white,
                              ),
                              icon: const Icon(Icons.edit_rounded, size: 19),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Key statistics
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.quiz_rounded,
                              value: '${progress.quizzesCompleted}',
                              label: 'Quizzes',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.analytics_rounded,
                              value: '$averageQuiz%',
                              label: 'Avg Score',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.menu_book_rounded,
                              value:
                                  '${completedTopics.length}/${allTopics.length}',
                              label: 'Topics',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Learning progress bar card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Learning Progress',
                                    style: textTheme.titleSmall,
                                  ),
                                  const Spacer(),
                                  Text(
                                    '$learningPercent%',
                                    style: textTheme.titleSmall?.copyWith(
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: learningRatio,
                                  minHeight: 8,
                                  backgroundColor: colorScheme.primaryContainer,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Bookmarked topics
                      Text(
                        'Bookmarked Topics (${bookmarkedTopics.length})',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      if (bookmarkedTopics.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'No bookmarked topics yet. Open any topic to save it here.',
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        )
                      else
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (int i = 0; i < bookmarkedTopics.length; i++) ...[
                                if (i > 0) const Divider(),
                                ListTile(
                                  leading: Icon(
                                    bookmarkedTopics[i].icon,
                                    color: colorScheme.primary,
                                  ),
                                  title: Text(bookmarkedTopics[i].shortTitle),
                                  subtitle: Text(
                                    bookmarkedTopics[i].title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Remove topic bookmark',
                                    icon: Icon(
                                      Icons.bookmark_remove_rounded,
                                      color: colorScheme.primary,
                                    ),
                                    onPressed: () => progress
                                        .toggleTopicBookmark(
                                          bookmarkedTopics[i].id,
                                        ),
                                  ),
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => TopicDetailScreen(
                                        initialTopicId: bookmarkedTopics[i].id,
                                        progress: progress,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),

                      // Saved References (official links & definitions)
                      Text(
                        'Saved References ($totalSavedRefs)',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      if (totalSavedRefs == 0)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'No saved references yet. Bookmark official links or definitions in the References tab.',
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        )
                      else
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (int i = 0; i < savedLinks.length; i++) ...[
                                if (i > 0) const Divider(),
                                ListTile(
                                  leading: Icon(
                                    Icons.open_in_new_rounded,
                                    color: colorScheme.primary,
                                  ),
                                  title: Text(savedLinks[i].name),
                                  subtitle: Text(
                                    savedLinks[i].organization,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Remove saved reference',
                                    icon: Icon(
                                      Icons.bookmark_remove_rounded,
                                      color: colorScheme.primary,
                                    ),
                                    onPressed: () => progress
                                        .toggleReferenceBookmark(
                                          savedLinks[i].id,
                                        ),
                                  ),
                                  onTap: () =>
                                      LinkLauncherService.openOfficialUrl(
                                        context,
                                        savedLinks[i].url,
                                      ),
                                ),
                              ],
                              for (int i = 0;
                                  i < savedDefinitions.length;
                                  i++) ...[
                                if (savedLinks.isNotEmpty || i > 0)
                                  const Divider(),
                                ListTile(
                                  leading: Icon(
                                    Icons.menu_book_rounded,
                                    color: colorScheme.primary,
                                  ),
                                  title: Text(savedDefinitions[i].term),
                                  subtitle: Text(
                                    savedDefinitions[i].definition,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: IconButton(
                                    tooltip: 'Remove saved definition',
                                    icon: Icon(
                                      Icons.bookmark_remove_rounded,
                                      color: colorScheme.primary,
                                    ),
                                    onPressed: () => progress
                                        .toggleReferenceBookmark(
                                          'def:${savedDefinitions[i].term}',
                                        ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),

                      // Completed topics
                      Text(
                        'Completed Topics (${completedTopics.length})',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      if (completedTopics.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'Complete lessons from the Learn tab to track them here.',
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        )
                      else
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (int i = 0; i < completedTopics.length; i++) ...[
                                if (i > 0) const Divider(),
                                ListTile(
                                  leading: Icon(
                                    Icons.check_circle_rounded,
                                    color: colorScheme.primary,
                                  ),
                                  title: Text(completedTopics[i].shortTitle),
                                  subtitle: Text(
                                    completedTopics[i].title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing:
                                      const Icon(Icons.chevron_right_rounded),
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => TopicDetailScreen(
                                        initialTopicId: completedTopics[i].id,
                                        progress: progress,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),

                      // Recent Quiz Attempts
                      if (progress.quizAttempts.isNotEmpty) ...[
                        Text(
                          'Recent Quiz Attempts',
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Column(
                            children: [
                              for (int i = 0;
                                  i < progress.quizAttempts.take(5).length;
                                  i++) ...[
                                if (i > 0) const Divider(),
                                _AttemptTile(attempt: progress.quizAttempts[i]),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Settings & Reset
                      Text('Settings', style: textTheme.titleLarge),
                      const SizedBox(height: 8),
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
                                'Clear saved lessons, bookmarks, and quiz history',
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

class _AttemptTile extends StatelessWidget {
  const _AttemptTile({required this.attempt});

  final QuizAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int pct = attempt.percentage.round();
    final String date =
        '${attempt.completedAt.year}-${attempt.completedAt.month.toString().padLeft(2, '0')}-${attempt.completedAt.day.toString().padLeft(2, '0')}';

    return ListTile(
      leading: Icon(Icons.emoji_events_rounded, color: colorScheme.primary),
      title: Text(attempt.category, style: textTheme.titleSmall),
      subtitle: Text('${attempt.score}/${attempt.total} correct · $date'),
      trailing: Chip(label: Text('$pct%')),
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
