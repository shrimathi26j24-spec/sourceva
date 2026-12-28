import 'package:material_ui/material_ui.dart';

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String category;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class ReferenceGuide {
  const ReferenceGuide({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.checklist,
    required this.icon,
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final List<String> checklist;
  final IconData icon;
}
