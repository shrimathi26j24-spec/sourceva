import 'package:material_ui/material_ui.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';

/// Dedicated educational guide explaining public information sources.
class PublicInfoGuideScreen extends StatelessWidget {
  const PublicInfoGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Public Information Guide')),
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
                          const Icon(
                            Icons.public_rounded,
                            size: 34,
                            color: AppColors.lightGreen,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'What is a Public Information Source?',
                            style: textTheme.headlineSmall?.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Any official record, notice, dataset, report, or portal made openly available to citizens so everyone can stay accurately informed.',
                            style: textTheme.bodyLarge?.copyWith(
                              color:
                                  AppColors.lightGreen.withValues(alpha: 0.92),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const _GuideCard(
                      icon: Icons.category_rounded,
                      title: 'Types of Public Information Sources',
                      points: [
                        'Official government portals and ministry directories.',
                        'Public notices, circulars, laws, and press releases.',
                        'Open data platforms sharing statistics and research datasets.',
                        'Public service portals explaining forms, eligibility, and tracking.',
                        'Educational libraries, census archives, and institutional reports.',
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Card(
                            color: colorScheme.primaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Official Sources',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Published directly by the responsible government agency or public body with accountable contact info and dates.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Unofficial Sources',
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Blogs, videos, or social posts that interpret or summarize news. Helpful for overview, but always verify against the official source.',
                                    style: textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _GuideCard(
                      icon: Icons.language_rounded,
                      title: 'Government Websites',
                      points: [
                        'Use reserved domains such as .gov, .gov.in, .nic.in, or .gov.uk.',
                        'Display official emblems, ministry names, and privacy policies.',
                        'Keep updated notices, guidelines, and downloadable PDFs.',
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _GuideCard(
                      icon: Icons.support_agent_rounded,
                      title: 'Public Service Portals',
                      points: [
                        'Explain how citizens access registrations, certificates, or benefits.',
                        'List official fees, deadlines, eligibility notes, and required documents.',
                        'Provide secure reference numbers for checking application status.',
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _GuideCard(
                      icon: Icons.health_and_safety_rounded,
                      title: 'Why Reliable Information Matters',
                      points: [
                        'Protects you from scams, fake fees, and misleading instructions.',
                        'Saves time by helping you prepare accurate documents the first time.',
                        'Prevents spreading rumors or outdated rules to family and friends.',
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _GuideCard(
                      icon: Icons.menu_book_rounded,
                      title: 'Examples of Public Information Sources',
                      points: [
                        'National Portal of India (www.india.gov.in)',
                        'Open Government Data Platform India (data.gov.in)',
                        'Press Information Bureau (pib.gov.in)',
                        'Official US Government Guide (www.usa.gov)',
                        'Official UK Government Portal (www.gov.uk)',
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
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.icon,
    required this.title,
    required this.points,
  });

  final IconData icon;
  final String title;
  final List<String> points;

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
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    size: 19,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title, style: textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < points.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: i == points.length - 1 ? 0 : 8),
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
                      child: Text(points[i], style: textTheme.bodyLarge),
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
