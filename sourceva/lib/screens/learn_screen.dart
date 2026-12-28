import 'package:material_ui/material_ui.dart';

import '../data/learning_topics_data.dart';
import '../models/learning_topic.dart';
import '../services/progress_controller.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/dashboard_search_bar.dart';
import 'government_info_screen.dart';
import 'public_info_guide_screen.dart';
import 'source_verification_guide_screen.dart';
import 'topic_detail_screen.dart';

/// Learn tab displaying all 8 structured learning categories plus quick access
/// to the dedicated Public Info, Source Verification, and Government Info guides.
class LearnScreen extends StatefulWidget {
  const LearnScreen({
    super.key,
    required this.progress,
  });

  final ProgressController progress;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LearningTopic> get _filteredTopics {
    final String q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) {
      return LearningTopicsData.topics;
    }
    return LearningTopicsData.topics.where((LearningTopic topic) {
      return topic.title.toLowerCase().contains(q) ||
          topic.shortTitle.toLowerCase().contains(q) ||
          topic.description.toLowerCase().contains(q) ||
          topic.level.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.progress,
      builder: (BuildContext context, _) {
        final List<LearningTopic> topics = _filteredTopics;
        final int completedCount = widget.progress.completedTopicIds.length;
        final int totalCount = LearningTopicsData.topics.length;

        return SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double width = constraints.maxWidth;
              final bool twoColumns = width >= Responsive.compactBreakpoint;

              return SingleChildScrollView(
                padding: Responsive.pagePadding(width),
                child: ResponsiveContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Learn', style: textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        '$completedCount of $totalCount categories completed. Tap any category to read the full lesson.',
                        style: textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DashboardSearchBar(
                        controller: _searchController,
                        query: _searchQuery,
                        onChanged: (String value) {
                          setState(() => _searchQuery = value);
                        },
                        onClear: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                      const SizedBox(height: 16),

                      // Dedicated Guide Shortcuts
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ActionChip(
                              avatar: Icon(
                                Icons.public_rounded,
                                size: 16,
                                color: colorScheme.primary,
                              ),
                              label: const Text('Public Info Guide'),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const PublicInfoGuideScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ActionChip(
                              avatar: Icon(
                                Icons.fact_check_rounded,
                                size: 16,
                                color: colorScheme.primary,
                              ),
                              label: const Text('Verification Checklist'),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => SourceVerificationGuideScreen(
                                    progress: widget.progress,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ActionChip(
                              avatar: Icon(
                                Icons.account_balance_rounded,
                                size: 16,
                                color: colorScheme.primary,
                              ),
                              label: const Text('Govt Info Guide'),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const GovernmentInfoScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        '8 Learning Categories',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),

                      if (topics.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'No categories match "$_searchQuery".',
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (!twoColumns)
                        for (int i = 0; i < topics.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          _TopicCategoryCard(
                            topic: topics[i],
                            isCompleted:
                                widget.progress.isTopicCompleted(topics[i].id),
                            isBookmarked:
                                widget.progress.isTopicBookmarked(topics[i].id),
                            onTap: () => _openTopic(topics[i].id),
                          ),
                        ]
                      else
                        _TwoColumnWrap(
                          children: [
                            for (final LearningTopic topic in topics)
                              _TopicCategoryCard(
                                topic: topic,
                                isCompleted:
                                    widget.progress.isTopicCompleted(topic.id),
                                isBookmarked:
                                    widget.progress.isTopicBookmarked(topic.id),
                                onTap: () => _openTopic(topic.id),
                              ),
                          ],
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

  void _openTopic(String topicId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(
          initialTopicId: topicId,
          progress: widget.progress,
        ),
      ),
    );
  }
}

class _TopicCategoryCard extends StatelessWidget {
  const _TopicCategoryCard({
    required this.topic,
    required this.isCompleted,
    required this.isBookmarked,
    required this.onTap,
  });

  final LearningTopic topic;
  final bool isCompleted;
  final bool isBookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        side: BorderSide(
          color: isCompleted ? colorScheme.primary : colorScheme.outlineVariant,
          width: isCompleted ? 1.4 : 1,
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
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? colorScheme.primary
                          : colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isCompleted ? Icons.check_rounded : topic.icon,
                      color: isCompleted
                          ? colorScheme.onPrimary
                          : colorScheme.onPrimaryContainer,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Category ${topic.order}',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${topic.durationMinutes} min · ${topic.level}',
                          style: textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  if (isBookmarked)
                    Icon(
                      Icons.bookmark_rounded,
                      size: 20,
                      color: colorScheme.primary,
                    )
                  else
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(topic.title, style: textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                topic.description,
                style: textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TwoColumnWrap extends StatelessWidget {
  const _TwoColumnWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final int rowCount = (children.length / 2).ceil();
    return Column(
      children: [
        for (int row = 0; row < rowCount; row++) ...[
          if (row > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[row * 2]),
                const SizedBox(width: 12),
                Expanded(
                  child: (row * 2 + 1 < children.length)
                      ? children[row * 2 + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
