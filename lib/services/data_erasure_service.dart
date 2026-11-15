<<<<<<< HEAD
import 'package:firebase_auth/firebase_auth.dart';
=======
>>>>>>> origin/main
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';
<<<<<<< HEAD
import 'local_storage_service.dart';
=======
>>>>>>> origin/main

/// Service implementing the Maternal "Right to Erasure" per SRDS §4.2.7.
///
/// Guarantees that mothers have full autonomy to permanently wipe
/// all on-device clinical records, medication histories, infant vitals,
/// and local preferences in a single atomic operation.
class DataErasureService {
  DataErasureService._internal();
  static final DataErasureService instance = DataErasureService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Retrieves counts of stored records across all local SQLite tables.
  Future<Map<String, int>> getStorageSummary() async {
    try {
      final db = await _dbHelper.database;
      final epds = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableEpdsAssessments}'),
          ) ?? 0;
      final questionnaires = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableInitialQuestionnaire}'),
          ) ?? 0;
      final meds = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableMedicationReminders}'),
          ) ?? 0;
      final growth = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableBabyGrowthRecords}'),
          ) ?? 0;
      final feeding = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableBabyFeedingSessions}'),
          ) ?? 0;

      return {
        'epds': epds,
        'questionnaires': questionnaires,
        'medications': meds,
        'growth': growth,
        'feeding': feeding,
        'total': epds + questionnaires + meds + growth + feeding,
      };
    } catch (e) {
      debugPrint('[DataErasureService] Error reading storage summary: $e');
      return {
        'epds': 0,
        'questionnaires': 0,
        'medications': 0,
        'growth': 0,
        'feeding': 0,
        'total': 0,
      };
    }
  }

  /// Permanently and irreversibly purges all local data per SRDS §4.2.7.
  Future<void> eraseAllLocalData() async {
    try {
<<<<<<< HEAD
      // 1. Wipe all user-specific Hive boxes from disk
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await LocalStorageService.instance.clearUserCache(uid);
      }

      // 2. Wipe all local SQLite tables atomically
      await _dbHelper.wipeAllData();

      // 3. Clear stored SharedPreferences while safely preserving language choice
=======
      // 1. Wipe all local SQLite tables atomically
      await _dbHelper.wipeAllData();

      // 2. Clear stored SharedPreferences while safely preserving language choice
>>>>>>> origin/main
      final prefs = await SharedPreferences.getInstance();
      final currentLang = prefs.getString('app_language') ?? 'en';

      await prefs.clear();

      // Restore language so UI does not flicker or crash
      await prefs.setString('app_language', currentLang);

      debugPrint('[DataErasureService] Successfully erased all local data per SRDS §4.2.7.');
    } catch (e) {
      debugPrint('[DataErasureService] Failed to erase local data: $e');
      rethrow;
    }
  }
}
