import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/medicine_model.dart';
import '../repositories/medication_repository.dart';
<<<<<<< HEAD
import 'local_storage_service.dart';
import 'notification_service.dart';
=======
>>>>>>> origin/main

/// Centralized offline-first service for Medicine Tracking & Recurring Schedules.
///
/// Implements SRDS §3.1.4 & §5.4.6:
/// - Offline-First SQLite persistence via [LocalMedicationRepository].
/// - Syncs to Cloud Firestore (`users/{uid}/medicines` and `users/{uid}/medicine_history`) when authenticated.
class MedicineService {
  MedicineService._privateConstructor();
  static final MedicineService instance = MedicineService._privateConstructor();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final LocalMedicationRepository _localRepo = LocalMedicationRepository();

  String? get _currentUid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> _medicinesCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('medicines');
  }

  CollectionReference<Map<String, dynamic>> _historyCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('medicine_history');
  }

  // ==========================================
  // PART 1: MEDICINE DEFINITIONS CRUD (OFFLINE-FIRST)
  // ==========================================

  /// Stream of active medicines for the current user.
  /// Falls back to local SQLite if offline or not logged in.
  Stream<List<MedicineModel>> streamMedicines() {
    final uid = _currentUid;
    if (uid == null) {
      return Stream.fromFuture(_localRepo.getActiveMedicines());
    }

    return _medicinesCollection(uid)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) {
        return await _localRepo.getActiveMedicines(userId: uid);
      }
      final list = snapshot.docs.map((doc) {
        return MedicineModel.fromFirestore(doc.data(), doc.id);
      }).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      // Cache to local SQLite in background
      for (final med in list) {
        _localRepo.saveMedicine(med).catchError((_) {});
      }
      return list;
    }).handleError((_) => _localRepo.getActiveMedicines(userId: uid));
  }

<<<<<<< HEAD
  /// Gets all active medicines from Hive/SQLite (or Firestore if available).
=======
  /// Gets all active medicines from SQLite (or Firestore if available).
>>>>>>> origin/main
  Future<List<MedicineModel>> getMedicines() async {
    final uid = _currentUid;
    if (uid == null) {
      return _localRepo.getActiveMedicines();
    }

<<<<<<< HEAD
    // 1. Check local Hive cache
    final cached = await LocalStorageService.instance.getCachedMedicines(uid);

=======
>>>>>>> origin/main
    try {
      final snapshot = await _medicinesCollection(uid).get();
      if (snapshot.docs.isNotEmpty) {
        final list = snapshot.docs.map((doc) {
          return MedicineModel.fromFirestore(doc.data(), doc.id);
        }).toList();
        list.sort((a, b) => a.name.compareTo(b.name));
<<<<<<< HEAD

        // Sync to Hive
        await LocalStorageService.instance.saveMedicines(uid, list);
        return list;
      }
    } catch (e) {
      debugPrint('[MedicineService] Firestore fetch failed, using Hive/SQLite: $e');
    }

    if (cached.isNotEmpty) return cached;
    return _localRepo.getActiveMedicines(userId: uid);
  }

  /// Creates a new medicine definition offline-first (Hive + SQLite + Firestore if logged in).
=======
        return list;
      }
    } catch (e) {
      debugPrint('[MedicineService] Firestore fetch failed, using SQLite: $e');
    }
    return _localRepo.getActiveMedicines(userId: uid);
  }

  /// Creates a new medicine definition offline-first (SQLite + Firestore if logged in).
