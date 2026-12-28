import 'package:material_ui/material_ui.dart';

import '../data/learning_topics_data.dart';
import '../models/learning_topic.dart';
import '../services/progress_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';

/// Detailed learning screen for any of the 8 Sourceva categories.
/// Supports bookmarking, completion toggling, and Previous/Next navigation.
class TopicDetailScreen extends StatefulWidget {
  const TopicDetailScreen({
    super.key,
    required this.initialTopicId,
    required this.progress,
  });

  final String initialTopicId;
  final ProgressController progress;

  @override
  State<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends State<TopicDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    final int foundIndex = LearningTopicsData.topics
        .indexWhere((LearningTopic t) => t.id == widget.initialTopicId);
    _currentIndex = foundIndex >= 0 ? foundIndex : 0;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _goToTopicIndex(int index) {
    setState(() => _currentIndex = index);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: AppTheme.animationMedium,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<LearningTopic> allTopics = LearningTopicsData.topics;
    final LearningTopic topic = allTopics[_currentIndex];
    final bool hasPrevious = _currentIndex > 0;
    final bool hasNext = _currentIndex < allTopics.length - 1;

    return ListenableBuilder(
      listenable: widget.progress,
      builder: (BuildContext context, _) {
        final ColorScheme colorScheme = Theme.of(context).colorScheme;
        final TextTheme textTheme = Theme.of(context).textTheme;
        final bool isBookmarked = widget.progress.isTopicBookmarked(topic.id);
        final bool isCompleted = widget.progress.isTopicCompleted(topic.id);

        return Scaffold(
          appBar: AppBar(
            title: Text('Topic ${topic.order} of ${allTopics.length}'),
            actions: [
              IconButton(
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark topic',
                onPressed: () {
                  widget.progress.toggleTopicBookmark(topic.id);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          isBookmarked
                              ? 'Removed from bookmarks.'
                              : 'Topic bookmarked locally.',
                        ),
                      ),
                    );
                },
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  controller: _scrollController,
                  padding: Responsive.pagePadding(constraints.maxWidth),
                  child: ResponsiveContainer(
                    maxWidth: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hero header
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            gradient: AppColors.heroGradient,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusXLarge),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: AppColors.lightGreen
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      topic.icon,
                                      color: AppColors.lightGreen,
                                      size: 26,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.lightGreen
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${topic.durationMinutes} min · ${topic.level}',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: AppColors.lightGreen,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                topic.title,
                                style: textTheme.headlineMedium?.copyWith(
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                topic.description,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: AppColors.lightGreen
                                      .withValues(alpha: 0.92),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Simple Explanation
                        _DetailSectionCard(
                          icon: Icons.lightbulb_rounded,
                          title: 'Simple Explanation',
                          child: Text(
                            topic.simpleExplanation,
                            style: textTheme.bodyLarge,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Important Points
                        _DetailSectionCard(
                          icon: Icons.star_rounded,
                          title: 'Important Points',
                          child: _BulletList(
                            items: topic.importantPoints,
                            icon: Icons.check_circle_rounded,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Realistic Examples
                        _DetailSectionCard(
                          icon: Icons.explore_rounded,
                          title: 'Realistic Examples',
                          child: _BulletList(
                            items: topic.examples,
                            icon: Icons.article_outlined,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Step-by-Step Guidance
                        _DetailSectionCard(
                          icon: Icons.format_list_numbered_rounded,
                          title: 'Step-by-Step Guidance',
                          child: Column(
                            children: [
                              for (int i = 0; i < topic.steps.length; i++)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i == topic.steps.length - 1 ? 0 : 12,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 26,
                                        height: 26,
                                        decoration: BoxDecoration(
                                          color: colorScheme.primary,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${i + 1}',
                                          style:
                                              textTheme.labelMedium?.copyWith(
                                            color: colorScheme.onPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          topic.steps[i],
                                          style: textTheme.bodyLarge,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Key Takeaways
                        Card(
                          color: colorScheme.surfaceContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.key_rounded,
                                      color: colorScheme.primary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Key Takeaways',
                                      style: textTheme.titleMedium?.copyWith(
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _BulletList(
                                  items: topic.keyTakeaways,
                                  icon: Icons.verified_rounded,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Complete & Bookmark action row
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              widget.progress.toggleTopicCompletion(topic.id);
                            },
                            icon: Icon(
                              isCompleted
                                  ? Icons.replay_rounded
                                  : Icons.check_circle_rounded,
                            ),
                            label: Text(
                              isCompleted
                                  ? 'Completed · Tap to Unmark'
                                  : 'Mark Topic Complete',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Previous / Next Topic navigation
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: hasPrevious
                                    ? () => _goToTopicIndex(_currentIndex - 1)
                                    : null,
                                icon: const Icon(Icons.arrow_back_rounded),
                                label: const Text('Previous'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.tonalIcon(
                                onPressed: hasNext
                                    ? () => _goToTopicIndex(_currentIndex + 1)
                                    : null,
                                iconAlignment: IconAlignment.end,
                                icon: const Icon(Icons.arrow_forward_rounded),
                                label: const Text('Next Topic'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  const _DetailSectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Text(title, style: textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({
    required this.items,
    required this.icon,
  });

  final List<String> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        for (int i = 0; i < items.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == items.length - 1 ? 0 : 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 18, color: colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    items[i],
                    style: textTheme.bodyLarge?.copyWith(height: 1.45),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
