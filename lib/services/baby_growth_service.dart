import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/baby_tracking_models.dart';
import '../models/growth_calculation_result.dart';
import '../repositories/baby_repository.dart';
<<<<<<< HEAD
import 'local_storage_service.dart';
=======
>>>>>>> origin/main

/// Centralized offline-first service for Infant Growth tracking, WHO calculations,
/// and Feeding Session logs per SRDS §3.1.8 & §5.6.2.
class BabyGrowthService {
  BabyGrowthService._privateConstructor() {
    _initAndSeed();
  }
<<<<<<< HEAD
  static final BabyGrowthService instance =
      BabyGrowthService._privateConstructor();
=======
  static final BabyGrowthService instance = BabyGrowthService._privateConstructor();
>>>>>>> origin/main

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
<<<<<<< HEAD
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
=======
    return _firestore?.collection('users').doc(uid).collection('growth_records');
  }

  CollectionReference<Map<String, dynamic>>? _feedingCollection(String uid) {
    return _firestore?.collection('users').doc(uid).collection('feeding_sessions');
>>>>>>> origin/main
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
<<<<<<< HEAD
        final seededRecords = await _repository.getGrowthRecords(
          userId: _currentUid,
        );
=======
        final seededRecords = await _repository.getGrowthRecords(userId: _currentUid);
>>>>>>> origin/main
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
<<<<<<< HEAD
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
=======
          .listen((snapshot) async {
        for (final doc in snapshot.docs) {
          final cloudRec = BabyGrowthRecord.fromFirestore(doc.data(), doc.id);
          await _repository.saveGrowthRecord(cloudRec);
        }
        await _refreshGrowthStream();
      }, onError: (e) {
        debugPrint('[BabyGrowthService] Cloud growth stream error: $e');
      });
>>>>>>> origin/main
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

<<<<<<< HEAD
    // 1. Persist to local SQLite & Hive immediately
    await _repository.saveGrowthRecord(record);
    if (uid != null) {
      await LocalStorageService.instance.saveSingleBabyGrowthRecord(
        uid,
        record,
      );
    }
=======
    // 1. Persist to local SQLite immediately
    await _repository.saveGrowthRecord(record);
>>>>>>> origin/main
    await _refreshGrowthStream();

    // 2. Background Firestore Sync if authenticated
    if (uid != null) {
      final col = _growthCollection(uid);
      if (col != null) {
<<<<<<< HEAD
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
=======
        unawaited(col
            .doc(recordId)
            .set(record.toFirestore())
            .catchError((e) {
          debugPrint('[BabyGrowthService] Background sync failed for $recordId: $e');
        }));
>>>>>>> origin/main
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
<<<<<<< HEAD
        unawaited(
          col.doc(recordId).delete().catchError((e) {
            debugPrint('[BabyGrowthService] Background delete error: $e');
          }),
        );
=======
        unawaited(col
            .doc(recordId)
            .delete()
            .catchError((e) {
          debugPrint('[BabyGrowthService] Background delete error: $e');
        }));
>>>>>>> origin/main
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
<<<<<<< HEAD
      final sessions = await _repository.getFeedingSessions(
        userId: _currentUid,
      );
=======
      final sessions = await _repository.getFeedingSessions(userId: _currentUid);
>>>>>>> origin/main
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
<<<<<<< HEAD
        unawaited(
          col.doc(session.id).set(session.toMap()).catchError((e) {
            debugPrint('[BabyGrowthService] Cloud feeding sync error: $e');
          }),
        );
=======
        unawaited(col
            .doc(session.id)
            .set(session.toMap())
            .catchError((e) {
          debugPrint('[BabyGrowthService] Cloud feeding sync error: $e');
        }));
>>>>>>> origin/main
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
<<<<<<< HEAD
        unawaited(
          col.doc(sessionId).delete().catchError((e) {
            debugPrint('[BabyGrowthService] Cloud feeding delete error: $e');
          }),
        );
=======
        unawaited(col
            .doc(sessionId)
            .delete()
            .catchError((e) {
          debugPrint('[BabyGrowthService] Cloud feeding delete error: $e');
        }));
>>>>>>> origin/main
      }
    }
  }

  // ===========================================================================
  // PART 3: GROWTH CALCULATIONS & TRENDS
  // ===========================================================================

<<<<<<< HEAD
  GrowthCalculationResult calculateGrowthMetrics(
    List<BabyGrowthRecord> records,
  ) {
=======
  GrowthCalculationResult calculateGrowthMetrics(List<BabyGrowthRecord> records) {
>>>>>>> origin/main
    if (records.isEmpty) {
      return GrowthCalculationResult.empty();
    }

    // Sort chronologically (oldest first to newest last)
    final sorted = List<BabyGrowthRecord>.from(records)
      ..sort((a, b) => a.date.compareTo(b.date));

    final latest = sorted.last;
    final previous = sorted.length >= 2 ? sorted[sorted.length - 2] : null;

<<<<<<< HEAD
    final weightChange = previous != null
        ? (latest.weightKg - previous.weightKg)
        : 0.0;
    final lengthChange = previous != null
        ? (latest.lengthCm - previous.lengthCm)
        : 0.0;
    final headChange = previous != null
        ? (latest.headCircumferenceCm - previous.headCircumferenceCm)
        : 0.0;
=======
    final weightChange = previous != null ? (latest.weightKg - previous.weightKg) : 0.0;
    final lengthChange = previous != null ? (latest.lengthCm - previous.lengthCm) : 0.0;
    final headChange = previous != null ? (latest.headCircumferenceCm - previous.headCircumferenceCm) : 0.0;
>>>>>>> origin/main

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