>>>>>>> origin/main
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
    final now = DateTime.now();
    final medId = "med_${now.millisecondsSinceEpoch}_${name.trim().hashCode.abs()}";

    final medicine = MedicineModel(
      medicineId: medId,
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

<<<<<<< HEAD
    // 1. Save to local SQLite & Hive immediately
    await _localRepo.saveMedicine(medicine);
    if (uid != null) {
      await LocalStorageService.instance.saveSingleMedicine(uid, medicine);
    }
    debugPrint('[MedicineService] Saved medicine $medId to local Hive & SQLite');

    // 2. Sync to Firestore in background or queue pending offline task
=======
    // 1. Save to local SQLite immediately
    await _localRepo.saveMedicine(medicine);
    debugPrint('[MedicineService] Saved medicine $medId to local SQLite');

    // 2. Sync to Firestore in background if authenticated
>>>>>>> origin/main
    if (uid != null) {
      _medicinesCollection(uid)
          .doc(medId)
          .set(medicine.toFirestore())
          .catchError((e) {
<<<<<<< HEAD
        debugPrint('[MedicineService] Firestore addMedicine background error, queuing sync: $e');
        LocalStorageService.instance.queuePendingSync(PendingSyncItem(
          id: 'sync_med_$medId',
          uid: uid,
          collection: 'medicines',
          documentId: medId,
          action: 'create',
          payload: {
            'medicineId': medId,
            'userId': uid,
            'name': medicine.name,
            'dosage': medicine.dosage,
            'unit': medicine.unit,
            'frequency': medicine.frequency,
            'timing': medicine.timing,
            'scheduledTimes': medicine.scheduledTimes,
            'startDate': medicine.startDate.toIso8601String(),
            'endDate': medicine.endDate?.toIso8601String(),
            'notes': medicine.notes,
            'iconType': medicine.iconType,
            'isActive': medicine.isActive,
            'createdAt': medicine.createdAt.toIso8601String(),
            'updatedAt': medicine.updatedAt.toIso8601String(),
          },
          createdAt: now,
        ));
      });
    }

    // 3. Schedule offline local notifications for medicine intake
    NotificationService.instance.scheduleMedicineReminders(medicine);

    return medicine;
  }

  /// Updates an existing medicine in Hive/SQLite (+ Firestore sync).
=======
        debugPrint('[MedicineService] Firestore addMedicine background error: $e');
      });
    }

    return medicine;
  }

  /// Updates an existing medicine in SQLite (+ Firestore sync).
>>>>>>> origin/main
  Future<void> updateMedicine(MedicineModel medicine) async {
    final updated = medicine.copyWith(updatedAt: DateTime.now());
    await _localRepo.saveMedicine(updated);

    final uid = _currentUid;
    if (uid != null) {
<<<<<<< HEAD
      await LocalStorageService.instance.saveSingleMedicine(uid, updated);
=======
>>>>>>> origin/main
      _medicinesCollection(uid)
          .doc(medicine.medicineId)
          .update(updated.toFirestore())
          .catchError((e) {
        debugPrint('[MedicineService] Firestore updateMedicine error: $e');
      });
    }
<<<<<<< HEAD

    if (updated.isActive) {
      NotificationService.instance.scheduleMedicineReminders(updated);
    } else {
      NotificationService.instance.cancelMedicineReminders(updated.medicineId);
    }
  }

  /// Deletes a medicine (or soft-deletes) in Hive/SQLite (+ Firestore sync).
  Future<void> deleteMedicine(String medicineId, {bool hardDelete = false}) async {
    await _localRepo.deleteMedicine(medicineId);
    NotificationService.instance.cancelMedicineReminders(medicineId);

    final uid = _currentUid;
    if (uid != null) {
      await LocalStorageService.instance.deleteMedicine(uid, medicineId);
=======
  }

  /// Deletes a medicine (or soft-deletes) in SQLite (+ Firestore sync).
  Future<void> deleteMedicine(String medicineId, {bool hardDelete = false}) async {
    await _localRepo.deleteMedicine(medicineId);

    final uid = _currentUid;
    if (uid != null) {
>>>>>>> origin/main
      if (hardDelete) {
        _medicinesCollection(uid).doc(medicineId).delete().catchError((_) {});
      } else {
        _medicinesCollection(uid).doc(medicineId).update({
          'isActive': false,
          'updatedAt': FieldValue.serverTimestamp(),
        }).catchError((_) {});
      }
    }
  }

  // ==========================================
  // PART 2: RECURRING SCHEDULE & DOSE INTAKE (OFFLINE-FIRST)
  // ==========================================

  /// Stream of intake history for a specific date (e.g. today "2026-10-12").
  Stream<List<MedicineHistoryEntry>> streamHistoryForDate(String dateStr) {
    final uid = _currentUid;
    if (uid == null) {
      return Stream.fromFuture(_localRepo.getHistoryForDate(dateStr));
    }

    return _historyCollection(uid)
        .where('scheduledDateStr', isEqualTo: dateStr)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) {
        return await _localRepo.getHistoryForDate(dateStr, userId: uid);
      }
      final list = snapshot.docs.map((doc) {
        return MedicineHistoryEntry.fromFirestore(doc.data(), doc.id);
      }).toList();
      for (final h in list) {
        _localRepo.recordDoseHistory(h).catchError((_) {});
      }
      return list;
    }).handleError((_) => _localRepo.getHistoryForDate(dateStr, userId: uid));
  }

  /// Stream of all history records for adherence and analytics (newest first).
  Stream<List<MedicineHistoryEntry>> streamAllHistory() {
    final uid = _currentUid;
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    if (uid == null) {
      return Stream.fromFuture(_localRepo.getHistoryRange(
        startDate: thirtyDaysAgo,
        endDate: now,
      ));
    }

    return _historyCollection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) {
        return await _localRepo.getHistoryRange(
          startDate: thirtyDaysAgo,
          endDate: now,
          userId: uid,
        );
      }
      final list = snapshot.docs.map((doc) {
        return MedicineHistoryEntry.fromFirestore(doc.data(), doc.id);
      }).toList();
      for (final h in list) {
        _localRepo.recordDoseHistory(h).catchError((_) {});
      }
      return list;
    }).handleError((_) => _localRepo.getHistoryRange(
          startDate: thirtyDaysAgo,
          endDate: now,
          userId: uid,
        ));
  }

  /// Records/Toggles dose intake with deterministic identity:
  /// Writes to local SQLite immediately, then syncs to Firestore if online.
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
    final historyId = MedicineHistoryEntry.generateId(
      medicineId: medicineId,
      dateStr: dateStr,
      timeStr: timeStr,
    );
    final now = DateTime.now();

    final entry = MedicineHistoryEntry(
      historyId: historyId,
      userId: uid,
      medicineId: medicineId,
      medicineName: medicineName,
      scheduledDateStr: dateStr,
      scheduledTime: timeStr,
      status: isTaken ? DoseStatus.taken : DoseStatus.pending,
      takenAt: isTaken ? now : null,
      iconType: iconType,
      notes: notes,
      createdAt: now,
    );

