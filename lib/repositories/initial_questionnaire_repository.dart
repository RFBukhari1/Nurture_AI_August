import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/initial_questionnaire_result.dart';
import '../services/database_helper.dart';

/// Abstract repository interface for Initial Questionnaire assessment results.
///
/// Decouples the UI and mapping engine from the underlying storage mechanism.
abstract class InitialQuestionnaireRepository {
  /// Saves a completed Initial Questionnaire result locally.
  Future<void> saveResult(InitialQuestionnaireResult result);

  /// Retrieves the most recent result for [userId] (or device user if null).
  Future<InitialQuestionnaireResult?> getLatestResult({String? userId});

  /// Retrieves all historical results for [userId], ordered chronologically (newest first).
  Future<List<InitialQuestionnaireResult>> getHistory({String? userId});

  /// Clears result history (useful for testing or profile reset).
  Future<void> clearHistory({String? userId});
}

/// SQLite-backed implementation of [InitialQuestionnaireRepository].
class SqliteInitialQuestionnaireRepository implements InitialQuestionnaireRepository {
  final DatabaseHelper _dbHelper;

  SqliteInitialQuestionnaireRepository([DatabaseHelper? dbHelper])
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Map<String, dynamic> _toMap(InitialQuestionnaireResult result) {
    return {
      DatabaseHelper.colQuestionnaireId: result.questionnaireId,
      DatabaseHelper.colIqrUserId: result.userId,
      DatabaseHelper.colIqrCompletedAt: result.completedAt.toIso8601String(),
      DatabaseHelper.colRawResponses: jsonEncode(
        result.rawResponses.map((k, v) => MapEntry(k.toString(), v)),
      ),
      DatabaseHelper.colDomainProfile: jsonEncode(result.domainProfile.toMap()),
      DatabaseHelper.colContextFlags: jsonEncode(result.contextFlags),
      DatabaseHelper.colHistoryFlags: jsonEncode(result.historyFlags),
      DatabaseHelper.colSupportSource: result.supportSource,
      DatabaseHelper.colSupportNeeds: jsonEncode(result.supportNeeds),
      DatabaseHelper.colCopingPreferences: jsonEncode(result.copingPreferences),
      DatabaseHelper.colTriggers: jsonEncode(result.triggers),
      DatabaseHelper.colUserGoals: jsonEncode(result.userGoals),
      DatabaseHelper.colPersonalizationSettings: jsonEncode(
        result.personalizationSettings.toMap(),
      ),
      DatabaseHelper.colSafetyState: jsonEncode(result.safetyState.toMap()),
      DatabaseHelper.colQuestionnaireVersion: result.questionnaireVersion,
      DatabaseHelper.colScoringVersion: result.scoringVersion,
      DatabaseHelper.colIqrCreatedAt: result.createdAt.toIso8601String(),
    };
  }

  InitialQuestionnaireResult _fromMap(Map<String, dynamic> map) {
    final rawResponsesJson = map[DatabaseHelper.colRawResponses] as String;
    final Map<String, dynamic> decodedRaw = jsonDecode(rawResponsesJson) as Map<String, dynamic>;
    final parsedRaw = <int, int>{};
    decodedRaw.forEach((k, v) {
      final kInt = int.tryParse(k);
      if (kInt != null && v is int) {
        parsedRaw[kInt] = v;
      }
    });

    final domainMap = jsonDecode(map[DatabaseHelper.colDomainProfile] as String) as Map<String, dynamic>;
    final contextList = (jsonDecode(map[DatabaseHelper.colContextFlags] as String) as List<dynamic>)
        .map((e) => e as String)
        .toList();
    final historyList = (jsonDecode(map[DatabaseHelper.colHistoryFlags] as String) as List<dynamic>)
        .map((e) => e as String)
        .toList();
    final needsList = (jsonDecode(map[DatabaseHelper.colSupportNeeds] as String) as List<dynamic>)
        .map((e) => e as String)
        .toList();
    final copingList = (jsonDecode(map[DatabaseHelper.colCopingPreferences] as String) as List<dynamic>)
        .map((e) => e as String)
        .toList();
    final triggersList = (jsonDecode(map[DatabaseHelper.colTriggers] as String) as List<dynamic>)
        .map((e) => e as String)
        .toList();
    final goalsList = (jsonDecode(map[DatabaseHelper.colUserGoals] as String) as List<dynamic>)
        .map((e) => e as String)
        .toList();
    final personalizationMap =
        jsonDecode(map[DatabaseHelper.colPersonalizationSettings] as String) as Map<String, dynamic>;
    final safetyMap = jsonDecode(map[DatabaseHelper.colSafetyState] as String) as Map<String, dynamic>;

    return InitialQuestionnaireResult(
      questionnaireId: map[DatabaseHelper.colQuestionnaireId] as String,
      userId: map[DatabaseHelper.colIqrUserId] as String?,
      completedAt: DateTime.parse(map[DatabaseHelper.colIqrCompletedAt] as String),
      rawResponses: parsedRaw,
      domainProfile: SupportDomainProfile.fromMap(domainMap),
      contextFlags: contextList,
      historyFlags: historyList,
      supportSource: map[DatabaseHelper.colSupportSource] as String? ?? 'NOT_SPECIFIED',
      supportNeeds: needsList,
      copingPreferences: copingList,
      triggers: triggersList,
      userGoals: goalsList,
      personalizationSettings: PersonalizationSettings.fromMap(personalizationMap),
      safetyState: InitialQuestionnaireSafetyState.fromMap(safetyMap),
      questionnaireVersion: map[DatabaseHelper.colQuestionnaireVersion] as String? ?? '1.0',
      scoringVersion: map[DatabaseHelper.colScoringVersion] as String? ?? '1.0',
      createdAt: DateTime.parse(map[DatabaseHelper.colIqrCreatedAt] as String),
    );
  }

