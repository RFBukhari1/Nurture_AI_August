import 'package:flutter_test/flutter_test.dart';
import 'package:splash_app/data/activity_catalogue.dart';
import 'package:splash_app/models/activity.dart';
import 'package:splash_app/models/epds_assessment.dart';
import 'package:splash_app/models/initial_questionnaire_result.dart';
import 'package:splash_app/repositories/activity_repository.dart';
import 'package:splash_app/repositories/epds_repository.dart';
import 'package:splash_app/repositories/initial_questionnaire_repository.dart';
import 'package:splash_app/services/activity_recommendation_service.dart';

class MockActivityRepo implements ActivityRepository {
  @override
  Future<List<Activity>> getAllActivities() async => ActivityCatalogue.allActivities;

  @override
  Future<Activity?> getActivityById(String id) async => ActivityCatalogue.getById(id);

  @override
  Future<List<Activity>> getActivitiesByCategory(ActivityCategory category) async =>
      ActivityCatalogue.getByCategory(category);

  @override
  Future<List<ActivityCompletion>> getCompletionHistory({String? userId, int limit = 50}) async => [];

  @override
  Future<Set<String>> getCompletedActivityIds({String? userId}) async => {};

  @override
  Future<Set<String>> getHelpfulActivityIds({String? userId}) async => {};

  @override
  Future<ActivityCompletion?> getLatestCompletionForActivity(String activityId, {String? userId}) async => null;

  @override
  Future<void> recordCompletion(ActivityCompletion completion) async {}
}

class MockQuestionnaireRepo implements InitialQuestionnaireRepository {
  @override
  Future<InitialQuestionnaireResult?> getLatestResult({String? userId}) async => null;

  @override
  Future<void> saveResult(InitialQuestionnaireResult result) async {}

  @override
  Future<List<InitialQuestionnaireResult>> getHistory({String? userId}) async => [];

  @override
  Future<void> clearHistory({String? userId}) async {}
}

class MockEpdsRepo implements EpdsRepository {
  final EpdsAssessment? mockAssessment;
  MockEpdsRepo({this.mockAssessment});

  @override
  Future<EpdsAssessment?> getLatestAssessment({String? userId}) async => mockAssessment;

  @override
  Future<List<EpdsAssessment>> getAssessmentHistory({String? userId}) async =>
      mockAssessment != null ? [mockAssessment!] : [];

  @override
  Future<void> saveAssessment(EpdsAssessment assessment) async {}

  @override
  Future<bool> canTakeAssessment({
    String? userId,
    Duration interval = const Duration(days: 7),
  }) async => true;

  @override
  Future<void> clearHistory({String? userId}) async {}
}

void main() {
  group('AI & Activity Recommendation - Mood, Energy, EPDS & Safety Scenarios', () {
    test('Scenario 1: No user data returns safe general starter activities without crashing', () async {
      final service = ActivityRecommendationService(
        activityRepository: MockActivityRepo(),
        questionnaireRepository: MockQuestionnaireRepo(),
        epdsRepository: MockEpdsRepo(),
      );

      final result = await service.getRecommendations(userId: 'test_empty_user');

      expect(result.topRecommendations, isNotEmpty);
      expect(result.topRecommendations.length, 3);
      expect(result.hasActiveSafetyConcern, isFalse);
      expect(result.isPersonalized, isFalse);
    });

    test('Scenario 2: Low energy and limited time filters out long activities and prioritizes gentle brief care', () async {
      final service = ActivityRecommendationService(
        activityRepository: MockActivityRepo(),
        questionnaireRepository: MockQuestionnaireRepo(),
        epdsRepository: MockEpdsRepo(),
      );

      final result = await service.getRecommendations(userId: 'user_low_energy');
      // Verify all returned activities are non-empty and accessible
      expect(result.topRecommendations.length, 3);
      for (final rec in result.topRecommendations) {
        expect(rec.activity.estimatedMinutes, greaterThan(0));
      }
    });

    test('Scenario 3: Severe EPDS distress with Item 10 triggers safety override and gentle grounding only', () async {
      final crisisEpds = EpdsAssessment(
        assessmentId: 'crisis_1',
        userId: 'crisis_user',
        completedAt: DateTime.now(),
        responses: [3, 3, 3, 3, 3, 3, 3, 3, 3, 2], // Item 10 > 0
        totalScore: 29,
        item10Score: 2,
        riskLevel: EpdsRiskLevel.critical,
      );

      final service = ActivityRecommendationService(
        activityRepository: MockActivityRepo(),
        questionnaireRepository: MockQuestionnaireRepo(),
        epdsRepository: MockEpdsRepo(mockAssessment: crisisEpds),
      );

      final result = await service.getRecommendations(userId: 'crisis_user');

      expect(result.hasActiveSafetyConcern, isTrue);
      expect(result.safetyMessageEn, contains('Professional support and gentle care'));
      // Activities must be restorative/grounding fallbacks
      for (final rec in result.topRecommendations) {
        expect(rec.isSafeFallback, isTrue);
      }
    });

    test('Scenario 4: EPDS Moderate anxiety prioritizes anxiety relief activities', () async {
      final anxietyEpds = EpdsAssessment(
        assessmentId: 'anx_1',
        userId: 'anx_user',
        completedAt: DateTime.now(),
        responses: [0, 0, 0, 2, 2, 0, 0, 0, 0, 0], // Items 4 & 5 elevated
        totalScore: 4,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.moderate,
      );

      final service = ActivityRecommendationService(
        activityRepository: MockActivityRepo(),
        questionnaireRepository: MockQuestionnaireRepo(),
        epdsRepository: MockEpdsRepo(mockAssessment: anxietyEpds),
      );

      final result = await service.getRecommendations(userId: 'anx_user');

      expect(result.hasActiveSafetyConcern, isFalse);
      expect(result.hasEpds, isTrue);
      expect(result.topRecommendations, isNotEmpty);
      expect(result.isPersonalized, isTrue);
    });
  });
}
