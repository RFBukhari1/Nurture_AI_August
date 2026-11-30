import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/medicine_model.dart';
import '../repositories/medication_repository.dart';
import 'notification_service.dart';

/// Centralized offline-first service for Medicine Tracking & Recurring Schedules.
///
/// Implements Clinical Protocol & §5.4.6:
/// - Offline-First SQLite persistence via [LocalMedicationRepository].
/// - Syncs to Cloud Firestore (`users/{uid}/medicines` and `users/{uid}/medicine_history`) when authenticated.
class MedicineService {
  MedicineService._privateConstructor();
  static final MedicineService instance = MedicineService._privateConstructor();

  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  final LocalMedicationRepository _localRepo = LocalMedicationRepository();

  static final List<MedicineModel> _memoryMeds = [];
  static final List<MedicineHistoryEntry> _memoryHistory = [];
  static String? _loadedForUid;

  String get _prefsKeyMeds => 'nurture_meds_local_v2_${_currentUid ?? 'guest'}';
  String get _prefsKeyHist => 'nurture_hist_local_v2_${_currentUid ?? 'guest'}';

  /// Clears in-memory medicines & dose history on sign-out or account switch.
  void resetForAccountSwitch() {
    _memoryMeds.clear();
    _memoryHistory.clear();
    _loadedForUid = null;
  }

  void _ensureUidScope() {
    final uid = _currentUid;
    if (_loadedForUid != uid) {
      _memoryMeds.clear();
      _memoryHistory.clear();
      _loadedForUid = uid;
    }
  }

