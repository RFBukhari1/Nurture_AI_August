import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/mood_entry.dart';

class MoodService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveMood(String mood) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception('unauthenticated');
    }

    final entry = MoodEntry(mood: mood, date: DateTime.now());

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('mood_entries')
        .add(entry.toMap());
  }

  Future<List<MoodEntry>> getMoodHistory() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception('unauthenticated');
    }

    final querySnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('mood_entries')
        .orderBy('date', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => MoodEntry.fromFirestore(doc))
        .toList();
  }
}
