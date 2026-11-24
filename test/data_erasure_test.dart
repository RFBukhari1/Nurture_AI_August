import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:splash_app/models/baby_tracking_models.dart';
import 'package:splash_app/models/epds_assessment.dart';
import 'package:splash_app/models/medicine_model.dart';
import 'package:splash_app/repositories/baby_repository.dart';
import 'package:splash_app/repositories/epds_repository.dart';
import 'package:splash_app/repositories/medication_repository.dart';
import 'package:splash_app/services/data_erasure_service.dart';
import 'package:splash_app/services/database_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late DatabaseHelper dbHelper;
  late SqliteEpdsRepository epdsRepo;
  late LocalMedicationRepository medRepo;
  late LocalBabyRepository babyRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'app_language': 'en', 'some_old_pref': '123'});

    dbHelper = DatabaseHelper.instance;
    dbHelper.resetForTesting(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );

    epdsRepo = SqliteEpdsRepository(dbHelper);
    medRepo = LocalMedicationRepository(dbHelper: dbHelper);
    babyRepo = LocalBabyRepository(dbHelper: dbHelper);
  });

  tearDown(() async {
    await dbHelper.close();
  });

  group('SRDS §4.2.7 Right to Erasure & Local Data Purge', () {
    test('Storage summary reports accurate record counts before and after erasure', () async {
      // 1. Seed EPDS assessment
      await epdsRepo.saveAssessment(
        EpdsAssessment(
          assessmentId: 'epds_test_1',
          userId: 'test_user',
          completedAt: DateTime.now(),
          responses: [1, 0, 2, 1, 0, 1, 0, 1, 2, 0],
          totalScore: 8,
          item10Score: 0,
          riskLevel: EpdsRiskLevel.low,
        ),
      );

      // 2. Seed Medication reminder
      await medRepo.saveMedicine(
        MedicineModel(
          medicineId: 'med_test_1',
          name: 'Prenatal Multivitamin',
          dosage: '1',
          unit: 'tablet',
          frequency: 'Once Daily',
          timing: 'Morning',
          scheduledTimes: ['08:00 AM'],
          startDate: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      // 3. Seed Baby growth record
      await babyRepo.saveGrowthRecord(
        BabyGrowthRecord(
          id: 'growth_test_1',
          month: 2,
          date: DateTime.now(),
          weightKg: 5.4,
          lengthCm: 57.5,
          headCircumferenceCm: 39.0,
        ),
      );

      // 4. Seed Feeding session
      await babyRepo.saveFeedingSession(
        FeedingSession(
          id: 'feed_test_1',
          type: FeedingType.breastfeeding,
          startTime: DateTime.now(),
          durationMinutes: 15,
          breastfeedingSide: BreastfeedingSide.both,
          leftDurationMinutes: 8,
          rightDurationMinutes: 7,
        ),
      );

      // Verify records are present
      final beforeSummary = await DataErasureService.instance.getStorageSummary();
      expect(beforeSummary['epds'], equals(1));
      expect(beforeSummary['medications'], equals(1));
      expect(beforeSummary['growth'], equals(1));
      expect(beforeSummary['feeding'], equals(1));
      expect(beforeSummary['total'], equals(4));

      // Execute Right to Erasure
      await DataErasureService.instance.eraseAllLocalData();

      // Verify all tables are completely wiped
      final afterSummary = await DataErasureService.instance.getStorageSummary();
      expect(afterSummary['epds'], equals(0));
      expect(afterSummary['medications'], equals(0));
      expect(afterSummary['growth'], equals(0));
      expect(afterSummary['feeding'], equals(0));
      expect(afterSummary['total'], equals(0));

      // Verify repositories return empty lists
      final history = await epdsRepo.getAssessmentHistory();
      expect(history.isEmpty, isTrue);

      final meds = await medRepo.getActiveMedicines();
      expect(meds.isEmpty, isTrue);

      final growth = await babyRepo.getGrowthRecords();
      expect(growth.isEmpty, isTrue);
    });

    test('Data erasure clears non-essential preferences while preserving language', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_language', 'ur');
      await prefs.setString('user_nickname', 'Amina');

      await DataErasureService.instance.eraseAllLocalData();

      // Check SharedPreferences
      expect(prefs.getString('user_nickname'), isNull);
      expect(prefs.getString('app_language'), equals('ur'));
    });

    test('Wiping data on empty database executes safely without errors', () async {
      final summaryBefore = await DataErasureService.instance.getStorageSummary();
      expect(summaryBefore['total'], equals(0));

      await expectLater(
        DataErasureService.instance.eraseAllLocalData(),
        completes,
      );

      final summaryAfter = await DataErasureService.instance.getStorageSummary();
      expect(summaryAfter['total'], equals(0));
    });
  });
}
