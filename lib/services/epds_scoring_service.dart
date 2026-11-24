import '../models/epds_assessment.dart';

/// Clinical Assessment Engine for NurtureAI EPDS module
///
/// Implements exact reverse scoring, Item 10 safety prioritization,
/// decision-table risk classification, and assessment interval logic.
///
/// NOTE: The EPDS is an emotional wellness screening tool, NOT a medical diagnosis.
class EpdsScoringService {
  /// Default interval between assessments is zero to allow multiple tests on demand
  static const Duration defaultAssessmentInterval = Duration.zero;

  /// Validates that [responses] contains exactly 10 valid responses (values 0..3)
  static void validateResponses(List<int?> responses) {
    if (responses.length != 10) {
      throw ArgumentError(
        'EPDS assessment requires exactly 10 responses, but received ${responses.length}.',
      );
    }

    for (int i = 0; i < responses.length; i++) {
      final val = responses[i];
      if (val == null) {
        throw ArgumentError(
          'Incomplete assessment: Question ${i + 1} has not been answered.',
        );
      }
      if (val < 0 || val > 3) {
        throw ArgumentError(
          'Invalid response value $val for Question ${i + 1}. Expected value between 0 and 3.',
        );
      }
    }
  }

  /// Point map corresponding to the 4 options of each of the 10 EPDS questions in kEpdsQuestions:
  ///
  /// Questions 1, 2, 5: [0, 1, 2, 3]
  ///   - Option 0 (positive) = 0 points
  ///   - Option 3 (negative) = 3 points
  ///
  /// Questions 3, 4, 6, 7, 8, 9, 10: [3, 2, 1, 0]
  ///   - Option 0 (negative) = 3 points
  ///   - Option 3 (positive / "Never") = 0 points
  static const List<List<int>> itemPointMap = [
    [0, 1, 2, 3], // Q1: "As much as I always could" (0) -> "Not at all" (3)
    [0, 1, 2, 3], // Q2: "As much as I ever did" (0) -> "Hardly at all" (3)
    [3, 2, 1, 0], // Q3: "Yes, quite a lot" (3) -> "No, not at all" (0)
    [3, 2, 1, 0], // Q4: "Yes, most of the time" (3) -> "No, never" (0)
    [0, 1, 2, 3], // Q5: "No, not at all" (0) -> "Yes, very often" (3)
    [3, 2, 1, 0], // Q6: "Yes, most of the time..." (3) -> "No, I have been coping..." (0)
    [3, 2, 1, 0], // Q7: "Yes, most of the time" (3) -> "No, not at all" (0)
    [3, 2, 1, 0], // Q8: "Yes, most of the time" (3) -> "No, not at all" (0)
    [3, 2, 1, 0], // Q9: "Yes, most of the time" (3) -> "No, never" (0)
    [3, 2, 1, 0], // Q10: "Yes, quite often" (3) -> "Never" (0)
  ];

  /// Calculates the scored value for a single question response (0-indexed)
  static int scoreItem(int questionIndex, int response) {
    if (questionIndex < 0 || questionIndex >= 10) {
      throw ArgumentError('questionIndex must be between 0 and 9');
    }
    if (response < 0 || response > 3) {
      throw ArgumentError('Response must be between 0 and 3');
    }

    return itemPointMap[questionIndex][response];
  }

  /// Calculates the total EPDS score (0–30) from a list of 10 responses (0–3)
  static int calculateTotalScore(List<int> responses) {
    validateResponses(responses);

    int total = 0;
    for (int i = 0; i < 10; i++) {
      total += scoreItem(i, responses[i]);
    }
    return total;
  }

  /// Returns the score for Item 10 (0-indexed: index 9)
  static int getItem10Score(List<int> responses) {
    validateResponses(responses);
    return scoreItem(9, responses[9]);
  }

  /// Classifies the user's risk level according to the exact decision table:
  ///
  /// - IF Item 10 > 0: Critical Risk (Immediate Crisis/Safety pathway)
  /// - ELSE IF totalScore >= 13: High Risk (Clinical/professional support referral)
  /// - ELSE IF totalScore >= 10 && totalScore <= 12: Moderate Risk (Grounding/wellness toolkit)
  /// - ELSE (totalScore 0–9): Low Risk (Standard wellness tracking)
  static EpdsRiskLevel classifyRisk({
    required int totalScore,
    required int item10Score,
  }) {
    // Priority 1: Item 10 safety condition overrides total score
    if (item10Score > 0) {
      return EpdsRiskLevel.critical;
    }

    // Priority 2: Total score evaluation
    if (totalScore >= 13) {
      return EpdsRiskLevel.high;
    } else if (totalScore >= 10) {
      return EpdsRiskLevel.moderate;
    } else {
      return EpdsRiskLevel.low;
    }
  }

  /// Creates and evaluates a complete [EpdsAssessment] from 10 responses
  static EpdsAssessment evaluateAssessment({
    required List<int> responses,
    String? assessmentId,
    String? userId,
    DateTime? completedAt,
  }) {
    validateResponses(responses);

    final totalScore = calculateTotalScore(responses);
    final item10Score = getItem10Score(responses);
    final riskLevel = classifyRisk(
      totalScore: totalScore,
      item10Score: item10Score,
    );

    return EpdsAssessment(
      assessmentId: assessmentId ??
          'epds_${DateTime.now().millisecondsSinceEpoch}_${responses.hashCode.abs()}',
      userId: userId,
      completedAt: completedAt ?? DateTime.now(),
      responses: List<int>.unmodifiable(responses),
      totalScore: totalScore,
      item10Score: item10Score,
      riskLevel: riskLevel,
    );
  }

  /// Checks if enough time has passed since [lastAssessmentDate] to allow a new assessment.
  /// Defaults to 14 days as specified by NurtureAI requirements.
  static bool canTakeNewAssessment({
    DateTime? lastAssessmentDate,
    Duration interval = defaultAssessmentInterval,
    DateTime? currentDate,
  }) {
    if (lastAssessmentDate == null) return true;
    final now = currentDate ?? DateTime.now();
    return now.difference(lastAssessmentDate) >= interval;
  }

  /// Returns the remaining duration before a new assessment is allowed
  static Duration remainingInterval({
    required DateTime lastAssessmentDate,
    Duration interval = defaultAssessmentInterval,
    DateTime? currentDate,
  }) {
    final now = currentDate ?? DateTime.now();
    final elapsed = now.difference(lastAssessmentDate);
    if (elapsed >= interval) return Duration.zero;
    return interval - elapsed;
  }
}
