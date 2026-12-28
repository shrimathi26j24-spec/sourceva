import 'package:material_ui/material_ui.dart';

import '../data/reference_data.dart';
import '../models/learning_topic.dart';
import '../services/link_launcher_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';

/// Dedicated section explaining government departments, portals, public
/// services, procedures, eligibility, required documents, and status tracking.
class GovernmentInfoScreen extends StatelessWidget {
  const GovernmentInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Government Information')),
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
                            Icons.account_balance_rounded,
                            color: AppColors.lightGreen,
                            size: 34,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Understanding Government Information & Services',
                            style: textTheme.headlineSmall?.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Examples below explain typical workflows. Always confirm exact fees, rules, and document lists on the official portal for your region.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.lightGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _InfoBlock(
                      icon: Icons.domain_rounded,
                      title: 'Government Departments',
                      body:
                          'Public responsibilities are grouped into ministries and departments (such as Education, Health, Transport, Finance, and Citizen Services). Identifying the correct department ensures you read current rules from the right authority.',
                      example:
                          'Illustrative example: Checking a transport department portal for vehicle rules rather than a general blog.',
                    ),
                    const SizedBox(height: 12),
                    const _InfoBlock(
                      icon: Icons.web_rounded,
                      title: 'Government Portals',
                      body:
                          'National and regional portals organize links to official departments, announcements, open data, and digital services in one directory so citizens do not have to guess website addresses.',
                      example:
                          'Official example: National Portal of India (india.gov.in), USA.gov, and GOV.UK.',
                    ),
                    const SizedBox(height: 12),
                    const _InfoBlock(
                      icon: Icons.support_agent_rounded,
                      title: 'Public Service Information',
                      body:
                          'Official service pages explain what a service provides, who oversees it, published processing timelines, and official fees—helping citizens avoid unofficial intermediaries.',
                      example:
                          'Illustrative example: Reading official fee schedules directly on the portal before paying online.',
                    ),
                    const SizedBox(height: 12),
                    const _InfoBlock(
                      icon: Icons.alt_route_rounded,
                      title: 'Application Procedures',
                      body:
                          'Typical digital procedures follow five clear stages: read official instructions, verify eligibility, gather documents, submit through the official portal, and track status using the issued receipt.',
                      example:
                          'Illustrative example: Saving a confirmation PDF immediately after submitting a request.',
                    ),
                    const SizedBox(height: 12),
                    const _InfoBlock(
                      icon: Icons.checklist_rounded,
                      title: 'Eligibility Requirements',
                      body:
                          'Eligibility criteria describe who qualifies to apply for a service or program. Because criteria vary by agency, year, and location, never rely on outdated screenshots.',
                      example:
                          'Illustrative example: Criteria often specify age range, residency, or prior registration status.',
                    ),
                    const SizedBox(height: 12),
                    const _InfoBlock(
                      icon: Icons.folder_open_rounded,
                      title: 'Required Documents',
                      body:
                          'Agencies list exact supporting documents and accepted file formats (such as PDF or JPG). Reviewing clarity, expiry dates, and file-size limits ahead of time prevents avoidable delays.',
                      example:
                          'Illustrative example: Always confirm the latest document checklist on the issuing agency website.',
                    ),
                    const SizedBox(height: 12),
                    const _InfoBlock(
                      icon: Icons.track_changes_rounded,
                      title: 'Application Status Information',
                      body:
                          'After submission, most official portals issue a unique reference or acknowledgment number. Enter it only on the official portal’s tracking page—never through unsolicited SMS links.',
                      example:
                          'Illustrative example: Bookmarking the official "Track Status" page right after applying.',
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Verified Official Reference Links',
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    for (final OfficialLink link in ReferenceData.officialLinks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                Icons.open_in_new_rounded,
                                size: 20,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                            title: Text(link.name, style: textTheme.titleSmall),
                            subtitle: Text(
                              '${link.organization}\n${link.url}',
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

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.icon,
    required this.title,
    required this.body,
    required this.example,
  });

  final IconData icon;
  final String title;
  final String body;
  final String example;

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
                Expanded(child: Text(title, style: textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 10),
            Text(body, style: textTheme.bodyLarge),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                example,
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
