import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import 'database_service.dart';

/// Stores lightweight app flags (such as onboarding completion) in SQLite.
class AppPreferencesService {
  AppPreferencesService._();

  static final AppPreferencesService instance = AppPreferencesService._();

  static const String _onboardingCompletedKey = 'onboarding_completed';

  Future<bool> hasCompletedOnboarding() async {
    try {
      final Database db = await DatabaseService.instance.database;
      final List<Map<String, Object?>> rows = await db.query(
        DatabaseService.preferencesTable,
        columns: ['value'],
        where: 'key = ?',
        whereArgs: [_onboardingCompletedKey],
        limit: 1,
      );
      if (rows.isEmpty) {
        return false;
      }
      return rows.first['value'] == 'true';
    } on MissingPluginException {
      return false;
    } on DatabaseException {
      return false;
    } on StateError {
      return false;
    }
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    try {
      final Database db = await DatabaseService.instance.database;
      await db.insert(
        DatabaseService.preferencesTable,
        {
          'key': _onboardingCompletedKey,
          'value': completed ? 'true' : 'false',
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on MissingPluginException {
      // Ignore in environments without SQLite platform channels (e.g., tests).
    } on DatabaseException {
      // Keep navigation non-blocking if local persistence fails.
    } on StateError {
      // Ignore when sqflite's databaseFactory is not initialized (e.g., tests).
    }
  }
}
