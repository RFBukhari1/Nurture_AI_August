import '../models/epds_assessment.dart';
import '../models/initial_questionnaire_result.dart';
import '../repositories/epds_repository.dart';
import '../repositories/initial_questionnaire_repository.dart';

/// Active safety signal calculated across the user's latest assessments.
///
/// NOTE: Safety signals are never diluted, averaged away, or silenced by
/// low symptom scores or mild support domain profiles.
class CombinedSafetySignal {
  final bool hasActiveSafetyConcern;
  final String? questionnaireSafetyLevel;
  final int? epdsItem10Score;
  final List<String> activeSafetySources;
  final DateTime? latestSafetyTimestamp;

  const CombinedSafetySignal({
    required this.hasActiveSafetyConcern,
    this.questionnaireSafetyLevel,
    this.epdsItem10Score,
    required this.activeSafetySources,
    this.latestSafetyTimestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'hasActiveSafetyConcern': hasActiveSafetyConcern,
      'questionnaireSafetyLevel': questionnaireSafetyLevel,
      'epdsItem10Score': epdsItem10Score,
      'activeSafetySources': activeSafetySources,
      'latestSafetyTimestamp': latestSafetyTimestamp?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'CombinedSafetySignal(active: $hasActiveSafetyConcern, sources: $activeSafetySources)';
  }
}

/// Aggregated user evaluation snapshot combining Initial Questionnaire and EPDS assessments.
///
/// NOTE: This object represents an aggregation layer only. It preserves the 8 distinct
/// dimensions (Support Profile, Context, History, Stated Support Needs, User Goals,
/// Coping Preferences, Personalization, Safety) without calculating arbitrary combined
/// severity scores, prescribing clinical treatment plans, or selecting activity recommendations.
class UserEvaluation {
  final String? userId;
  final InitialQuestionnaireResult? latestQuestionnaireResult;
  final EpdsAssessment? latestEpdsResult;
  final CombinedSafetySignal safetySignal;
  final DateTime evaluatedAt;
  final String evaluationVersion;

  const UserEvaluation({
    this.userId,
    this.latestQuestionnaireResult,
    this.latestEpdsResult,
    required this.safetySignal,
    required this.evaluatedAt,
    this.evaluationVersion = '1.0',
  });

  /// True if the user has completed at least one assessment
  bool get hasAnyAssessment =>
      latestQuestionnaireResult != null || latestEpdsResult != null;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'latestQuestionnaireResult': latestQuestionnaireResult?.toJson(),
      'latestEpdsResult': latestEpdsResult?.toJson(),
      'safetySignal': safetySignal.toMap(),
      'evaluatedAt': evaluatedAt.toIso8601String(),
      'evaluationVersion': evaluationVersion,
    };
  }

  @override
  String toString() {
    return 'UserEvaluation(user: $userId, questionnaire: ${latestQuestionnaireResult != null}, epds: ${latestEpdsResult != null}, safety: ${safetySignal.hasActiveSafetyConcern})';
  }
}

/// Aggregation service for retrieving and combining Initial Questionnaire and EPDS data.
///
/// Strictly decoupled from activity recommendation, intervention selection, or clinical
/// diagnostic rules.
class CombinedEvaluationService {
  static const String evaluationVersion = '1.0';

  final InitialQuestionnaireRepository _questionnaireRepo;
  final EpdsRepository _epdsRepo;

  CombinedEvaluationService({
    InitialQuestionnaireRepository? questionnaireRepo,
    EpdsRepository? epdsRepo,
  })  : _questionnaireRepo = questionnaireRepo ?? LocalInitialQuestionnaireRepository(),
        _epdsRepo = epdsRepo ?? LocalEpdsRepository();

  /// Retrieves the latest assessments for [userId] and constructs a [UserEvaluation].
  Future<UserEvaluation> evaluateUser({String? userId}) async {
    final questionnaireResult = await _questionnaireRepo.getLatestResult(userId: userId);
    final epdsResult = await _epdsRepo.getLatestAssessment(userId: userId);

    final activeSources = <String>[];
    String? qSafetyLevel;
    int? epdsItem10;
    DateTime? latestSafetyTime;

    // Check Initial Questionnaire Safety (Q34)
    if (questionnaireResult != null &&
        questionnaireResult.safetyState.hasSafetyConcern) {
      activeSources.add('initial_questionnaire_q34');
      qSafetyLevel = questionnaireResult.safetyState.safetyLevel;
      latestSafetyTime = questionnaireResult.safetyState.assessedAt;
    }

    // Check EPDS Item 10
    if (epdsResult != null && epdsResult.item10Score > 0) {
      activeSources.add('epds_item10');
      epdsItem10 = epdsResult.item10Score;
      if (latestSafetyTime == null ||
          epdsResult.completedAt.isAfter(latestSafetyTime)) {
        latestSafetyTime = epdsResult.completedAt;
      }
    }

    final combinedSafety = CombinedSafetySignal(
      hasActiveSafetyConcern: activeSources.isNotEmpty,
      questionnaireSafetyLevel: qSafetyLevel,
      epdsItem10Score: epdsItem10,
      activeSafetySources: List.unmodifiable(activeSources),
      latestSafetyTimestamp: latestSafetyTime,
    );

    return UserEvaluation(
      userId: userId,
      latestQuestionnaireResult: questionnaireResult,
      latestEpdsResult: epdsResult,
      safetySignal: combinedSafety,
      evaluatedAt: DateTime.now(),
      evaluationVersion: evaluationVersion,
    );
  }
}
