import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/epds_assessment.dart';

/// Service responsible for EPDS assessment operations, Firestore persistence,
/// and assessment history retrieval.
///
/// Follows strict per-user Firestore isolation:
/// `users/{uid}/epds_assessments/{assessmentId}`
class EpdsService {
  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;

  EpdsService._privateConstructor({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _customAuth = auth,
        _customFirestore = firestore;

  static final EpdsService instance = EpdsService._privateConstructor();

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

  /// Helper getter to reference the subcollection for the currently authenticated user:
  /// `users/{uid}/epds_assessments`
  CollectionReference<Map<String, dynamic>>? _userAssessmentsCollection(String uid) {
    return _firestore?.collection('users').doc(uid).collection('epds_assessments');
  }

  /// Saves a completed EPDS assessment to Firestore under:
  /// `users/{uid}/epds_assessments/{assessmentId}`
  ///
  /// Requirements:
  /// 1. Verifies that `FirebaseAuth.instance.currentUser` is not null.
  /// 2. Uses the authenticated user's UID (no email/phone search or fake UID).
  /// 3. Generates a NEW document so previous assessments are never overwritten.
  /// 4. Stores score, severity, answers (responses), and Firestore server timestamp for `completedAt`.
  /// 5. Returns the persisted [EpdsAssessment] model populated with the generated ID and user ID.
  Future<EpdsAssessment> saveAssessment({
    required List<int> responses,
    required int totalScore,
    required int item10Score,
    required EpdsRiskLevel riskLevel,
    DateTime? completedAt,
  }) async {
    final user = _auth?.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'Cannot save EPDS assessment: No user is currently logged in.',
      );
    }

    final uid = user.uid;
    final collection = _userAssessmentsCollection(uid);
    if (collection == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        message: 'Firestore is not initialized.',
      );
    }
    final docRef = collection.doc();
    final docId = docRef.id;

    final now = completedAt ?? DateTime.now();

    final dataToSave = <String, dynamic>{
      'assessmentId': docId,
      'userId': uid,
      'score': totalScore,
      'totalScore': totalScore,
      'severity': riskLevel.displayName,
      'riskLevel': riskLevel.name,
      'item10Score': item10Score,
      'answers': List<int>.unmodifiable(responses),
      'responses': List<int>.unmodifiable(responses),
      'completedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    };

    try {
      await docRef.set(dataToSave);
      debugPrint('[EpdsService] Assessment $docId successfully saved for user $uid');
    } catch (e) {
      debugPrint('[EpdsService] Failed to save EPDS assessment: $e');
      rethrow;
    }

    return EpdsAssessment(
      assessmentId: docId,
      userId: uid,
      completedAt: now,
      responses: List<int>.unmodifiable(responses),
      totalScore: totalScore,
      item10Score: item10Score,
      riskLevel: riskLevel,
    );
  }

  /// Convenience wrapper to save an existing [EpdsAssessment] instance
  Future<EpdsAssessment> saveEpdsAssessment(EpdsAssessment assessment) async {
    return saveAssessment(
      responses: assessment.responses,
      totalScore: assessment.totalScore,
      item10Score: assessment.item10Score,
      riskLevel: assessment.riskLevel,
      completedAt: assessment.completedAt,
    );
  }

  /// Retrieves the authenticated user's complete EPDS assessment history from:
  /// `users/{uid}/epds_assessments`
  ///
  /// Ordered by completion date (newest first).
  /// Enforces authentication and never executes cross-user or collection-wide queries.
  Future<List<EpdsAssessment>> getAssessmentHistory() async {
    final user = _auth?.currentUser;
    if (user == null) {
      debugPrint('[EpdsService] getAssessmentHistory aborted: unauthenticated.');
      return <EpdsAssessment>[];
    }

    final uid = user.uid;
    final collection = _userAssessmentsCollection(uid);
    if (collection == null) return <EpdsAssessment>[];

    try {
      final snapshot = await collection
          .orderBy('completedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return EpdsAssessment.fromFirestore(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      debugPrint('[EpdsService] Error fetching EPDS assessment history: $e');
      rethrow;
    }
  }

  /// Retrieves the most recent assessment for the currently authenticated user.
  Future<EpdsAssessment?> getLatestAssessment() async {
    final user = _auth?.currentUser;
    if (user == null) return null;

    final uid = user.uid;
    final collection = _userAssessmentsCollection(uid);
    if (collection == null) return null;

    try {
      final snapshot = await collection
          .orderBy('completedAt', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      return EpdsAssessment.fromFirestore(doc.data(), doc.id);
    } catch (e) {
      debugPrint('[EpdsService] Error fetching latest assessment: $e');
      rethrow;
    }
  }
}
