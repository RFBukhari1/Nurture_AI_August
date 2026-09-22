import 'package:cloud_firestore/cloud_firestore.dart';

class EpdsAssessment {
  final String? id;
  final int score;
  final int anxietyScore;
  final int q10Score;
  final String severity;
  final List<int> answers;
  final DateTime completedAt;

  EpdsAssessment({
    this.id,
    required this.score,
    required this.anxietyScore,
    required this.q10Score,
    required this.severity,
    required this.answers,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'score': score,
      'anxietyScore': anxietyScore,
      'q10Score': q10Score,
      'severity': severity,
      'answers': answers,
      'completedAt': FieldValue.serverTimestamp(),
    };
  }

  factory EpdsAssessment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EpdsAssessment(
      id: doc.id,
      score: data['score'] as int? ?? 0,
      anxietyScore: data['anxietyScore'] as int? ?? 0,
      q10Score: data['q10Score'] as int? ?? 0,
      severity: data['severity'] as String? ?? 'Unknown',
      answers: List<int>.from(data['answers'] ?? []),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
