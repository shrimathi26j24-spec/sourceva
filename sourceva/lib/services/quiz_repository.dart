import 'dart:math';

import '../models/learning_topic.dart';
import 'json_loader_service.dart';

/// Loads Sourceva's 32 quiz questions from the local JSON asset.
class QuizRepository {
  QuizRepository._();

  static const String assetPath = 'assets/data/quiz_questions.json';
  static List<QuizQuestionItem>? _cache;

  static Future<List<QuizQuestionItem>> loadAllQuestions() async {
    if (_cache != null) {
      return _cache!;
    }
    final List<dynamic> rawList = await JsonLoaderService.loadList(assetPath);
    final List<QuizQuestionItem> parsed = rawList
        .whereType<Map<String, dynamic>>()
        .map(QuizQuestionItem.fromJson)
        .toList();
    _cache = parsed;
    return parsed;
  }

  static Future<List<QuizQuestionItem>> getQuizSession({
    String? categoryId,
    int? maxQuestions,
    Random? random,
  }) async {
    final List<QuizQuestionItem> all = await loadAllQuestions();
    final List<QuizQuestionItem> filtered = categoryId == null
        ? List<QuizQuestionItem>.from(all)
        : all.where((QuizQuestionItem q) => q.categoryId == categoryId).toList();

    filtered.shuffle(random ?? Random());
    if (maxQuestions != null && filtered.length > maxQuestions) {
      return filtered.sublist(0, maxQuestions);
    }
    return filtered;
  }
}
