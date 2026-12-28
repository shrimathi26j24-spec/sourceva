import 'package:material_ui/material_ui.dart';

/// Complete educational topic model for each of Sourceva's 8 learning categories.
class LearningTopic {
  const LearningTopic({
    required this.id,
    required this.order,
    required this.title,
    required this.shortTitle,
    required this.description,
    required this.simpleExplanation,
    required this.importantPoints,
    required this.examples,
    required this.steps,
    required this.keyTakeaways,
    required this.durationMinutes,
    required this.level,
    required this.icon,
    this.isFeatured = false,
  });

  final String id;
  final int order;
  final String title;
  final String shortTitle;
  final String description;
  final String simpleExplanation;
  final List<String> importantPoints;
  final List<String> examples;
  final List<String> steps;
  final List<String> keyTakeaways;
  final int durationMinutes;
  final String level;
  final IconData icon;
  final bool isFeatured;
}

class OfficialLink {
  const OfficialLink({
    required this.id,
    required this.name,
    required this.organization,
    required this.description,
    required this.url,
    required this.region,
  });

  final String id;
  final String name;
  final String organization;
  final String description;
  final String url;
  final String region;
}

class DefinitionItem {
  const DefinitionItem({
    required this.term,
    required this.category,
    required this.definition,
  });

  final String term;
  final String category;
  final String definition;
}

class FaqItem {
  const FaqItem({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;
}

class VerificationStep {
  const VerificationStep({
    required this.id,
    required this.number,
    required this.title,
    required this.description,
    required this.tip,
    required this.icon,
  });

  final String id;
  final int number;
  final String title;
  final String description;
  final String tip;
  final IconData icon;
}

class QuizQuestionItem {
  const QuizQuestionItem({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String categoryId;
  final String categoryName;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  factory QuizQuestionItem.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawOptions = json['options'] as List<dynamic>;
    return QuizQuestionItem(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String,
      question: json['question'] as String,
      options: rawOptions.map((Object? e) => e.toString()).toList(),
      correctIndex: json['correctIndex'] as int,
      explanation: json['explanation'] as String,
    );
  }
}
