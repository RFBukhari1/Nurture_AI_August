import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/baby_tracking_models.dart';
import '../models/growth_calculation_result.dart';
import '../repositories/baby_repository.dart';
import 'local_storage_service.dart';

/// Centralized offline-first service for Infant Growth tracking, WHO calculations,
/// and Feeding Session logs per SRDS §3.1.8 & §5.6.2.
class BabyGrowthService {
  BabyGrowthService._privateConstructor() {
    _initAndSeed();
  }
  static final BabyGrowthService instance =
      BabyGrowthService._privateConstructor();

  final BabyRepository _repository = LocalBabyRepository();

  final StreamController<List<BabyGrowthRecord>> _growthController =
      StreamController<List<BabyGrowthRecord>>.broadcast();

  final StreamController<List<FeedingSession>> _feedingController =
      StreamController<List<FeedingSession>>.broadcast();

  FirebaseAuth? get _auth {
    try {
      if (Firebase.apps.isNotEmpty) return FirebaseAuth.instance;
    } catch (_) {}
    return null;
  }

  FirebaseFirestore? get _firestore {
    try {
      if (Firebase.apps.isNotEmpty) return FirebaseFirestore.instance;
    } catch (_) {}
    return null;
  }

  String? get _currentUid {
    try {
      return _auth?.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>>? _growthCollection(String uid) {
    return _firestore
        ?.collection('users')
        .doc(uid)
        .collection('growth_records');
  }

  CollectionReference<Map<String, dynamic>>? _feedingCollection(String uid) {
    return _firestore
        ?.collection('users')
        .doc(uid)
        .collection('feeding_sessions');
  }

  bool _isSeeded = false;

  Future<void> _initAndSeed() async {
    try {
      final records = await _repository.getGrowthRecords(userId: _currentUid);
      if (records.isEmpty) {
        // Seed initial reference growth history (Month 0 to Month 7)
        final initialHistory = WhoGrowthStandards.getInitialGrowthHistory();
        for (final rec in initialHistory) {
          await _repository.saveGrowthRecord(rec);
        }
        final seededRecords = await _repository.getGrowthRecords(
          userId: _currentUid,
        );
        _growthController.add(seededRecords);
      } else {
        _growthController.add(records);
      }

      final feeds = await _repository.getFeedingSessions(userId: _currentUid);
      _feedingController.add(feeds);
      _isSeeded = true;
    } catch (e) {
      debugPrint('[BabyGrowthService] _initAndSeed error: $e');
    }
  }

  // ===========================================================================
  // PART 1: GROWTH RECORDS (OFFLINE-FIRST)
  // ===========================================================================

  /// Real-time stream of infant growth records.
  /// Emits offline SQLite records immediately and updates when cloud sync occurs.
  Stream<List<BabyGrowthRecord>> streamGrowthRecords() {
    _refreshGrowthStream();

    // If authenticated, also listen to Firestore in the background
    final uid = _currentUid;
    if (uid != null) {
      _growthCollection(uid)
          ?.orderBy('date', descending: true)
          .snapshots()
          .listen(
            (snapshot) async {
              final cloudList = <BabyGrowthRecord>[];
              for (final doc in snapshot.docs) {
                final cloudRec = BabyGrowthRecord.fromFirestore(
                  doc.data(),
                  doc.id,
                );
                cloudList.add(cloudRec);
                await _repository.saveGrowthRecord(cloudRec);
              }
              if (cloudList.isNotEmpty) {
                await LocalStorageService.instance.saveBabyGrowthRecords(
                  uid,
                  cloudList,
                );
              }
              await _refreshGrowthStream();
            },
            onError: (e) {
              debugPrint('[BabyGrowthService] Cloud growth stream error: $e');
            },
          );
    }

    return _growthController.stream;
  }

  Future<void> _refreshGrowthStream() async {
    try {
      final records = await _repository.getGrowthRecords(userId: _currentUid);
      if (records.isEmpty && !_isSeeded) {
        await _initAndSeed();
      } else {
        _growthController.add(records);
      }
    } catch (e) {
      debugPrint('[BabyGrowthService] _refreshGrowthStream error: $e');
    }
  }

  /// Retrieves list of all growth records for current user from local SQLite.
  Future<List<BabyGrowthRecord>> getGrowthRecords() async {
    final records = await _repository.getGrowthRecords(userId: _currentUid);
    if (records.isEmpty) {
      await _initAndSeed();
      return _repository.getGrowthRecords(userId: _currentUid);
    }
    return records;
  }

  /// Adds a new infant growth record with full offline persistence.
  Future<BabyGrowthRecord> addGrowthRecord({
    required int month,
    required double weightKg,
    required double lengthCm,
    required double headCircumferenceCm,
    DateTime? date,
    String notes = '',
  }) async {
    final uid = _currentUid;
    final now = DateTime.now();
    final recordDate = date ?? now;
    final recordId = uid != null
        ? 'growth_${now.millisecondsSinceEpoch}_m$month'
        : 'growth_${now.millisecondsSinceEpoch}_m$month';

    final record = BabyGrowthRecord(
      id: recordId,
      userId: uid,
      month: month,
      date: recordDate,
      weightKg: weightKg,
      lengthCm: lengthCm,
      headCircumferenceCm: headCircumferenceCm,
      notes: notes,
    );

    // 1. Persist to local SQLite & Hive immediately
    await _repository.saveGrowthRecord(record);
    if (uid != null) {
      await LocalStorageService.instance.saveSingleBabyGrowthRecord(
        uid,
        record,
      );
    }
    await _refreshGrowthStream();

    // 2. Background Firestore Sync if authenticated
    if (uid != null) {
      final col = _growthCollection(uid);
      if (col != null) {
        unawaited(
          col.doc(recordId).set(record.toFirestore()).catchError((e) {
            debugPrint(
              '[BabyGrowthService] Background sync failed for $recordId, queueing offline: $e',
            );
            LocalStorageService.instance.queuePendingSync(
              PendingSyncItem(
                id: 'sync_growth_$recordId',
                uid: uid,
                collection: 'growth_records',
                documentId: recordId,
                action: 'create',
                payload: {
                  'recordId': recordId,
                  'userId': uid,
                  'month': month,
                  'date': recordDate.toIso8601String(),
                  'weightKg': weightKg,
                  'weight': weightKg,
                  'lengthCm': lengthCm,
                  'height': lengthCm,
                  'headCircumferenceCm': headCircumferenceCm,
                  'headCircumference': headCircumferenceCm,
                  'notes': notes,
                  'createdAt': now.toIso8601String(),
                },
                createdAt: now,
              ),
            );
          }),
        );
      }
    }

    return record;
  }

  /// Deletes a growth record locally and syncs to cloud if connected.
  Future<void> deleteGrowthRecord(String recordId) async {
    await _repository.deleteGrowthRecord(recordId);
    await _refreshGrowthStream();

    final uid = _currentUid;
    if (uid != null) {
      final col = _growthCollection(uid);
      if (col != null) {
        unawaited(
          col.doc(recordId).delete().catchError((e) {
            debugPrint('[BabyGrowthService] Background delete error: $e');
          }),
        );
      }
    }
  }

  // ===========================================================================
  // PART 2: FEEDING SESSIONS (OFFLINE-FIRST)
  // ===========================================================================

  /// Real-time stream of feeding sessions from offline SQLite storage.
  Stream<List<FeedingSession>> streamFeedingSessions() {
    _refreshFeedingStream();
    return _feedingController.stream;
  }

  Future<void> _refreshFeedingStream() async {
    try {
      final sessions = await _repository.getFeedingSessions(
        userId: _currentUid,
      );
      _feedingController.add(sessions);
    } catch (e) {
      debugPrint('[BabyGrowthService] _refreshFeedingStream error: $e');
    }
  }

  Future<List<FeedingSession>> getFeedingSessions() async {
    return _repository.getFeedingSessions(userId: _currentUid);
  }

  /// Saves a feeding session offline in SQLite.
  Future<void> addFeedingSession(FeedingSession session) async {
    await _repository.saveFeedingSession(session);
    await _refreshFeedingStream();

    final uid = _currentUid;
    if (uid != null) {
      final col = _feedingCollection(uid);
      if (col != null) {
        unawaited(
          col.doc(session.id).set(session.toMap()).catchError((e) {
            debugPrint('[BabyGrowthService] Cloud feeding sync error: $e');
          }),
        );
      }
    }
  }

  Future<void> deleteFeedingSession(String sessionId) async {
    await _repository.deleteFeedingSession(sessionId);
    await _refreshFeedingStream();

    final uid = _currentUid;
    if (uid != null) {
      final col = _feedingCollection(uid);
      if (col != null) {
        unawaited(
          col.doc(sessionId).delete().catchError((e) {
            debugPrint('[BabyGrowthService] Cloud feeding delete error: $e');
          }),
        );
      }
    }
  }

  // ===========================================================================
  // PART 3: GROWTH CALCULATIONS & TRENDS
  // ===========================================================================

  GrowthCalculationResult calculateGrowthMetrics(
    List<BabyGrowthRecord> records,
  ) {
    if (records.isEmpty) {
      return GrowthCalculationResult.empty();
    }

    // Sort chronologically (oldest first to newest last)
    final sorted = List<BabyGrowthRecord>.from(records)
      ..sort((a, b) => a.date.compareTo(b.date));

    final latest = sorted.last;
    final previous = sorted.length >= 2 ? sorted[sorted.length - 2] : null;

    final weightChange = previous != null
        ? (latest.weightKg - previous.weightKg)
        : 0.0;
    final lengthChange = previous != null
        ? (latest.lengthCm - previous.lengthCm)
        : 0.0;
    final headChange = previous != null
        ? (latest.headCircumferenceCm - previous.headCircumferenceCm)
        : 0.0;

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
