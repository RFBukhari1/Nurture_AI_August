import 'package:sqflite/sqflite.dart';

import '../models/baby_tracking_models.dart';
import '../services/database_helper.dart';

/// Abstract repository for offline-first Infant Growth & Feeding tracking per Clinical Protocol & §5.6.2.
abstract class BabyRepository {
  Future<List<BabyGrowthRecord>> getGrowthRecords({String? userId});
  Future<BabyGrowthRecord?> getGrowthRecordById(String recordId);
  Future<void> saveGrowthRecord(BabyGrowthRecord record);
  Future<void> deleteGrowthRecord(String recordId);

  Future<List<FeedingSession>> getFeedingSessions({String? userId, int limit});
  Future<void> saveFeedingSession(FeedingSession session);
  Future<void> deleteFeedingSession(String sessionId);
}

/// Offline SQLite implementation of [BabyRepository].
class LocalBabyRepository implements BabyRepository {
  final DatabaseHelper _dbHelper;
  final Database? _dbOverride;

  LocalBabyRepository({DatabaseHelper? dbHelper, Database? dbOverride})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance,
        _dbOverride = dbOverride;

  Future<Database> get _database async => _dbOverride ?? await _dbHelper.database;

  // ===========================================================================
  // GROWTH RECORDS
  // ===========================================================================

  @override
  Future<List<BabyGrowthRecord>> getGrowthRecords({String? userId}) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps;

    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableBabyGrowthRecords,
        where: '${DatabaseHelper.colGrowthUserId} = ?',
        whereArgs: [userId],
        orderBy: '${DatabaseHelper.colGrowthDate} DESC',
      );
    } else {
      maps = await db.query(
        DatabaseHelper.tableBabyGrowthRecords,
        where: '${DatabaseHelper.colGrowthUserId} IS NULL',
        orderBy: '${DatabaseHelper.colGrowthDate} DESC',
      );
    }

    return maps.map((m) => BabyGrowthRecord.fromMap(m)).toList();
  }

  Future<void> wipeDummyRecords() async {
    final db = await _database;
    await db.delete(
      DatabaseHelper.tableBabyGrowthRecords,
      where: "${DatabaseHelper.colGrowthId} IN ('growth_0','growth_1','growth_2','growth_3','growth_4','growth_5','growth_6','growth_7')",
    );
    await db.delete(
      DatabaseHelper.tableBabyFeedingSessions,
      where: "${DatabaseHelper.colFeedId} IN ('feed-1','feed-2','feed-3','feed-4','feed-5')",
    );
  }

  @override
  Future<BabyGrowthRecord?> getGrowthRecordById(String recordId) async {
    final db = await _database;
    final maps = await db.query(
      DatabaseHelper.tableBabyGrowthRecords,
      where: '${DatabaseHelper.colGrowthId} = ?',
      whereArgs: [recordId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return BabyGrowthRecord.fromMap(maps.first);
  }

  @override
  Future<void> saveGrowthRecord(BabyGrowthRecord record) async {
    final db = await _database;
    await db.insert(
      DatabaseHelper.tableBabyGrowthRecords,
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteGrowthRecord(String recordId) async {
    final db = await _database;
    await db.delete(
      DatabaseHelper.tableBabyGrowthRecords,
      where: '${DatabaseHelper.colGrowthId} = ?',
      whereArgs: [recordId],
    );
  }

  // ===========================================================================
  // FEEDING SESSIONS
  // ===========================================================================

  @override
  Future<List<FeedingSession>> getFeedingSessions({
    String? userId,
    int limit = 50,
  }) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps;

    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableBabyFeedingSessions,
        where: '${DatabaseHelper.colFeedUserId} = ?',
        whereArgs: [userId],
        orderBy: '${DatabaseHelper.colFeedStartTime} DESC',
        limit: limit,
      );
    } else {
      maps = await db.query(
        DatabaseHelper.tableBabyFeedingSessions,
        where: '${DatabaseHelper.colFeedUserId} IS NULL',
        orderBy: '${DatabaseHelper.colFeedStartTime} DESC',
        limit: limit,
      );
    }

    return maps.map((m) => FeedingSession.fromMap(m)).toList();
  }

  @override
  Future<void> saveFeedingSession(FeedingSession session) async {
    final db = await _database;
    await db.insert(
      DatabaseHelper.tableBabyFeedingSessions,
      session.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteFeedingSession(String sessionId) async {
    final db = await _database;
    await db.delete(
      DatabaseHelper.tableBabyFeedingSessions,
      where: '${DatabaseHelper.colFeedId} = ?',
      whereArgs: [sessionId],
    );
  }
}
