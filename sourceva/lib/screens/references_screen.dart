import 'package:material_ui/material_ui.dart';

import '../data/content_data.dart';
import '../models/content_models.dart';
import '../services/progress_controller.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/dashboard_search_bar.dart';

/// Offline reference hub with verification checklists and bookmarking.
class ReferencesScreen extends StatefulWidget {
  const ReferencesScreen({
    super.key,
    required this.progress,
  });

  final ProgressController progress;

  @override
  State<ReferencesScreen> createState() => _ReferencesScreenState();
}

class _ReferencesScreenState extends State<ReferencesScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ReferenceGuide> get _filteredGuides {
    final String query = _searchQuery.trim().toLowerCase();
    return ContentData.referenceGuides.where((ReferenceGuide guide) {
      if (_savedOnly && !widget.progress.isReferenceBookmarked(guide.id)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return guide.title.toLowerCase().contains(query) ||
          guide.summary.toLowerCase().contains(query) ||
          guide.category.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.progress,
      builder: (BuildContext context, _) {
        final List<ReferenceGuide> guides = _filteredGuides;
        final int savedCount = widget.progress.bookmarkedReferenceIds.length;

        return SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                padding: Responsive.pagePadding(constraints.maxWidth),
                child: ResponsiveContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('References', style: textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Quick checklists, rubrics, and source guides available offline.',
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
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          FilterChip(
                            label: const Text('All Guides'),
                            selected: !_savedOnly,
                            onSelected: (_) {
                              setState(() => _savedOnly = false);
                            },
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            avatar: const Icon(Icons.bookmark_rounded, size: 16),
                            label: Text('Saved ($savedCount)'),
                            selected: _savedOnly,
                            onSelected: (_) {
                              setState(() => _savedOnly = !_savedOnly);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (guides.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.bookmark_border_rounded,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _savedOnly
                                        ? 'No saved references yet. Tap the bookmark icon on any guide.'
                                        : 'No references match your search.',
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        for (int i = 0; i < guides.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          _ReferenceCard(
                            guide: guides[i],
                            isBookmarked: widget.progress
                                .isReferenceBookmarked(guides[i].id),
                            onToggleBookmark: () {
                              widget.progress
                                  .toggleReferenceBookmark(guides[i].id);
                            },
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

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({
    required this.guide,
    required this.isBookmarked,
    required this.onToggleBookmark,
  });

  final ReferenceGuide guide;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(guide.icon, color: colorScheme.onPrimaryContainer),
          ),
          title: Text(guide.title, style: textTheme.titleMedium),
          subtitle: Text(
            '${guide.category} · ${guide.checklist.length} points',
            style: textTheme.labelMedium,
          ),
          trailing: IconButton(
            tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark guide',
            onPressed: onToggleBookmark,
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
              color: isBookmarked
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(guide.summary, style: textTheme.bodyMedium),
            const SizedBox(height: 12),
            for (final String point in guide.checklist)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 17,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(point, style: textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
