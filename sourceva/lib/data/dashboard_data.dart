import 'package:material_ui/material_ui.dart';

import '../models/dashboard_models.dart';

/// Curated offline starter content for the Sourceva Home Dashboard.
class DashboardData {
  DashboardData._();

  static const List<LearningCategory> categories = [
    LearningCategory(
      id: 'public_sources',
      title: 'Public Sources',
      subtitle: 'Records & portals',
      icon: Icons.account_balance_rounded,
      topicCount: 4,
    ),
    LearningCategory(
      id: 'verification',
      title: 'Verification',
      subtitle: 'Check credibility',
      icon: Icons.verified_user_rounded,
      topicCount: 4,
    ),
    LearningCategory(
      id: 'open_data',
      title: 'Open Data',
      subtitle: 'Read datasets',
      icon: Icons.dataset_rounded,
      topicCount: 3,
    ),
    LearningCategory(
      id: 'citations',
      title: 'Citations',
      subtitle: 'Trace origins',
      icon: Icons.format_quote_rounded,
      topicCount: 3,
    ),
  ];

  static const List<FeaturedTopic> featuredTopics = [
    FeaturedTopic(
      id: 'topic_official_portals',
      categoryId: 'public_sources',
      categoryLabel: 'Public Sources',
      title: 'How to Identify Official Government Portals',
      summary:
          'Recognize authentic public-sector domains, publication dates, and issuing departments before relying on a page.',
      keyPoints: [
        'Verify the official top-level domain and publishing agency name.',
        'Check the "Last Updated" date and archive notes for relevance.',
        'Cross-check contact details and legal disclosure pages.',
      ],
      durationMinutes: 5,
      level: 'Beginner',
      icon: Icons.public_rounded,
    ),
    FeaturedTopic(
      id: 'topic_lateral_reading',
      categoryId: 'verification',
      categoryLabel: 'Verification',
      title: 'Lateral Reading for Fast Fact-Checks',
      summary:
          'Open secondary trusted sources instead of judging a webpage solely by its own design or claims.',
      keyPoints: [
        'Leave the page briefly to search the author and organization.',
        'Compare key claims against at least two independent sources.',
        'Watch for emotional headlines or missing primary citations.',
      ],
      durationMinutes: 6,
      level: 'Beginner',
      icon: Icons.fact_check_rounded,
    ),
    FeaturedTopic(
      id: 'topic_open_datasets',
      categoryId: 'open_data',
      categoryLabel: 'Open Data',
      title: 'Reading Open Datasets Without Misinterpretation',
      summary:
          'Understand column definitions, collection windows, and sampling limits before drawing conclusions.',
      keyPoints: [
        'Read the dataset dictionary and methodology sheet first.',
        'Distinguish raw counts from percentages or per-capita rates.',
        'Note missing values and reporting lag across regions.',
      ],
      durationMinutes: 7,
      level: 'Intermediate',
      icon: Icons.analytics_rounded,
    ),
    FeaturedTopic(
      id: 'topic_primary_citations',
      categoryId: 'citations',
      categoryLabel: 'Citations',
      title: 'Tracing Claims Back to Primary Sources',
      summary:
          'Follow embedded links and references to confirm that summaries accurately reflect the original report.',
      keyPoints: [
        'Click through secondary articles to locate the original study or record.',
        'Check whether quotes preserve full surrounding context.',
        'Confirm publication year, sample scope, and revision history.',
      ],
      durationMinutes: 4,
      level: 'Beginner',
      icon: Icons.link_rounded,
    ),
  ];

  static const List<DailyTip> dailyTips = [
    DailyTip(
      id: 'tip_1',
      label: 'Daily Tip · Verify',
      tip: 'Always check the publication date first—accurate facts from years ago can still mislead in a current discussion.',
      sourceNote: 'Sourceva Research Habit',
    ),
    DailyTip(
      id: 'tip_2',
      label: 'Daily Tip · Find',
      tip: 'Use "About" and "Methodology" pages to see who funds, publishes, and reviews a public information portal.',
      sourceNote: 'Source Evaluation Guide',
    ),
    DailyTip(
      id: 'tip_3',
      label: 'Daily Tip · Understand',
      tip: 'When a chart looks dramatic, inspect the Y-axis scale and units before accepting the headline takeaway.',
      sourceNote: 'Data Literacy Basics',
    ),
  ];

  static const List<String> referenceQuickItems = [
    'Official Portal Domain Checklist',
    '5-Step Source Reliability Rubric',
    'Primary vs. Secondary Source Guide',
    'Open Data Glossary & Units',
  ];
}
