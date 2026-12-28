import 'package:flutter/foundation.dart';

import '../models/quiz_attempt.dart';
import '../utils/app_constants.dart';
import 'app_preferences_service.dart';

/// Shared reactive state keeping Home, Learn, Quiz, References, Search, and
/// Profile synchronized with SQLite local storage.
class ProgressController extends ChangeNotifier {
  ProgressController({AppPreferencesService? preferences})
      : _preferences = preferences ?? AppPreferencesService.instance;

  final AppPreferencesService _preferences;

  String _userName = AppConstants.defaultUserName;
  Set<String> _completedTopicIds = <String>{};
  Set<String> _bookmarkedTopicIds = <String>{};
  Set<String> _bookmarkedReferenceIds = <String>{};
  Set<String> _checkedVerificationSteps = <String>{};
  List<QuizAttempt> _quizAttempts = <QuizAttempt>[];
  bool _isLoaded = false;

  String get userName => _userName;
  Set<String> get completedTopicIds => Set<String>.unmodifiable(_completedTopicIds);
  Set<String> get bookmarkedTopicIds => Set<String>.unmodifiable(_bookmarkedTopicIds);
  Set<String> get bookmarkedReferenceIds =>
      Set<String>.unmodifiable(_bookmarkedReferenceIds);
  Set<String> get checkedVerificationSteps =>
      Set<String>.unmodifiable(_checkedVerificationSteps);
  List<QuizAttempt> get quizAttempts => List<QuizAttempt>.unmodifiable(_quizAttempts);
  bool get isLoaded => _isLoaded;

  int get quizzesCompleted => _quizAttempts.length;

  double get averageQuizScore {
    if (_quizAttempts.isEmpty) {
      return 0.0;
    }
    final double sum = _quizAttempts.fold<double>(
      0.0,
      (double acc, QuizAttempt attempt) => acc + attempt.percentage,
    );
    return sum / _quizAttempts.length;
  }

  int get bestQuizScore {
    if (_quizAttempts.isEmpty) {
      return 0;
    }
    double best = 0;
    for (final QuizAttempt attempt in _quizAttempts) {
      if (attempt.percentage > best) {
        best = attempt.percentage;
      }
    }
    return best.round();
  }

  bool isTopicCompleted(String topicId) => _completedTopicIds.contains(topicId);

  bool isTopicBookmarked(String topicId) => _bookmarkedTopicIds.contains(topicId);

  bool isReferenceBookmarked(String refId) =>
      _bookmarkedReferenceIds.contains(refId);

  bool isVerificationStepChecked(String stepId) =>
      _checkedVerificationSteps.contains(stepId);

  Future<void> load() async {
    if (_isLoaded) {
      return;
    }
    final results = await Future.wait<Object>([
      _preferences.getUserName(),
      _preferences.getTopicProgress(),
      _preferences.getCheckedVerificationSteps(),
      _preferences.getBookmarkedReferenceIds(),
      _preferences.getQuizAttempts(),
    ]);

    _userName = results[0] as String;
    final ({Set<String> completed, Set<String> bookmarked}) topicProgress =
        results[1] as ({Set<String> completed, Set<String> bookmarked});
    _completedTopicIds = topicProgress.completed;
    _bookmarkedTopicIds = topicProgress.bookmarked;
    _checkedVerificationSteps = results[2] as Set<String>;
    _bookmarkedReferenceIds = results[3] as Set<String>;
    _quizAttempts = results[4] as List<QuizAttempt>;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> updateUserName(String name) async {
    final String cleaned =
        name.trim().isEmpty ? AppConstants.defaultUserName : name.trim();
    _userName = cleaned;
    notifyListeners();
    await _preferences.setUserName(cleaned);
  }

  Future<void> toggleTopicCompletion(String topicId) async {
    final Set<String> updated = Set<String>.from(_completedTopicIds);
    final bool nowCompleted = updated.add(topicId);
    if (!nowCompleted) {
      updated.remove(topicId);
    }
    _completedTopicIds = updated;
    notifyListeners();
    await _preferences.saveTopicState(
      topicId: topicId,
      isCompleted: nowCompleted,
      isBookmarked: _bookmarkedTopicIds.contains(topicId),
    );
  }

  Future<void> toggleTopicBookmark(String topicId) async {
    final Set<String> updated = Set<String>.from(_bookmarkedTopicIds);
    final bool nowBookmarked = updated.add(topicId);
    if (!nowBookmarked) {
      updated.remove(topicId);
    }
    _bookmarkedTopicIds = updated;
    notifyListeners();
    await _preferences.saveTopicState(
      topicId: topicId,
      isCompleted: _completedTopicIds.contains(topicId),
      isBookmarked: nowBookmarked,
    );
  }

  Future<void> toggleReferenceBookmark(String refId) async {
    final Set<String> updated = Set<String>.from(_bookmarkedReferenceIds);
    if (!updated.remove(refId)) {
      updated.add(refId);
    }
    _bookmarkedReferenceIds = updated;
    notifyListeners();
    await _preferences.setBookmarkedReferenceIds(updated);
  }

  Future<void> toggleVerificationStep(String stepId) async {
    final Set<String> updated = Set<String>.from(_checkedVerificationSteps);
    if (!updated.remove(stepId)) {
      updated.add(stepId);
    }
    _checkedVerificationSteps = updated;
    notifyListeners();
    await _preferences.setCheckedVerificationSteps(updated);
  }

  Future<void> resetVerificationChecklist() async {
    _checkedVerificationSteps = <String>{};
    notifyListeners();
    await _preferences.setCheckedVerificationSteps(_checkedVerificationSteps);
  }

  Future<QuizAttempt> recordQuizResult({
    required String category,
    required int score,
    required int total,
  }) async {
    final double percentage = total == 0 ? 0.0 : (score / total) * 100.0;
    final QuizAttempt attempt = QuizAttempt(
      category: category,
      score: score,
      total: total,
      percentage: percentage,
      completedAt: DateTime.now(),
    );
    final QuizAttempt saved = await _preferences.insertQuizAttempt(attempt);
    _quizAttempts = [saved, ..._quizAttempts];
    notifyListeners();
    return saved;
  }

  Future<void> resetAllProgress() async {
    _completedTopicIds = <String>{};
    _bookmarkedTopicIds = <String>{};
    _bookmarkedReferenceIds = <String>{};
    _checkedVerificationSteps = <String>{};
    _quizAttempts = <QuizAttempt>[];
    notifyListeners();
    await _preferences.clearLearningProgress();
  }
}
