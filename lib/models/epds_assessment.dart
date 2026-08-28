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
    final data = doc.data() as Map<String, dynamic>;
    return EpdsAssessment(
      id: doc.id,
      userId: data['userId'] ?? '',
      score: data['score'] ?? 0,
      answers: List<int>.from(data['answers'] ?? []),
      riskLevel: data['riskLevel'] ?? '',
      selfHarmFlag: data['selfHarmFlag'] ?? false,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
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
