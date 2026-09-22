import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/baby_growth_record.dart';

class BabyGrowthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveGrowthRecord(double heightCm, double weightKg, int monthNumber) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception('unauthenticated');

    final record = BabyGrowthRecord(
      heightCm: heightCm,
      weightKg: weightKg,
      monthNumber: monthNumber,
      date: DateTime.now(),
    );

    // Save using monthNumber as the doc ID to overwrite previous log for the same month
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('baby_growth')
        .doc('month_$monthNumber')
        .set(record.toMap());
  }

  Stream<List<BabyGrowthRecord>> getGrowthHistoryStream() {
    final User? user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('baby_growth')
        .orderBy('monthNumber', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BabyGrowthRecord.fromFirestore(doc))
            .toList());
  }

  Future<BabyGrowthRecord?> getLatestRecord() async {
    final User? user = _auth.currentUser;
    if (user == null) return null;

    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('baby_growth')
        .orderBy('monthNumber', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return BabyGrowthRecord.fromFirestore(snapshot.docs.first);
    }
    return null;
  }
}
