import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:splash_app/models/epds_assessment.dart';
import 'package:splash_app/services/database_helper.dart';
import 'package:splash_app/services/epds_scoring_service.dart';
import 'package:splash_app/repositories/epds_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DatabaseHelper.instance.resetForTesting(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  group('NurtureAI EPDS Scoring & Validation Tests', () {
    // -------------------------------------------------------------------------
    // TEST 1: All responses produce the expected clinical scores
    // -------------------------------------------------------------------------
    test('TEST 1: All responses produce the expected clinical scores', () {
      // Case A: Maximum possible depression score (30)
      // Q1, Q2, Q5 option 3 = 3 each (9)
      // Q3, Q4, Q6, Q7, Q8, Q9, Q10 option 0 = 3 each (21)
      // Total = 30
      final maxScoreResponses = [3, 3, 0, 0, 3, 0, 0, 0, 0, 0];
      expect(EpdsScoringService.calculateTotalScore(maxScoreResponses), equals(30));

      // Case B: Minimum possible depression score (0) - All positive emotions
      // Q1, Q2, Q5 option 0 = 0 each
      // Q3, Q4, Q6, Q7, Q8, Q9, Q10 option 3 = 0 each ("Never" / "No, not at all")
      // Total = 0
      final minScoreResponses = [0, 0, 3, 3, 0, 3, 3, 3, 3, 3];
      expect(EpdsScoringService.calculateTotalScore(minScoreResponses), equals(0));
      expect(EpdsScoringService.getItem10Score(minScoreResponses), equals(0));
    });

    // -------------------------------------------------------------------------
    // TEST 2: Item 1 scoring
    // -------------------------------------------------------------------------
    test('TEST 2: Item 1 scoring matches kEpdsQuestions points [0, 1, 2, 3]', () {
      expect(EpdsScoringService.scoreItem(0, 0), equals(0)); // As much as I always could
      expect(EpdsScoringService.scoreItem(0, 1), equals(1));
      expect(EpdsScoringService.scoreItem(0, 2), equals(2));
      expect(EpdsScoringService.scoreItem(0, 3), equals(3)); // Not at all
    });

    // -------------------------------------------------------------------------
    // TEST 3: Item 2 scoring
    // -------------------------------------------------------------------------
    test('TEST 3: Item 2 scoring matches kEpdsQuestions points [0, 1, 2, 3]', () {
      expect(EpdsScoringService.scoreItem(1, 0), equals(0)); // As much as I ever did
      expect(EpdsScoringService.scoreItem(1, 1), equals(1));
      expect(EpdsScoringService.scoreItem(1, 2), equals(2));
      expect(EpdsScoringService.scoreItem(1, 3), equals(3)); // Hardly at all
    });

    // -------------------------------------------------------------------------
    // TEST 4: Item 4 and Item 10 scoring
    // -------------------------------------------------------------------------
    test('TEST 4: Item 4 and Item 10 scoring match kEpdsQuestions points [3, 2, 1, 0]', () {
      expect(EpdsScoringService.scoreItem(3, 0), equals(3)); // Yes, most of the time
      expect(EpdsScoringService.scoreItem(3, 3), equals(0)); // No, never

      expect(EpdsScoringService.scoreItem(9, 0), equals(3)); // Yes, quite often
      expect(EpdsScoringService.scoreItem(9, 1), equals(2)); // Sometimes
      expect(EpdsScoringService.scoreItem(9, 2), equals(1)); // Hardly ever
      expect(EpdsScoringService.scoreItem(9, 3), equals(0)); // Never
    });

    // -------------------------------------------------------------------------
    // TEST 5: Low Risk: score 0–9 + Item 10 negative
    // -------------------------------------------------------------------------
    test('TEST 5: Low Risk: score 0–9 + Item 10 negative', () {
      // Total score = 0, Item 10 = 0
      final risk0 = EpdsScoringService.classifyRisk(totalScore: 0, item10Score: 0);
      expect(risk0, equals(EpdsRiskLevel.low));
      expect(risk0.displayName, equals('Low Risk'));
      expect(risk0.actionGuidance, equals('Standard wellness tracking'));

      // Total score = 9, Item 10 = 0 (boundary)
      final risk9 = EpdsScoringService.classifyRisk(totalScore: 9, item10Score: 0);
      expect(risk9, equals(EpdsRiskLevel.low));
    });

    // -------------------------------------------------------------------------
    // TEST 6: Moderate Risk: score 10–12 + Item 10 negative
    // -------------------------------------------------------------------------
    test('TEST 6: Moderate Risk: score 10–12 + Item 10 negative', () {
      for (int score = 10; score <= 12; score++) {
        final risk = EpdsScoringService.classifyRisk(totalScore: score, item10Score: 0);
        expect(risk, equals(EpdsRiskLevel.moderate));
        expect(risk.displayName, equals('Moderate Risk'));
        expect(risk.actionGuidance, equals('Grounding/wellness toolkit guidance'));
      }
    });

    // -------------------------------------------------------------------------
    // TEST 7: High Risk: score >= 13 + Item 10 negative
    // -------------------------------------------------------------------------
    test('TEST 7: High Risk: score >= 13 + Item 10 negative', () {
      final scores = [13, 14, 20, 25, 30];
      for (final score in scores) {
        final risk = EpdsScoringService.classifyRisk(totalScore: score, item10Score: 0);
        expect(risk, equals(EpdsRiskLevel.high));
        expect(risk.displayName, equals('High Risk'));
        expect(risk.actionGuidance, equals('Clinical/professional support referral guidance'));
      }
    });

    // -------------------------------------------------------------------------
    // TEST 8: Critical Risk: Item 10 positive regardless of total score
    // -------------------------------------------------------------------------
    test('TEST 8: Critical Risk: Item 10 positive regardless of total score', () {
      // Low total score (e.g. 2 or 5) but Item 10 is positive -> Critical Risk!
      final criticalLowScore = EpdsScoringService.classifyRisk(totalScore: 3, item10Score: 1);
      expect(criticalLowScore, equals(EpdsRiskLevel.critical));
      expect(criticalLowScore.displayName, equals('Critical Risk'));
      expect(criticalLowScore.actionGuidance, equals('Immediate Crisis/Safety pathway'));

      // Moderate score with Item 10 positive -> Critical Risk!
      final criticalModScore = EpdsScoringService.classifyRisk(totalScore: 11, item10Score: 2);
      expect(criticalModScore, equals(EpdsRiskLevel.critical));

      // High score with Item 10 positive -> Critical Risk!
      final criticalHighScore = EpdsScoringService.classifyRisk(totalScore: 22, item10Score: 3);
      expect(criticalHighScore, equals(EpdsRiskLevel.critical));
    });

    // -------------------------------------------------------------------------
    // TEST 9: Assessment cannot be saved if a question is unanswered
    // -------------------------------------------------------------------------
    test('TEST 9: Assessment cannot be saved if a question is unanswered', () {
      // Missing questions (< 10 items)
      expect(
        () => EpdsScoringService.validateResponses([0, 1, 2, 3, 0]),
        throwsArgumentError,
      );

      // Null entry in responses
      expect(
        () => EpdsScoringService.validateResponses([0, 1, 2, null, 0, 1, 2, 3, 0, 1]),
        throwsArgumentError,
      );

      // Out of range value
      expect(
        () => EpdsScoringService.validateResponses([0, 1, 2, 3, 0, 1, 2, 3, 0, 4]),
        throwsArgumentError,
      );
    });

    // -------------------------------------------------------------------------
    // TEST 10: Clean-state SQLite database creation, table verification, insertion, and retrieval
    // -------------------------------------------------------------------------
    test('TEST 10: Clean-state SQLite database creates table, inserts multiple assessments, and retrieves with 100% field fidelity', () async {
      final repository = SqliteEpdsRepository();

      // Clean state check: history is initially empty
      final initialHistory = await repository.getAssessmentHistory(userId: 'user_fatima');
      expect(initialHistory, isEmpty);

      // Create Assessment 1 (Low Risk)
      final a1 = EpdsAssessment(
        assessmentId: 'epds_clean_001',
        userId: 'user_fatima',
        completedAt: DateTime(2026, 9, 15, 14, 30, 45),
        responses: const [0, 0, 3, 3, 0, 3, 3, 3, 3, 3], // score 0, Q10 = 0
        totalScore: 0,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.low,
      );

      // Create Assessment 2 (Moderate Risk)
      final a2 = EpdsAssessment(
        assessmentId: 'epds_clean_002',
        userId: 'user_fatima',
        completedAt: DateTime(2026, 9, 20, 18, 15, 00),
        responses: const [1, 1, 2, 2, 1, 2, 2, 1, 0, 3], // score 12, Q10 = 0
        totalScore: 12,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.moderate,
      );

      // Create Assessment 3 (Critical Risk with Item 10 positive)
      final a3 = EpdsAssessment(
        assessmentId: 'epds_clean_003',
        userId: 'user_fatima',
        completedAt: DateTime(2026, 9, 22, 09, 45, 10),
        responses: const [3, 2, 1, 0, 3, 2, 1, 0, 3, 0], // Q10 = option 0 ("Yes, quite often" = 3)
        totalScore: 18,
        item10Score: 3,
        riskLevel: EpdsRiskLevel.critical,
      );

      // Insert all three into SQLite
      await repository.saveAssessment(a1);
      await repository.saveAssessment(a2);
      await repository.saveAssessment(a3);

      // Retrieve all history
      final history = await repository.getAssessmentHistory(userId: 'user_fatima');
      expect(history.length, equals(3));

      // Retrieve latest
      final latest = await repository.getLatestAssessment(userId: 'user_fatima');
      expect(latest, isNotNull);
      expect(latest!.assessmentId, equals('epds_clean_003'));

      // Verify 100% exact field fidelity for Assessment 1
      final retrievedA1 = history.firstWhere((e) => e.assessmentId == 'epds_clean_001');
      expect(retrievedA1.assessmentId, equals(a1.assessmentId));
      expect(retrievedA1.userId, equals(a1.userId));
      expect(retrievedA1.completedAt, equals(a1.completedAt));
      expect(retrievedA1.responses, equals(a1.responses));
      expect(retrievedA1.responses.length, equals(10));
      expect(retrievedA1.totalScore, equals(a1.totalScore));
      expect(retrievedA1.item10Score, equals(a1.item10Score));
      expect(retrievedA1.riskLevel, equals(a1.riskLevel));

      // Verify 100% exact field fidelity for Assessment 2
      final retrievedA2 = history.firstWhere((e) => e.assessmentId == 'epds_clean_002');
      expect(retrievedA2.assessmentId, equals(a2.assessmentId));
      expect(retrievedA2.userId, equals(a2.userId));
      expect(retrievedA2.completedAt, equals(a2.completedAt));
      expect(retrievedA2.responses, equals(a2.responses));
      expect(retrievedA2.responses.length, equals(10));
      expect(retrievedA2.totalScore, equals(a2.totalScore));
      expect(retrievedA2.item10Score, equals(a2.item10Score));
      expect(retrievedA2.riskLevel, equals(a2.riskLevel));

      // Verify 100% exact field fidelity for Assessment 3
      final retrievedA3 = history.firstWhere((e) => e.assessmentId == 'epds_clean_003');
      expect(retrievedA3.assessmentId, equals(a3.assessmentId));
      expect(retrievedA3.userId, equals(a3.userId));
      expect(retrievedA3.completedAt, equals(a3.completedAt));
      expect(retrievedA3.responses, equals(a3.responses));
      expect(retrievedA3.responses.length, equals(10));
      expect(retrievedA3.totalScore, equals(a3.totalScore));
      expect(retrievedA3.item10Score, equals(a3.item10Score));
      expect(retrievedA3.riskLevel, equals(a3.riskLevel));
    });

    // -------------------------------------------------------------------------
    // TEST 11: Multiple assessments stored and retrieved in chronological order
    // -------------------------------------------------------------------------
    test('TEST 11: Multiple assessments stored and retrieved in chronological order', () async {
      final repository = SqliteEpdsRepository();
      await repository.clearHistory(userId: 'user_aisha');

      // Assessment 1: 1 month ago
      final a1 = EpdsScoringService.evaluateAssessment(
        assessmentId: 'a1',
        userId: 'user_aisha',
        responses: [3, 3, 0, 0, 3, 0, 0, 0, 0, 0], // score 30, high risk
        completedAt: DateTime(2026, 8, 1),
      );

      // Assessment 2: 2 weeks ago
      final a2 = EpdsScoringService.evaluateAssessment(
        assessmentId: 'a2',
        userId: 'user_aisha',
        responses: [1, 1, 2, 2, 1, 2, 2, 2, 2, 3], // moderate score, Item 10 = 0
        completedAt: DateTime(2026, 8, 15),
      );

      // Assessment 3: Today
      final a3 = EpdsScoringService.evaluateAssessment(
        assessmentId: 'a3',
        userId: 'user_aisha',
        responses: [0, 0, 3, 3, 0, 3, 3, 3, 3, 3], // score 0, low risk
        completedAt: DateTime(2026, 9, 1),
      );

      // Save in random order
      await repository.saveAssessment(a2);
      await repository.saveAssessment(a1);
      await repository.saveAssessment(a3);

      final history = await repository.getAssessmentHistory(userId: 'user_aisha');
      expect(history.length, equals(3));

      // Should be sorted newest first: a3 (Sept 1), a2 (Aug 15), a1 (Aug 1)
      expect(history[0].assessmentId, equals('a3'));
      expect(history[1].assessmentId, equals('a2'));
      expect(history[2].assessmentId, equals('a1'));

      final latest = await repository.getLatestAssessment(userId: 'user_aisha');
      expect(latest!.assessmentId, equals('a3'));
      expect(latest.totalScore, equals(0));
      expect(latest.riskLevel, equals(EpdsRiskLevel.low));

      // Verify clearHistory removes records
      await repository.clearHistory(userId: 'user_aisha');
      final cleared = await repository.getAssessmentHistory(userId: 'user_aisha');
      expect(cleared, isEmpty);
    });

    // -------------------------------------------------------------------------
    // TEST 12: One-time automatic migration from SharedPreferences to SQLite
    // -------------------------------------------------------------------------
    test('TEST 12: One-time automatic migration transfers legacy SharedPreferences data to SQLite without loss', () async {
      // 1. Simulate legacy SharedPreferences data
      final legacyAssessment = EpdsAssessment(
        assessmentId: 'legacy_sp_001',
        userId: 'user_legacy',
        completedAt: DateTime(2026, 9, 10, 12, 0, 0),
        responses: const [0, 1, 2, 3, 0, 1, 2, 3, 0, 3],
        totalScore: 12,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.moderate,
      );

      final legacyJson = '[${jsonEncode(legacyAssessment.toJson())}]';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('nurture_ai_epds_assessments', legacyJson);
      expect(prefs.getBool('nurture_ai_epds_migrated_to_sqlite'), isNull);

      // 2. Initialize SqliteEpdsRepository and perform a read
      final repository = SqliteEpdsRepository();
      final history = await repository.getAssessmentHistory(userId: 'user_legacy');

      // 3. Confirm migrated into SQLite
      expect(history.length, equals(1));
      expect(history.first.assessmentId, equals('legacy_sp_001'));
      expect(history.first.totalScore, equals(12));
      expect(history.first.item10Score, equals(0));
      expect(history.first.riskLevel, equals(EpdsRiskLevel.moderate));

      // 4. Confirm migration flag set and legacy data preserved
      expect(prefs.getBool('nurture_ai_epds_migrated_to_sqlite'), isTrue);
      expect(prefs.getString('nurture_ai_epds_assessments'), equals(legacyJson));
    });

    // -------------------------------------------------------------------------
    // Configurable Assessment Interval Test
    // -------------------------------------------------------------------------
    test('Assessment interval check allows immediate re-assessment by default and respects custom intervals', () {
      final past10Days = DateTime(2026, 9, 10);
      final currentDate = DateTime(2026, 9, 20);

      // Default is Duration.zero (allows immediate re-assessment)
      expect(
        EpdsScoringService.canTakeNewAssessment(
          lastAssessmentDate: past10Days,
          currentDate: currentDate,
        ),
        isTrue,
      );

      // With custom 14-day interval, 10 days elapsed is false
      expect(
        EpdsScoringService.canTakeNewAssessment(
          lastAssessmentDate: past10Days,
          interval: const Duration(days: 14),
          currentDate: currentDate,
        ),
        isFalse,
      );

      // With custom 14-day interval, 15 days elapsed is true
      final past15Days = DateTime(2026, 9, 5);
      expect(
        EpdsScoringService.canTakeNewAssessment(
          lastAssessmentDate: past15Days,
          interval: const Duration(days: 14),
          currentDate: currentDate,
        ),
        isTrue,
      );
    });
  });
}
