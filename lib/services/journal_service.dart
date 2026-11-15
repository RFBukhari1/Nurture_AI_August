<<<<<<< HEAD
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/journal_entry.dart';
import 'local_storage_service.dart';
=======
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/journal_entry.dart';
>>>>>>> origin/main

class JournalService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

<<<<<<< HEAD
  String? get _currentUid => _auth.currentUser?.uid;

  Future<void> saveEntry(JournalEntry entry) async {
    final uid = _currentUid;
    if (uid == null) {
      throw Exception('unauthenticated');
    }

    final collection = _firestore
        .collection('users')
        .doc(uid)
        .collection('journal_entries');

    final docRef = collection.doc();
    final entryWithId = JournalEntry(
      id: docRef.id,
      dateStr: entry.dateStr,
      content: entry.content,
      leafAsset: entry.leafAsset,
      mood: entry.mood,
      createdAt: entry.createdAt,
    );

    // 1. Cache to Hive immediately
    try {
      final list = await getCachedEntries(uid);
      list.add(entryWithId);
      await LocalStorageService.instance.saveUserData(
        uid,
        'journal_entries_list',
        list.map((e) => {
          'id': e.id,
          'dateStr': e.dateStr,
          'content': e.content,
          'leafAsset': e.leafAsset,
          'mood': e.mood,
          'createdAt': e.createdAt.toIso8601String(),
        }).toList(),
      );
    } catch (_) {}

    // 2. Persist to Firestore or queue offline
    try {
      await docRef.set(entryWithId.toMap());
    } catch (e) {
      debugPrint('[JournalService] Firestore saveEntry failed, queueing offline: $e');
      await LocalStorageService.instance.queuePendingSync(PendingSyncItem(
        id: 'sync_journal_${docRef.id}',
        uid: uid,
        collection: 'journal_entries',
        documentId: docRef.id,
        action: 'create',
        payload: {
          'id': docRef.id,
          'dateStr': entryWithId.dateStr,
          'content': entryWithId.content,
          'leafAsset': entryWithId.leafAsset,
          'mood': entryWithId.mood,
          'createdAt': entryWithId.createdAt.toIso8601String(),
        },
        createdAt: DateTime.now(),
      ));
    }
  }

  Future<List<JournalEntry>> getCachedEntries(String uid) async {
    try {
      final raw = await LocalStorageService.instance.getUserData(uid, 'journal_entries_list');
      if (raw is List) {
        return raw.map((item) {
          final m = Map<String, dynamic>.from(item as Map);
          return JournalEntry(
            id: m['id'] as String?,
            dateStr: m['dateStr'] as String? ?? '',
            content: m['content'] as String? ?? '',
            leafAsset: m['leafAsset'] as String? ?? 'assets/images/leaf_green_1.png',
            mood: m['mood'] as String? ?? 'Neutral / Okay',
            createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
          );
        }).toList();
      }
    } catch (_) {}
    return [];
  }

  Stream<List<JournalEntry>> getEntriesStream() {
    final uid = _currentUid;
    if (uid == null) {
=======
  Future<void> saveEntry(JournalEntry entry) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception('unauthenticated');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('journal_entries')
        .add(entry.toMap());
  }

  Stream<List<JournalEntry>> getEntriesStream() {
    final User? user = _auth.currentUser;
    if (user == null) {
>>>>>>> origin/main
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
<<<<<<< HEAD
        .doc(uid)
        .collection('journal_entries')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .asyncMap((snapshot) async {
      final cloudList = snapshot.docs
          .map((doc) => JournalEntry.fromFirestore(doc))
          .toList();
      if (cloudList.isNotEmpty) {
        await LocalStorageService.instance.saveUserData(
          uid,
          'journal_entries_list',
          cloudList.map((e) => {
            'id': e.id,
            'dateStr': e.dateStr,
            'content': e.content,
            'leafAsset': e.leafAsset,
            'mood': e.mood,
            'createdAt': e.createdAt.toIso8601String(),
          }).toList(),
        );
      }
      return cloudList;
    }).handleError((error) async {
      debugPrint('[JournalService] Error in journal stream, falling back to Hive: $error');
      return await getCachedEntries(uid);
=======
        .doc(user.uid)
        .collection('journal_entries')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => JournalEntry.fromFirestore(doc))
          .toList();
>>>>>>> origin/main
    });
  }
}
