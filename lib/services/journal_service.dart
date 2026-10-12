import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/journal_entry.dart';

class JournalService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('journal_entries')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => JournalEntry.fromFirestore(doc))
          .toList();
    });
  }
}
