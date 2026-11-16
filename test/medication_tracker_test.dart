import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:splash_app/models/medicine_model.dart';
import 'package:splash_app/repositories/medication_repository.dart';
import 'package:splash_app/services/database_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  setUp(() {
    DatabaseHelper.instance.customDatabaseFactory = databaseFactoryFfi;
    DatabaseHelper.instance.customDatabasePath = inMemoryDatabasePath;
  });

  group('Medicine Tracker Models & Logic', () {
    test('MedicineModel serialize and deserialize with SQLite columns', () {
      final now = DateTime(2026, 10, 1, 8, 0);
      final med = MedicineModel(
        medicineId: 'med_test_101',
        name: 'Iron Supplement (Fefol)',
        dosage: '1',
        frequency: 'Daily',
        scheduledTimes: ['09:00 AM', '09:00 PM'],
        timing: 'After breakfast',
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 30),
        notes: 'Take with orange juice',
        iconType: 'dropperBottle',
        unit: 'tablet',
        createdAt: now,
        updatedAt: now,
        isActive: true,
      );

      final map = med.toFirestore();
      expect(map['name'], 'Iron Supplement (Fefol)');
      expect(map['scheduledTimes'], contains('09:00 AM'));
      expect(map['isActive'], isTrue);

      final reconstructed = MedicineModel.fromFirestore(map, 'med_test_101');
      expect(reconstructed.medicineId, med.medicineId);
      expect(reconstructed.name, med.name);
      expect(reconstructed.scheduledTimes, equals(['09:00 AM', '09:00 PM']));
      expect(reconstructed.isActive, isTrue);
    });

    test('MedicineHistoryEntry correctly parses DoseStatus', () {
      final now = DateTime.now();
      final entryTaken = MedicineHistoryEntry(
        historyId: 'hist_1',
        medicineId: 'med_1',
        medicineName: 'Folic Acid',
        scheduledDateStr: '2026-10-13',
        scheduledTime: '08:00 AM',
        status: DoseStatus.taken,
        createdAt: now,
      );
      final takenMap = entryTaken.toFirestore();
      expect(takenMap['status'], 'taken');
      expect(MedicineHistoryEntry.fromFirestore(takenMap, 'hist_1').status, DoseStatus.taken);

      final entrySkipped = MedicineHistoryEntry(
        historyId: 'hist_2',
        medicineId: 'med_1',
        medicineName: 'Folic Acid',
        scheduledDateStr: '2026-10-13',
        scheduledTime: '08:00 PM',
        status: DoseStatus.skipped,
        createdAt: now,
      );
      final skippedMap = entrySkipped.toFirestore();
      expect(skippedMap['status'], 'skipped');
      expect(MedicineHistoryEntry.fromFirestore(skippedMap, 'hist_2').status, DoseStatus.skipped);
    });

    test('LocalMedicationRepository operations with in-memory SQLite', () async {
      final repo = LocalMedicationRepository(dbHelper: DatabaseHelper.instance);
      final now = DateTime.now();

      // 1. Save medication offline
      final med = MedicineModel(
        medicineId: 'm1',
        name: 'Calcium + Vit D',
        dosage: '1',
        frequency: 'Daily',
        scheduledTimes: ['02:00 PM'],
        timing: 'With lunch',
        startDate: now,
        createdAt: now,
        updatedAt: now,
        isActive: true,
      );
      await repo.saveMedicine(med);

      // 2. Query active medicines
      final active = await repo.getActiveMedicines();
      expect(active.length, 1);
      expect(active.first.name, 'Calcium + Vit D');

      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      // 3. Log a Taken dose
      await repo.recordDoseHistory(MedicineHistoryEntry(
        historyId: 'h1',
        medicineId: 'm1',
        medicineName: 'Calcium + Vit D',
        scheduledDateStr: todayStr,
        scheduledTime: '02:00 PM',
        status: DoseStatus.taken,
        createdAt: now,
      ));

      // 4. Log a Skipped dose
      await repo.recordDoseHistory(MedicineHistoryEntry(
        historyId: 'h2',
        medicineId: 'm1',
        medicineName: 'Calcium + Vit D',
        scheduledDateStr: todayStr,
        scheduledTime: '08:00 PM',
        status: DoseStatus.skipped,
        createdAt: now,
      ));

      // 5. Verify adherence rate: 1 taken out of 2 total = 50% (0.5)
      final adherence = await repo.getWeeklyAdherenceRate();
      expect(adherence, closeTo(0.5, 0.01));

      // 6. Verify history records
      final history = await repo.getHistoryForDate(todayStr);
      expect(history.length, 2);

      // 7. Delete medication (soft delete)
      await repo.deleteMedicine('m1');
      final activeAfterDelete = await repo.getActiveMedicines();
      expect(activeAfterDelete.isEmpty, isTrue);

      await DatabaseHelper.instance.close();
    });
  });
}
