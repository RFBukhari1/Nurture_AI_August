import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/mood_entry.dart';
<<<<<<< HEAD
import 'local_storage_service.dart';
=======
>>>>>>> origin/main

/// Service managing user mood logs in Cloud Firestore with strict UID isolation.
/// Path: `users/{uid}/mood_entries/{entryId}`
class MoodService {
  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;

  MoodService._privateConstructor({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _customAuth = auth,
        _customFirestore = firestore;

  static final MoodService instance = MoodService._privateConstructor();

  FirebaseAuth? get _auth {
    if (_customAuth != null) return _customAuth;
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore? get _firestore {
    if (_customFirestore != null) return _customFirestore;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  String? get currentUserId {
    try {
      return _auth?.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>>? _userMoodCollection(String uid) {
    return _firestore?.collection('users').doc(uid).collection('mood_entries');
  }

  /// Logs a mood entry for the authenticated user.
  Future<MoodEntry> logMood({
    required String mood,
    int? energyLevel,
    int? stressLevel,
    int? availableTimeMinutes,
    String? note,
  }) async {
    final uid = currentUserId;
    if (uid == null) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'Cannot log mood: No user is currently logged in.',
      );
    }

    final collection = _userMoodCollection(uid);
    if (collection == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        message: 'Firestore is not initialized.',
      );
    }
    final docRef = collection.doc();
    final now = DateTime.now();

    final entry = MoodEntry(
      id: docRef.id,
      userId: uid,
      mood: mood.toLowerCase(),
      energyLevel: energyLevel,
      stressLevel: stressLevel,
      availableTimeMinutes: availableTimeMinutes,
      note: note,
      timestamp: now,
      createdAt: now,
    );

<<<<<<< HEAD
    // 1. Immediately cache in Hive local storage for offline responsiveness
    try {
      await LocalStorageService.instance.saveUserData(uid, 'latest_mood', {
        'id': docRef.id,
        'userId': uid,
        'mood': entry.mood,
        'energyLevel': entry.energyLevel,
        'stressLevel': entry.stressLevel,
        'availableTimeMinutes': entry.availableTimeMinutes,
        'note': entry.note,
        'timestamp': now.toIso8601String(),
        'createdAt': now.toIso8601String(),
      });
    } catch (_) {}

    // 2. Persist to Firestore or queue offline
    try {
      await docRef.set(entry.toFirestore());
      debugPrint('[MoodService] Logged mood "${entry.mood}" for user $uid');
    } catch (e) {
      debugPrint('[MoodService] Failed to persist mood to cloud, queueing offline: $e');
      await LocalStorageService.instance.queuePendingSync(PendingSyncItem(
        id: 'sync_mood_${docRef.id}',
        uid: uid,
        collection: 'mood_entries',
        documentId: docRef.id,
        action: 'create',
        payload: {
          'id': docRef.id,
          'userId': uid,
          'mood': entry.mood,
          'energyLevel': entry.energyLevel,
          'stressLevel': entry.stressLevel,
          'availableTimeMinutes': entry.availableTimeMinutes,
          'note': entry.note,
          'timestamp': now.toIso8601String(),
          'createdAt': now.toIso8601String(),
        },
        createdAt: now,
      ));
    }
=======
    await docRef.set(entry.toFirestore());
    debugPrint('[MoodService] Logged mood "${entry.mood}" for user $uid');
>>>>>>> origin/main
    return entry;
  }

  /// Fetches the user's latest mood entry.
  Future<MoodEntry?> getLatestMood({String? userId}) async {
    final uid = userId ?? currentUserId;
    if (uid == null) return null;

<<<<<<< HEAD
    // Check Hive cache first
    try {
      final cached = await LocalStorageService.instance.getUserData(uid, 'latest_mood');
      if (cached is Map) {
        final m = Map<String, dynamic>.from(cached);
        final now = DateTime.now();
        final moodObj = MoodEntry(
          id: m['id'] as String? ?? '',
          userId: uid,
          mood: m['mood'] as String? ?? 'okay',
          energyLevel: m['energyLevel'] as int?,
          stressLevel: m['stressLevel'] as int?,
          availableTimeMinutes: m['availableTimeMinutes'] as int?,
          note: m['note'] as String?,
          timestamp: DateTime.tryParse(m['timestamp']?.toString() ?? '') ?? now,
          createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? now,
        );
        return moodObj;
      }
    } catch (_) {}

=======
>>>>>>> origin/main
    final collection = _userMoodCollection(uid);
    if (collection == null) return null;

    try {
      final snapshot = await collection
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return MoodEntry.fromFirestore(snapshot.docs.first.data(), snapshot.docs.first.id);
    } catch (e) {
      debugPrint('[MoodService] Error fetching latest mood: $e');
      return null;
    }
  }

  /// Fetches recent mood history (e.g., last 7 days or limit).
  Future<List<MoodEntry>> getRecentMoods({String? userId, int limit = 14}) async {
    final uid = userId ?? currentUserId;
    if (uid == null) return [];

    final collection = _userMoodCollection(uid);
    if (collection == null) return [];

    try {
      final snapshot = await collection
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => MoodEntry.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('[MoodService] Error fetching recent moods: $e');
      return [];
    }
  }

  /// Streams the user's mood entries in real time.
  Stream<List<MoodEntry>> streamRecentMoods({String? userId, int limit = 14}) {
    final uid = userId ?? currentUserId;
    if (uid == null) return Stream.value([]);

    final collection = _userMoodCollection(uid);
    if (collection == null) return Stream.value([]);

    return collection
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MoodEntry.fromFirestore(doc.data(), doc.id))
            .toList());
  }
}
