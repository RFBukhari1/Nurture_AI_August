import 'package:cloud_firestore/cloud_firestore.dart';

/// NurtureAI EPDS (Edinburgh Postnatal Depression Scale) Risk Level
///
/// NOTE: The EPDS is an emotional wellness screening tool, NOT a medical diagnosis.
enum EpdsRiskLevel {
  low,
  moderate,
  high,
  critical;

  String get displayName {
    switch (this) {
      case EpdsRiskLevel.low:
        return "Low Risk";
      case EpdsRiskLevel.moderate:
        return "Moderate Risk";
      case EpdsRiskLevel.high:
        return "High Risk";
      case EpdsRiskLevel.critical:
        return "Critical Risk";
    }
  }

  String get actionGuidance {
    switch (this) {
      case EpdsRiskLevel.low:
        return "Standard wellness tracking";
      case EpdsRiskLevel.moderate:
        return "Grounding/wellness toolkit guidance";
      case EpdsRiskLevel.high:
        return "Clinical/professional support referral guidance";
      case EpdsRiskLevel.critical:
        return "Immediate Crisis/Safety pathway";
    }
  }

  static EpdsRiskLevel fromString(String value) {
    switch (value.toLowerCase().trim()) {
      case 'critical':
      case 'critical risk':
        return EpdsRiskLevel.critical;
      case 'high':
      case 'high risk':
        return EpdsRiskLevel.high;
      case 'moderate':
      case 'moderate risk':
        return EpdsRiskLevel.moderate;
      case 'low':
      case 'low risk':
      default:
        return EpdsRiskLevel.low;
    }
  }
}

/// NurtureAI EPDS Assessment Domain Model
///
/// Represents a single completed EPDS assessment, including raw responses,
/// calculated scores, risk level, and timestamp.
class EpdsAssessment {
  final String assessmentId;
  final String? userId;
  final DateTime completedAt;
  final List<int> responses;
  final int totalScore;
  final int item10Score;
  final EpdsRiskLevel riskLevel;

  const EpdsAssessment({
    required this.assessmentId,
    this.userId,
    required this.completedAt,
    required this.responses,
    required this.totalScore,
    required this.item10Score,
    required this.riskLevel,
  });

  /// Convenience check: true if Item 10 was positive (non-zero) or flagged as critical
  bool get isCritical => riskLevel == EpdsRiskLevel.critical || item10Score > 0;

  /// Severity string matching the risk level display name (e.g., 'Low Risk', 'Moderate Risk', 'High Risk', 'Critical Risk')
  String get severity => riskLevel.displayName;

  /// Serializes assessment for Firestore persistence under users/{uid}/epds_assessments/{assessmentId}
  Map<String, dynamic> toFirestore() {
    return {
      'assessmentId': assessmentId,
      'userId': userId,
      'score': totalScore,
      'totalScore': totalScore,
      'severity': severity,
      'riskLevel': riskLevel.name,
      'item10Score': item10Score,
      'answers': responses,
      'responses': responses,
      'completedAt': Timestamp.fromDate(completedAt),
    };
  }

  /// Deserializes assessment from Firestore DocumentSnapshot or Map data
  factory EpdsAssessment.fromFirestore(Map<String, dynamic> data, String docId) {
    DateTime parseTimestamp(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    final rawAnswers = data['answers'] ?? data['responses'];
    final List<int> parsedResponses = (rawAnswers is List)
        ? rawAnswers.map((e) => (e as num).toInt()).toList()
        : <int>[];

    final score = (data['score'] ?? data['totalScore'] ?? 0) as int;
    final item10 = (data['item10Score'] ?? (parsedResponses.length >= 10 ? parsedResponses[9] : 0)) as int;

    EpdsRiskLevel parsedRiskLevel;
    if (data['riskLevel'] != null) {
      parsedRiskLevel = EpdsRiskLevel.fromString(data['riskLevel'].toString());
    } else if (data['severity'] != null) {
      parsedRiskLevel = EpdsRiskLevel.fromString(data['severity'].toString());
    } else {
      parsedRiskLevel = EpdsRiskLevel.low;
    }

    return EpdsAssessment(
      assessmentId: docId.isNotEmpty ? docId : (data['assessmentId'] as String? ?? ''),
      userId: data['userId'] as String?,
      completedAt: parseTimestamp(data['completedAt']),
      responses: parsedResponses,
      totalScore: score,
      item10Score: item10,
      riskLevel: parsedRiskLevel,
    );
  }

  EpdsAssessment copyWith({
    String? assessmentId,
    String? userId,
    DateTime? completedAt,
    List<int>? responses,
    int? totalScore,
    int? item10Score,
    EpdsRiskLevel? riskLevel,
  }) {
    return EpdsAssessment(
      assessmentId: assessmentId ?? this.assessmentId,
      userId: userId ?? this.userId,
      completedAt: completedAt ?? this.completedAt,
      responses: responses ?? this.responses,
      totalScore: totalScore ?? this.totalScore,
      item10Score: item10Score ?? this.item10Score,
      riskLevel: riskLevel ?? this.riskLevel,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'assessmentId': assessmentId,
      'userId': userId,
      'completedAt': completedAt.toIso8601String(),
      'responses': responses,
      'totalScore': totalScore,
      'item10Score': item10Score,
      'riskLevel': riskLevel.name,
      'severity': severity,
    };
  }

  factory EpdsAssessment.fromJson(Map<String, dynamic> json) {
    return EpdsAssessment(
      assessmentId: json['assessmentId'] as String,
      userId: json['userId'] as String?,
      completedAt: DateTime.parse(json['completedAt'] as String),
      responses: (json['responses'] as List<dynamic>).map((e) => (e as num).toInt()).toList(),
      totalScore: json['totalScore'] as int,
      item10Score: json['item10Score'] as int,
      riskLevel: EpdsRiskLevel.fromString(json['riskLevel'] as String),
    );
  }

  @override
  String toString() {
    return 'EpdsAssessment(id: $assessmentId, date: $completedAt, score: $totalScore/30, item10: $item10Score, risk: ${riskLevel.displayName})';
  }
}
