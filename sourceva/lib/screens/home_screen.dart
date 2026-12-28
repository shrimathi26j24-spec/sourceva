import 'package:material_ui/material_ui.dart';

import '../data/dashboard_data.dart';
import '../data/learning_topics_data.dart';
import '../models/dashboard_models.dart';
import '../models/learning_topic.dart';
import '../services/progress_controller.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/daily_tip_card.dart';
import '../widgets/learning_progress_card.dart';
import '../widgets/shortcut_action_card.dart';
import '../widgets/sourceva_logo.dart';
import 'government_info_screen.dart';
import 'public_info_guide_screen.dart';
import 'search_screen.dart';
import 'source_verification_guide_screen.dart';
import 'topic_detail_screen.dart';

/// Main Home Dashboard featuring personalized welcome message, working global
/// search trigger, learning progress, Quiz & Reference shortcuts, all 8
/// learning categories, featured topics, dedicated guides, and daily tips.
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
  late final ProgressController _progress;
  late final bool _ownsProgress;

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
    super.dispose();
  }

  void _onProgressChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _nextTip() {
    setState(() {
      _dailyTipIndex = (_dailyTipIndex + 1) % DashboardData.dailyTips.length;
    });
  }

  void _openTopic(String topicId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TopicDetailScreen(
          initialTopicId: topicId,
          progress: _progress,
        ),
      ),
    );
  }

  void _openNextTopic() {
    final LearningTopic next = LearningTopicsData.topics.firstWhere(
      (LearningTopic t) => !_progress.isTopicCompleted(t.id),
      orElse: () => LearningTopicsData.topics.first,
    );
    _openTopic(next.id);
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(progress: _progress),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool effectiveDarkMode = colorScheme.brightness == Brightness.dark;

    final List<LearningTopic> allTopics = LearningTopicsData.topics;
    final List<LearningTopic> featured = LearningTopicsData.featuredTopics;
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
          IconButton(
            tooltip: 'Search',
            onPressed: _openSearch,
            icon: const Icon(Icons.search_rounded),
          ),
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
            final int categoryColumns =
                width >= Responsive.mediumBreakpoint ? 4 : 2;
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
                            'Welcome, ${_progress.userName}!',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppConstants.appTagline,
                            style: textTheme.bodyLarge?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. Search bar opening live offline SearchScreen
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 50),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLarge),
                          side: BorderSide(color: colorScheme.outlineVariant),
                        ),
                        child: InkWell(
                          onTap: _openSearch,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search_rounded,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Search topics, definitions, guides...',
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 3. Learning progress
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 90),
                      child: LearningProgressCard(
                        completedCount: _progress.completedTopicIds.length,
                        totalCount: allTopics.length,
                        onContinueTap: _openNextTopic,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 4. Quiz & Reference shortcuts
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 130),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: ShortcutActionCard(
                                title: 'Quiz Shortcut',
                                subtitle: '32 practice questions',
                                icon: Icons.quiz_rounded,
                                isPrimary: true,
                                onTap: () => widget.onNavigateToTab?.call(2),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ShortcutActionCard(
                                title: 'References',
                                subtitle: 'Links, guides & FAQs',
                                icon: Icons.bookmarks_rounded,
                                onTap: () => widget.onNavigateToTab?.call(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // 5. Dedicated guides strip
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 160),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _GuidePill(
                              icon: Icons.public_rounded,
                              label: 'Public Info Guide',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const PublicInfoGuideScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _GuidePill(
                              icon: Icons.fact_check_rounded,
                              label: 'Verification Checklist',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => SourceVerificationGuideScreen(
                                    progress: _progress,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _GuidePill(
                              icon: Icons.account_balance_rounded,
                              label: 'Govt Procedures',
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const GovernmentInfoScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 6. All 8 Learning Categories
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 190),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Learning Categories',
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleLarge,
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => widget.onNavigateToTab?.call(1),
                            child: const Text('View all'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 220),
                      child: _AdaptiveGrid(
                        columns: categoryColumns,
                        spacing: 10,
                        children: [
                          for (final LearningTopic topic in allTopics)
                            _CompactCategoryTile(
                              topic: topic,
                              isCompleted: _progress.isTopicCompleted(topic.id),
                              onTap: () => _openTopic(topic.id),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 7. Featured Topics
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 250),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Featured Topics',
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleLarge,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${featured.length} highlighted',
                            style: textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 280),
                      child: _AdaptiveGrid(
                        columns: topicColumns,
                        spacing: 12,
                        children: [
                          for (final LearningTopic topic in featured)
                            PressScaleCard(
                              onTap: () => _openTopic(topic.id),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: _progress
                                                    .isTopicCompleted(topic.id)
                                                ? colorScheme.primary
                                                : colorScheme.primaryContainer,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            _progress.isTopicCompleted(topic.id)
                                                ? Icons.check_rounded
                                                : topic.icon,
                                            size: 20,
                                            color: _progress
                                                    .isTopicCompleted(topic.id)
                                                ? colorScheme.onPrimary
                                                : colorScheme
                                                    .onPrimaryContainer,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          '${topic.durationMinutes} min · ${topic.level}',
                                          style: textTheme.labelMedium,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      topic.title,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      topic.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 8. Daily Tips
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 310),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Daily Learning Tip',
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleLarge,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 340),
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

class _GuidePill extends StatelessWidget {
  const _GuidePill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return ActionChip(
      avatar: Icon(icon, size: 17, color: colorScheme.primary),
      label: Text(label),
      onPressed: onTap,
    );
  }
}

class _CompactCategoryTile extends StatelessWidget {
  const _CompactCategoryTile({
    required this.topic,
    required this.isCompleted,
    required this.onTap,
  });

  final LearningTopic topic;
  final bool isCompleted;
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
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? colorScheme.primary
                          : colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      isCompleted ? Icons.check_rounded : topic.icon,
                      size: 19,
                      color: isCompleted
                          ? colorScheme.onPrimary
                          : colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '0${topic.order}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                topic.shortTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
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
