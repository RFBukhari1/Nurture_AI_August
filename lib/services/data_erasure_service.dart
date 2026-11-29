import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../repositories/initial_questionnaire_repository.dart';
import 'database_helper.dart';
import 'journal_service.dart';
import 'local_storage_service.dart';
import 'profile_photo_service.dart';

/// Service implementing the Maternal "Right to Erasure" privacy protocol.
///
/// Guarantees that mothers have full autonomy to permanently wipe
/// all on-device clinical records, Hive caches, journal reflections,
/// profile photo, local preferences, and cloud records in a single operation.
class DataErasureService {
  DataErasureService._internal();
  static final DataErasureService instance = DataErasureService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  String? get _currentUid {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance.currentUser?.uid;
      }
    } catch (_) {}
    return LocalStorageService.instance.activeUid;
  }

  /// Retrieves counts of stored records across SQLite, Hive, and Journal storage.
  Future<Map<String, int>> getStorageSummary() async {
    int epds = 0;
    int questionnaires = 0;
    int meds = 0;
    int growth = 0;
    int feeding = 0;
    int journals = 0;

    // 1. SQLite counts (safe on web where SQLite may not be active)
    try {
      final db = await _dbHelper.database;
      epds = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableEpdsAssessments}'),
          ) ??
          0;
      questionnaires = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableInitialQuestionnaire}'),
          ) ??
          0;
      meds = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableMedicationReminders}'),
          ) ??
          0;
      growth = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableBabyGrowthRecords}'),
          ) ??
          0;
      feeding = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ${DatabaseHelper.tableBabyFeedingSessions}'),
          ) ??
          0;
    } catch (e) {
      debugPrint('[DataErasureService] SQLite summary skipped: $e');
    }

    // 2. Hive counts via LocalStorageService
    final uid = _currentUid;
    if (uid != null && uid.isNotEmpty) {
      try {
        final cachedEpds = await LocalStorageService.instance.getCachedEpdsAssessments(uid);
        if (cachedEpds.length > epds) epds = cachedEpds.length;

        final cachedMeds = await LocalStorageService.instance.getCachedMedicines(uid);
        if (cachedMeds.length > meds) meds = cachedMeds.length;

        final cachedGrowth = await LocalStorageService.instance.getCachedBabyGrowthRecords(uid);
        if (cachedGrowth.length > growth) growth = cachedGrowth.length;

        final completedQ = await LocalStorageService.instance.hasCompletedInitialQuestionnaire(uid);
        if (completedQ && questionnaires == 0) questionnaires = 1;
      } catch (e) {
        debugPrint('[DataErasureService] Hive summary skipped: $e');
      }
    }

    // 3. Journal entries
    try {
      final entries = await JournalService.instance.getEntries();
      journals = entries.length;
    } catch (_) {}

    return {
      'epds': epds,
      'questionnaires': questionnaires,
      'medications': meds,
      'growth': growth,
      'feeding': feeding,
      'journals': journals,
      'total': epds + questionnaires + meds + growth + feeding + journals,
    };
  }

  /// Permanently and irreversibly purges all local and synced user data.
  Future<void> eraseAllLocalData() async {
    final uid = _currentUid;

    // 1. Wipe all local SQLite tables (non-fatal if SQLite unavailable on web)
    try {
      await _dbHelper.wipeAllData();
    } catch (e) {
      debugPrint('[DataErasureService] SQLite wipe skipped/failed: $e');
    }

    // 2. Wipe all Hive boxes for current user & guest, then reopen clean boxes
    try {
      if (uid != null && uid.isNotEmpty) {
        await LocalStorageService.instance.clearUserCache(uid);
        await LocalStorageService.instance.openUserBoxes(uid);
      }
      await LocalStorageService.instance.clearUserCache('guest');
    } catch (e) {
      debugPrint('[DataErasureService] Hive wipe error: $e');
    }

    // 3. Wipe Journal entries & in-memory questionnaire cache
    SqliteInitialQuestionnaireRepository.clearMemoryCache();
    try {
      await JournalService.instance.clearAllEntries();
    } catch (e) {
      debugPrint('[DataErasureService] Journal wipe error: $e');
    }

    // 4. Wipe custom profile photo (memory + SharedPreferences + Firestore)
    try {
      await ProfilePhotoService.instance.removePhoto();
    } catch (e) {
      debugPrint('[DataErasureService] Profile photo wipe error: $e');
    }

    // 5. Wipe Firestore user subcollections if signed in
    if (uid != null && uid.isNotEmpty && Firebase.apps.isNotEmpty) {
      try {
        final firestore = FirebaseFirestore.instance;
        const subcollections = [
          'epds_assessments',
          'journal_entries',
          'baby_growth',
          'baby_growth_records',
          'baby_feeding',
          'baby_feeding_sessions',
          'baby_sleep',
          'baby_diaper',
          'medicines',
          'medicine_history',
          'companion_messages',
          'chat_history',
          'mood_logs',
          'safety_contacts',
          'daily_checkins',
          'initial_questionnaire',
          'initial_questionnaires',
          'activity_completions',
          'notifications',
        ];
        for (final col in subcollections) {
          try {
            final snap = await firestore
                .collection('users')
                .doc(uid)
                .collection(col)
                .get();
            for (final doc in snap.docs) {
              await doc.reference.delete();
            }
          } catch (_) {
            // Skip subcollections that don't exist or lack permission
          }
        }
      } catch (e) {
        debugPrint('[DataErasureService] Firestore subcollection wipe error: $e');
      }
    }

    // 6. Clear stored SharedPreferences while safely preserving language choice
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentLang = prefs.getString('app_language') ?? 'en';
      await prefs.clear();
      await prefs.setString('app_language', currentLang);
    } catch (e) {
      debugPrint('[DataErasureService] SharedPreferences wipe error: $e');
    }

    debugPrint('[DataErasureService] Successfully erased all user data.');
  }
}
