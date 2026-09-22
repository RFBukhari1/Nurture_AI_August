import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/medicine_entry.dart';

class MedicineService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addMedicine(MedicineItem item) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception('unauthenticated');

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('medicines')
        .add(item.toMap());
  }

  Future<void> toggleMedicine(MedicineItem item) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception('unauthenticated');

    final bool newStatus = !item.isCompleted;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('medicines')
        .doc(item.id)
        .update({'isCompleted': newStatus});

    if (newStatus) {
      // Log history
      final historyEntry = MedicineHistoryEntry(
        id: '', // Firestore generates
        title: item.title,
        dateStr: 'Today',
        timeStr: item.time,
        status: 'Taken',
        iconType: item.iconType,
        takenAt: DateTime.now(),
      );
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('medicine_history')
          .add(historyEntry.toMap());
    } else {
      // Remove today's history log for this item
      final querySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('medicine_history')
          .where('title', isEqualTo: item.title)
          .where('dateStr', isEqualTo: 'Today')
          .get();

      for (var doc in querySnapshot.docs) {
        await doc.reference.delete();
      }
    }
  }

  Stream<List<MedicineItem>> getMedicinesStream() {
    final User? user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('medicines')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MedicineItem.fromFirestore(doc))
            .toList());
  }

  Stream<List<MedicineHistoryEntry>> getHistoryStream() {
    final User? user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('medicine_history')
        .orderBy('takenAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MedicineHistoryEntry.fromFirestore(doc))
            .toList());
  }
}
