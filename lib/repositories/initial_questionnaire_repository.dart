import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/initial_questionnaire_result.dart';
import '../services/database_helper.dart';
import '../services/local_storage_service.dart';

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

/// SQLite, Hive, and Firestore-backed implementation of [InitialQuestionnaireRepository].
class SqliteInitialQuestionnaireRepository implements InitialQuestionnaireRepository {
  final DatabaseHelper _dbHelper;
  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;
  final LocalStorageService? _customLocalStorage;

  SqliteInitialQuestionnaireRepository([
    DatabaseHelper? dbHelper,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    LocalStorageService? localStorage,
  ])  : _dbHelper = dbHelper ?? DatabaseHelper.instance,
        _customAuth = auth,
        _customFirestore = firestore,
        _customLocalStorage = localStorage;

  String? _currentFirebaseUid() {
    try {
      return (_customAuth ?? FirebaseAuth.instance).currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore? _firestoreOrNull() {
    if (_customFirestore != null) return _customFirestore;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  LocalStorageService get _localStorage =>
      _customLocalStorage ?? LocalStorageService.instance;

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
  static final Map<String, InitialQuestionnaireResult> _memoryCache = {};

  static void clearMemoryCache() {
    _memoryCache.clear();
  }

  @override
  Future<void> saveResult(InitialQuestionnaireResult result) async {
    final effectiveUid =
        (result.userId != null && result.userId!.isNotEmpty)
            ? result.userId
            : _currentFirebaseUid();

    final normalizedResult =
        (result.userId == null && effectiveUid != null)
            ? InitialQuestionnaireResult(
                questionnaireId: result.questionnaireId,
                userId: effectiveUid,
                completedAt: result.completedAt,
                rawResponses: result.rawResponses,
                domainProfile: result.domainProfile,
                contextFlags: result.contextFlags,
                historyFlags: result.historyFlags,
                supportSource: result.supportSource,
                supportNeeds: result.supportNeeds,
                copingPreferences: result.copingPreferences,
                triggers: result.triggers,
                userGoals: result.userGoals,
                personalizationSettings: result.personalizationSettings,
                safetyState: result.safetyState,
                questionnaireVersion: result.questionnaireVersion,
                scoringVersion: result.scoringVersion,
                createdAt: result.createdAt,
              )
            : result;

    // 1. Instant in-memory cache (0ms availability across screens)
    final cacheKey = effectiveUid ?? '_guest_';
    _memoryCache[cacheKey] = normalizedResult;

    // 2. Persist to SharedPreferences immediately (never blocked by SQLite web worker)
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(_toMap(normalizedResult));
      if (effectiveUid != null && effectiveUid.isNotEmpty) {
        await prefs.setString('$_prefsUserPrefix$effectiveUid', jsonStr);
      } else {
        await prefs.setString(_prefsLatestKey, jsonStr);
      }
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SharedPreferences save error: $e');
    }

    // 3. Persist in UID-isolated encrypted Hive box
    if (effectiveUid != null && effectiveUid.isNotEmpty && _localStorage.isInitialized) {
      try {
        await _localStorage.saveInitialQuestionnaireResult(
          effectiveUid,
          normalizedResult,
        );
      } catch (e) {
        debugPrint('[InitialQuestionnaireRepository] Hive save error: $e');
      }
    }

    // 4. Persist to SQLite
    try {
      final db = await _dbHelper.database;
      await db.insert(
        DatabaseHelper.tableInitialQuestionnaire,
        _toMap(normalizedResult),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SQLite insert error: $e');
    }

    // 5. Sync to Firestore (with offline queue fallback)
    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      final firestore = _firestoreOrNull();
      final payload = normalizedResult.toJson();
      if (firestore != null) {
        try {
          await firestore
              .collection('users')
              .doc(effectiveUid)
              .collection('initial_questionnaire')
              .doc(normalizedResult.questionnaireId)
              .set({
            ...payload,
            'syncedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        } catch (e) {
          debugPrint('[InitialQuestionnaireRepository] Firestore save error (queuing offline sync): $e');
          try {
            await _localStorage.queuePendingSync(
              PendingSyncItem(
                id: 'iqr_${normalizedResult.questionnaireId}',
                uid: effectiveUid,
                collection: 'initial_questionnaire',
                documentId: normalizedResult.questionnaireId,
                action: 'create',
                payload: payload,
                createdAt: DateTime.now(),
              ),
            );
          } catch (_) {}
        }
      }
    }
  }

  @override
  Future<InitialQuestionnaireResult?> getLatestResult({String? userId}) async {
    final effectiveUid =
        (userId != null && userId.isNotEmpty) ? userId : _currentFirebaseUid();
    final cacheKey = effectiveUid ?? '_guest_';

    final candidates = <InitialQuestionnaireResult>[];

    // 1. In-memory cache
    final mem = _memoryCache[cacheKey];
    if (mem != null) {
      candidates.add(mem);
    }

    // 2. SharedPreferences (fast, reliable on web & mobile)
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = (effectiveUid != null && effectiveUid.isNotEmpty)
          ? prefs.getString('$_prefsUserPrefix$effectiveUid')
          : prefs.getString(_prefsLatestKey);
      if (rawJson != null && rawJson.isNotEmpty) {
        final parsed = _fromMap(jsonDecode(rawJson) as Map<String, dynamic>);
        if (effectiveUid == null ||
            parsed.userId == null ||
            parsed.userId == effectiveUid) {
          candidates.add(parsed);
        }
      }
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SharedPreferences read error: $e');
    }

    // 3. UID-isolated Hive cache
    if (effectiveUid != null &&
        effectiveUid.isNotEmpty &&
        _localStorage.isInitialized) {
      try {
        final hiveResult =
            await _localStorage.getCachedInitialQuestionnaireResult(effectiveUid);
        if (hiveResult != null) {
          candidates.add(hiveResult);
        }
      } catch (e) {
        debugPrint('[InitialQuestionnaireRepository] Hive query error: $e');
      }
    }

    // 4. SQLite
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> results;
      if (effectiveUid != null && effectiveUid.isNotEmpty) {
        results = await db.query(
          DatabaseHelper.tableInitialQuestionnaire,
          where: '${DatabaseHelper.colIqrUserId} = ?',
          whereArgs: [effectiveUid],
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
        candidates.add(_fromMap(results.first));
      }
    } catch (e) {
      debugPrint('[InitialQuestionnaireRepository] SQLite query error: $e');
    }

    // Pick the newest local candidate by completedAt so stale SQLite rows never shadow fresh saves
    if (candidates.isNotEmpty) {
      candidates.sort((a, b) => b.completedAt.compareTo(a.completedAt));
      final newest = candidates.first;
      _memoryCache[cacheKey] = newest;
      return newest;
    }

    // 4. Fallback to Firestore when online and local cache is empty (e.g. fresh login/new device)
    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      final firestore = _firestoreOrNull();
      if (firestore != null) {
        try {
          final snapshot = await firestore
              .collection('users')
              .doc(effectiveUid)
              .collection('initial_questionnaire')
              .orderBy('completedAt', descending: true)
              .limit(1)
              .get();

          if (snapshot.docs.isNotEmpty) {
            final remote = InitialQuestionnaireResult.fromJson(
              snapshot.docs.first.data(),
            );
            // Cache locally in SQLite + Hive for offline use
            try {
              final db = await _dbHelper.database;
              await db.insert(
                DatabaseHelper.tableInitialQuestionnaire,
                _toMap(remote),
                conflictAlgorithm: ConflictAlgorithm.replace,
              );
            } catch (_) {}
            try {
              await _localStorage.saveInitialQuestionnaireResult(
                effectiveUid,
                remote,
              );
            } catch (_) {}
            return remote;
          }
        } catch (e) {
          debugPrint('[InitialQuestionnaireRepository] Firestore fetch error: $e');
        }
      }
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
