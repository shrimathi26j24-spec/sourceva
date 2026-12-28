import 'package:material_ui/material_ui.dart';

import '../data/dashboard_data.dart';
import '../models/dashboard_models.dart';
import '../services/progress_controller.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/category_card.dart';
import '../widgets/daily_tip_card.dart';
import '../widgets/dashboard_search_bar.dart';
import '../widgets/featured_topic_card.dart';
import '../widgets/learning_progress_card.dart';
import '../widgets/shortcut_action_card.dart';
import '../widgets/sourceva_logo.dart';

/// Main Home Dashboard for Sourceva featuring welcome message, search bar,
/// learning progress, quiz/reference shortcuts, categories, featured topics,
/// and rotating daily tips.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.progress,
    this.onNavigateToTab,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final ProgressController? progress;
  final ValueChanged<int>? onNavigateToTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final ProgressController _progress;
  late final bool _ownsProgress;

  String _searchQuery = '';
  String? _selectedCategoryId;
  int _dailyTipIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsProgress = widget.progress == null;
    _progress = widget.progress ?? ProgressController();
    _progress.addListener(_onProgressChanged);
    if (_ownsProgress) {
      _progress.load();
    }
  }

  @override
  void dispose() {
    _progress.removeListener(_onProgressChanged);
    if (_ownsProgress) {
      _progress.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }

  void _onProgressChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Set<String> get _completedTopicIds => _progress.completedTopicIds;

  Future<void> _toggleTopicCompletion(String topicId) async {
    await _progress.toggleTopicCompletion(topicId);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _toggleCategory(String categoryId) {
    setState(() {
      _selectedCategoryId =
          _selectedCategoryId == categoryId ? null : categoryId;
    });
  }

  void _nextTip() {
    setState(() {
      _dailyTipIndex = (_dailyTipIndex + 1) % DashboardData.dailyTips.length;
    });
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
          topic.categoryLabel.toLowerCase().contains(query) ||
          topic.level.toLowerCase().contains(query);
    }).toList();
  }

  List<LearningCategory> get _filteredCategories {
    final String query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return DashboardData.categories;
    }
    return DashboardData.categories.where((LearningCategory category) {
      return category.title.toLowerCase().contains(query) ||
          category.subtitle.toLowerCase().contains(query);
    }).toList();
  }

  void _openNextTopic() {
    final FeaturedTopic target = DashboardData.featuredTopics.firstWhere(
      (FeaturedTopic t) => !_completedTopicIds.contains(t.id),
      orElse: () => DashboardData.featuredTopics.first,
    );
    _showTopicSheet(target);
  }

  void _showTopicSheet(FeaturedTopic topic) {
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
        final bool isDone = _completedTopicIds.contains(topic.id);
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
                      _toggleTopicCompletion(topic.id);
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

  void _showShortcutSheet({
    required IconData icon,
    required String title,
    required String description,
    required List<String> items,
    required String buttonLabel,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusXLarge),
        ),
      ),
      builder: (BuildContext sheetContext) {
        final ColorScheme colorScheme = Theme.of(sheetContext).colorScheme;
        final TextTheme textTheme = Theme.of(sheetContext).textTheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: colorScheme.onPrimaryContainer),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(title, style: textTheme.headlineSmall),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(description, style: textTheme.bodyLarge),
                const SizedBox(height: 16),
                for (final String item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_right_rounded,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(item, style: textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(buttonLabel),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openQuizShortcut() {
    if (widget.onNavigateToTab != null) {
      widget.onNavigateToTab!(2);
      return;
    }
    _showShortcutSheet(
      icon: Icons.quiz_rounded,
      title: 'Quick Knowledge Quiz',
      description:
          'Test your ability to identify reliable public sources, evaluate citations, and spot misleading claims.',
      items: const [
        'Official Portals & Domains (5 questions)',
        'Source Reliability Checks (5 questions)',
        'Reading Open Data Accurately (5 questions)',
      ],
      buttonLabel: 'Got It',
    );
  }

  void _openReferenceShortcut() {
    if (widget.onNavigateToTab != null) {
      widget.onNavigateToTab!(3);
      return;
    }
    _showShortcutSheet(
      icon: Icons.menu_book_rounded,
      title: 'Reference Guide',
      description:
          'Fast offline checklists and guides to verify information sources anytime.',
      items: DashboardData.referenceQuickItems,
      buttonLabel: 'Close Guide',
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool effectiveDarkMode = colorScheme.brightness == Brightness.dark;

    final List<LearningCategory> visibleCategories = _filteredCategories;
    final List<FeaturedTopic> visibleTopics = _filteredTopics;
    final DailyTip currentTip = DashboardData.dailyTips[_dailyTipIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            SourcevaLogo(size: 36, showSurface: false),
            SizedBox(width: 8),
            Text(AppConstants.appName),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filledTonal(
              tooltip: effectiveDarkMode
                  ? 'Switch to light theme'
                  : 'Switch to dark theme',
              onPressed: widget.onToggleTheme,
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
            final int categoryColumns = width >= Responsive.mediumBreakpoint
                ? 4
                : 2;
            final int topicColumns =
                width >= Responsive.compactBreakpoint ? 2 : 1;

            return SingleChildScrollView(
              padding: padding,
              child: ResponsiveContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Welcome message
                    AnimatedEntrance(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back!',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ready to find, verify, and understand public information today?',
                            style: textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. Search bar
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 50),
                      child: DashboardSearchBar(
                        controller: _searchController,
                        query: _searchQuery,
                        onChanged: (String value) {
                          setState(() => _searchQuery = value);
                        },
                        onClear: _clearSearch,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 3. Learning progress
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 100),
                      child: LearningProgressCard(
                        completedCount: _completedTopicIds.length,
                        totalCount: DashboardData.featuredTopics.length,
                        onContinueTap: _openNextTopic,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 4. Quiz & Reference shortcuts
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 140),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: ShortcutActionCard(
                                title: 'Quiz Shortcut',
                                subtitle: 'Test your knowledge',
                                icon: Icons.quiz_rounded,
                                isPrimary: true,
                                onTap: _openQuizShortcut,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ShortcutActionCard(
                                title: 'Reference',
                                subtitle: 'Quick guides & checks',
                                icon: Icons.menu_book_rounded,
                                onTap: _openReferenceShortcut,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 5. Learning categories
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 180),
                      child: _SectionHeader(
                        title: 'Learning Categories',
                        trailing: _selectedCategoryId == null
                            ? Text(
                                '${DashboardData.categories.length} tracks',
                                style: textTheme.labelMedium,
                              )
                            : TextButton(
                                onPressed: () {
                                  setState(() => _selectedCategoryId = null);
                                },
                                child: const Text('Show all'),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (visibleCategories.isNotEmpty)
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 210),
                        child: _AdaptiveGrid(
                          columns: categoryColumns,
                          spacing: 12,
                          children: [
                            for (final LearningCategory category
                                in visibleCategories)
                              CategoryCard(
                                category: category,
                                isSelected: _selectedCategoryId == category.id,
                                onTap: () => _toggleCategory(category.id),
                              ),
                          ],
                        ),
                      )
                    else
                      Text(
                        'No categories match "$_searchQuery".',
                        style: textTheme.bodyMedium,
                      ),
                    const SizedBox(height: 24),

                    // 6. Featured topics
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 240),
                      child: _SectionHeader(
                        title: 'Featured Topics',
                        trailing: Text(
                          '${visibleTopics.length} available',
                          style: textTheme.labelMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (visibleTopics.isEmpty)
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
                                  'No topics found for your current filter.',
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  _clearSearch();
                                  setState(() => _selectedCategoryId = null);
                                },
                                child: const Text('Reset'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 270),
                        child: _AdaptiveGrid(
                          columns: topicColumns,
                          spacing: 12,
                          children: [
                            for (final FeaturedTopic topic in visibleTopics)
                              FeaturedTopicCard(
                                topic: topic,
                                isCompleted:
                                    _completedTopicIds.contains(topic.id),
                                onTap: () => _showTopicSheet(topic),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),

                    // 7. Daily tips
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 300),
                      child: _SectionHeader(
                        title: 'Daily Tips',
                        trailing: Icon(
                          Icons.auto_awesome_rounded,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 330),
                      child: DailyTipCard(
                        tip: currentTip,
                        tipIndex: _dailyTipIndex,
                        totalTips: DashboardData.dailyTips.length,
                        onNextTip: _nextTip,
                      ),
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Spacer(),
        ?trailing,
      ],
    );
  }
}

class _AdaptiveGrid extends StatelessWidget {
  const _AdaptiveGrid({
    required this.columns,
    required this.spacing,
    required this.children,
  });

  final int columns;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: spacing),
            children[i],
          ],
        ],
      );
    }

    final int rowCount = (children.length / columns).ceil();
    return Column(
      children: [
        for (int row = 0; row < rowCount; row++) ...[
          if (row > 0) SizedBox(height: spacing),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int col = 0; col < columns; col++) ...[
                  if (col > 0) SizedBox(width: spacing),
                  Expanded(
                    child: (row * columns + col < children.length)
                        ? children[row * columns + col]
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
}
