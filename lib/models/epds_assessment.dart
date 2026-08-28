import 'package:cloud_firestore/cloud_firestore.dart';

class EpdsAssessment {
  final String id;
  final String userId;
  final int score;
  final List<int> answers;
  final String riskLevel;
  final bool selfHarmFlag;
  final DateTime? completedAt;

  EpdsAssessment({
    required this.id,
    required this.userId,
    required this.score,
    required this.answers,
    required this.riskLevel,
    required this.selfHarmFlag,
    this.completedAt,
  });

  factory EpdsAssessment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    final rawAnswers = data['answers'];
    final rawCompletedAt = data['completedAt'];
    return EpdsAssessment(
      id: doc.id,
      userId: data['userId'] is String ? data['userId'] as String : '',
      score: data['score'] is num ? (data['score'] as num).toInt() : 0,
      answers: rawAnswers is List
          ? rawAnswers.whereType<num>().map((answer) => answer.toInt()).toList()
          : <int>[],
      riskLevel: data['riskLevel'] is String ? data['riskLevel'] as String : '',
      selfHarmFlag: data['selfHarmFlag'] is bool
          ? data['selfHarmFlag'] as bool
          : false,
      completedAt: rawCompletedAt is Timestamp ? rawCompletedAt.toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'score': score,
      'answers': answers,
      'riskLevel': riskLevel,
      'selfHarmFlag': selfHarmFlag,
      'completedAt': FieldValue.serverTimestamp(),
    };
  }
}
