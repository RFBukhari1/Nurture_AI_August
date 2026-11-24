import 'package:cloud_firestore/cloud_firestore.dart';

/// Dose status for scheduled intakes
enum DoseStatus {
  pending,
  taken,
  skipped,
  missed,
}

/// Domain model representing a medicine definition under:
/// `users/{uid}/medicines/{medicineId}`
class MedicineModel {
  final String medicineId;
  final String? userId;
  final String name;
  final String dosage;
  final String unit;
  final String frequency; // e.g., 'Once daily', 'Twice daily', 'Three times daily', 'Daily'
  final String timing; // e.g., 'After breakfast', 'Before bed'
  final List<String> scheduledTimes; // e.g., ['08:00 AM', '08:00 PM']
  final DateTime startDate;
  final DateTime? endDate;
  final String notes;
  final String iconType; // 'pillBottle', 'dropperBottle', 'medicineBag'
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MedicineModel({
    required this.medicineId,
    this.userId,
    required this.name,
    this.dosage = '1',
    this.unit = 'tablet',
    this.frequency = 'Once daily',
    this.timing = 'After breakfast',
    this.scheduledTimes = const ['08:00 AM'],
    required this.startDate,
    this.endDate,
    this.notes = '',
    this.iconType = 'pillBottle',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  MedicineModel copyWith({
    String? medicineId,
    String? userId,
    String? name,
    String? dosage,
    String? unit,
    String? frequency,
    String? timing,
    List<String>? scheduledTimes,
    DateTime? startDate,
    DateTime? endDate,
    String? notes,
    String? iconType,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicineModel(
      medicineId: medicineId ?? this.medicineId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      unit: unit ?? this.unit,
      frequency: frequency ?? this.frequency,
      timing: timing ?? this.timing,
      scheduledTimes: scheduledTimes ?? this.scheduledTimes,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: notes ?? this.notes,
      iconType: iconType ?? this.iconType,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicineId': medicineId,
      'userId': userId,
      'name': name,
      'dosage': dosage,
      'unit': unit,
      'frequency': frequency,
      'timing': timing,
      'scheduledTimes': scheduledTimes,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'notes': notes,
      'iconType': iconType,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val, DateTime fallback) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? fallback;
      return fallback;
    }

    final rawTimes = json['scheduledTimes'];
    final List<String> times = (rawTimes is List)
        ? rawTimes.map((e) => e.toString()).toList()
        : [json['time']?.toString() ?? '08:00 AM'];

    final now = DateTime.now();

    return MedicineModel(
      medicineId: (json['medicineId'] ?? '').toString(),
      userId: json['userId'] as String?,
      name: json['name'] as String? ?? json['title'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '1',
      unit: json['unit'] as String? ?? 'tablet',
      frequency: json['frequency'] as String? ?? 'Once daily',
      timing: json['timing'] as String? ?? 'After breakfast',
      scheduledTimes: times,
      startDate: parseDate(json['startDate'], now),
      endDate: json['endDate'] != null ? parseDate(json['endDate'], now) : null,
      notes: json['notes'] as String? ?? '',
      iconType: json['iconType'] as String? ?? 'pillBottle',
      isActive: json['isActive'] as bool? ?? true,
      createdAt: parseDate(json['createdAt'], now),
      updatedAt: parseDate(json['updatedAt'], now),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'medicineId': medicineId,
      'userId': userId,
      'name': name,
      'dosage': dosage,
      'unit': unit,
      'frequency': frequency,
      'timing': timing,
      'scheduledTimes': scheduledTimes,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'notes': notes,
      'iconType': iconType,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory MedicineModel.fromFirestore(Map<String, dynamic> data, String docId) {
    DateTime parseDate(dynamic val, DateTime fallback) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? fallback;
      return fallback;
    }

    final rawTimes = data['scheduledTimes'];
    final List<String> times = (rawTimes is List)
        ? rawTimes.map((e) => e.toString()).toList()
        : [data['time']?.toString() ?? '08:00 AM'];

    final now = DateTime.now();

    return MedicineModel(
      medicineId: docId.isNotEmpty ? docId : (data['medicineId'] as String? ?? ''),
      userId: data['userId'] as String?,
      name: data['name'] as String? ?? data['title'] as String? ?? '',
      dosage: data['dosage'] as String? ?? '1',
      unit: data['unit'] as String? ?? 'tablet',
      frequency: data['frequency'] as String? ?? 'Once daily',
      timing: data['timing'] as String? ?? 'After breakfast',
      scheduledTimes: times,
      startDate: parseDate(data['startDate'], now),
      endDate: data['endDate'] != null ? parseDate(data['endDate'], now) : null,
      notes: data['notes'] as String? ?? '',
      iconType: data['iconType'] as String? ?? 'pillBottle',
      isActive: data['isActive'] as bool? ?? true,
      createdAt: parseDate(data['createdAt'], now),
      updatedAt: parseDate(data['updatedAt'], now),
    );
  }
}

/// Represents an individual scheduled/recorded dose under:
/// `users/{uid}/medicine_history/{historyId}`
///
/// Deterministic identity prevents duplicate history records on rebuilds.
class MedicineHistoryEntry {
  final String historyId;
  final String? userId;
  final String medicineId;
  final String medicineName;
  final String scheduledDateStr; // e.g. "2026-10-12"
  final String scheduledTime; // e.g. "08:00 AM"
  final DoseStatus status; // pending, taken, skipped, missed
  final DateTime? takenAt;
  final String notes;
  final String iconType;
  final DateTime createdAt;

  const MedicineHistoryEntry({
    required this.historyId,
    this.userId,
    required this.medicineId,
    required this.medicineName,
    required this.scheduledDateStr,
    required this.scheduledTime,
    required this.status,
    this.takenAt,
    this.notes = '',
    this.iconType = 'pillBottle',
    required this.createdAt,
  });

  /// Deterministic ID generator to prevent duplicate daily records:
  /// e.g. "med123_2026-10-12_08:00_AM"
  static String generateId({
    required String medicineId,
    required String dateStr,
    required String timeStr,
  }) {
    final cleanTime = timeStr.replaceAll(RegExp(r'[\s:]'), '_');
    return '${medicineId}_${dateStr}_$cleanTime';
  }

  MedicineHistoryEntry copyWith({
    String? historyId,
    String? userId,
    String? medicineId,
    String? medicineName,
    String? scheduledDateStr,
    String? scheduledTime,
    DoseStatus? status,
    DateTime? takenAt,
    String? notes,
    String? iconType,
    DateTime? createdAt,
  }) {
    return MedicineHistoryEntry(
      historyId: historyId ?? this.historyId,
      userId: userId ?? this.userId,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      scheduledDateStr: scheduledDateStr ?? this.scheduledDateStr,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
      notes: notes ?? this.notes,
      iconType: iconType ?? this.iconType,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isTaken => status == DoseStatus.taken;

  Map<String, dynamic> toJson() {
    return {
      'historyId': historyId,
      'userId': userId,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'scheduledDateStr': scheduledDateStr,
      'scheduledTime': scheduledTime,
      'status': status.name,
      'takenAt': takenAt?.toIso8601String(),
      'notes': notes,
      'iconType': iconType,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MedicineHistoryEntry.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val, DateTime fallback) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? fallback;
      return fallback;
    }

    final now = DateTime.now();
    final statusStr = json['status'] as String? ?? 'taken';
    final parsedStatus = DoseStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == statusStr.toLowerCase(),
      orElse: () => DoseStatus.taken,
    );

    return MedicineHistoryEntry(
      historyId: (json['historyId'] ?? '').toString(),
      userId: json['userId'] as String?,
      medicineId: json['medicineId'] as String? ?? '',
      medicineName: json['medicineName'] as String? ?? '',
      scheduledDateStr: json['scheduledDateStr'] as String? ?? '',
      scheduledTime: json['scheduledTime'] as String? ?? '',
      status: parsedStatus,
      takenAt: json['takenAt'] != null ? parseDate(json['takenAt'], now) : null,
      notes: json['notes'] as String? ?? '',
      iconType: json['iconType'] as String? ?? 'pillBottle',
      createdAt: parseDate(json['createdAt'], now),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'historyId': historyId,
      'userId': userId,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'scheduledDateStr': scheduledDateStr,
      'scheduledTime': scheduledTime,
      'status': status.name,
      'takenAt': takenAt != null ? Timestamp.fromDate(takenAt!) : null,
      'notes': notes,
      'iconType': iconType,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory MedicineHistoryEntry.fromFirestore(Map<String, dynamic> data, String docId) {
    DateTime parseDate(dynamic val, DateTime fallback) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? fallback;
      return fallback;
    }

    final now = DateTime.now();
    final statusStr = data['status'] as String? ?? 'taken';
    final parsedStatus = DoseStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == statusStr.toLowerCase(),
      orElse: () => DoseStatus.taken,
    );

    return MedicineHistoryEntry(
      historyId: docId.isNotEmpty ? docId : (data['historyId'] as String? ?? ''),
      userId: data['userId'] as String?,
      medicineId: data['medicineId'] as String? ?? '',
      medicineName: data['medicineName'] as String? ?? '',
      scheduledDateStr: data['scheduledDateStr'] as String? ?? '',
      scheduledTime: data['scheduledTime'] as String? ?? '',
      status: parsedStatus,
      takenAt: data['takenAt'] != null ? parseDate(data['takenAt'], now) : null,
      notes: data['notes'] as String? ?? '',
      iconType: data['iconType'] as String? ?? 'pillBottle',
      createdAt: parseDate(data['createdAt'], now),
    );
  }
}
