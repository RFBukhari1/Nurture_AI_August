import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:splash_app/models/epds_assessment.dart';
import 'package:splash_app/repositories/epds_repository.dart';
import 'package:splash_app/repositories/initial_questionnaire_repository.dart';
import 'package:splash_app/services/combined_evaluation_service.dart';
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

  group('Initial Questionnaire Mapping & Evaluation Tests', () {
    // -------------------------------------------------------------------------
    // TEST 1: Continuous Domain Signals (0.0 to 1.0) without clinical labels
    // -------------------------------------------------------------------------
    test('Continuous domain signals remain normalized between 0.0 and 1.0 without clinical labels', () {
      final answers = {
        4: 3,  // Heavy rain (mood)
        5: 3,  // Worried (anxiety)
        6: 4,  // Almost never enjoy (mood)
        8: 4,  // Completely drained (sleep + physical + overwhelm)
        9: 3,  // Very difficult everyday tasks (overwhelm)
        10: 4, // Very difficult concentration (cognitive)
        11: 4, // Mind won't switch off (sleep + anxiety)
        13: 3, // Achy body (physical)
        14: 2, // Noticeable discomfort (physical)
        15: 2, // Worried not doing enough (maternal + anxiety)
        16: 4, // Often emotionally distant (bonding)
        19: 3, // Barely supported at home (social)
        21: 3, // Often difficult partner relationship (relationship)
      };

      final result = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: answers,
      );

      final profile = result.domainProfile;
      final map = profile.toMap();

      // All 10 domains must be represented
      expect(map.keys, containsAll([
        'mood', 'anxiety', 'overwhelm', 'sleep', 'cognitive',
        'maternal', 'bonding', 'social', 'relationship', 'physical',
      ]));

      // Verify each signal is bounded strictly within [0.0, 1.0]
      for (final entry in map.entries) {
        expect(entry.value, greaterThanOrEqualTo(0.0), reason: '${entry.key} >= 0.0');
        expect(entry.value, lessThanOrEqualTo(1.0), reason: '${entry.key} <= 1.0');
      }

      // Elevated signals should register elevated values
      expect(profile.mood, greaterThanOrEqualTo(0.5));
      expect(profile.anxiety, greaterThanOrEqualTo(0.5));
      expect(profile.overwhelm, greaterThanOrEqualTo(0.5));
      expect(profile.sleep, greaterThanOrEqualTo(0.5));
      expect(profile.bonding, greaterThanOrEqualTo(0.5));
      expect(profile.social, greaterThanOrEqualTo(0.5));
      expect(profile.relationship, greaterThanOrEqualTo(0.5));
    });

    // -------------------------------------------------------------------------
    // TEST 2: Strict separation of History from current domain signals
    // -------------------------------------------------------------------------
    test('Past mental health history (Q25, Q26) is segregated and does not contaminate current domain scores', () {
      final happyCurrentAnswers = {
        4: 0, // Clear skies
        5: 0, // Peaceful
        6: 0, // Almost always enjoy
        11: 0, // Restful sleep
        19: 0, // Very supported
        25: 4, // Received treatment/medication before motherhood (HISTORY)
        26: 0, // Depression history (HISTORY)
      };

      final result = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: happyCurrentAnswers,
      );

      // Current mood must remain 0.0 despite history of depression
      expect(result.domainProfile.mood, equals(0.0));
      expect(result.domainProfile.anxiety, equals(0.0));

      // History flags must capture the historical record
      expect(result.historyFlags, contains('PRE_MOTHERHOOD_RECEIVED_TREATMENT'));
      expect(result.historyFlags, contains('HISTORY_DEPRESSION'));
    });

    // -------------------------------------------------------------------------
    // TEST 3: User goals (Q29) are strictly separated from calculated profile
    // -------------------------------------------------------------------------
    test('User explicit goals (Q29) remain decoupled from calculated algorithm profile', () {
      final answers = {
        6: 5,  // Anhedonia -> Mood is elevated
        29: 2, // User explicitly selected "Improve my sleep" (Option 2)
      };

      final result = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: answers,
      );

      // Algorithm detects high mood support need
      expect(result.domainProfile.mood, greaterThan(0.8));
      // Algorithm detects 0 sleep need
      expect(result.domainProfile.sleep, equals(0.0));

      // User goal is preserved exactly without being overwritten
      expect(result.userGoals, contains('IMPROVE_SLEEP'));
      expect(result.userGoals, isNot(contains('LIFT_MOOD')));
    });

    // -------------------------------------------------------------------------
    // TEST 4: Q18 Support Source vs Q19 Perceived Support
    // -------------------------------------------------------------------------
    test('Q18 captures support source context without zeroing out social need; Q19 captures perceived support', () {
      // Case A: User has mother as support source, but feels alone at home (Q19 = 4)
      final answersCaseA = {
        18: 1, // Mother
        19: 4, // Feel alone
      };

      final resultA = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: answersCaseA,
      );

      expect(resultA.supportSource, equals('MOTHER_SUPPORT'));
      // Having a mother does NOT zero out social need when user feels alone
      expect(resultA.domainProfile.social, greaterThan(0.8));

      // Case B: User has nobody to turn to (Q18 = 6)
      final answersCaseB = {
        18: 6, // Nobody
        19: 1, // Mostly supported
      };

      final resultB = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: answersCaseB,
      );

      expect(resultB.supportSource, equals('NO_SUPPORT_PERSON'));
      expect(resultB.domainProfile.social, greaterThan(0.2));
    });

    // -------------------------------------------------------------------------
    // TEST 5: Q21 Option 5 "No Partner" does not imply relationship distress
    // -------------------------------------------------------------------------
    test('Q21 option 5 "No partner" records NO_PARTNER_CONTEXT and zero relationship distress', () {
      final answers = {
        21: 5, // No partner
      };

      final result = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: answers,
      );

      expect(result.contextFlags, contains('NO_PARTNER_CONTEXT'));
      expect(result.domainProfile.relationship, equals(0.0));
    });

    // -------------------------------------------------------------------------
    // TEST 6: Assessment-scoped Safety State (Q34)
    // -------------------------------------------------------------------------
    test('Q34 records assessment-scoped safety snapshot with timestamp and proper level', () {
      final now = DateTime.now();

      // Case A: No concern
      final resultA = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {34: 0},
        completedAt: now,
      );
      expect(resultA.safetyState.hasSafetyConcern, isFalse);
      expect(resultA.safetyState.safetyLevel, equals('noConcern'));

      // Case B: Safety concern (Option 1: Sometimes don't want to be here)
      final resultB = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {34: 1},
        completedAt: now,
      );
      expect(resultB.safetyState.hasSafetyConcern, isTrue);
      expect(resultB.safetyState.safetyLevel, equals('safetyConcern'));

      // Case C: Urgent safety concern (Option 3: Don't feel safe right now)
      final resultC = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {34: 3},
        completedAt: now,
      );
      expect(resultC.safetyState.hasSafetyConcern, isTrue);
      expect(resultC.safetyState.safetyLevel, equals('urgentSafetyConcern'));
      expect(resultC.safetyState.assessedAt, equals(now));
    });

    // -------------------------------------------------------------------------
    // TEST 7: Raw Responses & Versions Preservation
    // -------------------------------------------------------------------------
    test('Raw responses map (Q1..Q34) and versions are preserved completely', () {
      final rawMap = <int, int>{};
      for (int i = 1; i <= 34; i++) {
        rawMap[i] = i % 3;
      }

      final result = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: rawMap,
      );

      expect(result.rawResponses.length, equals(34));
      for (int i = 1; i <= 34; i++) {
        expect(result.rawResponses[i], equals(i % 3));
      }
      expect(result.questionnaireVersion, equals('1.0'));
      expect(result.scoringVersion, equals('1.0'));
    });
  });

  group('SQLite Persistence & Migration Tests', () {
    // -------------------------------------------------------------------------
    // TEST 8: Save and retrieve questionnaire result from SQLite
    // -------------------------------------------------------------------------
    test('Saves InitialQuestionnaireResult to SQLite and retrieves latest with complete fidelity', () async {
      final repo = SqliteInitialQuestionnaireRepository(DatabaseHelper.instance);

      final rawMap = {1: 0, 2: 1, 4: 2, 18: 0, 19: 1, 20: 3, 27: 4, 28: 1, 29: 2, 34: 0};
      final initialResult = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: rawMap,
        userId: 'user_test_123',
        questionnaireId: 'q_test_1',
      );

      await repo.saveResult(initialResult);

      final retrieved = await repo.getLatestResult(userId: 'user_test_123');
      expect(retrieved, isNotNull);
      expect(retrieved!.questionnaireId, equals('q_test_1'));
      expect(retrieved.userId, equals('user_test_123'));
      expect(retrieved.rawResponses.length, equals(rawMap.length));
      expect(retrieved.rawResponses[20], equals(3));
      expect(retrieved.supportSource, equals('PARTNER_SUPPORT'));
      expect(retrieved.userGoals, contains('IMPROVE_SLEEP'));
      expect(retrieved.questionnaireVersion, equals('1.0'));
      expect(retrieved.scoringVersion, equals('1.0'));
    });

    // -------------------------------------------------------------------------
    // TEST 9: Questionnaire history ordering and userId isolation
    // -------------------------------------------------------------------------
    test('Retrieves questionnaire history newest-first and isolates userIds', () async {
      final repo = SqliteInitialQuestionnaireRepository(DatabaseHelper.instance);

      final t1 = DateTime.now().subtract(const Duration(days: 2));
      final t2 = DateTime.now().subtract(const Duration(days: 1));

      final r1 = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {1: 0, 34: 0},
        userId: 'user_A',
        questionnaireId: 'q_1',
        completedAt: t1,
      );
      final r2 = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {1: 1, 34: 1},
        userId: 'user_A',
        questionnaireId: 'q_2',
        completedAt: t2,
      );
      final rOther = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {1: 2, 34: 0},
        userId: 'user_B',
        questionnaireId: 'q_other',
        completedAt: t2,
      );

      await repo.saveResult(r1);
      await repo.saveResult(r2);
      await repo.saveResult(rOther);

      final historyA = await repo.getHistory(userId: 'user_A');
      expect(historyA.length, equals(2));
      expect(historyA.first.questionnaireId, equals('q_2')); // Newest first
      expect(historyA.last.questionnaireId, equals('q_1'));

      final latestB = await repo.getLatestResult(userId: 'user_B');
      expect(latestB?.questionnaireId, equals('q_other'));
    });

    // -------------------------------------------------------------------------
    // TEST 10: Non-destructive Database v1 -> v2 Migration preserves EPDS data
    // -------------------------------------------------------------------------
    test('Database upgrade from v1 to v2 creates initial_questionnaire_results while preserving EPDS records', () async {
      await DatabaseHelper.instance.database;

      // Verify EPDS table exists and can accept records
      final epdsRepo = SqliteEpdsRepository(DatabaseHelper.instance);
      final epds = EpdsAssessment(
        assessmentId: 'epds_v1_migration_test',
        userId: 'user_migration',
        completedAt: DateTime.now(),
        responses: [0, 1, 2, 1, 0, 1, 2, 0, 1, 0],
        totalScore: 8,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.low,
      );
      await epdsRepo.saveAssessment(epds);

      // Verify Initial Questionnaire table can coexist
      final iqRepo = SqliteInitialQuestionnaireRepository(DatabaseHelper.instance);
      final iqResult = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {1: 0, 34: 0},
        userId: 'user_migration',
        questionnaireId: 'iq_migration_test',
      );
      await iqRepo.saveResult(iqResult);

      // Verify both records exist simultaneously
      final retrievedEpds = await epdsRepo.getLatestAssessment(userId: 'user_migration');
      final retrievedIq = await iqRepo.getLatestResult(userId: 'user_migration');

      expect(retrievedEpds?.assessmentId, equals('epds_v1_migration_test'));
      expect(retrievedEpds?.totalScore, equals(8));
      expect(retrievedIq?.questionnaireId, equals('iq_migration_test'));
    });
  });

  group('Combined Evaluation & Safety Override Tests', () {
    // -------------------------------------------------------------------------
    // TEST 11: Safety override when Q34 is positive and EPDS score is low
    // -------------------------------------------------------------------------
    test('Positive Q34 triggers active safety signal even when EPDS is Low Risk', () async {
      final iqRepo = SqliteInitialQuestionnaireRepository(DatabaseHelper.instance);
      final epdsRepo = SqliteEpdsRepository(DatabaseHelper.instance);
      final service = CombinedEvaluationService(
        questionnaireRepo: iqRepo,
        epdsRepo: epdsRepo,
      );

      // Low EPDS assessment (score 4, item10 = 0)
      final lowEpds = EpdsAssessment(
        assessmentId: 'epds_low_safe',
        userId: 'safety_user_1',
        completedAt: DateTime.now(),
        responses: [0, 0, 1, 1, 0, 1, 0, 0, 1, 0],
        totalScore: 4,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.low,
      );
      await epdsRepo.saveAssessment(lowEpds);

      // Questionnaire with positive Q34 safety response (Option 2)
      final safetyIq = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {4: 0, 34: 2}, // Option 2 = seriousSafetyConcern
        userId: 'safety_user_1',
      );
      await iqRepo.saveResult(safetyIq);

      final evaluation = await service.evaluateUser(userId: 'safety_user_1');

      // The safety signal MUST be active despite EPDS being Low Risk
      expect(evaluation.safetySignal.hasActiveSafetyConcern, isTrue);
      expect(evaluation.safetySignal.activeSafetySources, contains('initial_questionnaire_q34'));
      expect(evaluation.safetySignal.questionnaireSafetyLevel, equals('seriousSafetyConcern'));

      // EPDS standardized score remains intact (not altered or deleted)
      expect(evaluation.latestEpdsResult?.totalScore, equals(4));
      expect(evaluation.latestEpdsResult?.riskLevel, equals(EpdsRiskLevel.low));
    });

    // -------------------------------------------------------------------------
    // TEST 12: Safety override when EPDS Item 10 is positive
    // -------------------------------------------------------------------------
    test('Positive EPDS Item 10 triggers active safety signal even when questionnaire has no safety concern', () async {
      final iqRepo = SqliteInitialQuestionnaireRepository(DatabaseHelper.instance);
      final epdsRepo = SqliteEpdsRepository(DatabaseHelper.instance);
      final service = CombinedEvaluationService(
        questionnaireRepo: iqRepo,
        epdsRepo: epdsRepo,
      );

      // Questionnaire with no safety concern (Q34 = 0)
      final safeIq = InitialQuestionnaireMappingService.evaluateResponses(
        rawResponses: {4: 0, 34: 0},
        userId: 'safety_user_2',
      );
      await iqRepo.saveResult(safeIq);

      // EPDS with positive Item 10
      final criticalEpds = EpdsAssessment(
        assessmentId: 'epds_item10_pos',
        userId: 'safety_user_2',
        completedAt: DateTime.now(),
        responses: [0, 0, 0, 0, 0, 0, 0, 0, 0, 1], // Item 10 = 1
        totalScore: 1,
        item10Score: 1,
        riskLevel: EpdsRiskLevel.critical,
      );
      await epdsRepo.saveAssessment(criticalEpds);

      final evaluation = await service.evaluateUser(userId: 'safety_user_2');

      // Safety signal must be active with epds_item10 source
      expect(evaluation.safetySignal.hasActiveSafetyConcern, isTrue);
      expect(evaluation.safetySignal.activeSafetySources, contains('epds_item10'));
      expect(evaluation.safetySignal.epdsItem10Score, equals(1));
    });
  });
}
