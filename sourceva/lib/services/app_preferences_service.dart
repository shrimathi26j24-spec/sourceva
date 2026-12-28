import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import 'database_service.dart';

/// Stores lightweight app flags, learning progress, quiz stats, and bookmarks in SQLite.
class AppPreferencesService {
  AppPreferencesService._();

  static final AppPreferencesService instance = AppPreferencesService._();

  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _completedTopicsKey = 'completed_topic_ids';
  static const String _bookmarkedRefsKey = 'bookmarked_reference_ids';
  static const String _bestQuizScoreKey = 'best_quiz_score';
  static const String _quizzesCompletedKey = 'quizzes_completed';
  static const String _lastTabIndexKey = 'last_tab_index';

  Future<bool> hasCompletedOnboarding() async {
    final String? value = await _readValue(_onboardingCompletedKey);
    return value == 'true';
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _writeValue(_onboardingCompletedKey, completed ? 'true' : 'false');
  }

  Future<Set<String>> getCompletedTopicIds() async {
    return _readStringSet(_completedTopicsKey);
  }

  Future<void> setCompletedTopicIds(Set<String> ids) async {
    await _writeStringSet(_completedTopicsKey, ids);
  }

  Future<Set<String>> getBookmarkedReferenceIds() async {
    return _readStringSet(_bookmarkedRefsKey);
  }

  Future<void> setBookmarkedReferenceIds(Set<String> ids) async {
    await _writeStringSet(_bookmarkedRefsKey, ids);
  }

  Future<int> getBestQuizScore() async {
    final String? raw = await _readValue(_bestQuizScoreKey);
    return int.tryParse(raw ?? '') ?? 0;
  }

  Future<void> setBestQuizScore(int score) async {
    await _writeValue(_bestQuizScoreKey, score.toString());
  }

  Future<int> getQuizzesCompleted() async {
    final String? raw = await _readValue(_quizzesCompletedKey);
    return int.tryParse(raw ?? '') ?? 0;
  }

  Future<void> setQuizzesCompleted(int count) async {
    await _writeValue(_quizzesCompletedKey, count.toString());
  }

  Future<int> getLastTabIndex() async {
    final String? raw = await _readValue(_lastTabIndexKey);
    return int.tryParse(raw ?? '') ?? 0;
  }

  Future<void> setLastTabIndex(int index) async {
    await _writeValue(_lastTabIndexKey, index.toString());
  }

  Future<void> clearLearningProgress() async {
    await _writeStringSet(_completedTopicsKey, <String>{});
    await _writeStringSet(_bookmarkedRefsKey, <String>{});
    await _writeValue(_bestQuizScoreKey, '0');
    await _writeValue(_quizzesCompletedKey, '0');
  }

  Future<Set<String>> _readStringSet(String key) async {
    final String? raw = await _readValue(key);
    if (raw == null || raw.isEmpty) {
      return <String>{};
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        return decoded.whereType<String>().toSet();
      }
      return <String>{};
    } on FormatException {
      return <String>{};
    }
  }

  Future<void> _writeStringSet(String key, Set<String> ids) async {
    await _writeValue(key, jsonEncode(ids.toList()..sort()));
  }

  Future<String?> _readValue(String key) async {
    try {
      final Database db = await DatabaseService.instance.database;
      final List<Map<String, Object?>> rows = await db.query(
        DatabaseService.preferencesTable,
        columns: ['value'],
        where: 'key = ?',
        whereArgs: [key],
        limit: 1,
      );
      if (rows.isEmpty) {
        return null;
      }
      return rows.first['value'] as String?;
    } on MissingPluginException {
      return null;
    } on DatabaseException {
      return null;
    } on StateError {
      return null;
    }
  }

  Future<void> _writeValue(String key, String value) async {
    try {
      final Database db = await DatabaseService.instance.database;
      await db.insert(
        DatabaseService.preferencesTable,
        {
          'key': key,
          'value': value,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on MissingPluginException {
      // Ignore in environments without SQLite platform channels (e.g., tests).
    } on DatabaseException {
      // Keep UI interactions non-blocking if local persistence fails.
    } on StateError {
      // Ignore when sqflite's databaseFactory is not initialized (e.g., tests).
    }
  }
}