  static const String _prefsLatestKey = 'nurture_ai_initial_questionnaire_latest';
  static const String _prefsUserPrefix = 'nurture_ai_initial_questionnaire_';

  @override
  Future<void> saveResult(InitialQuestionnaireResult result) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        DatabaseHelper.tableInitialQuestionnaire,
        _toMap(result),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SQLite insert error: $e');
    }

    // Always mirror to SharedPreferences for Web reliability & immediate availability
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(_toMap(result));
      await prefs.setString(_prefsLatestKey, jsonStr);
      if (result.userId != null && result.userId!.isNotEmpty) {
        await prefs.setString('$_prefsUserPrefix${result.userId}', jsonStr);
      }
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SharedPreferences mirror error: $e');
    }
  }

  @override
  Future<InitialQuestionnaireResult?> getLatestResult({String? userId}) async {
    // 1. Try SQLite
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> results;

      if (userId != null && userId.isNotEmpty) {
        results = await db.query(
          DatabaseHelper.tableInitialQuestionnaire,
          where: '${DatabaseHelper.colIqrUserId} = ?',
          whereArgs: [userId],
          orderBy: '${DatabaseHelper.colIqrCompletedAt} DESC',
          limit: 1,
        );
      } else {
        results = await db.query(
          DatabaseHelper.tableInitialQuestionnaire,
          orderBy: '${DatabaseHelper.colIqrCompletedAt} DESC',
          limit: 1,
        );
      }

      if (results.isNotEmpty) {
        return _fromMap(results.first);
      }
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SQLite query error: $e');
    }

    // 2. Fallback to SharedPreferences (vital for web reloads)
    try {
      final prefs = await SharedPreferences.getInstance();
      String? rawJson;
      if (userId != null && userId.isNotEmpty) {
        rawJson = prefs.getString('$_prefsUserPrefix$userId');
      }
      rawJson ??= prefs.getString(_prefsLatestKey);

      if (rawJson != null && rawJson.isNotEmpty) {
        final map = jsonDecode(rawJson) as Map<String, dynamic>;
        return _fromMap(map);
      }
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SharedPreferences fallback error: $e');
    }

    return null;
  }

  @override
  Future<List<InitialQuestionnaireResult>> getHistory({String? userId}) async {
    final List<InitialQuestionnaireResult> history = [];

    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> results;

      if (userId != null && userId.isNotEmpty) {
        results = await db.query(
          DatabaseHelper.tableInitialQuestionnaire,
          where: '${DatabaseHelper.colIqrUserId} = ?',
          whereArgs: [userId],
          orderBy: '${DatabaseHelper.colIqrCompletedAt} DESC',
        );
      } else {
        results = await db.query(
          DatabaseHelper.tableInitialQuestionnaire,
          orderBy: '${DatabaseHelper.colIqrCompletedAt} DESC',
        );
      }

      history.addAll(results.map(_fromMap));
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SQLite getHistory error: $e');
    }

    if (history.isEmpty) {
      final latest = await getLatestResult(userId: userId);
      if (latest != null) {
        history.add(latest);
      }
    }

    return history;
  }

  @override
  Future<void> clearHistory({String? userId}) async {
    try {
      final db = await _dbHelper.database;
      if (userId != null && userId.isNotEmpty) {
        await db.delete(
          DatabaseHelper.tableInitialQuestionnaire,
          where: '${DatabaseHelper.colIqrUserId} = ?',
          whereArgs: [userId],
        );
      } else {
        await db.delete(DatabaseHelper.tableInitialQuestionnaire);
      }
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SQLite delete error: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      if (userId != null && userId.isNotEmpty) {
        await prefs.remove('$_prefsUserPrefix$userId');
      }
      await prefs.remove(_prefsLatestKey);
    } catch (_) {}
  }
}

/// Concrete local repository implementation backed by SQLite.
class LocalInitialQuestionnaireRepository extends SqliteInitialQuestionnaireRepository {
  LocalInitialQuestionnaireRepository([super.dbHelper]);
}
