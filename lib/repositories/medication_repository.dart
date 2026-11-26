import 'dart:convert';
import 'package:sqflite/sqflite.dart';

import '../models/medicine_model.dart';
import '../services/database_helper.dart';

/// Abstract repository for offline-first medication tracking per Clinical Protocol & §5.4.6.
abstract class MedicationRepository {
  Future<List<MedicineModel>> getActiveMedicines({String? userId});
  Future<MedicineModel?> getMedicineById(String medicineId);
  Future<void> saveMedicine(MedicineModel medicine);
  Future<void> deleteMedicine(String medicineId);
  Future<void> recordDoseHistory(MedicineHistoryEntry entry);
  Future<List<MedicineHistoryEntry>> getHistoryForDate(String dateStr, {String? userId});
  Future<List<MedicineHistoryEntry>> getHistoryRange({
    required DateTime startDate,
    required DateTime endDate,
    String? userId,
  });
  Future<double> getWeeklyAdherenceRate({String? userId});
}

/// SQLite-backed local persistence implementation for Medication Tracker.
class LocalMedicationRepository implements MedicationRepository {
  final DatabaseHelper _dbHelper;

  LocalMedicationRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  @override
  Future<List<MedicineModel>> getActiveMedicines({String? userId}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableMedicationReminders,
        where: '${DatabaseHelper.colMedUserId} = ? AND ${DatabaseHelper.colMedIsActive} = 1',
        whereArgs: [userId],
        orderBy: '${DatabaseHelper.colMedName} ASC',
      );
    } else {
      maps = await db.query(
        DatabaseHelper.tableMedicationReminders,
        where: '${DatabaseHelper.colMedIsActive} = 1',
        orderBy: '${DatabaseHelper.colMedName} ASC',
      );
    }

    return maps.map(_mapToMedicine).toList();
  }

  @override
  Future<MedicineModel?> getMedicineById(String medicineId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableMedicationReminders,
      where: '${DatabaseHelper.colMedId} = ?',
      whereArgs: [medicineId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return _mapToMedicine(maps.first);
  }

  @override
  Future<void> saveMedicine(MedicineModel medicine) async {
    final db = await _dbHelper.database;
    final data = {
      DatabaseHelper.colMedId: medicine.medicineId,
      DatabaseHelper.colMedUserId: medicine.userId,
      DatabaseHelper.colMedName: medicine.name,
      DatabaseHelper.colMedDosage: medicine.dosage,
      DatabaseHelper.colMedUnit: medicine.unit,
      DatabaseHelper.colMedFrequency: medicine.frequency,
      DatabaseHelper.colMedTiming: medicine.timing,
      DatabaseHelper.colMedScheduledTimes: jsonEncode(medicine.scheduledTimes),
      DatabaseHelper.colMedStartDate: medicine.startDate.toIso8601String(),
      DatabaseHelper.colMedEndDate: medicine.endDate?.toIso8601String(),
      DatabaseHelper.colMedNotes: medicine.notes,
      DatabaseHelper.colMedIconType: medicine.iconType,
      DatabaseHelper.colMedIsActive: medicine.isActive ? 1 : 0,
      DatabaseHelper.colMedCreatedAt: medicine.createdAt.toIso8601String(),
      DatabaseHelper.colMedUpdatedAt: medicine.updatedAt.toIso8601String(),
    };

    await db.insert(
      DatabaseHelper.tableMedicationReminders,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteMedicine(String medicineId) async {
    final db = await _dbHelper.database;
    // Soft delete by setting is_active = 0 to preserve past intake history integrity
    await db.update(
      DatabaseHelper.tableMedicationReminders,
      {DatabaseHelper.colMedIsActive: 0, DatabaseHelper.colMedUpdatedAt: DateTime.now().toIso8601String()},
      where: '${DatabaseHelper.colMedId} = ?',
      whereArgs: [medicineId],
    );
  }

  @override
  Future<void> recordDoseHistory(MedicineHistoryEntry entry) async {
    final db = await _dbHelper.database;
    final data = {
      DatabaseHelper.colHistId: entry.historyId,
      DatabaseHelper.colHistUserId: entry.userId,
      DatabaseHelper.colHistMedId: entry.medicineId,
      DatabaseHelper.colHistMedName: entry.medicineName,
      DatabaseHelper.colHistDateStr: entry.scheduledDateStr,
      DatabaseHelper.colHistTimeStr: entry.scheduledTime,
      DatabaseHelper.colHistStatus: entry.status.name,
      DatabaseHelper.colHistTakenAt: entry.takenAt?.toIso8601String(),
      DatabaseHelper.colHistNotes: entry.notes,
      DatabaseHelper.colHistIconType: entry.iconType,
      DatabaseHelper.colHistCreatedAt: entry.createdAt.toIso8601String(),
    };

    await db.insert(
      DatabaseHelper.tableMedicationHistory,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<MedicineHistoryEntry>> getHistoryForDate(String dateStr, {String? userId}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps;

    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableMedicationHistory,
        where: '${DatabaseHelper.colHistDateStr} = ? AND ${DatabaseHelper.colHistUserId} = ?',
        whereArgs: [dateStr, userId],
        orderBy: '${DatabaseHelper.colHistTimeStr} ASC',
      );
    } else {
      maps = await db.query(
        DatabaseHelper.tableMedicationHistory,
        where: '${DatabaseHelper.colHistDateStr} = ?',
        whereArgs: [dateStr],
        orderBy: '${DatabaseHelper.colHistTimeStr} ASC',
      );
    }

    return maps.map(_mapToHistoryEntry).toList();
  }

  @override
  Future<List<MedicineHistoryEntry>> getHistoryRange({
    required DateTime startDate,
    required DateTime endDate,
    String? userId,
  }) async {
    final db = await _dbHelper.database;
    final startStr = _formatDateStr(startDate);
    final endStr = _formatDateStr(endDate);

    final List<Map<String, dynamic>> maps;
    if (userId != null && userId.isNotEmpty) {
      maps = await db.query(
        DatabaseHelper.tableMedicationHistory,
        where: '${DatabaseHelper.colHistDateStr} >= ? AND ${DatabaseHelper.colHistDateStr} <= ? AND ${DatabaseHelper.colHistUserId} = ?',
        whereArgs: [startStr, endStr, userId],
        orderBy: '${DatabaseHelper.colHistDateStr} DESC, ${DatabaseHelper.colHistTimeStr} ASC',
      );
    } else {
      maps = await db.query(
        DatabaseHelper.tableMedicationHistory,
        where: '${DatabaseHelper.colHistDateStr} >= ? AND ${DatabaseHelper.colHistDateStr} <= ?',
        whereArgs: [startStr, endStr],
        orderBy: '${DatabaseHelper.colHistDateStr} DESC, ${DatabaseHelper.colHistTimeStr} ASC',
      );
    }

    return maps.map(_mapToHistoryEntry).toList();
  }

  @override
  Future<double> getWeeklyAdherenceRate({String? userId}) async {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    final entries = await getHistoryRange(startDate: sevenDaysAgo, endDate: now, userId: userId);

    if (entries.isEmpty) return 1.0; // Default 100% if no recorded doses yet

    int takenCount = 0;
    int totalScheduled = entries.length;

    for (final e in entries) {
      if (e.status == DoseStatus.taken) {
        takenCount++;
      }
    }

    return (takenCount / totalScheduled).clamp(0.0, 1.0);
  }

  MedicineModel _mapToMedicine(Map<String, dynamic> map) {
    List<String> times = ['08:00 AM'];
    final rawTimes = map[DatabaseHelper.colMedScheduledTimes];
    if (rawTimes is String && rawTimes.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTimes);
        if (decoded is List) times = decoded.map((e) => e.toString()).toList();
      } catch (_) {}
    }

    return MedicineModel(
      medicineId: map[DatabaseHelper.colMedId] as String,
      userId: map[DatabaseHelper.colMedUserId] as String?,
      name: map[DatabaseHelper.colMedName] as String,
      dosage: map[DatabaseHelper.colMedDosage] as String? ?? '1',
      unit: map[DatabaseHelper.colMedUnit] as String? ?? 'tablet',
      frequency: map[DatabaseHelper.colMedFrequency] as String? ?? 'Once daily',
      timing: map[DatabaseHelper.colMedTiming] as String? ?? 'After breakfast',
      scheduledTimes: times,
      startDate: DateTime.tryParse(map[DatabaseHelper.colMedStartDate] as String? ?? '') ?? DateTime.now(),
      endDate: map[DatabaseHelper.colMedEndDate] != null ? DateTime.tryParse(map[DatabaseHelper.colMedEndDate] as String) : null,
      notes: map[DatabaseHelper.colMedNotes] as String? ?? '',
      iconType: map[DatabaseHelper.colMedIconType] as String? ?? 'pillBottle',
      isActive: (map[DatabaseHelper.colMedIsActive] as int? ?? 1) == 1,
      createdAt: DateTime.tryParse(map[DatabaseHelper.colMedCreatedAt] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map[DatabaseHelper.colMedUpdatedAt] as String? ?? '') ?? DateTime.now(),
    );
  }

  MedicineHistoryEntry _mapToHistoryEntry(Map<String, dynamic> map) {
    final statusStr = map[DatabaseHelper.colHistStatus] as String? ?? 'taken';
    final parsedStatus = DoseStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == statusStr.toLowerCase(),
      orElse: () => DoseStatus.taken,
    );

    return MedicineHistoryEntry(
      historyId: map[DatabaseHelper.colHistId] as String,
      userId: map[DatabaseHelper.colHistUserId] as String?,
      medicineId: map[DatabaseHelper.colHistMedId] as String,
      medicineName: map[DatabaseHelper.colHistMedName] as String,
      scheduledDateStr: map[DatabaseHelper.colHistDateStr] as String,
      scheduledTime: map[DatabaseHelper.colHistTimeStr] as String,
      status: parsedStatus,
      takenAt: map[DatabaseHelper.colHistTakenAt] != null ? DateTime.tryParse(map[DatabaseHelper.colHistTakenAt] as String) : null,
      notes: map[DatabaseHelper.colHistNotes] as String? ?? '',
      iconType: map[DatabaseHelper.colHistIconType] as String? ?? 'pillBottle',
      createdAt: DateTime.tryParse(map[DatabaseHelper.colHistCreatedAt] as String? ?? '') ?? DateTime.now(),
    );
  }

  String _formatDateStr(DateTime dt) {
    return "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
  }
}
