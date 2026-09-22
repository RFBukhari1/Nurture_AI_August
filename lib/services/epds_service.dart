import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/epds_assessment.dart';

class EpdsService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveAssessment(EpdsAssessment assessment) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception('unauthenticated');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('epds_assessments')
        .add(assessment.toMap());
  }

  Future<List<EpdsAssessment>> getAssessmentHistory() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception('unauthenticated');
    }

    final querySnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('epds_assessments')
        .orderBy('completedAt', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => EpdsAssessment.fromFirestore(doc))
        .toList();
  }
}
