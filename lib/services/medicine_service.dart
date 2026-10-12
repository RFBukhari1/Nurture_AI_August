import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/medicine_model.dart';

/// Centralized Firestore service for Medicine Tracking & Recurring Schedules.
///
/// Follows strict per-user UID isolation:
/// - Medicines: `users/{uid}/medicines/{medicineId}`
/// - Intake History: `users/{uid}/medicine_history/{historyId}`
class MedicineService {
  MedicineService._privateConstructor();
  static final MedicineService instance = MedicineService._privateConstructor();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get _currentUid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> _medicinesCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('medicines');
  }

  CollectionReference<Map<String, dynamic>> _historyCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('medicine_history');
  }

  // ==========================================
  // PART 1: MEDICINE DEFINITIONS CRUD
  // ==========================================

  /// Stream of active medicines for the current authenticated user.
  /// If no user is logged in, emits an empty list.
  Stream<List<MedicineModel>> streamMedicines() {
    final uid = _currentUid;
    if (uid == null) {
      return Stream.value(<MedicineModel>[]);
    }

    return _medicinesCollection(uid)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) {
        return MedicineModel.fromFirestore(doc.data(), doc.id);
      }).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  /// Gets all medicines for current user.
  Future<List<MedicineModel>> getMedicines() async {
    final uid = _currentUid;
    if (uid == null) return [];

    try {
      final snapshot = await _medicinesCollection(uid).get();
      final list = snapshot.docs.map((doc) {
        return MedicineModel.fromFirestore(doc.data(), doc.id);
      }).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    } catch (e) {
      debugPrint('[MedicineService] getMedicines error: $e');
      rethrow;
    }
  }

  /// Creates a new medicine definition under `users/{uid}/medicines/{medicineId}`.
  Future<MedicineModel> addMedicine({
    required String name,
    String dosage = '1',
    String unit = 'tablet',
    String frequency = 'Once daily',
    String timing = 'After breakfast',
    List<String> scheduledTimes = const ['08:00 AM'],
    DateTime? startDate,
    DateTime? endDate,
    String notes = '',
    String iconType = 'pillBottle',
  }) async {
    final uid = _currentUid;
    if (uid == null) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'Cannot add medicine: User is not authenticated.',
      );
    }

    final collection = _medicinesCollection(uid);
    final docRef = collection.doc();
    final now = DateTime.now();

    final medicine = MedicineModel(
      medicineId: docRef.id,
      userId: uid,
      name: name.trim(),
      dosage: dosage.trim().isNotEmpty ? dosage.trim() : '1',
      unit: unit.trim().isNotEmpty ? unit.trim() : 'tablet',
      frequency: frequency.trim().isNotEmpty ? frequency.trim() : 'Once daily',
      timing: timing.trim().isNotEmpty ? timing.trim() : 'Daily',
      scheduledTimes: scheduledTimes.isNotEmpty ? scheduledTimes : ['08:00 AM'],
      startDate: startDate ?? now,
      endDate: endDate,
      notes: notes.trim(),
      iconType: iconType,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    try {
      await docRef.set(medicine.toFirestore());
      debugPrint('[MedicineService] Added medicine ${docRef.id} for user $uid');
      return medicine;
    } catch (e) {
      debugPrint('[MedicineService] addMedicine error: $e');
      rethrow;
    }
  }

  /// Updates an existing medicine under `users/{uid}/medicines/{medicineId}`.
  Future<void> updateMedicine(MedicineModel medicine) async {
    final uid = _currentUid;
    if (uid == null) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'Cannot update medicine: User is not authenticated.',
      );
    }

    try {
      await _medicinesCollection(uid)
          .doc(medicine.medicineId)
          .update(medicine.toFirestore());
    } catch (e) {
      debugPrint('[MedicineService] updateMedicine error: $e');
      rethrow;
    }
  }

  /// Deletes a medicine (or soft-deletes by setting isActive = false).
  Future<void> deleteMedicine(String medicineId, {bool hardDelete = false}) async {
    final uid = _currentUid;
    if (uid == null) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'Cannot delete medicine: User is not authenticated.',
      );
    }

    try {
      if (hardDelete) {
        await _medicinesCollection(uid).doc(medicineId).delete();
      } else {
        await _medicinesCollection(uid).doc(medicineId).update({
          'isActive': false,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      debugPrint('[MedicineService] Deleted medicine $medicineId');
    } catch (e) {
      debugPrint('[MedicineService] deleteMedicine error: $e');
      rethrow;
    }
  }

  // ==========================================
  // PART 2: RECURRING SCHEDULE & DOSE INTAKE
  // ==========================================

  /// Stream of intake history for a specific date (e.g. today "2026-10-12").
  Stream<List<MedicineHistoryEntry>> streamHistoryForDate(String dateStr) {
    final uid = _currentUid;
    if (uid == null) {
      return Stream.value(<MedicineHistoryEntry>[]);
    }

    return _historyCollection(uid)
        .where('scheduledDateStr', isEqualTo: dateStr)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return MedicineHistoryEntry.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Stream of all history records for adherence and analytics (newest first).
  Stream<List<MedicineHistoryEntry>> streamAllHistory() {
    final uid = _currentUid;
    if (uid == null) {
      return Stream.value(<MedicineHistoryEntry>[]);
    }

    return _historyCollection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return MedicineHistoryEntry.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Records/Toggles dose intake with deterministic identity:
  /// `users/{uid}/medicine_history/{historyId}` where historyId is
  /// `{medicineId}_{dateStr}_{timeStr}`.
  ///
  /// Prevents duplicate entries on screen rebuilds or repeated taps.
  Future<MedicineHistoryEntry> markDoseTaken({
    required String medicineId,
    required String medicineName,
    required String dateStr,
    required String timeStr,
    required bool isTaken,
    String iconType = 'pillBottle',
    String notes = '',
  }) async {
    final uid = _currentUid;
    if (uid == null) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'Cannot record dose: User is not authenticated.',
      );
    }

    final historyId = MedicineHistoryEntry.generateId(
      medicineId: medicineId,
      dateStr: dateStr,
      timeStr: timeStr,
    );

    final docRef = _historyCollection(uid).doc(historyId);
    final now = DateTime.now();

    if (!isTaken) {
      // If unchecking today's dose, update status to pending or delete
      try {
        await docRef.delete();
      } catch (e) {
        debugPrint('[MedicineService] delete history doc error: $e');
      }
      return MedicineHistoryEntry(
        historyId: historyId,
        userId: uid,
        medicineId: medicineId,
        medicineName: medicineName,
        scheduledDateStr: dateStr,
        scheduledTime: timeStr,
        status: DoseStatus.pending,
        takenAt: null,
        iconType: iconType,
        createdAt: now,
      );
    }

    final entry = MedicineHistoryEntry(
      historyId: historyId,
      userId: uid,
      medicineId: medicineId,
      medicineName: medicineName,
      scheduledDateStr: dateStr,
      scheduledTime: timeStr,
      status: DoseStatus.taken,
      takenAt: now,
      iconType: iconType,
      notes: notes,
      createdAt: now,
    );

    try {
      await docRef.set(entry.toFirestore(), SetOptions(merge: true));
      debugPrint('[MedicineService] Recorded dose $historyId for user $uid');
      return entry;
    } catch (e) {
      debugPrint('[MedicineService] markDoseTaken error: $e');
      rethrow;
    }
  }

  /// Marks a scheduled dose as skipped
  Future<void> markDoseSkipped({
    required String medicineId,
    required String medicineName,
    required String dateStr,
    required String timeStr,
    String iconType = 'pillBottle',
  }) async {
    final uid = _currentUid;
    if (uid == null) return;

    final historyId = MedicineHistoryEntry.generateId(
      medicineId: medicineId,
      dateStr: dateStr,
      timeStr: timeStr,
    );

    final entry = MedicineHistoryEntry(
      historyId: historyId,
      userId: uid,
      medicineId: medicineId,
      medicineName: medicineName,
      scheduledDateStr: dateStr,
      scheduledTime: timeStr,
      status: DoseStatus.skipped,
      takenAt: null,
      iconType: iconType,
      createdAt: DateTime.now(),
    );

    await _historyCollection(uid)
        .doc(historyId)
        .set(entry.toFirestore(), SetOptions(merge: true));
  }
}
