import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Centralized SQLite database manager for NurtureAI.
///
/// Encapsulates database creation, schema management, and platform-specific
/// initialization so that the repository and UI remain completely platform-agnostic.
class DatabaseHelper {
  static const String _databaseName = 'nurture_ai.db';
  static const int _databaseVersion = 5;

  // Table & Column names - EPDS
  static const String tableEpdsAssessments = 'epds_assessments';
  static const String colAssessmentId = 'assessment_id';
  static const String colUserId = 'user_id';
  static const String colCompletedAt = 'completed_at';
  static const String colResponses = 'responses';
  static const String colTotalScore = 'total_score';
  static const String colItem10Score = 'item10_score';
  static const String colRiskLevel = 'risk_level';
  static const String colCreatedAt = 'created_at';

  // Table & Column names - Initial Questionnaire
  static const String tableInitialQuestionnaire = 'initial_questionnaire_results';
  static const String colQuestionnaireId = 'questionnaire_id';
  static const String colIqrUserId = 'user_id';
  static const String colIqrCompletedAt = 'completed_at';
  static const String colRawResponses = 'raw_responses';
  static const String colDomainProfile = 'domain_profile';
  static const String colContextFlags = 'context_flags';
  static const String colHistoryFlags = 'history_flags';
  static const String colSupportSource = 'support_source';
  static const String colSupportNeeds = 'support_needs';
  static const String colCopingPreferences = 'coping_preferences';
  static const String colTriggers = 'triggers';
  static const String colUserGoals = 'user_goals';
  static const String colPersonalizationSettings = 'personalization_settings';
  static const String colSafetyState = 'safety_state';
  static const String colQuestionnaireVersion = 'questionnaire_version';
  static const String colScoringVersion = 'scoring_version';
  static const String colIqrCreatedAt = 'created_at';

  // Table & Column names - Activity Completions
  static const String tableActivityCompletions = 'activity_completions';
  static const String colCompletionId = 'completion_id';
  static const String colActCompActivityId = 'activity_id';
  static const String colActCompUserId = 'user_id';
  static const String colStartedAt = 'started_at';
  static const String colActCompCompletedAt = 'completed_at';
  static const String colDurationSeconds = 'duration_seconds';
  static const String colFeedback = 'feedback';
  static const String colActCompCreatedAt = 'created_at';

  // Table & Column names - Offline Medication Reminders (Clinical Protocol & §5.4.6)
  static const String tableMedicationReminders = 'medication_reminders';
  static const String colMedId = 'medicine_id';
  static const String colMedUserId = 'user_id';
  static const String colMedName = 'name';
  static const String colMedDosage = 'dosage';
  static const String colMedUnit = 'unit';
  static const String colMedFrequency = 'frequency';
  static const String colMedTiming = 'timing';
  static const String colMedScheduledTimes = 'scheduled_times';
  static const String colMedStartDate = 'start_date';
  static const String colMedEndDate = 'end_date';
  static const String colMedNotes = 'notes';
  static const String colMedIconType = 'icon_type';
  static const String colMedIsActive = 'is_active';
  static const String colMedCreatedAt = 'created_at';
  static const String colMedUpdatedAt = 'updated_at';

  // Table & Column names - Offline Medication Intake History
  static const String tableMedicationHistory = 'medication_history';
  static const String colHistId = 'history_id';
  static const String colHistUserId = 'user_id';
  static const String colHistMedId = 'medicine_id';
  static const String colHistMedName = 'medicine_name';
  static const String colHistDateStr = 'scheduled_date_str';
  static const String colHistTimeStr = 'scheduled_time';
  static const String colHistStatus = 'status'; // taken, skipped, snoozed, pending
  static const String colHistTakenAt = 'taken_at';
  static const String colHistNotes = 'notes';
  static const String colHistIconType = 'icon_type';
  static const String colHistCreatedAt = 'created_at';

  // Table & Column names - Infant Growth Records (Clinical Protocol & §5.6.2)
  static const String tableBabyGrowthRecords = 'baby_growth_records';
  static const String colGrowthId = 'record_id';
  static const String colGrowthUserId = 'user_id';
  static const String colGrowthMonth = 'month';
  static const String colGrowthDate = 'date';
  static const String colGrowthWeightKg = 'weight_kg';
  static const String colGrowthLengthCm = 'length_cm';
  static const String colGrowthHeadCircCm = 'head_circumference_cm';
  static const String colGrowthNotes = 'notes';
  static const String colGrowthCreatedAt = 'created_at';
  static const String colGrowthUpdatedAt = 'updated_at';

