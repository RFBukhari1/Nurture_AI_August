import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/baby_tracking_models.dart';
import '../models/growth_calculation_result.dart';
import '../repositories/baby_repository.dart';

/// Centralized offline-first service for Infant Growth tracking, WHO calculations,
/// and Feeding Session logs per Clinical Protocol & §5.6.2.
class BabyGrowthService {
  BabyGrowthService._privateConstructor() {
    _initAndSeed();
  }
<<<<<<< HEAD
  static final BabyGrowthService instance =
      BabyGrowthService._privateConstructor();
=======
  static final BabyGrowthService instance = BabyGrowthService._privateConstructor();
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

  final BabyRepository _repository = LocalBabyRepository();

  static final List<BabyGrowthRecord> _memoryRecords = [];
  static final List<FeedingSession> _memorySessions = [];
  static const String _prefsKeyGrowth = 'nurture_baby_growth_records_v5';
  static const String _prefsKeyFeeding = 'nurture_baby_feeding_sessions_v4';

  static bool isDummyRecord(BabyGrowthRecord r) {
    if (r.id.startsWith('user_rec_')) {
      return false;
    }
    // Check known dummy seed IDs
    if (r.id == 'growth_0' ||
        r.id == 'growth_1' ||
        r.id == 'growth_2' ||
        r.id == 'growth_3' ||
        r.id == 'growth_4' ||
        r.id == 'growth_5' ||
        r.id == 'growth_6' ||
        r.id == 'growth_7') {
      return true;
    }
    // Check known dummy seed notes
    final n = r.notes.toLowerCase();
    if (n.contains('birth measurements') ||
        n.contains('well-child') ||
        n.contains('immunizations') ||
        n.contains('smiling and lifting head') ||
        n.contains('rolling from tummy') ||
        n.contains('purees tasting') ||
        n.contains('sitting with hand support') ||
        n.contains('milestone check') ||
        n.contains('baseline') ||
        n.contains('zayn')) {
      return true;
    }
    // Check known dummy seed values (e.g. Month 7 with 8.2 kg and 70.8 cm or Month 0 with 3.4 kg)
<<<<<<< HEAD
    if (r.month == 7 &&
        (r.weightKg - 8.2).abs() < 0.05 &&
        (r.lengthCm - 70.8).abs() < 0.5) {
      return true;
    }
    if (r.month == 0 &&
        (r.weightKg - 3.4).abs() < 0.05 &&
        (r.lengthCm - 50.2).abs() < 0.5) {
=======
    if (r.month == 7 && (r.weightKg - 8.2).abs() < 0.05 && (r.lengthCm - 70.8).abs() < 0.5) {
      return true;
    }
    if (r.month == 0 && (r.weightKg - 3.4).abs() < 0.05 && (r.lengthCm - 50.2).abs() < 0.5) {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      return true;
    }
    return false;
  }

  static bool isDummyFeedingSession(FeedingSession s) {
    if (s.id == 'feed-1' ||
        s.id == 'feed-2' ||
        s.id == 'feed-3' ||
        s.id == 'feed-4' ||
        s.id == 'feed-5') {
      return true;
    }
    final n = (s.notes ?? '').toLowerCase();
    if (n.contains('calm nursing') ||
        n.contains('good latch') ||
        n.contains('nursed on both sides') ||
        n.contains('pumped bottle') ||
        n.contains('fed by dad') ||
        n.contains('morning wake-up feed') ||
        n.contains('fell asleep peacefully')) {
      return true;
    }
    return false;
  }

  final StreamController<List<BabyGrowthRecord>> _growthController =
      StreamController<List<BabyGrowthRecord>>.broadcast();

  final StreamController<List<FeedingSession>> _feedingController =
      StreamController<List<FeedingSession>>.broadcast();

  Future<void> _saveRecordsToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _memoryRecords.map((r) => r.toMap()).toList();
      await prefs.setString(_prefsKeyGrowth, jsonEncode(data));
    } catch (e) {
      debugPrint('[BabyGrowthService] Save records prefs error: $e');
    }
  }

  Future<void> _saveSessionsToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _memorySessions.map((s) => s.toMap()).toList();
      await prefs.setString(_prefsKeyFeeding, jsonEncode(data));
    } catch (e) {
      debugPrint('[BabyGrowthService] Save sessions prefs error: $e');
    }
  }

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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  }

  bool _isSeeded = false;

  Future<void> _initAndSeed() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Clean legacy dummy cache keys
      await prefs.remove('nurture_baby_growth_records');
      await prefs.remove('nurture_baby_growth_records_v2');
      await prefs.remove('nurture_baby_growth_records_v3');
      await prefs.remove('nurture_baby_growth_records_v4');
      await prefs.remove('nurture_baby_feeding_sessions');
      await prefs.remove('nurture_baby_feeding_sessions_v2');
      await prefs.remove('nurture_baby_feeding_sessions_v3');

      // 1. SharedPreferences check for records
      final rawGrowth = prefs.getString(_prefsKeyGrowth);
      if (rawGrowth != null && rawGrowth.isNotEmpty) {
        final decoded = jsonDecode(rawGrowth) as List<dynamic>;
        final list = decoded
<<<<<<< HEAD
            .map(
              (item) => BabyGrowthRecord.fromMap(
                Map<String, dynamic>.from(item as Map),
              ),
            )
=======
            .map((item) => BabyGrowthRecord.fromMap(Map<String, dynamic>.from(item as Map)))
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
            .where((r) => !isDummyRecord(r))
            .toList();
        _memoryRecords.clear();
        _memoryRecords.addAll(list);
      } else {
        _memoryRecords.removeWhere(isDummyRecord);
      }

      // 2. SharedPreferences check for feeding sessions
      final rawFeed = prefs.getString(_prefsKeyFeeding);
      if (rawFeed != null && rawFeed.isNotEmpty) {
        final decoded = jsonDecode(rawFeed) as List<dynamic>;
        final list = decoded
<<<<<<< HEAD
            .map(
              (item) => FeedingSession.fromMap(
                Map<String, dynamic>.from(item as Map),
              ),
            )
=======
            .map((item) => FeedingSession.fromMap(Map<String, dynamic>.from(item as Map)))
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
            .where((s) => !isDummyFeedingSession(s))
            .toList();
        _memorySessions.clear();
        _memorySessions.addAll(list);
      } else {
        _memorySessions.removeWhere(isDummyFeedingSession);
      }

      // 3. Best-effort SQLite load & purge
      try {
        if (_repository is LocalBabyRepository) {
<<<<<<< HEAD
          await (_repository).wipeDummyRecords();
=======
          await (_repository as LocalBabyRepository).wipeDummyRecords();
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        }
        final records = await _repository.getGrowthRecords(userId: _currentUid);
        for (final r in records) {
          if (!isDummyRecord(r) && !_memoryRecords.any((m) => m.id == r.id)) {
            _memoryRecords.add(r);
          }
        }
        final feeds = await _repository.getFeedingSessions(userId: _currentUid);
        for (final f in feeds) {
<<<<<<< HEAD
          if (!isDummyFeedingSession(f) &&
              !_memorySessions.any((m) => m.id == f.id)) {
=======
          if (!isDummyFeedingSession(f) && !_memorySessions.any((m) => m.id == f.id)) {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
            _memorySessions.add(f);
          }
        }
      } catch (_) {}

      // 4. Best-effort Firestore purge of dummy docs
      try {
        final uid = _currentUid;
        if (uid != null) {
          final growthDocs = await _growthCollection(uid)?.get();
          if (growthDocs != null) {
            for (final doc in growthDocs.docs) {
              final r = BabyGrowthRecord.fromFirestore(doc.data(), doc.id);
              if (isDummyRecord(r)) {
                await doc.reference.delete();
              }
            }
          }
          final feedDocs = await _feedingCollection(uid)?.get();
          if (feedDocs != null) {
            for (final doc in feedDocs.docs) {
              final data = Map<String, dynamic>.from(doc.data());
              data['id'] ??= doc.id;
              final f = FeedingSession.fromMap(data);
              if (isDummyFeedingSession(f)) {
                await doc.reference.delete();
              }
            }
          }
        }
      } catch (_) {}

      _memoryRecords.removeWhere(isDummyRecord);
      _memorySessions.removeWhere(isDummyFeedingSession);
      await _saveRecordsToPrefs();
      await _saveSessionsToPrefs();

      _growthController.add(List.from(_memoryRecords));
      _feedingController.add(List.from(_memorySessions));

      _isSeeded = true;
    } catch (e) {
      debugPrint('[BabyGrowthService] _initAndSeed error: $e');
    }
  }

  // ===========================================================================
  // PART 1: GROWTH RECORDS (OFFLINE-FIRST)
  // ===========================================================================

  /// Real-time stream of infant growth records.
  Stream<List<BabyGrowthRecord>> streamGrowthRecords() {
    _memoryRecords.removeWhere(isDummyRecord);
    scheduleMicrotask(() {
      if (!_growthController.isClosed) {
        _growthController.add(List.from(_memoryRecords));
      }
    });
    _refreshGrowthStream();

    final uid = _currentUid;
    if (uid != null) {
      _growthCollection(uid)
          ?.orderBy('date', descending: true)
          .snapshots()
<<<<<<< HEAD
          .listen(
            (snapshot) async {
              for (final doc in snapshot.docs) {
                final cloudRec = BabyGrowthRecord.fromFirestore(
                  doc.data(),
                  doc.id,
                );
                if (isDummyRecord(cloudRec)) {
                  unawaited(doc.reference.delete().catchError((_) {}));
                  continue;
                }
                _memoryRecords.removeWhere((r) => r.id == cloudRec.id);
                _memoryRecords.add(cloudRec);
                _memoryRecords.sort((a, b) => a.month.compareTo(b.month));
                await _repository.saveGrowthRecord(cloudRec);
              }
              _memoryRecords.removeWhere(isDummyRecord);
              _saveRecordsToPrefs();
              _growthController.add(List.from(_memoryRecords));
            },
            onError: (e) {
              debugPrint('[BabyGrowthService] Cloud growth stream error: $e');
            },
          );
=======
          .listen((snapshot) async {
        for (final doc in snapshot.docs) {
          final cloudRec = BabyGrowthRecord.fromFirestore(doc.data(), doc.id);
          if (isDummyRecord(cloudRec)) {
            unawaited(doc.reference.delete().catchError((_) {}));
            continue;
          }
          _memoryRecords.removeWhere((r) => r.id == cloudRec.id);
          _memoryRecords.add(cloudRec);
          _memoryRecords.sort((a, b) => a.month.compareTo(b.month));
          await _repository.saveGrowthRecord(cloudRec);
        }
        _memoryRecords.removeWhere(isDummyRecord);
        _saveRecordsToPrefs();
        _growthController.add(List.from(_memoryRecords));
      }, onError: (e) {
        debugPrint('[BabyGrowthService] Cloud growth stream error: $e');
      });
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    }

    return _growthController.stream;
  }

  Future<void> _refreshGrowthStream() async {
    try {
      if (!_isSeeded) {
        await _initAndSeed();
      } else {
        _memoryRecords.removeWhere(isDummyRecord);
        _growthController.add(List.from(_memoryRecords));
      }
    } catch (e) {
      debugPrint('[BabyGrowthService] _refreshGrowthStream error: $e');
    }
  }

  /// Retrieves list of all growth records for current user.
  Future<List<BabyGrowthRecord>> getGrowthRecords() async {
    _memoryRecords.removeWhere(isDummyRecord);
    if (!_isSeeded) {
      await _initAndSeed();
    }
    _memoryRecords.removeWhere(isDummyRecord);
    return List.from(_memoryRecords);
  }

  /// Returns the latest recorded baby growth measurement (highest month/date).
  Future<BabyGrowthRecord?> getLatestGrowthRecord() async {
    final records = await getGrowthRecords();
    if (records.isEmpty) return null;
    final sorted = List<BabyGrowthRecord>.from(records)
      ..sort((a, b) => a.month.compareTo(b.month));
    return sorted.last;
  }

  /// Returns the most recent feeding session.
  Future<FeedingSession?> getLatestFeedingSession() async {
    final sessions = await getFeedingSessions();
    if (sessions.isEmpty) return null;
    final sorted = List<FeedingSession>.from(sessions)
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    return sorted.first;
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
    final recordId = 'user_rec_growth_${now.millisecondsSinceEpoch}_m$month';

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

    // 1. Immediately store in memory and SharedPreferences
    _memoryRecords.removeWhere((r) => r.id == recordId || r.month == month);
    _memoryRecords.add(record);
    _memoryRecords.sort((a, b) => a.month.compareTo(b.month));
    _saveRecordsToPrefs();
    _growthController.add(List.from(_memoryRecords));

    // 2. Best-effort SQLite & Firestore sync
    _repository.saveGrowthRecord(record).catchError((_) {});
    if (uid != null) {
<<<<<<< HEAD
      _growthCollection(
        uid,
      )?.doc(recordId).set(record.toFirestore()).catchError((_) {});
=======
      _growthCollection(uid)?.doc(recordId).set(record.toFirestore()).catchError((_) {});
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    }

    return record;
  }

  /// Deletes a growth record locally and syncs to cloud if connected.
  Future<void> deleteGrowthRecord(String recordId) async {
    _memoryRecords.removeWhere((r) => r.id == recordId);
    _saveRecordsToPrefs();
    _growthController.add(List.from(_memoryRecords));
    _repository.deleteGrowthRecord(recordId).catchError((_) {});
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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      }
    }
  }

  // ===========================================================================
  // PART 2: FEEDING SESSIONS (OFFLINE-FIRST)
  // ===========================================================================

  /// Real-time stream of feeding sessions from offline storage.
  Stream<List<FeedingSession>> streamFeedingSessions() {
    scheduleMicrotask(() {
      if (!_feedingController.isClosed && _memorySessions.isNotEmpty) {
        _feedingController.add(List.from(_memorySessions));
      }
    });
    _refreshFeedingStream();
    return _feedingController.stream;
  }

  Future<void> _refreshFeedingStream() async {
    try {
      if (_memorySessions.isEmpty && !_isSeeded) {
        await _initAndSeed();
      } else {
        _feedingController.add(List.from(_memorySessions));
      }
    } catch (e) {
      debugPrint('[BabyGrowthService] _refreshFeedingStream error: $e');
    }
  }

  Future<List<FeedingSession>> getFeedingSessions() async {
    if (_memorySessions.isNotEmpty) {
      return List.from(_memorySessions);
    }
    await _initAndSeed();
    return List.from(_memorySessions);
  }

  /// Saves a feeding session with immediate in-memory and SharedPreferences persistence.
  Future<void> addFeedingSession(FeedingSession session) async {
    _memorySessions.removeWhere((s) => s.id == session.id);
    _memorySessions.insert(0, session);
    _saveSessionsToPrefs();
    _feedingController.add(List.from(_memorySessions));

    // Best-effort SQLite & Firestore sync
    _repository.saveFeedingSession(session).catchError((_) {});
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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      }
    }
  }

  Future<void> deleteFeedingSession(String sessionId) async {
    _memorySessions.removeWhere((s) => s.id == sessionId);
    _saveSessionsToPrefs();
    _feedingController.add(List.from(_memorySessions));

    _repository.deleteFeedingSession(sessionId).catchError((_) {});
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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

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
