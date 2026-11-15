import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:splash_app/models/baby_tracking_models.dart';
import 'package:splash_app/models/growth_clinical_alert.dart';
import 'package:splash_app/repositories/baby_repository.dart';
import 'package:splash_app/services/database_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  group('SRDS §5.6.2 Clinical Decision Table & Alert Evaluator', () {
    test('Weight < P3 triggers clinical undergrowth alert', () {
      // Month 1 P3 is 3.4 kg. A weight of 2.9 kg is well below P3.
      final alerts = GrowthAlertEvaluator.evaluateMeasurements(
        month: 1,
        weightKg: 2.8,
        lengthCm: 54.7, // P50 length
        headCircumferenceCm: 37.3, // P50 head
      );

      expect(alerts.isNotEmpty, isTrue);
      final weightAlert = alerts.firstWhere((a) => a.metric == GrowthMetric.weight);
      expect(weightAlert.isUndergrowth, isTrue);
      expect(weightAlert.percentile, lessThanOrEqualTo(3));
      expect(weightAlert.title, contains('Below 3rd Percentile'));
      expect(weightAlert.clinicalAction, contains('pediatrician'));
    });

    test('Weight > P97 triggers clinical overgrowth alert', () {
      // Month 1 P97 is 5.8 kg. A weight of 6.5 kg is above P97.
      final alerts = GrowthAlertEvaluator.evaluateMeasurements(
        month: 1,
        weightKg: 6.5,
        lengthCm: 54.7,
        headCircumferenceCm: 37.3,
      );

      expect(alerts.isNotEmpty, isTrue);
      final weightAlert = alerts.firstWhere((a) => a.metric == GrowthMetric.weight);
      expect(weightAlert.isOvergrowth, isTrue);
      expect(weightAlert.percentile, greaterThanOrEqualTo(97));
      expect(weightAlert.title, contains('Above 97th Percentile'));
    });

    test('Length < P3 triggers linear undergrowth alert', () {
      // Month 0 (birth) P3 is 46.1 cm. Length 43.0 cm is < P3.
      final alerts = GrowthAlertEvaluator.evaluateMeasurements(
        month: 0,
        weightKg: 3.3, // P50
        lengthCm: 43.0,
        headCircumferenceCm: 34.5, // P50
      );

      expect(alerts.isNotEmpty, isTrue);
      final lengthAlert = alerts.firstWhere((a) => a.metric == GrowthMetric.length);
      expect(lengthAlert.isUndergrowth, isTrue);
      expect(lengthAlert.percentile, lessThanOrEqualTo(3));
    });

    test('Normal infant measurements (P50) produce zero clinical alerts', () {
      // Month 7 normal: 8.3 kg (P50), 69.2 cm (P50), 43.9 cm (P50)
      final record = BabyGrowthRecord(
        month: 7,
        date: DateTime.now(),
        weightKg: 8.3,
        lengthCm: 69.2,
        headCircumferenceCm: 43.9,
      );

      final alerts = GrowthAlertEvaluator.evaluateRecord(record);
      expect(alerts.isEmpty, isTrue);
      expect(GrowthAlertEvaluator.hasClinicalAlert(record), isFalse);
    });
  });

  group('Offline SQLite Baby Repository (SRDS §3.1.8 & §5.6.2)', () {
    late Database testDb;
    late LocalBabyRepository repo;

    setUp(() async {
      testDb = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 5,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE ${DatabaseHelper.tableBabyGrowthRecords} (
                ${DatabaseHelper.colGrowthId} TEXT PRIMARY KEY,
                ${DatabaseHelper.colGrowthUserId} TEXT,
                ${DatabaseHelper.colGrowthMonth} INTEGER NOT NULL,
                ${DatabaseHelper.colGrowthDate} TEXT NOT NULL,
                ${DatabaseHelper.colGrowthWeightKg} REAL NOT NULL,
                ${DatabaseHelper.colGrowthLengthCm} REAL NOT NULL,
                ${DatabaseHelper.colGrowthHeadCircCm} REAL NOT NULL,
                ${DatabaseHelper.colGrowthNotes} TEXT,
                ${DatabaseHelper.colGrowthCreatedAt} TEXT NOT NULL,
                ${DatabaseHelper.colGrowthUpdatedAt} TEXT NOT NULL
              )
            ''');

            await db.execute('''
              CREATE TABLE ${DatabaseHelper.tableBabyFeedingSessions} (
                ${DatabaseHelper.colFeedId} TEXT PRIMARY KEY,
                ${DatabaseHelper.colFeedUserId} TEXT,
                ${DatabaseHelper.colFeedType} TEXT NOT NULL,
                ${DatabaseHelper.colFeedStartTime} TEXT NOT NULL,
                ${DatabaseHelper.colFeedDurationMinutes} INTEGER NOT NULL,
                ${DatabaseHelper.colFeedBreastSide} TEXT,
                ${DatabaseHelper.colFeedLeftDuration} INTEGER,
                ${DatabaseHelper.colFeedRightDuration} INTEGER,
                ${DatabaseHelper.colFeedBottleAmount} REAL,
                ${DatabaseHelper.colFeedBottleContent} TEXT,
                ${DatabaseHelper.colFeedNotes} TEXT,
                ${DatabaseHelper.colFeedCreatedAt} TEXT NOT NULL
              )
            ''');
          },
        ),
      );

      repo = LocalBabyRepository(dbOverride: testDb);
    });

    tearDown(() async {
      await testDb.close();
    });

    test('Growth records offline save, query, and delete', () async {
      final now = DateTime.now();
      final record = BabyGrowthRecord(
        id: 'growth_101',
        month: 2,
        date: now,
        weightKg: 5.6,
        lengthCm: 58.4,
        headCircumferenceCm: 39.1,
        notes: 'Monthly checkup',
      );

      // Save
      await repo.saveGrowthRecord(record);

      // Query
      final records = await repo.getGrowthRecords();
      expect(records.length, 1);
      expect(records.first.id, 'growth_101');
      expect(records.first.weightKg, 5.6);
      expect(records.first.month, 2);

      // Delete
      await repo.deleteGrowthRecord('growth_101');
      final recordsAfterDelete = await repo.getGrowthRecords();
      expect(recordsAfterDelete.isEmpty, isTrue);
    });

    test('Feeding sessions offline save, query, and delete', () async {
      final now = DateTime.now();
      final feed = FeedingSession(
        id: 'feed_201',
        type: FeedingType.bottle,
        startTime: now,
        durationMinutes: 15,
        bottleAmountMl: 150,
        bottleContent: BottleContent.formula,
        notes: 'Late evening feed',
      );

      // Save
      await repo.saveFeedingSession(feed);

      // Query
      final sessions = await repo.getFeedingSessions();
      expect(sessions.length, 1);
      expect(sessions.first.id, 'feed_201');
      expect(sessions.first.type, FeedingType.bottle);
      expect(sessions.first.bottleAmountMl, 150);
      expect(sessions.first.bottleContent, BottleContent.formula);

      // Delete
      await repo.deleteFeedingSession('feed_201');
      final sessionsAfterDelete = await repo.getFeedingSessions();
      expect(sessionsAfterDelete.isEmpty, isTrue);
    });
  });
}
