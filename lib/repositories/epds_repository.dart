import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/epds_assessment.dart';
import '../services/database_helper.dart';
import '../services/epds_scoring_service.dart';
import '../services/local_storage_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Abstract repository interface for EPDS assessments.
///
/// Decouples the UI and scoring engine from the underlying storage mechanism.
/// Allows future Firebase/Firestore synchronization without modifying the UI or scoring service.
abstract class EpdsRepository {
  /// Saves a completed EPDS assessment locally
  Future<void> saveAssessment(EpdsAssessment assessment);

  /// Retrieves the most recent assessment for [userId] (or the device user if null)
  Future<EpdsAssessment?> getLatestAssessment({String? userId});

  /// Retrieves all historical assessments for [userId], ordered chronologically (newest first)
  Future<List<EpdsAssessment>> getAssessmentHistory({String? userId});

  /// Checks if the user is eligible to take a new assessment based on [interval]
  Future<bool> canTakeAssessment({
    String? userId,
    Duration interval = EpdsScoringService.defaultAssessmentInterval,
  });

  /// Clears assessment history (useful for testing or profile reset)
  Future<void> clearHistory({String? userId});
}

/// SQLite-backed implementation of [EpdsRepository] using [DatabaseHelper].
///
/// Stores assessments with complete data fidelity (assessment ID, user ID,
/// completion date/time, all 10 responses, total score, Item 10 score, risk level).
/// Includes automatic one-time migration from legacy SharedPreferences data.
class SqliteEpdsRepository implements EpdsRepository {
  static const String _migrationKey = 'nurture_ai_epds_migrated_to_sqlite';
  static const String _legacyPrefsKey = 'nurture_ai_epds_assessments';

  final DatabaseHelper _dbHelper;
  bool _migrationAttempted = false;

  SqliteEpdsRepository([DatabaseHelper? dbHelper])
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  /// Ensures one-time migration from SharedPreferences to SQLite occurs safely
  Future<void> _ensureMigrated() async {
    if (_migrationAttempted) return;
    _migrationAttempted = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final alreadyMigrated = prefs.getBool(_migrationKey) ?? false;
      if (alreadyMigrated) return;

      final rawJson = prefs.getString(_legacyPrefsKey);
      if (rawJson != null && rawJson.trim().isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
        final db = await _dbHelper.database;
        final batch = db.batch();

        for (final item in decoded) {
          final assessment = EpdsAssessment.fromJson(item as Map<String, dynamic>);
          batch.insert(
            DatabaseHelper.tableEpdsAssessments,
            _toMap(assessment),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }

        await batch.commit(noResult: true);
      }

      await prefs.setBool(_migrationKey, true);
    } catch (_) {
      // Migration failure must not block repository access
    }
  }

  Map<String, dynamic> _toMap(EpdsAssessment assessment) {
    return {
      DatabaseHelper.colAssessmentId: assessment.assessmentId,
      DatabaseHelper.colUserId: assessment.userId,
      DatabaseHelper.colCompletedAt: assessment.completedAt.toIso8601String(),
      DatabaseHelper.colResponses: jsonEncode(assessment.responses),
      DatabaseHelper.colTotalScore: assessment.totalScore,
      DatabaseHelper.colItem10Score: assessment.item10Score,
      DatabaseHelper.colRiskLevel: assessment.riskLevel.name,
      DatabaseHelper.colCreatedAt: DateTime.now().toIso8601String(),
    };
  }

  EpdsAssessment _fromMap(Map<String, dynamic> map) {
    final rawResponses = map[DatabaseHelper.colResponses] as String;
    final List<dynamic> decodedResponses = jsonDecode(rawResponses) as List<dynamic>;
    final List<int> responses = decodedResponses.map((e) => e as int).toList();

    return EpdsAssessment(
      assessmentId: map[DatabaseHelper.colAssessmentId] as String,
      userId: map[DatabaseHelper.colUserId] as String?,
      completedAt: DateTime.parse(map[DatabaseHelper.colCompletedAt] as String),
      responses: responses,
      totalScore: map[DatabaseHelper.colTotalScore] as int,
      item10Score: map[DatabaseHelper.colItem10Score] as int,
      riskLevel: EpdsRiskLevel.values.firstWhere(
        (e) => e.name == map[DatabaseHelper.colRiskLevel],
        orElse: () => EpdsRiskLevel.low,
      ),
    );
  }

