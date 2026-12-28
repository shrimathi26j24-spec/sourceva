import 'package:material_ui/material_ui.dart';

import '../data/reference_data.dart';
import '../models/learning_topic.dart';
import '../services/link_launcher_service.dart';
import '../services/progress_controller.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/dashboard_search_bar.dart';
import 'government_info_screen.dart';
import 'public_info_guide_screen.dart';
import 'source_verification_guide_screen.dart';

/// Reference Materials tab containing guides, definitions, terminology,
/// interactive verification checklist shortcut, verified official links, and FAQs.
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
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final String q = _query.trim().toLowerCase();

    final List<DefinitionItem> definitions = ReferenceData.definitions
        .where(
          (DefinitionItem d) =>
              q.isEmpty ||
              d.term.toLowerCase().contains(q) ||
              d.definition.toLowerCase().contains(q) ||
              d.category.toLowerCase().contains(q),
        )
        .toList();

    final List<OfficialLink> links = ReferenceData.officialLinks
        .where(
          (OfficialLink l) =>
              q.isEmpty ||
              l.name.toLowerCase().contains(q) ||
              l.organization.toLowerCase().contains(q) ||
              l.region.toLowerCase().contains(q),
        )
        .toList();

    final List<FaqItem> faqs = ReferenceData.faqs
        .where(
          (FaqItem f) =>
              q.isEmpty ||
              f.question.toLowerCase().contains(q) ||
              f.answer.toLowerCase().contains(q),
        )
        .toList();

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
                    'Definitions, verification checklist, verified official links, and FAQs.',
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DashboardSearchBar(
                    controller: _searchController,
                    query: _query,
                    onChanged: (String value) => setState(() => _query = value),
                    onClear: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
                  const SizedBox(height: 20),

                  // Dedicated guides
                  Text('Dedicated Guides', style: textTheme.titleLarge),
                  const SizedBox(height: 10),
                  _GuideLinkTile(
                    icon: Icons.public_rounded,
                    title: 'Public Information Source Guide',
                    subtitle: 'Types, official vs. unofficial, and examples',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PublicInfoGuideScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _GuideLinkTile(
                    icon: Icons.fact_check_rounded,
                    title: 'Source Verification Checklist',
                    subtitle: 'Interactive 7-step educational guide',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SourceVerificationGuideScreen(
                          progress: widget.progress,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _GuideLinkTile(
                    icon: Icons.account_balance_rounded,
                    title: 'Government Information Guide',
                    subtitle: 'Departments, procedures, eligibility, and tracking',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const GovernmentInfoScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Verified Official Links
                  Text('Official Government Links', style: textTheme.titleLarge),
                  const SizedBox(height: 10),
                  if (links.isEmpty)
                    Text('No official links match "$_query".',
                        style: textTheme.bodyMedium)
                  else
                    for (final OfficialLink link in links)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            leading: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.open_in_new_rounded,
                                color: colorScheme.onPrimaryContainer,
                                size: 20,
                              ),
                            ),
                            title: Text(link.name, style: textTheme.titleSmall),
                            subtitle: Text(
                              '${link.organization} · ${link.region}\n${link.url}',
                              style: textTheme.bodyMedium,
                            ),
                            isThreeLine: true,
                            onTap: () => LinkLauncherService.openOfficialUrl(
                              context,
                              link.url,
                            ),
                          ),
                        ),
                      ),
                  const SizedBox(height: 20),

                  // Definitions & Terminology
                  Text(
                    'Definitions & Terminology',
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  if (definitions.isEmpty)
                    Text('No definitions match "$_query".',
                        style: textTheme.bodyMedium)
                  else
                    for (final DefinitionItem def in definitions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        def.term,
                                        style: textTheme.titleMedium,
                                      ),
                                    ),
                                    Chip(
                                      label: Text(def.category),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(def.definition, style: textTheme.bodyMedium),
                              ],
                            ),
                          ),
                        ),
                      ),
                  const SizedBox(height: 20),

                  // FAQs
                  Text(
                    'Frequently Asked Questions',
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  if (faqs.isEmpty)
                    Text('No FAQs match "$_query".', style: textTheme.bodyMedium)
                  else
                    for (final FaqItem faq in faqs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLarge),
                            side: BorderSide(color: colorScheme.outlineVariant),
                          ),
                          child: Theme(
                            data: Theme.of(context)
                                .copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              title: Text(
                                faq.question,
                                style: textTheme.titleSmall,
                              ),
                              childrenPadding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    faq.answer,
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
  }
}

class _GuideLinkTile extends StatelessWidget {
  const _GuideLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: colorScheme.onPrimaryContainer),
        ),
        title: Text(title, style: textTheme.titleSmall),
        subtitle: Text(subtitle, style: textTheme.bodyMedium),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