  Future<void> _saveMedsToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _memoryMeds.map((m) => m.toJson()).toList();
      await prefs.setString(_prefsKeyMeds, jsonEncode(data));
    } catch (e) {
      debugPrint('[MedicineService] Error saving meds to prefs: $e');
    }
  }

  Future<void> _saveHistoryToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _memoryHistory.map((h) => h.toJson()).toList();
      await prefs.setString(_prefsKeyHist, jsonEncode(data));
    } catch (e) {
      debugPrint('[MedicineService] Error saving history to prefs: $e');
    }
  }

  String? get _currentUid => _auth?.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> _medicinesCollection(String uid) {
    return _firestore!.collection('users').doc(uid).collection('medicines');
  }

  CollectionReference<Map<String, dynamic>> _historyCollection(String uid) {
    return _firestore!.collection('users').doc(uid).collection('medicine_history');
  }

  // ==========================================
  // PART 1: MEDICINE DEFINITIONS CRUD (OFFLINE-FIRST)
  // ==========================================

  /// Stream of active medicines for the current user.
  /// Falls back to local SQLite if offline or not logged in.
  Stream<List<MedicineModel>> streamMedicines() {
    return Stream.fromFuture(getMedicines());
  }

  /// Gets all active medicines from memory, SharedPreferences, SQLite or Firestore.
  Future<List<MedicineModel>> getMedicines() async {
    _ensureUidScope();
    if (_memoryMeds.isNotEmpty) {
      return List.from(_memoryMeds.where((m) => m.isActive));
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKeyMeds);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final list = decoded.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          return MedicineModel.fromJson(map);
        }).where((m) => m.isActive).toList();
        if (list.isNotEmpty) {
          _memoryMeds.clear();
          _memoryMeds.addAll(list);
          return List.from(_memoryMeds);
        }
      }
    } catch (e) {
      debugPrint('[MedicineService] Error reading meds prefs: $e');
    }

    final uid = _currentUid;
    if (uid != null) {
      try {
        final snapshot = await _medicinesCollection(uid).get();
        if (snapshot.docs.isNotEmpty) {
          final list = snapshot.docs.map((doc) {
            return MedicineModel.fromFirestore(doc.data(), doc.id);
          }).where((m) => m.isActive).toList();
          list.sort((a, b) => a.name.compareTo(b.name));
          _memoryMeds.clear();
          _memoryMeds.addAll(list);
          _saveMedsToPrefs();
          return List.from(_memoryMeds);
        }
      } catch (e) {
        debugPrint('[MedicineService] Firestore fetch error: $e');
      }
    }

    try {
      final list = await _localRepo.getActiveMedicines(userId: uid);
      if (list.isNotEmpty) {
        _memoryMeds.clear();
        _memoryMeds.addAll(list);
        _saveMedsToPrefs();
        return List.from(_memoryMeds);
      }
    } catch (e) {
      debugPrint('[MedicineService] SQLite fetch error: $e');
    }

    return List.from(_memoryMeds.where((m) => m.isActive));
  }

  /// Creates a new medicine definition offline-first (Memory + SharedPreferences + SQLite + Firestore).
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

    // 1. Immediately store in memory cache
    _memoryMeds.removeWhere((m) => m.medicineId == medId);
    _memoryMeds.add(medicine);

    // 2. Persist to SharedPreferences immediately (guaranteed on Web & Mobile)
    _saveMedsToPrefs();

    // 3. Best-effort SQLite & Firestore background sync
    _localRepo.saveMedicine(medicine).catchError((e) {
      debugPrint('[MedicineService] SQLite save warning: $e');
    });

    if (uid != null) {
      _medicinesCollection(uid).doc(medId).set(medicine.toFirestore()).catchError((e) {
        debugPrint('[MedicineService] Firestore addMedicine background error: $e');
      });
    }

    // 4. Schedule local out-of-app reminders for every dose time
    NotificationService.instance.scheduleMedicineReminders(medicine).catchError((e) {
      debugPrint('[MedicineService] Notification schedule warning: $e');
    });

    return medicine;
  }

  /// Updates an existing medicine in memory + SharedPreferences + SQLite (+ Firestore sync).
  Future<void> updateMedicine(MedicineModel medicine) async {
    final updated = medicine.copyWith(updatedAt: DateTime.now());
    final idx = _memoryMeds.indexWhere((m) => m.medicineId == medicine.medicineId);
    final oldTimes = idx != -1 ? _memoryMeds[idx].scheduledTimes : medicine.scheduledTimes;
    if (idx != -1) {
      _memoryMeds[idx] = updated;
    } else {
      _memoryMeds.add(updated);
    }
    _saveMedsToPrefs();

    _localRepo.saveMedicine(updated).catchError((_) {});

    final uid = _currentUid;
    if (uid != null) {
      _medicinesCollection(uid)
          .doc(medicine.medicineId)
          .update(updated.toFirestore())
          .catchError((e) {
        debugPrint('[MedicineService] Firestore updateMedicine error: $e');
      });
    }

    // Cancel prior times and reschedule updated reminders
    NotificationService.instance
        .cancelMedicineReminders(medicine.medicineId, scheduledTimes: oldTimes)
        .then((_) => NotificationService.instance.scheduleMedicineReminders(updated))
        .catchError((e) {
      debugPrint('[MedicineService] Notification reschedule warning: $e');
    });
  }

  /// Deletes a medicine (or soft-deletes) in memory + SharedPreferences + SQLite (+ Firestore sync).
  Future<void> deleteMedicine(String medicineId, {bool hardDelete = false}) async {
    List<String>? existingTimes;
    for (final m in _memoryMeds) {
      if (m.medicineId == medicineId) {
        existingTimes = List<String>.from(m.scheduledTimes);
        break;
      }
    }
    _memoryMeds.removeWhere((m) => m.medicineId == medicineId);
    _saveMedsToPrefs();

    _localRepo.deleteMedicine(medicineId).catchError((_) {});

    NotificationService.instance
        .cancelMedicineReminders(medicineId, scheduledTimes: existingTimes)
        .catchError((e) {
      debugPrint('[MedicineService] Notification cancel warning: $e');
    });

    final uid = _currentUid;
    if (uid != null) {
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

  /// Gets dose intake history for a specific date (e.g. "2026-10-12") offline-first.
  Future<List<MedicineHistoryEntry>> getHistoryForDate(String dateStr) async {
    final memoryFiltered = _memoryHistory.where((h) => h.scheduledDateStr == dateStr).toList();
    if (memoryFiltered.isNotEmpty) {
      return List.from(memoryFiltered);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKeyHist);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final list = decoded.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          return MedicineHistoryEntry.fromJson(map);
        }).toList();
        _memoryHistory.clear();
        _memoryHistory.addAll(list);
        final filtered = _memoryHistory.where((h) => h.scheduledDateStr == dateStr).toList();
        if (filtered.isNotEmpty) return List.from(filtered);
      }
    } catch (e) {
      debugPrint('[MedicineService] Error reading history prefs: $e');
    }

    final uid = _currentUid;
    if (uid == null) {
      try {
        final local = await _localRepo.getHistoryForDate(dateStr);
        if (local.isNotEmpty) {
          _memoryHistory.addAll(local);
          _saveHistoryToPrefs();
          return local;
        }
      } catch (_) {}
      return List.from(_memoryHistory.where((h) => h.scheduledDateStr == dateStr));
    }

    try {
      final snapshot = await _historyCollection(uid)
          .where('scheduledDateStr', isEqualTo: dateStr)
          .get()
          .timeout(const Duration(milliseconds: 1000));
      if (snapshot.docs.isNotEmpty) {
        final list = snapshot.docs.map((doc) => MedicineHistoryEntry.fromFirestore(doc.data(), doc.id)).toList();
        _memoryHistory.removeWhere((h) => h.scheduledDateStr == dateStr);
        _memoryHistory.addAll(list);
        _saveHistoryToPrefs();
        return list;
      }
    } catch (_) {}

    return List.from(_memoryHistory.where((h) => h.scheduledDateStr == dateStr));
  }

  /// Stream of intake history for a specific date (e.g. today "2026-10-12").
  Stream<List<MedicineHistoryEntry>> streamHistoryForDate(String dateStr) {
    final memoryFiltered = _memoryHistory.where((h) => h.scheduledDateStr == dateStr).toList();
    if (memoryFiltered.isNotEmpty) {
      return Stream.value(memoryFiltered);
    }

    final uid = _currentUid;
    if (uid == null) {
      return Stream.fromFuture(
        _localRepo.getHistoryForDate(dateStr).catchError((_) => memoryFiltered),
      );
    }

    return _historyCollection(uid)
        .where('scheduledDateStr', isEqualTo: dateStr)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.docs.isEmpty) {
        try {
          return await _localRepo.getHistoryForDate(dateStr, userId: uid);
        } catch (_) {
          return memoryFiltered;
        }
      }
      final list = snapshot.docs.map((doc) {
        return MedicineHistoryEntry.fromFirestore(doc.data(), doc.id);
      }).toList();
      for (final h in list) {
        _localRepo.recordDoseHistory(h).catchError((_) {});
      }
      return list;
    }).handleError((_) => memoryFiltered);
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

    // 1. Immediately update memory history & SharedPreferences
    _memoryHistory.removeWhere((h) => h.historyId == historyId);
    if (isTaken) {
      _memoryHistory.add(entry);
    }
    _saveHistoryToPrefs();

    // 2. Best-effort SQLite & Firestore sync
    _localRepo.recordDoseHistory(entry).catchError((e) {
      debugPrint('[MedicineService] SQLite recordDoseHistory warning: $e');
    });

    if (uid != null) {
      final docRef = _historyCollection(uid).doc(historyId);
      if (isTaken) {
        docRef.set(entry.toFirestore(), SetOptions(merge: true)).catchError((e) {
          debugPrint('[MedicineService] Firestore markDoseTaken background error: $e');
        });
      } else {
        docRef.delete().catchError((e) {
          debugPrint('[MedicineService] Firestore delete history doc error: $e');
        });
      }
    }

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