  @override
  Future<void> saveAssessment(EpdsAssessment assessment) async {
    // Validate responses before writing
    EpdsScoringService.validateResponses(assessment.responses);

    await _ensureMigrated();
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableEpdsAssessments,
      _toMap(assessment),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Synchronize to Hive local storage per user UID
    final uid = assessment.userId ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid != null && uid.isNotEmpty) {
      await LocalStorageService.instance.saveSingleEpdsAssessment(uid, assessment);
    }
  }

  @override
  Future<EpdsAssessment?> getLatestAssessment({String? userId}) async {
    final effectiveUid = userId ?? FirebaseAuth.instance.currentUser?.uid;
    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      final cached = await LocalStorageService.instance.getLatestCachedEpdsAssessment(effectiveUid);
      if (cached != null) return cached;
    }

    await _ensureMigrated();
    final db = await _dbHelper.database;

    final List<Map<String, dynamic>> results;
    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      results = await db.query(
        DatabaseHelper.tableEpdsAssessments,
        where: '${DatabaseHelper.colUserId} = ?',
        whereArgs: [effectiveUid],
        orderBy: '${DatabaseHelper.colCompletedAt} DESC',
        limit: 1,
      );
    } else {
      results = await db.query(
        DatabaseHelper.tableEpdsAssessments,
        orderBy: '${DatabaseHelper.colCompletedAt} DESC',
        limit: 1,
      );
    }

    if (results.isEmpty) return null;
    return _fromMap(results.first);
  }

  @override
  Future<List<EpdsAssessment>> getAssessmentHistory({String? userId}) async {
    final effectiveUid = userId ?? FirebaseAuth.instance.currentUser?.uid;
    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      final cached = await LocalStorageService.instance.getCachedEpdsAssessments(effectiveUid);
      if (cached.isNotEmpty) return cached;
    }

    await _ensureMigrated();
    final db = await _dbHelper.database;

    final List<Map<String, dynamic>> results;
    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      results = await db.query(
        DatabaseHelper.tableEpdsAssessments,
        where: '${DatabaseHelper.colUserId} = ?',
        whereArgs: [effectiveUid],
        orderBy: '${DatabaseHelper.colCompletedAt} DESC',
      );
    } else {
      results = await db.query(
        DatabaseHelper.tableEpdsAssessments,
        orderBy: '${DatabaseHelper.colCompletedAt} DESC',
      );
    }

    return results.map(_fromMap).toList();
  }

  @override
  Future<bool> canTakeAssessment({
    String? userId,
    Duration interval = EpdsScoringService.defaultAssessmentInterval,
  }) async {
    final latest = await getLatestAssessment(userId: userId);
    return EpdsScoringService.canTakeNewAssessment(
      lastAssessmentDate: latest?.completedAt,
      interval: interval,
    );
  }

  @override
  Future<void> clearHistory({String? userId}) async {
    await _ensureMigrated();
    final db = await _dbHelper.database;

    if (userId != null && userId.isNotEmpty) {
      await db.delete(
        DatabaseHelper.tableEpdsAssessments,
        where: '${DatabaseHelper.colUserId} = ?',
        whereArgs: [userId],
      );
    } else {
      await db.delete(DatabaseHelper.tableEpdsAssessments);
    }
  }
}

/// Concrete local repository implementation backed by SQLite.
///
/// Aliased from [SqliteEpdsRepository] to maintain 100% backward compatibility
/// across existing screens and services while making SQLite the sole source of truth.
class LocalEpdsRepository extends SqliteEpdsRepository {
  LocalEpdsRepository([super.dbHelper]);
}
