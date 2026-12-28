import 'package:flutter/foundation.dart';

import 'app_preferences_service.dart';

/// Shared reactive state holder preserving user progress across all tabs.
class ProgressController extends ChangeNotifier {
  ProgressController({AppPreferencesService? preferences})
      : _preferences = preferences ?? AppPreferencesService.instance;

  final AppPreferencesService _preferences;

  Set<String> _completedTopicIds = <String>{};
  Set<String> _bookmarkedReferenceIds = <String>{};
  int _bestQuizScore = 0;
  int _quizzesCompleted = 0;
  bool _isLoaded = false;

  Set<String> get completedTopicIds => Set<String>.unmodifiable(_completedTopicIds);
  Set<String> get bookmarkedReferenceIds =>
      Set<String>.unmodifiable(_bookmarkedReferenceIds);
  int get bestQuizScore => _bestQuizScore;
  int get quizzesCompleted => _quizzesCompleted;
  bool get isLoaded => _isLoaded;

  bool isTopicCompleted(String topicId) => _completedTopicIds.contains(topicId);

  bool isReferenceBookmarked(String refId) =>
      _bookmarkedReferenceIds.contains(refId);

  Future<void> load() async {
    if (_isLoaded) {
      return;
    }
    final List<Object> results = await Future.wait<Object>([
      _preferences.getCompletedTopicIds(),
      _preferences.getBookmarkedReferenceIds(),
      _preferences.getBestQuizScore(),
      _preferences.getQuizzesCompleted(),
    ]);

    _completedTopicIds = results[0] as Set<String>;
    _bookmarkedReferenceIds = results[1] as Set<String>;
    _bestQuizScore = results[2] as int;
    _quizzesCompleted = results[3] as int;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> toggleTopicCompletion(String topicId) async {
    final Set<String> updated = Set<String>.from(_completedTopicIds);
    if (!updated.remove(topicId)) {
      updated.add(topicId);
    }
    _completedTopicIds = updated;
    notifyListeners();
    await _preferences.setCompletedTopicIds(updated);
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

  Future<void> recordQuizResult({
    required int score,
    required int total,
  }) async {
    final int percent = total == 0 ? 0 : ((score / total) * 100).round();
    _quizzesCompleted += 1;
    if (percent > _bestQuizScore) {
      _bestQuizScore = percent;
    }
    notifyListeners();
    await Future.wait<void>([
      _preferences.setQuizzesCompleted(_quizzesCompleted),
      _preferences.setBestQuizScore(_bestQuizScore),
    ]);
  }

  Future<void> resetAllProgress() async {
    _completedTopicIds = <String>{};
    _bookmarkedReferenceIds = <String>{};
    _bestQuizScore = 0;
    _quizzesCompleted = 0;
    notifyListeners();
    await _preferences.clearLearningProgress();
  }
}
