import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../models/quiz_attempt.dart';
import '../utils/app_constants.dart';
import 'database_service.dart';

/// Persists profile info, onboarding status, topic progress, bookmarks,
/// verification checklist state, and quiz attempts in SQLite.
class AppPreferencesService {
  AppPreferencesService._();

  static final AppPreferencesService instance = AppPreferencesService._();

  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _userNameKey = 'user_display_name';
  static const String _verificationChecklistKey = 'verification_checklist_ids';
  static const String _bookmarkedReferencesKey = 'bookmarked_reference_ids';

  Future<bool> hasCompletedOnboarding() async {
    final String? value = await _readPreference(_onboardingCompletedKey);
    return value == 'true';
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _writePreference(_onboardingCompletedKey, completed ? 'true' : 'false');
  }

  Future<String> getUserName() async {
    final String? value = await _readPreference(_userNameKey);
    if (value == null || value.trim().isEmpty) {
      return AppConstants.defaultUserName;
    }
    return value.trim();
  }

  Future<void> setUserName(String name) async {
    final String trimmed = name.trim();
    await _writePreference(
      _userNameKey,
      trimmed.isEmpty ? AppConstants.defaultUserName : trimmed,
    );
  }

  Future<Set<String>> getCheckedVerificationSteps() async {
    final String? raw = await _readPreference(_verificationChecklistKey);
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

  Future<void> setCheckedVerificationSteps(Set<String> stepIds) async {
    await _writePreference(
      _verificationChecklistKey,
      jsonEncode(stepIds.toList()..sort()),
    );
  }

  Future<Set<String>> getBookmarkedReferenceIds() async {
    final String? raw = await _readPreference(_bookmarkedReferencesKey);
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

  Future<void> setBookmarkedReferenceIds(Set<String> refIds) async {
    await _writePreference(
      _bookmarkedReferencesKey,
      jsonEncode(refIds.toList()..sort()),
    );
  }

  Future<({Set<String> completed, Set<String> bookmarked})>
      getTopicProgress() async {
    final Set<String> completed = <String>{};
    final Set<String> bookmarked = <String>{};

    try {
      final Database db = await DatabaseService.instance.database;
      final List<Map<String, Object?>> rows =
          await db.query(DatabaseService.topicProgressTable);
      for (final Map<String, Object?> row in rows) {
        final String? id = row['topic_id'] as String?;
        if (id == null) {
          continue;
        }
        if ((row['is_completed'] as int?) == 1) {
          completed.add(id);
        }
        if ((row['is_bookmarked'] as int?) == 1) {
          bookmarked.add(id);
        }
      }
    } on MissingPluginException {
      // Ignore in environments without SQLite platform channels.
    } on DatabaseException {
      // Return empty sets gracefully on database error.
    } on StateError {
      // Ignore when databaseFactory is not initialized in unit/widget tests.
    }

    return (completed: completed, bookmarked: bookmarked);
  }

  Future<void> saveTopicState({
    required String topicId,
    required bool isCompleted,
    required bool isBookmarked,
  }) async {
    try {
      final Database db = await DatabaseService.instance.database;
      await db.insert(
        DatabaseService.topicProgressTable,
        {
          'topic_id': topicId,
          'is_completed': isCompleted ? 1 : 0,
          'is_bookmarked': isBookmarked ? 1 : 0,
          'updated_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on MissingPluginException {
      // Ignore in environments without SQLite platform channels.
    } on DatabaseException {
      // Keep UI interactions responsive.
    } on StateError {
      // Ignore in tests without databaseFactory.
    }
  }

  Future<List<QuizAttempt>> getQuizAttempts() async {
    try {
      final Database db = await DatabaseService.instance.database;
      final List<Map<String, Object?>> rows = await db.query(
        DatabaseService.quizAttemptsTable,
        orderBy: 'id DESC',
      );
      return rows.map(QuizAttempt.fromMap).toList();
    } on MissingPluginException {
      return <QuizAttempt>[];
    } on DatabaseException {
      return <QuizAttempt>[];
    } on StateError {
      return <QuizAttempt>[];
    }
  }

  Future<QuizAttempt> insertQuizAttempt(QuizAttempt attempt) async {
    try {
      final Database db = await DatabaseService.instance.database;
      final int id = await db.insert(
        DatabaseService.quizAttemptsTable,
        attempt.toMap(),
      );
      return QuizAttempt(
        id: id,
        category: attempt.category,
        score: attempt.score,
        total: attempt.total,
        percentage: attempt.percentage,
        completedAt: attempt.completedAt,
      );
    } on MissingPluginException {
      return attempt;
    } on DatabaseException {
      return attempt;
    } on StateError {
      return attempt;
    }
  }

  Future<void> clearLearningProgress() async {
    try {
      final Database db = await DatabaseService.instance.database;
      await db.delete(DatabaseService.topicProgressTable);
      await db.delete(DatabaseService.quizAttemptsTable);
      await _writePreference(_verificationChecklistKey, '[]');
      await _writePreference(_bookmarkedReferencesKey, '[]');
    } on MissingPluginException {
      // Ignore in environments without SQLite platform channels.
    } on DatabaseException {
      // Ignore errors gracefully.
    } on StateError {
      // Ignore in tests without databaseFactory.
    }
  }

  Future<String?> _readPreference(String key) async {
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

  Future<void> _writePreference(String key, String value) async {
    try {
      final Database db = await DatabaseService.instance.database;
      await db.insert(
        DatabaseService.preferencesTable,
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on MissingPluginException {
      // Ignore in environments without SQLite platform channels.
    } on DatabaseException {
      // Keep UI interactions non-blocking.
    } on StateError {
      // Ignore in tests without databaseFactory.
    }
  }
}
