import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:splash_app/models/activity.dart';
import 'package:splash_app/models/mood_entry.dart';
import 'package:splash_app/repositories/activity_repository.dart';
import 'package:splash_app/repositories/epds_repository.dart';
import 'package:splash_app/repositories/initial_questionnaire_repository.dart';
import 'package:splash_app/services/activity_recommendation_service.dart';
import 'package:splash_app/services/database_helper.dart';
import 'package:splash_app/services/initial_questionnaire_mapping_service.dart';
import 'package:splash_app/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveTempDir;

  setUpAll(() async {
    sqfliteFfiInit();
    hiveTempDir = await Directory.systemTemp.createTemp('nurture_ai_hive_test_');
    Hive.init(hiveTempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    if (await hiveTempDir.exists()) {
      await hiveTempDir.delete(recursive: true);
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    DatabaseHelper.instance.resetForTesting(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  group('Initial Questionnaire Personalization & Offline Isolation Tests', () {
    test(
      '1. Two users with different onboarding preferences receive different recommendations for identical mood, energy, and time',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final epdsRepo = LocalEpdsRepository();
        final actRepo = LocalActivityRepository();

        // User A: Quiet/solo indoor, wants to calm anxiety
        final userAResult = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'user_a',
          rawResponses: const {
            3: 3, // Just me and my baby (solo)
            27: 9, // Quiet time alone
            29: 1, // Calm my anxiety
            34: 0,
          },
        );
        await qRepo.saveResult(userAResult);

        // User B: Social/talking, wants to feel less alone
        final userBResult = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'user_b',
          rawResponses: const {
            3: 1, // Extended family
            19: 3, // Barely supported
            27: 0, // Talking to someone
            29: 4, // Feel less alone
            34: 0,
          },
        );
        await qRepo.saveResult(userBResult);

        final service = ActivityRecommendationService(
          activityRepository: actRepo,
          questionnaireRepository: qRepo,
          epdsRepository: epdsRepo,
        );

        final recA = await service.getRecommendations(
          userId: 'user_a',
          currentMood: 'sad',
          energyLevel: 3,
          availableTimeMinutes: 10,
        );
        final recB = await service.getRecommendations(
          userId: 'user_b',
          currentMood: 'sad',
          energyLevel: 3,
          availableTimeMinutes: 10,
        );

        final idsA = recA.topRecommendations.map((r) => r.activity.id).toList();
        final idsB = recB.topRecommendations.map((r) => r.activity.id).toList();

        expect(idsA, isNot(equals(idsB)));
        expect(idsB.any((id) => const {
              'send_one_message',
              'find_your_person',
              'village_check_in',
              'ask_for_one_small_help',
            }.contains(id)), isTrue);
      },
    );

    test(
      '2. Indoor/quiet preference + stressed mood + low energy + 10 min avoids outdoor movement',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
        );

        final qResult = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'user_indoor',
          rawResponses: const {
            27: 9, // Quiet time alone (indoor/solo)
            29: 9, // Manage stress
            34: 0,
          },
        );
        await qRepo.saveResult(qResult);

        final rec = await service.getRecommendations(
          userId: 'user_indoor',
          currentMood: 'stressed',
          energyLevel: 1,
          availableTimeMinutes: 10,
        );

        final ids = rec.topRecommendations.map((r) => r.activity.id).toList();
        expect(ids, isNot(contains('gentle_movement_break')));
        for (final r in rec.topRecommendations) {
          expect(r.activity.estimatedMinutes, lessThanOrEqualTo(10));
        }
      },
    );

    test(
      '3. Individual (quiet) vs social (talking) preferences steer social vs solo activities',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
        );

        final soloQ = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'solo_user',
          rawResponses: const {27: 9, 29: 3, 34: 0}, // Quiet time, quiet overthinking
        );
        final socialQ = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'social_user',
          rawResponses: const {27: 0, 29: 4, 34: 0}, // Talking, feel less alone
        );
        await qRepo.saveResult(soloQ);
        await qRepo.saveResult(socialQ);

        final soloRec = await service.getRecommendations(
          userId: 'solo_user',
          currentMood: 'stressed',
          energyLevel: 3,
          availableTimeMinutes: 15,
        );
        final socialRec = await service.getRecommendations(
          userId: 'social_user',
          currentMood: 'stressed',
          energyLevel: 3,
          availableTimeMinutes: 15,
        );

        expect(
          soloRec.topRecommendations.any((r) => r.activity.id == 'send_one_message'),
          isFalse,
        );
        expect(
          socialRec.topRecommendations.any((r) => const {
                'send_one_message',
                'find_your_person',
                'village_check_in',
                'ask_for_one_small_help',
              }.contains(r.activity.id)),
          isTrue,
        );
      },
    );

    test(
      '4. Creative interests (Q27=7) boost creative & reflective activities',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
        );

        final creativeQ = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'creative_user',
          rawResponses: const {
            27: 7, // Creating something
            29: 10, // Understand my feelings better
            34: 0,
          },
        );
        await qRepo.saveResult(creativeQ);

        final rec = await service.getRecommendations(
          userId: 'creative_user',
          currentMood: 'sad',
          energyLevel: 3,
          availableTimeMinutes: 30,
        );

        final hasCreative = rec.topRecommendations
            .any((r) => r.activity.copingPreferences.contains('creative'));
        expect(hasCreative, isTrue);
      },
    );

    test(
      '5. Mood and energy still influence recommendations for the same onboarding profile',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
        );

        final qResult = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'mood_shift_user',
          rawResponses: const {27: 5, 29: 9, 34: 0}, // Self-care, manage stress
        );
        await qRepo.saveResult(qResult);

        final anxiousLowEnergy = await service.getRecommendations(
          userId: 'mood_shift_user',
          currentMood: 'anxious',
          energyLevel: 1,
          availableTimeMinutes: 10,
        );
        final lonelyHighEnergy = await service.getRecommendations(
          userId: 'mood_shift_user',
          currentMood: 'lonely',
          energyLevel: 4,
          availableTimeMinutes: 10,
        );

        final idsAnxious = anxiousLowEnergy.topRecommendations.map((r) => r.activity.id).toList();
        final idsLonely = lonelyHighEnergy.topRecommendations.map((r) => r.activity.id).toList();

        expect(idsAnxious, isNot(equals(idsLonely)));
        expect(
          lonelyHighEnergy.topRecommendations.any(
            (r) =>
                r.activity.category == ActivityCategory.socialSupport ||
                r.activity.goals.contains('feel_less_alone'),
          ),
          isTrue,
        );
      },
    );

    test(
      '6. Available time is respected: activities exceeding availableTimeMinutes are excluded',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
        );

        final qResult = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'time_user',
          rawResponses: const {27: 4, 29: 9, 34: 0},
        );
        await qRepo.saveResult(qResult);

        final rec = await service.getRecommendations(
          userId: 'time_user',
          currentMood: 'stressed',
          energyLevel: 2,
          availableTimeMinutes: 3,
        );

        expect(rec.topRecommendations.length, equals(3));
        for (final r in rec.topRecommendations) {
          expect(r.activity.estimatedMinutes, lessThanOrEqualTo(3));
        }
      },
    );

    test(
      '7. Physical discomfort (Q14=4) and no-partner (Q21=5) constraints are respected',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
        );

        final constrainedQ = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'constrained_user',
          rawResponses: const {
            13: 3, // Achy or uncomfortable
            14: 4, // Ongoing health problem
            21: 5, // No partner
            27: 3, // Even if user likes going outside
            29: 7, // Have more energy
            34: 0,
          },
        );
        await qRepo.saveResult(constrainedQ);

        final rec = await service.getRecommendations(
          userId: 'constrained_user',
          currentMood: 'tired',
          energyLevel: 2,
          availableTimeMinutes: 10,
        );

        final ids = rec.topRecommendations.map((r) => r.activity.id).toList();
        expect(ids, isNot(contains('gentle_movement_break')));
        expect(ids, isNot(contains('say_what_i_need')));
        expect(ids, isNot(contains('one_specific_ask')));
      },
    );

    test(
      '8 & 9. Offline Hive caching works and switching accounts never mixes questionnaire responses',
      () async {
        // Simulate Hive initialized in LocalStorageService
        await LocalStorageService.instance.initialize();

        final qRepo = LocalInitialQuestionnaireRepository();

        final user1Q = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'uid_account_1',
          rawResponses: const {27: 7, 29: 0, 34: 0}, // Creative, lift mood
        );
        await qRepo.saveResult(user1Q);

        // Verify Hive cached uid_account_1
        final cachedUser1 = await LocalStorageService.instance
            .getCachedInitialQuestionnaireResult('uid_account_1');
        expect(cachedUser1, isNotNull);
        expect(cachedUser1!.userId, equals('uid_account_1'));
        expect(cachedUser1.copingPreferences, contains('CREATIVE'));

        // Switch to uid_account_2 (who has NOT completed the questionnaire)
        final cachedUser2 = await qRepo.getLatestResult(userId: 'uid_account_2');
        expect(cachedUser2, isNull);

        // Recommendations for uid_account_2 must NOT use uid_account_1's creative preference
        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
          moodFetcher: ({String? userId}) async => null,
        );
        final rec2 = await service.getRecommendations(userId: 'uid_account_2');
        expect(rec2.hasQuestionnaire, isFalse);
        expect(rec2.isPersonalized, isFalse);
      },
    );

    test(
      '10. Updating preferences changes subsequent recommendations immediately',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
        );

        // Initial preference: Improve sleep + quiet
        final firstQ = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'updating_user',
          completedAt: DateTime(2026, 1, 1),
          rawResponses: const {27: 9, 29: 2, 34: 0},
        );
        await qRepo.saveResult(firstQ);

        final firstRec = await service.getRecommendations(
          userId: 'updating_user',
          currentMood: 'calm',
          energyLevel: 3,
          availableTimeMinutes: 15,
        );

        // Updated preference: Talking + feel less alone
        final updatedQ = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'updating_user',
          completedAt: DateTime(2026, 1, 2),
          rawResponses: const {27: 0, 29: 4, 34: 0},
        );
        await qRepo.saveResult(updatedQ);

        final secondRec = await service.getRecommendations(
          userId: 'updating_user',
          currentMood: 'calm',
          energyLevel: 3,
          availableTimeMinutes: 15,
        );

        final firstIds = firstRec.topRecommendations.map((r) => r.activity.id).toList();
        final secondIds = secondRec.topRecommendations.map((r) => r.activity.id).toList();
        expect(secondIds, isNot(equals(firstIds)));
        expect(
          secondRec.topRecommendations.any(
            (r) =>
                r.activity.category == ActivityCategory.socialSupport ||
                r.activity.goals.contains('feel_less_alone'),
          ),
          isTrue,
        );
      },
    );

    test(
      'MoodEntry fetched via moodFetcher combines seamlessly with saved questionnaire',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final qResult = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'mood_fetcher_user',
          rawResponses: const {27: 9, 29: 9, 34: 0},
        );
        await qRepo.saveResult(qResult);

        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
          moodFetcher: ({String? userId}) async => MoodEntry(
            id: 'm1',
            userId: userId ?? 'mood_fetcher_user',
            mood: 'anxious',
            energyLevel: 1,
            availableTimeMinutes: 5,
            timestamp: DateTime.now(),
            createdAt: DateTime.now(),
          ),
        );

        final rec = await service.getRecommendations(userId: 'mood_fetcher_user');
        expect(rec.hasQuestionnaire, isTrue);
        expect(rec.isPersonalized, isTrue);
        expect(rec.topRecommendations.length, equals(3));
        for (final r in rec.topRecommendations) {
          expect(r.activity.estimatedMinutes, lessThanOrEqualTo(5));
        }
        // Should have unique categories and no duplicates
        final ids = rec.topRecommendations.map((r) => r.activity.id).toSet();
        expect(ids.length, equals(3));
      },
    );

    test(
      'Expanded 125-activity library surfaces new creativeExpression activities when user selects creative coping',
      () async {
        final qRepo = LocalInitialQuestionnaireRepository();
        final qResult = InitialQuestionnaireMappingService.evaluateResponses(
          userId: 'expanded_creative_user',
          rawResponses: const {
            27: 7, // Creating something
            29: 0, // Lift my mood
            34: 0,
          },
        );
        await qRepo.saveResult(qResult);

        final service = ActivityRecommendationService(
          activityRepository: LocalActivityRepository(),
          questionnaireRepository: qRepo,
          epdsRepository: LocalEpdsRepository(),
        );

        final rec = await service.getRecommendations(
          userId: 'expanded_creative_user',
          currentMood: 'calm',
          energyLevel: 3,
          availableTimeMinutes: 10,
        );

        final hasNewCreative = rec.topRecommendations.any(
          (r) => r.activity.category == ActivityCategory.creativeExpression,
        );
        expect(hasNewCreative, isTrue);
      },
    );
  });
}