  // Table & Column names - Infant Feeding Sessions (Clinical Protocol)
  static const String tableBabyFeedingSessions = 'baby_feeding_sessions';
  static const String colFeedId = 'session_id';
  static const String colFeedUserId = 'user_id';
  static const String colFeedType = 'type';
  static const String colFeedStartTime = 'start_time';
  static const String colFeedDurationMinutes = 'duration_minutes';
  static const String colFeedBreastSide = 'breastfeeding_side';
  static const String colFeedLeftDuration = 'left_duration_minutes';
  static const String colFeedRightDuration = 'right_duration_minutes';
  static const String colFeedBottleAmount = 'bottle_amount_ml';
  static const String colFeedBottleContent = 'bottle_content';
  static const String colFeedNotes = 'notes';
  static const String colFeedCreatedAt = 'created_at';

  // Singleton instance
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;
  bool _isFactoryInitialized = false;

  /// Custom database factory for testing (e.g. sqflite_common_ffi in unit tests)
  DatabaseFactory? customDatabaseFactory;

  /// Custom database path for testing (e.g. inMemoryDatabasePath)
  String? customDatabasePath;

  /// Initializes the database factory appropriately for the current platform.
  /// Strictly isolated here so the rest of the application never needs platform checks.
  void _initPlatformFactory() {
    if (_isFactoryInitialized) return;
    if (customDatabaseFactory != null) {
      databaseFactory = customDatabaseFactory!;
    } else if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }
    _isFactoryInitialized = true;
  }

  Completer<Database>? _dbOpenCompleter;

  /// Returns the active SQLite database instance, opening it if not already open.
  /// Uses a Completer lock to prevent concurrent initialization race conditions.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    if (_dbOpenCompleter != null) {
      return _dbOpenCompleter!.future;
    }

    _dbOpenCompleter = Completer<Database>();
    try {
      _database = await _initDatabase();
      _dbOpenCompleter!.complete(_database);
      return _database!;
    } catch (e, st) {
      _dbOpenCompleter!.completeError(e, st);
      _dbOpenCompleter = null;
      rethrow;
    }
  }

  Future<Database> _initDatabase() async {
    _initPlatformFactory();

    final String path;
    if (customDatabasePath != null) {
      path = customDatabasePath!;
    } else if (kIsWeb) {
      path = _databaseName;
    } else {
      final dbPath = await getDatabasesPath();
      path = p.join(dbPath, _databaseName);
    }

    final db = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    // Table 1: EPDS Assessments
    await db.execute('''
      CREATE TABLE $tableEpdsAssessments (
        $colAssessmentId TEXT PRIMARY KEY,
        $colUserId TEXT,
        $colCompletedAt TEXT NOT NULL,
        $colResponses TEXT NOT NULL,
        $colTotalScore INTEGER NOT NULL,
        $colItem10Score INTEGER NOT NULL,
        $colRiskLevel TEXT NOT NULL,
        $colCreatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_epds_completed_at ON $tableEpdsAssessments ($colCompletedAt DESC)
    ''');

    await db.execute('''
      CREATE INDEX idx_epds_user_id ON $tableEpdsAssessments ($colUserId)
    ''');

    // Table 2: Initial Questionnaire Results
    await _createInitialQuestionnaireTable(db);

    // Table 3: Activity Completions
    await _createActivityCompletionsTable(db);

    // Table 4 & 5: Offline Medication Reminders & History (Clinical Protocol & §5.4.6)
    await _createMedicationTables(db);

    // Table 6 & 7: Infant Growth Records & Feeding Sessions (Clinical Protocol & §5.6.2)
    await _createBabyTrackingTables(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createInitialQuestionnaireTable(db);
    }
    if (oldVersion < 3) {
      await _createActivityCompletionsTable(db);
    }
    if (oldVersion < 4) {
      await _createMedicationTables(db);
    }
    if (oldVersion < 5) {
      await _createBabyTrackingTables(db);
    }
  }

  Future<void> _createMedicationTables(Database db) async {
    // 1. Medication Reminders Definition Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableMedicationReminders (
        $colMedId TEXT PRIMARY KEY,
        $colMedUserId TEXT,
        $colMedName TEXT NOT NULL,
        $colMedDosage TEXT NOT NULL,
        $colMedUnit TEXT NOT NULL,
        $colMedFrequency TEXT NOT NULL,
        $colMedTiming TEXT NOT NULL,
        $colMedScheduledTimes TEXT NOT NULL,
        $colMedStartDate TEXT NOT NULL,
        $colMedEndDate TEXT,
        $colMedNotes TEXT,
        $colMedIconType TEXT NOT NULL,
        $colMedIsActive INTEGER NOT NULL,
        $colMedCreatedAt TEXT NOT NULL,
        $colMedUpdatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_med_user ON $tableMedicationReminders ($colMedUserId)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_med_active ON $tableMedicationReminders ($colMedIsActive)
    ''');

    // 2. Medication Intake History Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableMedicationHistory (
        $colHistId TEXT PRIMARY KEY,
        $colHistUserId TEXT,
        $colHistMedId TEXT NOT NULL,
        $colHistMedName TEXT NOT NULL,
        $colHistDateStr TEXT NOT NULL,
        $colHistTimeStr TEXT NOT NULL,
        $colHistStatus TEXT NOT NULL,
        $colHistTakenAt TEXT,
        $colHistNotes TEXT,
        $colHistIconType TEXT NOT NULL,
        $colHistCreatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_hist_date ON $tableMedicationHistory ($colHistDateStr DESC)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_hist_med ON $tableMedicationHistory ($colHistMedId)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_hist_user ON $tableMedicationHistory ($colHistUserId)
    ''');
  }

  Future<void> _createBabyTrackingTables(Database db) async {
    // 1. Infant Growth Records Table (Clinical Protocol & §5.6.2)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableBabyGrowthRecords (
        $colGrowthId TEXT PRIMARY KEY,
        $colGrowthUserId TEXT,
        $colGrowthMonth INTEGER NOT NULL,
        $colGrowthDate TEXT NOT NULL,
        $colGrowthWeightKg REAL NOT NULL,
        $colGrowthLengthCm REAL NOT NULL,
        $colGrowthHeadCircCm REAL NOT NULL,
        $colGrowthNotes TEXT,
        $colGrowthCreatedAt TEXT NOT NULL,
        $colGrowthUpdatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_growth_date ON $tableBabyGrowthRecords ($colGrowthDate DESC)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_growth_user ON $tableBabyGrowthRecords ($colGrowthUserId)
    ''');

    // 2. Infant Feeding Sessions Table (Clinical Protocol)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableBabyFeedingSessions (
        $colFeedId TEXT PRIMARY KEY,
        $colFeedUserId TEXT,
        $colFeedType TEXT NOT NULL,
        $colFeedStartTime TEXT NOT NULL,
        $colFeedDurationMinutes INTEGER NOT NULL,
        $colFeedBreastSide TEXT,
        $colFeedLeftDuration INTEGER,
        $colFeedRightDuration INTEGER,
        $colFeedBottleAmount REAL,
        $colFeedBottleContent TEXT,
        $colFeedNotes TEXT,
        $colFeedCreatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_feed_start_time ON $tableBabyFeedingSessions ($colFeedStartTime DESC)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_feed_user ON $tableBabyFeedingSessions ($colFeedUserId)
    ''');
  }

  Future<void> _createActivityCompletionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableActivityCompletions (
        $colCompletionId TEXT PRIMARY KEY,
        $colActCompActivityId TEXT NOT NULL,
        $colActCompUserId TEXT,
        $colStartedAt TEXT NOT NULL,
        $colActCompCompletedAt TEXT NOT NULL,
        $colDurationSeconds INTEGER NOT NULL,
        $colFeedback TEXT,
        $colActCompCreatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_act_comp_user ON $tableActivityCompletions ($colActCompUserId)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_act_comp_completed ON $tableActivityCompletions ($colActCompCompletedAt DESC)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_act_comp_activity ON $tableActivityCompletions ($colActCompActivityId)
    ''');
  }

  Future<void> _createInitialQuestionnaireTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableInitialQuestionnaire (
        $colQuestionnaireId TEXT PRIMARY KEY,
        $colIqrUserId TEXT,
        $colIqrCompletedAt TEXT NOT NULL,
        $colRawResponses TEXT NOT NULL,
        $colDomainProfile TEXT NOT NULL,
        $colContextFlags TEXT NOT NULL,
        $colHistoryFlags TEXT NOT NULL,
        $colSupportSource TEXT NOT NULL,
        $colSupportNeeds TEXT NOT NULL,
        $colCopingPreferences TEXT NOT NULL,
        $colTriggers TEXT NOT NULL,
        $colUserGoals TEXT NOT NULL,
        $colPersonalizationSettings TEXT NOT NULL,
        $colSafetyState TEXT NOT NULL,
        $colQuestionnaireVersion TEXT NOT NULL,
        $colScoringVersion TEXT NOT NULL,
        $colIqrCreatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_iqr_completed_at ON $tableInitialQuestionnaire ($colIqrCompletedAt DESC)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_iqr_user_id ON $tableInitialQuestionnaire ($colIqrUserId)
    ''');
  }

  /// Implements "Right to Erasure" (Clinical Protocol):
  /// Atomically deletes all locally stored data across all SQLite tables.
  Future<void> wipeAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tableEpdsAssessments);
      await txn.delete(tableInitialQuestionnaire);
      await txn.delete(tableActivityCompletions);
      await txn.delete(tableMedicationReminders);
      await txn.delete(tableMedicationHistory);
      await txn.delete(tableBabyGrowthRecords);
      await txn.delete(tableBabyFeedingSessions);
    });
  }

  /// Closes the active database connection
  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
    _dbOpenCompleter = null;
  }

  /// Resets the helper (useful for unit tests)
  void resetForTesting({DatabaseFactory? factory, String? path}) {
    _database = null;
    _isFactoryInitialized = false;
    _dbOpenCompleter = null;
    customDatabaseFactory = factory;
    customDatabasePath = path;
  }
}
