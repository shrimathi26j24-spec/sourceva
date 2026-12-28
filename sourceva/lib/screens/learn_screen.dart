import 'package:material_ui/material_ui.dart';

import '../data/dashboard_data.dart';
import '../models/dashboard_models.dart';
import '../services/progress_controller.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/dashboard_search_bar.dart';
import '../widgets/featured_topic_card.dart';

/// Learn tab displaying all structured topics with category filters and shared progress.
class LearnScreen extends StatefulWidget {
  const LearnScreen({
    super.key,
    required this.progress,
    this.initialCategoryId,
  });

  final ProgressController progress;
  final String? initialCategoryId;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FeaturedTopic> get _filteredTopics {
    final String query = _searchQuery.trim().toLowerCase();
    return DashboardData.featuredTopics.where((FeaturedTopic topic) {
      final bool matchesCategory = _selectedCategoryId == null ||
          topic.categoryId == _selectedCategoryId;
      if (!matchesCategory) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return topic.title.toLowerCase().contains(query) ||
          topic.summary.toLowerCase().contains(query) ||
          topic.categoryLabel.toLowerCase().contains(query);
    }).toList();
  }

  void _showTopicDetail(FeaturedTopic topic) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusXLarge),
        ),
      ),
      builder: (BuildContext sheetContext) {
        final bool isDone = widget.progress.isTopicCompleted(topic.id);
        final ColorScheme colorScheme = Theme.of(sheetContext).colorScheme;
        final TextTheme textTheme = Theme.of(sheetContext).textTheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(label: Text(topic.categoryLabel)),
                const SizedBox(height: 10),
                Text(topic.title, style: textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  '${topic.durationMinutes} min read · ${topic.level}',
                  style: textTheme.labelMedium,
                ),
                const SizedBox(height: 14),
                Text(topic.summary, style: textTheme.bodyLarge),
                const SizedBox(height: 16),
                Text('Key Takeaways', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                for (final String point in topic.keyPoints)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(point, style: textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      widget.progress.toggleTopicCompletion(topic.id);
                      Navigator.of(sheetContext).pop();
                    },
                    icon: Icon(
                      isDone
                          ? Icons.replay_rounded
                          : Icons.check_circle_rounded,
                    ),
                    label: Text(
                      isDone ? 'Mark as Incomplete' : 'Mark as Complete',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.progress,
      builder: (BuildContext context, _) {
        final List<FeaturedTopic> topics = _filteredTopics;
        final int completedCount = widget.progress.completedTopicIds.length;
        final int totalCount = DashboardData.featuredTopics.length;

        return SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final EdgeInsets padding =
                  Responsive.pagePadding(constraints.maxWidth);

              return SingleChildScrollView(
                padding: padding,
                child: ResponsiveContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Learn', style: textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        '$completedCount of $totalCount lessons completed across public source literacy.',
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
                      const SizedBox(height: 14),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: const Text('All'),
                                selected: _selectedCategoryId == null,
                                onSelected: (_) {
                                  setState(() => _selectedCategoryId = null);
                                },
                              ),
                            ),
                            for (final LearningCategory cat
                                in DashboardData.categories)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(cat.title),
                                  selected: _selectedCategoryId == cat.id,
                                  onSelected: (_) {
                                    setState(() {
                                      _selectedCategoryId =
                                          _selectedCategoryId == cat.id
                                              ? null
                                              : cat.id;
                                    });
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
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
                                    'No lessons match your current filter.',
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        for (int i = 0; i < topics.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          FeaturedTopicCard(
                            topic: topics[i],
                            isCompleted:
                                widget.progress.isTopicCompleted(topics[i].id),
                            onTap: () => _showTopicDetail(topics[i]),
                          ),
                        ],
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