<<<<<<< HEAD
    // 1. Record to SQLite & Hive immediately
    await _localRepo.recordDoseHistory(entry);
    if (uid != null) {
      await LocalStorageService.instance.saveSingleMedicineHistory(uid, entry);
    }
=======
    // 1. Record to SQLite immediately
    await _localRepo.recordDoseHistory(entry);
>>>>>>> origin/main

    // 2. Sync to Firestore if authenticated
    if (uid != null) {
      final docRef = _historyCollection(uid).doc(historyId);
      if (isTaken) {
        docRef.set(entry.toFirestore(), SetOptions(merge: true)).catchError((e) {
<<<<<<< HEAD
          debugPrint('[MedicineService] Firestore markDoseTaken background error, queueing sync: $e');
          LocalStorageService.instance.queuePendingSync(PendingSyncItem(
            id: 'sync_hist_$historyId',
            uid: uid,
            collection: 'medicine_history',
            documentId: historyId,
            action: 'update',
            payload: {
              'historyId': historyId,
              'userId': uid,
              'medicineId': medicineId,
              'medicineName': medicineName,
              'scheduledDateStr': dateStr,
              'scheduledTime': timeStr,
              'status': entry.status.name,
              'takenAt': entry.takenAt?.toIso8601String(),
              'notes': notes,
              'iconType': iconType,
              'createdAt': now.toIso8601String(),
            },
            createdAt: now,
          ));
=======
          debugPrint('[MedicineService] Firestore markDoseTaken background error: $e');
>>>>>>> origin/main
        });
      } else {
        docRef.delete().catchError((e) {
          debugPrint('[MedicineService] Firestore delete history doc error: $e');
        });
      }
    }

<<<<<<< HEAD
    // Cancel snooze notification if dose is taken
    if (isTaken) {
      NotificationService.instance.cancelSnoozeReminder(medicineId);
    }

=======
>>>>>>> origin/main
    return entry;
  }

  /// Marks a scheduled dose as skipped or snoozed
  Future<void> markDoseSkipped({
    required String medicineId,
    required String medicineName,
    required String dateStr,
    required String timeStr,
    String iconType = 'pillBottle',
  }) async {
    final uid = _currentUid;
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

    // Save offline first
    await _localRepo.recordDoseHistory(entry);

    if (uid != null) {
      _historyCollection(uid)
          .doc(historyId)
          .set(entry.toFirestore(), SetOptions(merge: true))
          .catchError((_) {});
    }
  }

  /// Returns weekly adherence rate (0.0 to 1.0)
  Future<double> getWeeklyAdherenceRate() async {
    return _localRepo.getWeeklyAdherenceRate(userId: _currentUid);
  }
}
