import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/baby_tracking_models.dart';
import '../models/growth_calculation_result.dart';

/// Centralized Firestore service for Infant Growth tracking and WHO growth calculations.
///
/// Follows strict per-user UID isolation:
/// - Growth Records: `users/{uid}/growth_records/{recordId}`
class BabyGrowthService {
  BabyGrowthService._privateConstructor();
  static final BabyGrowthService instance = BabyGrowthService._privateConstructor();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get _currentUid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> _growthCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('growth_records');
  }

  // ==========================================
  // PART 1: FIRESTORE GROWTH RECORDS CRUD
  // ==========================================

  /// Real-time stream of infant growth records for the authenticated user.
  /// Ordered chronologically (newest first).
  Stream<List<BabyGrowthRecord>> streamGrowthRecords() {
    final uid = _currentUid;
    if (uid == null) {
      return Stream.value(<BabyGrowthRecord>[]);
    }

    return _growthCollection(uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return BabyGrowthRecord.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Retrieves list of all growth records for current user.
  Future<List<BabyGrowthRecord>> getGrowthRecords() async {
    final uid = _currentUid;
    if (uid == null) return [];

    try {
      final snapshot = await _growthCollection(uid)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return BabyGrowthRecord.fromFirestore(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      debugPrint('[BabyGrowthService] getGrowthRecords error: $e');
      rethrow;
    }
  }

  /// Adds a new infant growth record under `users/{uid}/growth_records/{recordId}`.
  Future<BabyGrowthRecord> addGrowthRecord({
    required int month,
    required double weightKg,
    required double lengthCm,
    required double headCircumferenceCm,
    DateTime? date,
    String notes = '',
  }) async {
    final uid = _currentUid;
    if (uid == null) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'Cannot save growth record: User is not authenticated.',
      );
    }

    final collection = _growthCollection(uid);
    final docRef = collection.doc();
    final recordDate = date ?? DateTime.now();

    final record = BabyGrowthRecord(
      id: docRef.id,
      userId: uid,
      month: month,
      date: recordDate,
      weightKg: weightKg,
      lengthCm: lengthCm,
      headCircumferenceCm: headCircumferenceCm,
      notes: notes,
    );

    try {
      await docRef.set(record.toFirestore());
      debugPrint('[BabyGrowthService] Saved growth record ${docRef.id} for user $uid');
      return record;
    } catch (e) {
      debugPrint('[BabyGrowthService] addGrowthRecord error: $e');
      rethrow;
    }
  }

  /// Deletes a growth record under `users/{uid}/growth_records/{recordId}`.
  Future<void> deleteGrowthRecord(String recordId) async {
    final uid = _currentUid;
    if (uid == null) return;

    try {
      await _growthCollection(uid).doc(recordId).delete();
      debugPrint('[BabyGrowthService] Deleted growth record $recordId');
    } catch (e) {
      debugPrint('[BabyGrowthService] deleteGrowthRecord error: $e');
      rethrow;
    }
  }

  // ==========================================
  // PART 2: GROWTH CALCULATIONS & TRENDS
  // ==========================================

  /// Calculates weight change, height change, head circumference change,
  /// and WHO percentiles from a list of records.
  ///
  /// - Sorts records chronologically
  /// - Handles empty records gracefully
  /// - Handles single record correctly without crashes
  GrowthCalculationResult calculateGrowthMetrics(List<BabyGrowthRecord> records) {
    if (records.isEmpty) {
      return GrowthCalculationResult.empty();
    }

    // Sort chronologically (oldest first to newest last)
    final sorted = List<BabyGrowthRecord>.from(records)
      ..sort((a, b) => a.date.compareTo(b.date));

    final latest = sorted.last;
    final previous = sorted.length >= 2 ? sorted[sorted.length - 2] : null;

    final weightChange = previous != null ? (latest.weightKg - previous.weightKg) : 0.0;
    final lengthChange = previous != null ? (latest.lengthCm - previous.lengthCm) : 0.0;
    final headChange = previous != null ? (latest.headCircumferenceCm - previous.headCircumferenceCm) : 0.0;

    return GrowthCalculationResult(
      currentWeightKg: latest.weightKg,
      currentLengthCm: latest.lengthCm,
      currentHeadCircCm: latest.headCircumferenceCm,
      previousWeightKg: previous?.weightKg,
      previousLengthCm: previous?.lengthCm,
      previousHeadCircCm: previous?.headCircumferenceCm,
      weightChangeKg: weightChange,
      lengthChangeCm: lengthChange,
      headCircChangeCm: headChange,
      totalMeasurements: sorted.length,
      latestMeasurementDate: latest.date,
      previousMeasurementDate: previous?.date,
      currentWeightPercentile: latest.weightPercentile,
      currentLengthPercentile: latest.lengthPercentile,
      currentHeadCircPercentile: latest.headCircumferencePercentile,
    );
  }
}
