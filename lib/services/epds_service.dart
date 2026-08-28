import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/epds_assessment.dart';

class EpdsService {
  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  EpdsService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore,
      _auth = auth;

  FirebaseFirestore get _database => _firestore ?? FirebaseFirestore.instance;

  /// Validates and calculates the EPDS score from a list of exactly 10 answers (0-3).
  /// Questions 9 and 10 (indices 8 and 9) are reverse scored.
  int calculateScore(List<int> answers) {
    if (answers.length != 10) {
      throw ArgumentError('EPDS must have exactly 10 answers.');
    }

    int totalScore = 0;
    for (int i = 0; i < answers.length; i++) {
      int answer = answers[i];
      if (answer < 0 || answer > 3) {
        throw ArgumentError('Answer must be between 0 and 3.');
      }

      // Questions 9 and 10 are reverse-scored (indices 8 and 9)
      if (i == 8 || i == 9) {
        totalScore += (3 - answer);
      } else {
        totalScore += answer;
      }
    }
    if (totalScore < 0 || totalScore > 30) {
      throw ArgumentError('EPDS score must be between 0 and 30.');
    }
    return totalScore;
  }

  String _requireCurrentUser(String userId) {
    final currentUser = (_auth ?? FirebaseAuth.instance).currentUser;
    if (currentUser == null) {
      throw StateError('You must be signed in to access EPDS assessments.');
    }
    if (currentUser.uid != userId) {
      throw StateError(
        'EPDS assessments can only be accessed for the signed-in user.',
      );
    }
    return currentUser.uid;
  }

  /// Determines risk level categorization from EPDS score
  String getRiskLevel(int score) {
    if (score <= 9) return 'Minimal Symptoms';
    if (score <= 12) return 'Mild to Moderate Symptoms';
    return 'High Symptom Level';
  }

  /// Check for any thoughts of self harm (Question 10 / index 9)
  /// Reverse scored conceptually by the questionnaire, but the original selected index:
  /// 0: Never, 1: Hardly ever, 2: Sometimes, 3: Yes, quite often
  /// So any answer > 0 indicates some level of self harm thought.
  bool checkSelfHarm(List<int> answers) {
    if (answers.length != 10) return false;
    return answers[9] > 0;
  }

  /// Save the completed assessment to Firestore under the authenticated user
  Future<void> saveAssessment({
    required String userId,
    required List<int> answers,
  }) async {
    final authenticatedUserId = _requireCurrentUser(userId);
    final score = calculateScore(answers);
    final riskLevel = getRiskLevel(score);
    final selfHarmFlag = checkSelfHarm(answers);

    final assessmentRef = _database
        .collection('users')
        .doc(authenticatedUserId)
        .collection('epds_assessments')
        .doc();

    final assessment = EpdsAssessment(
      id: assessmentRef.id,
      userId: authenticatedUserId,
      score: score,
      answers: answers,
      riskLevel: riskLevel,
      selfHarmFlag: selfHarmFlag,
    );

    await assessmentRef.set(assessment.toFirestore());
  }

  /// Retrieve user's previous EPDS assessments
  Future<List<EpdsAssessment>> getAssessmentHistory(String userId) async {
    final authenticatedUserId = _requireCurrentUser(userId);
    final snapshot = await _database
        .collection('users')
        .doc(authenticatedUserId)
        .collection('epds_assessments')
        .get();

    final assessments = snapshot.docs
        .map((doc) => EpdsAssessment.fromFirestore(doc))
        .where((assessment) => assessment.userId == authenticatedUserId)
        .toList();
    assessments.sort((first, second) {
      if (first.completedAt == null && second.completedAt == null) return 0;
      if (first.completedAt == null) return 1;
      if (second.completedAt == null) return -1;
      return second.completedAt!.compareTo(first.completedAt!);
    });
    return assessments;
  }

  /// Retrieves the most recent assessment with a stored completion timestamp.
  Future<EpdsAssessment?> getLatestAssessment(String userId) async {
    final history = await getAssessmentHistory(userId);
    for (final assessment in history) {
      if (assessment.completedAt != null) return assessment;
    }
    return null;
  }
}
