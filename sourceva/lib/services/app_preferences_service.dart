import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import 'database_service.dart';

/// Stores lightweight app flags and learning progress in SQLite.
class AppPreferencesService {
  AppPreferencesService._();

  static final AppPreferencesService instance = AppPreferencesService._();

  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _completedTopicsKey = 'completed_topic_ids';

  Future<bool> hasCompletedOnboarding() async {
    final String? value = await _readValue(_onboardingCompletedKey);
    return value == 'true';
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _writeValue(_onboardingCompletedKey, completed ? 'true' : 'false');
  }

  Future<Set<String>> getCompletedTopicIds() async {
    final String? raw = await _readValue(_completedTopicsKey);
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

  Future<void> setCompletedTopicIds(Set<String> ids) async {
    await _writeValue(_completedTopicsKey, jsonEncode(ids.toList()..sort()));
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
