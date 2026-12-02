import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/journal_entry.dart';

/// Offline-first Journal Service for Maternal Reflections
/// Maintains persistent memories in SharedPreferences and syncs to Firestore.
class JournalService {
  JournalService._();
  static final JournalService instance = JournalService._();
  factory JournalService() => instance;

  static const String _prefsKeyPrefix = 'nurture_journal_entries_';

  String get _prefsKeyJournal {
    final uid = _auth?.currentUser?.uid;
    return '$_prefsKeyPrefix${uid ?? 'guest'}';
  }

  final List<JournalEntry> _memoryEntries = [];
  bool _isLoaded = false;
  String? _loadedForUid;

  /// Clears in-memory journal cache when signing out or switching accounts.
  void resetForAccountSwitch() {
    _memoryEntries.clear();
    _isLoaded = false;
    _loadedForUid = null;
    _entriesController.add(const []);
  }

  List<JournalEntry> get currentEntries => List.unmodifiable(_memoryEntries);

  final StreamController<List<JournalEntry>> _entriesController =
      StreamController<List<JournalEntry>>.broadcast();

  Stream<List<JournalEntry>> get entriesStream => _entriesController.stream;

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

  Future<List<JournalEntry>> getEntries() async {
    final currentUid = _auth?.currentUser?.uid;
    if (!_isLoaded || _loadedForUid != currentUid) {
      await loadEntries();
    }
    return List.unmodifiable(_memoryEntries);
  }

  Future<void> loadEntries() async {
    final currentUid = _auth?.currentUser?.uid;
    if (_loadedForUid != currentUid) {
      _memoryEntries.clear();
      _loadedForUid = currentUid;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_prefsKeyJournal);
      _memoryEntries.clear();
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonStr);
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            _memoryEntries.add(JournalEntry.fromMap(item));
          } else if (item is Map) {
            _memoryEntries.add(JournalEntry.fromMap(Map<String, dynamic>.from(item)));
          }
        }
      }
      _isLoaded = true;
      _entriesController.add(List.unmodifiable(_memoryEntries));
    } catch (e) {
      debugPrint('[JournalService] Load entries error: $e');
    }

    // Background sync with Firestore if authenticated
    try {
      final user = _auth?.currentUser;
      if (user != null && _firestore != null) {
        final snap = await _firestore!
            .collection('users')
            .doc(user.uid)
            .collection('journal_entries')
            .orderBy('createdAt', descending: false)
            .get();
        if (snap.docs.isNotEmpty) {
          final firestoreEntries = snap.docs.map((doc) => JournalEntry.fromFirestore(doc)).toList();
          if (firestoreEntries.isNotEmpty) {
            _memoryEntries.clear();
            _memoryEntries.addAll(firestoreEntries);
            await _saveToPrefs();
            _entriesController.add(List.unmodifiable(_memoryEntries));
          }
        }
      }
    } catch (e) {
      debugPrint('[JournalService] Firestore sync error: $e');
    }
  }

  Future<void> saveEntry(JournalEntry entry) async {
    final entryId = entry.id ??
        'j_${DateTime.now().microsecondsSinceEpoch}_${entry.content.hashCode.abs()}';
    final normalizedEntry = JournalEntry(
      id: entryId,
      dateStr: entry.dateStr,
      content: entry.content,
      leafAsset: entry.leafAsset,
      mood: entry.mood,
      createdAt: entry.createdAt,
    );

    // Prevent duplicate entries with the same id or identical content/timestamp
    _memoryEntries.removeWhere((e) =>
        (e.id != null && e.id == entryId) ||
        (e.content == normalizedEntry.content &&
            e.createdAt.difference(normalizedEntry.createdAt).inSeconds.abs() < 2 &&
            e.mood == normalizedEntry.mood));

    // 1. Immediately store in-memory so UI updates instantly
    _memoryEntries.add(normalizedEntry);
    _isLoaded = true;
    _entriesController.add(List.unmodifiable(_memoryEntries));

    // 2. Persist to SharedPreferences (survives screen navigation, page refresh, app restart)
    await _saveToPrefs();

    // 3. Sync to Firestore using deterministic doc ID so duplicates cannot happen
    try {
      final user = _auth?.currentUser;
      if (user != null && _firestore != null) {
        await _firestore!
            .collection('users')
            .doc(user.uid)
            .collection('journal_entries')
            .doc(entryId)
            .set({
              ...normalizedEntry.toMap(),
              'createdAt': FieldValue.serverTimestamp(),
            });
      }
    } catch (e) {
      debugPrint('[JournalService] Save Firestore error: $e');
    }
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _memoryEntries.map((e) => e.toMap()).toList();
      await prefs.setString(_prefsKeyJournal, jsonEncode(data));
    } catch (e) {
      debugPrint('[JournalService] Save prefs error: $e');
    }
  }

  Stream<List<JournalEntry>> getEntriesStream() {
    loadEntries();
    return entriesStream;
  }

  /// Permanently removes all journal entries from memory, SharedPreferences, and Firestore.
  Future<void> clearAllEntries() async {
    _memoryEntries.clear();
    _isLoaded = true;
    _entriesController.add(const []);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKeyJournal);
    } catch (e) {
      debugPrint('[JournalService] Clear prefs error: $e');
    }

    try {
      final user = _auth?.currentUser;
      if (user != null && _firestore != null) {
        final snap = await _firestore!
            .collection('users')
            .doc(user.uid)
            .collection('journal_entries')
            .get();
        for (final doc in snap.docs) {
          await doc.reference.delete();
        }
      }
    } catch (e) {
      debugPrint('[JournalService] Clear Firestore error: $e');
    }
  }
}
