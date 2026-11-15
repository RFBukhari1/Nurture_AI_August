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

/// Production SQLite & in-memory catalogue implementation of [ActivityRepository]
class LocalActivityRepository implements ActivityRepository {
  final DatabaseHelper _dbHelper;

  LocalActivityRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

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
    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableActivityCompletions,
      completion.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<ActivityCompletion>> getCompletionHistory({
    String? userId,
    int limit = 50,
  }) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        where: '${DatabaseHelper.colActCompUserId} = ?',
        whereArgs: [userId],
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
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        columns: [DatabaseHelper.colActCompActivityId],
        where: '${DatabaseHelper.colActCompUserId} = ?',
        whereArgs: [userId],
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
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        columns: [DatabaseHelper.colActCompActivityId],
        where: '${DatabaseHelper.colActCompUserId} = ? AND (${DatabaseHelper.colFeedback} = ? OR ${DatabaseHelper.colFeedback} = ?)',
        whereArgs: [userId, 'yes', 'a_little'],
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
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableActivityCompletions,
        where: '${DatabaseHelper.colActCompActivityId} = ? AND ${DatabaseHelper.colActCompUserId} = ?',
        whereArgs: [activityId, userId],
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
