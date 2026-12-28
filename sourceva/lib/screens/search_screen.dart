import 'package:material_ui/material_ui.dart';

import '../data/learning_topics_data.dart';
import '../data/reference_data.dart';
import '../models/learning_topic.dart';
import '../services/link_launcher_service.dart';
import '../services/progress_controller.dart';
import '../utils/responsive.dart';
import '../widgets/dashboard_search_bar.dart';
import 'government_info_screen.dart';
import 'public_info_guide_screen.dart';
import 'source_verification_guide_screen.dart';
import 'topic_detail_screen.dart';

/// Global offline search across learning topics, definitions, guides,
/// government information concepts, official portals, and FAQs.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.progress,
    this.initialQuery = '',
  });

  final ProgressController progress;
  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  late String _query;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String q = _query.trim().toLowerCase();

    final List<LearningTopic> matchingTopics = LearningTopicsData.topics.where((t) {
      if (q.isEmpty) {
        return true;
      }
      return t.title.toLowerCase().contains(q) ||
          t.shortTitle.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q) ||
          t.simpleExplanation.toLowerCase().contains(q);
    }).toList();

    final List<DefinitionItem> matchingDefinitions =
        ReferenceData.definitions.where((d) {
      if (q.isEmpty) {
        return false;
      }
      return d.term.toLowerCase().contains(q) ||
          d.definition.toLowerCase().contains(q) ||
          d.category.toLowerCase().contains(q);
    }).toList();

    final List<OfficialLink> matchingLinks =
        ReferenceData.officialLinks.where((l) {
      if (q.isEmpty) {
        return false;
      }
      return l.name.toLowerCase().contains(q) ||
          l.organization.toLowerCase().contains(q) ||
          l.description.toLowerCase().contains(q) ||
          l.url.toLowerCase().contains(q);
    }).toList();

    final List<FaqItem> matchingFaqs = ReferenceData.faqs.where((f) {
      if (q.isEmpty) {
        return false;
      }
      return f.question.toLowerCase().contains(q) ||
          f.answer.toLowerCase().contains(q);
    }).toList();

    final bool showGuideLinks = q.isEmpty ||
        'public information source guide'.contains(q) ||
        'source verification checklist'.contains(q) ||
        'government information procedures'.contains(q);

    final bool noResults = matchingTopics.isEmpty &&
        matchingDefinitions.isEmpty &&
        matchingLinks.isEmpty &&
        matchingFaqs.isEmpty &&
        !showGuideLinks;

    return Scaffold(
      appBar: AppBar(title: const Text('Search Sourceva')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              padding: Responsive.pagePadding(constraints.maxWidth),
              child: ResponsiveContainer(
                maxWidth: 760,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DashboardSearchBar(
                      controller: _controller,
                      query: _query,
                      onChanged: (String value) => setState(() => _query = value),
                      onClear: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    ),
                    const SizedBox(height: 18),
                    if (noResults)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 40,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No results found for "$_query"',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Try searching for "domain", "checklist", "open data", "government", or "misinformation".',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else ...[
                      if (matchingTopics.isNotEmpty) ...[
                        Text(
                          'Learning Topics (${matchingTopics.length})',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        for (final LearningTopic topic in matchingTopics)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                leading: Icon(
                                  topic.icon,
                                  color: colorScheme.primary,
                                ),
                                title: Text(
                                  topic.title,
                                  style: textTheme.titleSmall,
                                ),
                                subtitle: Text(
                                  topic.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => TopicDetailScreen(
                                        initialTopicId: topic.id,
                                        progress: widget.progress,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (showGuideLinks) ...[
                        Text('Guides & Tools', style: textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              ListTile(
                                leading: Icon(
                                  Icons.public_rounded,
                                  color: colorScheme.primary,
                                ),
                                title:
                                    const Text('Public Information Source Guide'),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const PublicInfoGuideScreen(),
                                  ),
                                ),
                              ),
                              const Divider(),
                              ListTile(
                                leading: Icon(
                                  Icons.fact_check_rounded,
                                  color: colorScheme.primary,
                                ),
                                title: const Text(
                                  'Source Verification Checklist',
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        SourceVerificationGuideScreen(
                                      progress: widget.progress,
                                    ),
                                  ),
                                ),
                              ),
                              const Divider(),
                              ListTile(
                                leading: Icon(
                                  Icons.account_balance_rounded,
                                  color: colorScheme.primary,
                                ),
                                title: const Text(
                                  'Government Information Guide',
                                ),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const GovernmentInfoScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (matchingDefinitions.isNotEmpty) ...[
                        Text(
                          'Definitions (${matchingDefinitions.length})',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        for (final DefinitionItem def in matchingDefinitions)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: ListTile(
                                leading: Icon(
                                  Icons.menu_book_rounded,
                                  color: colorScheme.primary,
                                ),
                                title: Text(
                                  def.term,
                                  style: textTheme.titleSmall,
                                ),
                                subtitle: Text(def.definition),
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (matchingLinks.isNotEmpty) ...[
                        Text(
                          'Official Portals (${matchingLinks.length})',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        for (final OfficialLink link in matchingLinks)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                leading: Icon(
                                  Icons.open_in_new_rounded,
                                  color: colorScheme.primary,
                                ),
                                title: Text(
                                  link.name,
                                  style: textTheme.titleSmall,
                                ),
                                subtitle: Text(
                                  '${link.organization}\n${link.url}',
                                ),
                                isThreeLine: true,
                                onTap: () => LinkLauncherService.openOfficialUrl(
                                  context,
                                  link.url,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                      ],
                      if (matchingFaqs.isNotEmpty) ...[
                        Text(
                          'FAQs (${matchingFaqs.length})',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        for (final FaqItem faq in matchingFaqs)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: ListTile(
                                title: Text(
                                  faq.question,
                                  style: textTheme.titleSmall,
                                ),
                                subtitle: Text(faq.answer),
                              ),
                            ),
                          ),
                      ],
                    ],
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
