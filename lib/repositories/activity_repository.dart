import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../data/activity_catalogue.dart';
import '../models/activity.dart';
import '../services/database_helper.dart';

/// Abstract repository contract for activities and completion logging.
abstract class ActivityRepository {
  /// Retrieves all activities from the catalogue
  Future<List<Activity>> getAllActivities();

  /// Retrieves a specific activity by ID
  Future<Activity?> getActivityById(String id);

  /// Retrieves activities filtered by category
  Future<List<Activity>> getActivitiesByCategory(ActivityCategory category);

  /// Records an activity completion record with user feedback
  Future<void> recordCompletion(ActivityCompletion completion);

  /// Retrieves completion history for a specific user (or global if null)
  Future<List<ActivityCompletion>> getCompletionHistory({
    String? userId,
    int limit = 50,
  });

  /// Retrieves the set of all completed activity IDs for the user
  Future<Set<String>> getCompletedActivityIds({String? userId});

  /// Retrieves activity IDs marked as helpful ('yes' or 'a_little')
  Future<Set<String>> getHelpfulActivityIds({String? userId});

  /// Retrieves the latest completion record for a specific activity
  Future<ActivityCompletion?> getLatestCompletionForActivity(
    String activityId, {
    String? userId,
  });
}

/// Production SQLite, SharedPreferences & Firestore-synced implementation of [ActivityRepository]
class LocalActivityRepository implements ActivityRepository {
  final DatabaseHelper _dbHelper;
  final Set<String> _hydratedUids = <String>{};

  LocalActivityRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  bool get _isFirebaseReady {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  String? _resolveUserId(String? userId) {
    if (userId != null && userId.isNotEmpty) return userId;
    if (_isFirebaseReady) {
      try {
        return FirebaseAuth.instance.currentUser?.uid;
      } catch (_) {}
    }
    return null;
  }

  String _prefsKey(String uid) => 'nurture_activity_completions_$uid';

  Future<void> _saveToPrefs(String uid, ActivityCompletion completion) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _prefsKey(uid);
      final raw = prefs.getString(key);
      final List<dynamic> list = raw != null && raw.isNotEmpty
          ? jsonDecode(raw) as List<dynamic>
          : <dynamic>[];
      list.removeWhere(
        (item) =>
            item is Map && item['completion_id'] == completion.completionId,
      );
      list.insert(0, completion.toMap());
      await prefs.setString(key, jsonEncode(list));
    } catch (_) {}
  }

  Future<void> _hydrateIfNeeded(String? effectiveUid) async {
    if (effectiveUid == null || effectiveUid.isEmpty) return;
    if (_hydratedUids.contains(effectiveUid)) return;
    _hydratedUids.add(effectiveUid);

    try {
      final db = await _dbHelper.database;
      final existing = await db.query(
        DatabaseHelper.tableActivityCompletions,
        columns: [DatabaseHelper.colCompletionId],
        where: '${DatabaseHelper.colActCompUserId} = ?',
        whereArgs: [effectiveUid],
        limit: 1,
      );
      if (existing.isNotEmpty) return;

      final List<ActivityCompletion> restored = [];

      // 1. Restore from UID-scoped SharedPreferences
      try {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString(_prefsKey(effectiveUid));
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw) as List<dynamic>;
          for (final item in decoded) {
            if (item is Map) {
              restored.add(
                ActivityCompletion.fromMap(Map<String, dynamic>.from(item)),
              );
            }
          }
        }
      } catch (_) {}

      // 2. Restore/merge from Firestore users/{uid}/activity_completions
      if (_isFirebaseReady) {
        try {
          final snap = await FirebaseFirestore.instance
              .collection('users')
              .doc(effectiveUid)
              .collection('activity_completions')
              .orderBy('completed_at', descending: true)
              .limit(100)
              .get();
          for (final doc in snap.docs) {
            final data = doc.data();
            data['user_id'] ??= effectiveUid;
            final comp = ActivityCompletion.fromMap(data);
            if (!restored.any((c) => c.completionId == comp.completionId)) {
              restored.add(comp);
            }
          }
        } catch (_) {}
      }

      if (restored.isNotEmpty) {
        final batch = db.batch();
        for (final comp in restored) {
          batch.insert(
            DatabaseHelper.tableActivityCompletions,
            comp.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
        await batch.commit(noResult: true);
      }
    } catch (_) {}
  }

  @override
  Future<List<Activity>> getAllActivities() async {
    return ActivityCatalogue.allActivities;
  }

  @override
  Future<Activity?> getActivityById(String id) async {
    return ActivityCatalogue.getById(id);
  }

  @override
  Future<List<Activity>> getActivitiesByCategory(ActivityCategory category) async {
    return ActivityCatalogue.getByCategory(category);
  }

  @override
  Future<void> recordCompletion(ActivityCompletion completion) async {
    final effectiveUid = _resolveUserId(completion.userId);
    final scopedCompletion =
        (completion.userId == null || completion.userId!.isEmpty) &&
                effectiveUid != null
            ? ActivityCompletion(
                completionId: completion.completionId,
                activityId: completion.activityId,
                userId: effectiveUid,
                startedAt: completion.startedAt,
                completedAt: completion.completedAt,
                durationSeconds: completion.durationSeconds,
                feedback: completion.feedback,
                createdAt: completion.createdAt,
              )
            : completion;

    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableActivityCompletions,
      scopedCompletion.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      await _saveToPrefs(effectiveUid, scopedCompletion);
      if (_isFirebaseReady) {
        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(effectiveUid)
              .collection('activity_completions')
              .doc(scopedCompletion.completionId)
              .set(scopedCompletion.toMap());
        } catch (_) {
          // Offline / Firestore unavailable: local SQLite & SharedPreferences still persist.
        }
      }
    }
  }

  @override
  Future<List<ActivityCompletion>> getCompletionHistory({
    String? userId,
    int limit = 50,
  }) async {
    final effectiveUid = _resolveUserId(userId);
    await _hydrateIfNeeded(effectiveUid);

    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        where: '${DatabaseHelper.colActCompUserId} = ?',
        whereArgs: [effectiveUid],
        orderBy: '${DatabaseHelper.colActCompCompletedAt} DESC',
        limit: limit,
      );
    } else {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        orderBy: '${DatabaseHelper.colActCompCompletedAt} DESC',
        limit: limit,
      );
    }

    return maps.map((m) => ActivityCompletion.fromMap(m)).toList();
  }

  @override
  Future<Set<String>> getCompletedActivityIds({String? userId}) async {
    final effectiveUid = _resolveUserId(userId);
    await _hydrateIfNeeded(effectiveUid);

    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        columns: [DatabaseHelper.colActCompActivityId],
        where: '${DatabaseHelper.colActCompUserId} = ?',
        whereArgs: [effectiveUid],
        distinct: true,
      );
    } else {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        columns: [DatabaseHelper.colActCompActivityId],
        distinct: true,
      );
    }

    return maps.map((m) => m[DatabaseHelper.colActCompActivityId] as String).toSet();
  }

  @override
  Future<Set<String>> getHelpfulActivityIds({String? userId}) async {
    final effectiveUid = _resolveUserId(userId);
    await _hydrateIfNeeded(effectiveUid);

    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        columns: [DatabaseHelper.colActCompActivityId],
        where: '${DatabaseHelper.colActCompUserId} = ? AND (${DatabaseHelper.colFeedback} = ? OR ${DatabaseHelper.colFeedback} = ?)',
        whereArgs: [effectiveUid, 'yes', 'a_little'],
        distinct: true,
      );
    } else {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        columns: [DatabaseHelper.colActCompActivityId],
        where: '${DatabaseHelper.colFeedback} = ? OR ${DatabaseHelper.colFeedback} = ?',
        whereArgs: ['yes', 'a_little'],
        distinct: true,
      );
    }

    return maps.map((m) => m[DatabaseHelper.colActCompActivityId] as String).toSet();
  }

  @override
  Future<ActivityCompletion?> getLatestCompletionForActivity(
    String activityId, {
    String? userId,
  }) async {
    final effectiveUid = _resolveUserId(userId);
    await _hydrateIfNeeded(effectiveUid);

    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (effectiveUid != null && effectiveUid.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        where: '${DatabaseHelper.colActCompActivityId} = ? AND ${DatabaseHelper.colActCompUserId} = ?',
        whereArgs: [activityId, effectiveUid],
        orderBy: '${DatabaseHelper.colActCompCompletedAt} DESC',
        limit: 1,
      );
    } else {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        where: '${DatabaseHelper.colActCompActivityId} = ?',
        whereArgs: [activityId],
        orderBy: '${DatabaseHelper.colActCompCompletedAt} DESC',
        limit: 1,
      );
    }

    if (maps.isEmpty) return null;
    return ActivityCompletion.fromMap(maps.first);
  }
}
