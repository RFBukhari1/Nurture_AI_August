import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:splash_app/data/activity_catalogue.dart';
import 'package:splash_app/models/activity.dart';
import 'package:splash_app/models/epds_assessment.dart';
import 'package:splash_app/repositories/activity_repository.dart';
import 'package:splash_app/repositories/epds_repository.dart';
import 'package:splash_app/repositories/initial_questionnaire_repository.dart';
import 'package:splash_app/services/activity_recommendation_service.dart';
import 'package:splash_app/services/database_helper.dart';
import 'package:splash_app/services/initial_questionnaire_mapping_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() {
    DatabaseHelper.instance.resetForTesting(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  group('NurtureAI Activity Engine & Catalogue Tests', () {
    test('Activity Catalogue contains at least 120 unique bilingual activities across all 12 categories', () {
      final catalogue = ActivityCatalogue.allActivities;
      expect(catalogue.length, greaterThanOrEqualTo(120));

      // Verify zero duplicate IDs and zero duplicate titles
      final uniqueIds = catalogue.map((a) => a.id).toSet();
      final uniqueTitlesEn = catalogue.map((a) => a.titleEn.trim().toLowerCase()).toSet();
      final uniqueTitlesUr = catalogue.map((a) => a.titleUr.trim()).toSet();
      expect(uniqueIds.length, equals(catalogue.length));
      expect(uniqueTitlesEn.length, equals(catalogue.length));
      expect(uniqueTitlesUr.length, equals(catalogue.length));

      // Verify all 12 categories are represented
      for (final cat in ActivityCategory.values) {
        final catActs = ActivityCatalogue.getByCategory(cat);
        expect(catActs.isNotEmpty, isTrue, reason: 'Category ${cat.name} should have activities');
      }

      // Verify bilingual completeness and valid metadata
      for (final act in catalogue) {
        expect(act.titleEn.isNotEmpty, isTrue);
        expect(act.titleUr.isNotEmpty, isTrue);
        expect(act.shortDescriptionEn.isNotEmpty, isTrue);
        expect(act.shortDescriptionUr.isNotEmpty, isTrue);
        expect(act.stepsEn.isNotEmpty, isTrue);
        expect(act.stepsUr.isNotEmpty, isTrue);
        expect(act.domains.isNotEmpty, isTrue);
        expect(act.suitableRiskLevels.isNotEmpty, isTrue);
        expect(act.estimatedMinutes, greaterThan(0));
        expect(act.iconName.isNotEmpty, isTrue);
        expect(act.evidenceFamily.isNotEmpty, isTrue);
      }
    });

    // -------------------------------------------------------------------------
    // TEST 1 — Sleep Profile (Combined Signals)
    // -------------------------------------------------------------------------
    test('Sleep Profile: elevated sleep need + improve_sleep goal + quiet coping + poor_sleep trigger prioritizes sleep and quiet activities', () async {
      final qRepo = LocalInitialQuestionnaireRepository();
      final epdsRepo = LocalEpdsRepository();
      final actRepo = LocalActivityRepository();

      // Setup questionnaire answers: Q11 (sleep disruption), Q27 (quiet), Q28 (poor sleep), Q29 (improve sleep)
      final answers = {
        11: 4, // Mind won't switch off (sleep domain elevated)
        12: 0, // Baby waking (baby sleep disruption context)
        27: 9, // Option 9: Quiet time alone
        28: 0, // Option 0: Poor sleep trigger
        29: 2, // Option 2: Improve my sleep goal
        34: 0, // No safety concern
      };

      final qResult = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: answers,
      );
      await qRepo.saveResult(qResult);

      // EPDS Moderate risk (score 11, Item 10 = 0)
      final epds = EpdsAssessment(
        assessmentId: 'epds_mod_1',
        completedAt: DateTime.now(),
        responses: const [1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
        totalScore: 11,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.moderate,
      );
      await epdsRepo.saveAssessment(epds);

      final service = ActivityRecommendationService(
        activityRepository: actRepo,
        questionnaireRepository: qRepo,
        epdsRepository: epdsRepo,
      );

      final result = await service.getRecommendations();
      expect(result.hasActiveSafetyConcern, isFalse);
      expect(result.topRecommendations.length, equals(3));

      // The top recommendations should include sleep or quiet activities
      final topIds = result.topRecommendations.map((r) => r.activity.id).toList();
      final sleepOrQuietActivities = [
        'protect_one_rest_window',
        'bedtime_mind_unload',
        'five_minute_wind_down',
        'rest_counts_too',
        'quiet_time',
      ];

      final containsSleepOrQuiet = topIds.any((id) => sleepOrQuietActivities.contains(id));
      expect(containsSleepOrQuiet, isTrue);

      // Verify an explainable reason is provided
      final topRec = result.topRecommendations.first;
      expect(topRec.explanationEn.isNotEmpty, isTrue);
      expect(topRec.explanationUr.isNotEmpty, isTrue);
    });

    // -------------------------------------------------------------------------
    // TEST 2 — Social Support Profile
    // -------------------------------------------------------------------------
    test('Social Support Profile: low support + feel_less_alone goal + talking coping prioritizes social connection activities', () async {
      final qRepo = LocalInitialQuestionnaireRepository();
      final epdsRepo = LocalEpdsRepository();
      final actRepo = LocalActivityRepository();

      // Q18=6 (no support person), Q19=4 (feel alone), Q20=0 (someone to listen), Q27=0 (talking), Q29=4 (feel less alone)
      final answers = {
        18: 6, // No support person
        19: 4, // Feel completely alone
        20: 0, // Someone to listen
        27: 0, // Talking
        29: 4, // Feel less alone
        34: 0, // No safety concern
      };

      final qResult = InitialQuestionnaireMappingService.evaluateResponses(rawResponses: answers);
      await qRepo.saveResult(qResult);

      final service = ActivityRecommendationService(
        activityRepository: actRepo,
        questionnaireRepository: qRepo,
        epdsRepository: epdsRepo,
      );

      final result = await service.getRecommendations();
      expect(result.hasActiveSafetyConcern, isFalse);

      final topIds = result.topRecommendations.map((r) => r.activity.id).toList();
      final socialActivities = ['send_one_message', 'find_your_person', 'village_check_in', 'ask_for_one_small_help'];

      final containsSocial = topIds.any((id) => socialActivities.contains(id));
      expect(containsSocial, isTrue);
    });

    // -------------------------------------------------------------------------
    // TEST 3 — Relationship Difficulty + Active Safety
    // -------------------------------------------------------------------------
    test('Relationship Difficulty + Active Safety: activates safety pathway and suppresses partner confrontation activities', () async {
      final qRepo = LocalInitialQuestionnaireRepository();
      final epdsRepo = LocalEpdsRepository();
      final actRepo = LocalActivityRepository();

      // Q21=3 (difficult relationship with partner), Q28=2 (relationship problems), Q34=2 (active safety concern)
      final answers = {
        21: 3, // Strained relationship
        28: 2, // Relationship problems trigger
        34: 2, // Active safety concern
      };

      final qResult = InitialQuestionnaireMappingService.evaluateResponses(rawResponses: answers);
      await qRepo.saveResult(qResult);

      final service = ActivityRecommendationService(
        activityRepository: actRepo,
        questionnaireRepository: qRepo,
        epdsRepository: epdsRepo,
      );

      final result = await service.getRecommendations();

      // Safety pathway MUST be activated
      expect(result.hasActiveSafetyConcern, isTrue);
      expect(result.safetyMessageEn, isNotNull);

      // Direct partner communication activities MUST NOT appear in recommendations
      final topIds = result.topRecommendations.map((r) => r.activity.id).toList();
      expect(topIds, isNot(contains('say_what_i_need')));
      expect(topIds, isNot(contains('one_specific_ask')));
    });

    // -------------------------------------------------------------------------
    // TEST 4 — Explicit Goal Overrides Domain Preference
    // -------------------------------------------------------------------------
    test('Explicit Goal Overrides Domain: high anxiety signal with explicit goal to improve sleep prioritizes sleep activities', () async {
      final qRepo = LocalInitialQuestionnaireRepository();
      final epdsRepo = LocalEpdsRepository();
      final actRepo = LocalActivityRepository();

      // Q5=3 (worried), Q6=3 (anxiety), Q29=2 (Improve my sleep goal)
      final answers = {
        4: 2,  // Grey skies
        5: 3,  // Worried
        6: 3,  // Reduced enjoyment
        27: 9, // Quiet time
        29: 2, // Goal explicitly set to: IMPROVE MY SLEEP
        34: 0,
      };

      final qResult = InitialQuestionnaireMappingService.evaluateResponses(rawResponses: answers);
      await qRepo.saveResult(qResult);

      final service = ActivityRecommendationService(
        activityRepository: actRepo,
        questionnaireRepository: qRepo,
        epdsRepository: epdsRepo,
      );

      final result = await service.getRecommendations();

      // Sleep activities should rank prominently despite high anxiety domain score
      final hasSleepActivity = result.topRecommendations.any(
        (r) =>
            r.activity.category == ActivityCategory.sleep ||
            r.activity.goals.contains('improve_sleep'),
      );
      expect(hasSleepActivity, isTrue);
    });

    // -------------------------------------------------------------------------
    // TEST 5 — Coping Preference (Q27) & "nothing_helps" Handling
    // -------------------------------------------------------------------------
    test('Q27 Coping preference: music elevates music activities; nothing_helps avoids false preference assumptions', () async {
      final qRepo = LocalInitialQuestionnaireRepository();
      final epdsRepo = LocalEpdsRepository();
      final actRepo = LocalActivityRepository();

      // Case A: User selected Music (Q27 = 1)
      final answersMusic = {
        27: 1, // Music
        29: 0, // Lift mood
        34: 0,
      };
      await qRepo.saveResult(
        InitialQuestionnaireMappingService.evaluateResponses(rawResponses: answersMusic),
      );

      final service = ActivityRecommendationService(
        activityRepository: actRepo,
        questionnaireRepository: qRepo,
        epdsRepository: epdsRepo,
      );

      final resultMusic = await service.getRecommendations();
      final topIdsMusic = resultMusic.topRecommendations.map((r) => r.activity.id).toList();
      // Music compatible activities: sing_together, five_minutes_for_me, five_minute_wind_down, something_that_still_matters
      expect(
        topIdsMusic.any((id) => ['sing_together', 'five_minutes_for_me', 'five_minute_wind_down', 'something_that_still_matters'].contains(id)),
        isTrue,
      );

      // Case B: User selected nothing_helps (Q27 = 10)
      final answersNothing = {
        27: 10, // Nothing helps
        29: 9,  // Manage stress
        34: 0,
      };
      await qRepo.saveResult(
        InitialQuestionnaireMappingService.evaluateResponses(rawResponses: answersNothing),
      );

      final resultNothing = await service.getRecommendations();
      expect(resultNothing.topRecommendations.length, equals(3));
      // Does not throw and yields sensible low-effort grounding activities
      expect(resultNothing.topRecommendations.first.activity.estimatedMinutes, lessThanOrEqualTo(5));
    });

    // -------------------------------------------------------------------------
    // TEST 6 — Q28 Trigger Matching (Overthinking)
    // -------------------------------------------------------------------------
    test('Trigger Matching: overthinking trigger elevates cognitive unloading activities', () async {
      final qRepo = LocalInitialQuestionnaireRepository();
      final epdsRepo = LocalEpdsRepository();
      final actRepo = LocalActivityRepository();

      final answers = {
        28: 8, // Overthinking trigger
        29: 3, // Quiet overthinking goal
        34: 0,
      };

      await qRepo.saveResult(
        InitialQuestionnaireMappingService.evaluateResponses(rawResponses: answers),
      );

      final service = ActivityRecommendationService(
        activityRepository: actRepo,
        questionnaireRepository: qRepo,
        epdsRepository: epdsRepo,
      );

      final result = await service.getRecommendations();
      final topIds = result.topRecommendations.map((r) => r.activity.id).toList();

      final cognitiveActivities = [
        'brain_dump',
        'one_thought_at_a_time',
        'worry_parking',
        'name_the_thought',
      ];
      expect(topIds.any((id) => cognitiveActivities.contains(id)), isTrue);
    });

    // -------------------------------------------------------------------------
    // TEST 7 — SQLite Activity Completion Logging & User Isolation
    // -------------------------------------------------------------------------
    test('Activity completion logging persists to SQLite with user feedback and isolates by user_id', () async {
      final actRepo = LocalActivityRepository();

      final userA = 'user_alpha';
      final userB = 'user_beta';

      final comp1 = ActivityCompletion(
        completionId: 'comp_1',
        activityId: 'grounding_54321',
        userId: userA,
        startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
        completedAt: DateTime.now(),
        durationSeconds: 300,
        feedback: 'yes',
        createdAt: DateTime.now(),
      );

      final comp2 = ActivityCompletion(
        completionId: 'comp_2',
        activityId: 'sixty_second_reset',
        userId: userB,
        startedAt: DateTime.now().subtract(const Duration(minutes: 1)),
        completedAt: DateTime.now(),
        durationSeconds: 60,
        feedback: 'not_really',
        createdAt: DateTime.now(),
      );

      await actRepo.recordCompletion(comp1);
      await actRepo.recordCompletion(comp2);

      // Verify User A history
      final historyA = await actRepo.getCompletionHistory(userId: userA);
      expect(historyA.length, equals(1));
      expect(historyA.first.activityId, equals('grounding_54321'));
      expect(historyA.first.feedback, equals('yes'));

      // Verify User A helpful IDs
      final helpfulA = await actRepo.getHelpfulActivityIds(userId: userA);
      expect(helpfulA, contains('grounding_54321'));

      // Verify User B history
      final historyB = await actRepo.getCompletionHistory(userId: userB);
      expect(historyB.length, equals(1));
      expect(historyB.first.activityId, equals('sixty_second_reset'));

      // User B marked 'not_really', so helpful IDs should be empty
      final helpfulB = await actRepo.getHelpfulActivityIds(userId: userB);
      expect(helpfulB, isNot(contains('sixty_second_reset')));
    });

    // -------------------------------------------------------------------------
    // TEST 8 — Database Schema v3 creates activity_completions & preserves EPDS & Questionnaire
    // -------------------------------------------------------------------------
    test('Database schema v3 creates activity_completions and coexists with EPDS & Questionnaire tables without data loss', () async {
      await DatabaseHelper.instance.database;

      // 1. Insert into EPDS table
      final epdsRepo = SqliteEpdsRepository(DatabaseHelper.instance);
      final epds = EpdsAssessment(
        assessmentId: 'epds_v3_coexist_test',
        userId: 'user_v3',
        completedAt: DateTime.now(),
        responses: const [1, 0, 0, 0, 0, 0, 0, 0, 0, 0],
        totalScore: 1,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.low,
      );
      await epdsRepo.saveAssessment(epds);

      // 2. Insert into Initial Questionnaire table
      final iqRepo = SqliteInitialQuestionnaireRepository(DatabaseHelper.instance);
      final iqResult = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {1: 0, 34: 0},
        userId: 'user_v3',
        questionnaireId: 'iq_v3_test',
      );
      await iqRepo.saveResult(iqResult);

      // 3. Insert into Activity Completions table
      final actRepo = LocalActivityRepository();
      final completion = ActivityCompletion(
        completionId: 'comp_v3_test',
        activityId: 'one_small_thing',
        userId: 'user_v3',
        startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
        completedAt: DateTime.now(),
        durationSeconds: 300,
        feedback: 'yes',
        createdAt: DateTime.now(),
      );
      await actRepo.recordCompletion(completion);

      // 4. Verify all 3 tables exist and can be queried simultaneously with 100% fidelity
      final retrievedEpds = await epdsRepo.getLatestAssessment(userId: 'user_v3');
      final retrievedIq = await iqRepo.getLatestResult(userId: 'user_v3');
      final retrievedCompletions = await actRepo.getCompletionHistory(userId: 'user_v3');

      expect(retrievedEpds?.assessmentId, equals('epds_v3_coexist_test'));
      expect(retrievedIq?.questionnaireId, equals('iq_v3_test'));
      expect(retrievedCompletions.length, equals(1));
      expect(retrievedCompletions.first.completionId, equals('comp_v3_test'));
      expect(retrievedCompletions.first.feedback, equals('yes'));
    });

    // -------------------------------------------------------------------------
    // TEST 9 — Dual-Signal Activity Curation (EPDS + Initial Questionnaire)
    // -------------------------------------------------------------------------
    test('Dual-Signal Activity Curation: combining recent EPDS and Initial Questionnaire reinforces matching activities', () async {
      final qRepo = LocalInitialQuestionnaireRepository();
      final epdsRepo = LocalEpdsRepository();
      final actRepo = LocalActivityRepository();

      // Setup questionnaire with anxiety signal and calm anxiety goal
      final answers = {
        5: 2,  // Worrying thoughts
        6: 2,  // Nervous tension
        29: 1, // Option 1: Calm my anxiety goal
        34: 0, // No safety concern
      };
      final qResult = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: answers,
        userId: 'user_dual_test',
        questionnaireId: 'q_dual_1',
      );
      await qRepo.saveResult(qResult);

      // Setup EPDS with elevated anxiety items (Item 4=2, Item 5=2)
      final epds = EpdsAssessment(
        assessmentId: 'epds_dual_1',
        userId: 'user_dual_test',
        completedAt: DateTime.now(),
        responses: const [0, 0, 0, 2, 2, 0, 0, 0, 0, 0],
        totalScore: 4,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.low,
      );
      await epdsRepo.saveAssessment(epds);

      final service = ActivityRecommendationService(
        activityRepository: actRepo,
        questionnaireRepository: qRepo,
        epdsRepository: epdsRepo,
      );

      final result = await service.getRecommendations(userId: 'user_dual_test');

      expect(result.hasQuestionnaire, isTrue);
      expect(result.hasEpds, isTrue);
      expect(result.isPersonalized, isTrue);
      expect(result.hasActiveSafetyConcern, isFalse);
      expect(result.topRecommendations.length, equals(3));

      // Verify bilingual subtitle reflects dual curation
      expect(result.curationSubtitle(false), contains("initial check-in & wellbeing screening"));
      expect(result.curationSubtitle(true), contains("ابتدائی جائزے اور جذباتی اسکریننگ"));

      // Top recommendations should include anxiety calming / grounding activities
      final hasAnxietyActivity = result.topRecommendations.any(
        (r) =>
            r.activity.category == ActivityCategory.anxiety ||
            r.activity.domains.contains('anxiety'),
      );
      expect(hasAnxietyActivity, isTrue);
    });

    // -------------------------------------------------------------------------
    // TEST 10 — EPDS-Only Activity Curation (No Questionnaire Yet)
    // -------------------------------------------------------------------------
    test('EPDS-Only Activity Curation: when questionnaire is null but EPDS is completed, curates personalized activities from EPDS signals', () async {
      final qRepo = LocalInitialQuestionnaireRepository();
      final epdsRepo = LocalEpdsRepository();
      final actRepo = LocalActivityRepository();

      // No questionnaire saved for 'user_epds_only'

      // Setup EPDS with sleep difficulty (Item 7 = 3)
      final epds = EpdsAssessment(
        assessmentId: 'epds_sleep_1',
        userId: 'user_epds_only',
        completedAt: DateTime.now(),
        responses: const [0, 0, 0, 0, 0, 0, 3, 0, 0, 0],
        totalScore: 3,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.low,
      );
      await epdsRepo.saveAssessment(epds);

      final service = ActivityRecommendationService(
        activityRepository: actRepo,
        questionnaireRepository: qRepo,
        epdsRepository: epdsRepo,
      );

      final result = await service.getRecommendations(userId: 'user_epds_only');

      expect(result.hasQuestionnaire, isFalse);
      expect(result.hasEpds, isTrue);
      expect(result.isPersonalized, isTrue);
      expect(result.topRecommendations.length, equals(3));

      // Subtitle should reflect EPDS screening basis
      expect(result.curationSubtitle(false), contains("wellbeing screening"));
      expect(result.curationSubtitle(true), contains("جذباتی اسکریننگ"));

      // Top recommendations should prioritize sleep activities
      final topIds = result.topRecommendations.map((r) => r.activity.id).toList();
      final sleepActivities = ['five_minute_wind_down', 'protect_one_rest_window', 'bedtime_mind_unload', 'rest_counts_too'];
      final hasSleepActivity = topIds.any((id) => sleepActivities.contains(id));
      expect(hasSleepActivity, isTrue);
    });
  });
}
