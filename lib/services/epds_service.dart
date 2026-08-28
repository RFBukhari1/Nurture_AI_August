import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/epds_assessment.dart';

class EpdsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
    return totalScore;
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
    final score = calculateScore(answers);
    final riskLevel = getRiskLevel(score);
    final selfHarmFlag = checkSelfHarm(answers);

    final assessmentRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('epds_assessments')
        .doc();

    final assessment = EpdsAssessment(
      id: assessmentRef.id,
      userId: userId,
      score: score,
      answers: answers,
      riskLevel: riskLevel,
      selfHarmFlag: selfHarmFlag,
    );

    await assessmentRef.set(assessment.toFirestore());
  }

  /// Retrieve user's previous EPDS assessments
  Future<List<EpdsAssessment>> getAssessmentHistory(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('epds_assessments')
        .orderBy('completedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => EpdsAssessment.fromFirestore(doc))
        .toList();
  }
}
