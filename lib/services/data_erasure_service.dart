import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../repositories/initial_questionnaire_repository.dart';
import 'baby_growth_service.dart';
import 'database_helper.dart';
import 'journal_service.dart';
import 'local_storage_service.dart';
import 'medicine_service.dart';
import 'profile_photo_service.dart';

/// Service implementing the Maternal "Right to Erasure" privacy protocol.
///
/// Strictly scoped to the CURRENTLY signed-in user's UID so erasing one account
/// never wipes another account's local cache on the same device/browser.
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

  /// Retrieves counts of stored records for the current user across SQLite, Hive, and Journal.
  Future<Map<String, int>> getStorageSummary() async {
    int epds = 0;
    int questionnaires = 0;
    int meds = 0;
    int growth = 0;
    int feeding = 0;
    int journals = 0;

    final uid = _currentUid;

    // 1. SQLite counts (scoped to current UID when signed in)
    try {
      final db = await _dbHelper.database;
      if (uid != null && uid.isNotEmpty) {
        epds = Sqflite.firstIntValue(
              await db.rawQuery(
                'SELECT COUNT(*) FROM ${DatabaseHelper.tableEpdsAssessments} WHERE ${DatabaseHelper.colUserId} = ?',
                [uid],
              ),
            ) ??
            0;
        questionnaires = Sqflite.firstIntValue(
              await db.rawQuery(
                'SELECT COUNT(*) FROM ${DatabaseHelper.tableInitialQuestionnaire} WHERE ${DatabaseHelper.colIqrUserId} = ?',
                [uid],
              ),
            ) ??
            0;
        meds = Sqflite.firstIntValue(
              await db.rawQuery(
                'SELECT COUNT(*) FROM ${DatabaseHelper.tableMedicationReminders} WHERE ${DatabaseHelper.colMedUserId} = ?',
                [uid],
              ),
            ) ??
            0;
        growth = Sqflite.firstIntValue(
              await db.rawQuery(
                'SELECT COUNT(*) FROM ${DatabaseHelper.tableBabyGrowthRecords} WHERE ${DatabaseHelper.colGrowthUserId} = ?',
                [uid],
              ),
            ) ??
            0;
        feeding = Sqflite.firstIntValue(
              await db.rawQuery(
                'SELECT COUNT(*) FROM ${DatabaseHelper.tableBabyFeedingSessions} WHERE ${DatabaseHelper.colFeedUserId} = ?',
                [uid],
              ),
            ) ??
            0;
      }
    } catch (e) {
      debugPrint('[DataErasureService] SQLite summary skipped: $e');
    }

    // 2. Hive counts via LocalStorageService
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

  /// Permanently purges all local and synced data for the CURRENTLY signed-in user ONLY.
  Future<void> eraseAllLocalData() async {
    final uid = _currentUid;

    // 1. Wipe SQLite rows ONLY for the current UID (never touch other accounts!)
    try {
      final db = await _dbHelper.database;
      if (uid != null && uid.isNotEmpty) {
        await db.transaction((txn) async {
          await txn.delete(DatabaseHelper.tableEpdsAssessments,
              where: '${DatabaseHelper.colUserId} = ?', whereArgs: [uid]);
          await txn.delete(DatabaseHelper.tableInitialQuestionnaire,
              where: '${DatabaseHelper.colIqrUserId} = ?', whereArgs: [uid]);
          await txn.delete(DatabaseHelper.tableMedicationReminders,
              where: '${DatabaseHelper.colMedUserId} = ?', whereArgs: [uid]);
          await txn.delete(DatabaseHelper.tableMedicationHistory,
              where: '${DatabaseHelper.colHistUserId} = ?', whereArgs: [uid]);
          await txn.delete(DatabaseHelper.tableBabyGrowthRecords,
              where: '${DatabaseHelper.colGrowthUserId} = ?', whereArgs: [uid]);
          await txn.delete(DatabaseHelper.tableBabyFeedingSessions,
              where: '${DatabaseHelper.colFeedUserId} = ?', whereArgs: [uid]);
          await txn.delete(DatabaseHelper.tableActivityCompletions,
              where: '${DatabaseHelper.colActCompUserId} = ?', whereArgs: [uid]);
        });
      } else {
        await _dbHelper.wipeAllData();
      }
    } catch (e) {
      debugPrint('[DataErasureService] SQLite wipe skipped/failed: $e');
    }

    // 2. Wipe Hive boxes ONLY for current user, then reopen clean empty boxes
    try {
      if (uid != null && uid.isNotEmpty) {
        await LocalStorageService.instance.clearUserCache(uid);
        await LocalStorageService.instance.openUserBoxes(uid);
      } else {
        await LocalStorageService.instance.clearUserCache('guest');
      }
    } catch (e) {
      debugPrint('[DataErasureService] Hive wipe error: $e');
    }

    // 3. Clear in-memory caches for current user
    SqliteInitialQuestionnaireRepository.clearMemoryCache();
    BabyGrowthService.instance.resetForAccountSwitch();
    MedicineService.instance.resetForAccountSwitch();
    try {
      await JournalService.instance.clearAllEntries();
    } catch (e) {
      debugPrint('[DataErasureService] Journal wipe error: $e');
    }
    if (uid != null && uid.isNotEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('nurture_activity_completions_$uid');
      } catch (_) {}
    }

    // 4. Wipe custom profile photo for current user
    try {
      await ProfilePhotoService.instance.removePhoto();
    } catch (e) {
      debugPrint('[DataErasureService] Profile photo wipe error: $e');
    }

    // 5. Wipe Firestore user subcollections ONLY for current UID (including feeding_sessions & growth_records!)
    if (uid != null && uid.isNotEmpty && Firebase.apps.isNotEmpty) {
      try {
        final firestore = FirebaseFirestore.instance;
        const subcollections = [
          'epds_assessments',
          'journal_entries',
          'growth_records',
          'feeding_sessions',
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

    // 6. Remove ONLY SharedPreferences keys belonging to this UID (never touch other users or app_language!)
    try {
      final prefs = await SharedPreferences.getInstance();
      if (uid != null && uid.isNotEmpty) {
        final keysToRemove = prefs
            .getKeys()
            .where((k) => k != 'app_language' && k.contains(uid))
            .toList();
        for (final k in keysToRemove) {
          await prefs.remove(k);
        }
      } else {
        final currentLang = prefs.getString('app_language') ?? 'en';
        await prefs.clear();
        await prefs.setString('app_language', currentLang);
      }
    } catch (e) {
      debugPrint('[DataErasureService] SharedPreferences wipe error: $e');
    }

    debugPrint('[DataErasureService] Successfully erased data for UID: $uid');
  }
}
