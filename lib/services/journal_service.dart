import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/journal_entry.dart';

class JournalService {
  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  JournalService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore,
        _auth = auth;

  FirebaseFirestore get _database => _firestore ?? FirebaseFirestore.instance;
  FirebaseAuth get _authInstance => _auth ?? FirebaseAuth.instance;

  String get _currentUserId {
    final currentUser = _authInstance.currentUser;
    if (currentUser == null) {
      throw StateError('You must be signed in to access the journal.');
    }
    return currentUser.uid;
  }

  /// Save a new journal entry
  Future<String> createEntry({required String mood}) async {
    if (mood.trim().isEmpty) {
      throw ArgumentError('Journal mood cannot be empty.');
    }

    final userId = _currentUserId;
    final entryRef = _database
        .collection('users')
        .doc(userId)
        .collection('journal_entries')
        .doc();

    final now = FieldValue.serverTimestamp();

    await entryRef.set({
      'userId': userId,
      'mood': mood,
      'createdAt': now,
      'updatedAt': now,
    });

    return entryRef.id;
  }

  /// Update an existing journal entry
  Future<void> updateEntry(String entryId, {required String mood}) async {
    if (mood.trim().isEmpty) {
      throw ArgumentError('Journal mood cannot be empty.');
    }

    final userId = _currentUserId;
    final entryRef = _database
        .collection('users')
        .doc(userId)
        .collection('journal_entries')
        .doc(entryId);
        
    final snapshot = await entryRef.get();
    if (!snapshot.exists) {
       throw StateError('Journal entry not found.');
    }
    
    final data = snapshot.data() as Map<String, dynamic>;
    if (data['userId'] != userId) {
      throw StateError('You do not have permission to edit this entry.');
    }

    await entryRef.update({
      'mood': mood,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete an existing journal entry
  Future<void> deleteEntry(String entryId) async {
    final userId = _currentUserId;
    final entryRef = _database
        .collection('users')
        .doc(userId)
        .collection('journal_entries')
        .doc(entryId);
        
    final snapshot = await entryRef.get();
    if (!snapshot.exists) {
       throw StateError('Journal entry not found.');
    }
    
    final data = snapshot.data() as Map<String, dynamic>;
    if (data['userId'] != userId) {
      throw StateError('You do not have permission to delete this entry.');
    }

    await entryRef.delete();
  }

  /// Get all journal entries for the current user
  Future<List<JournalEntry>> getEntries() async {
    final userId = _currentUserId;
    final snapshot = await _database
        .collection('users')
        .doc(userId)
        .collection('journal_entries')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => JournalEntry.fromFirestore(doc))
        .where((entry) => entry.userId == userId)
        .toList();
  }
}
