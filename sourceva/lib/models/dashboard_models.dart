import 'package:material_ui/material_ui.dart';

class LearningCategory {
  const LearningCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.topicCount,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final int topicCount;
}

class FeaturedTopic {
  const FeaturedTopic({
    required this.id,
    required this.categoryId,
    required this.categoryLabel,
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.durationMinutes,
    required this.level,
    required this.icon,
  });

  final String id;
  final String categoryId;
  final String categoryLabel;
  final String title;
  final String summary;
  final List<String> keyPoints;
  final int durationMinutes;
  final String level;
  final IconData icon;
}

class DailyTip {
  const DailyTip({
    required this.id,
    required this.label,
    required this.tip,
    required this.sourceNote,
  });

  final String id;
  final String label;
  final String tip;
  final String sourceNote;
}
