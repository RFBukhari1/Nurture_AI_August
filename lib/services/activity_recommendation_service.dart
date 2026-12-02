import 'package:firebase_auth/firebase_auth.dart';

import '../models/activity.dart';
import '../models/initial_questionnaire_result.dart';
import '../models/mood_entry.dart';
import '../repositories/activity_repository.dart';
import '../repositories/epds_repository.dart';
import '../repositories/initial_questionnaire_repository.dart';
import 'explainable_wellness_service.dart';
import 'initial_questionnaire_mapping_service.dart';
import 'mood_service.dart';

typedef MoodFetcher = Future<MoodEntry?> Function({String? userId});

/// Wraps an activity with its explainable recommendation reason and internal ranking score.
///
/// NOTE: The [internalScore] is strictly an internal ranking heuristic.
/// It must NEVER be displayed to the user as a clinical score or diagnostic percentage.
class RecommendedActivity {
  final Activity activity;
  final double internalScore;
  final String explanationEn;
  final String explanationUr;
  final bool isSafeFallback;

  const RecommendedActivity({
    required this.activity,
    required this.internalScore,
    required this.explanationEn,
    required this.explanationUr,
    this.isSafeFallback = false,
  });

  String localizedExplanation(bool isUrdu) =>
      isUrdu ? explanationUr : explanationEn;
}

/// The evaluation result returned to the UI by the [ActivityRecommendationService].
class ActivityRecommendationResult {
  /// Top 3 recommended activities for the "For You" section
  final List<RecommendedActivity> topRecommendations;

  /// Whether an active safety concern was flagged in the latest assessment snapshot
  final bool hasActiveSafetyConcern;

  /// Human-friendly safety pathway headline / guidance if safety is flagged
  final String? safetyMessageEn;
  final String? safetyMessageUr;

  /// Whether the recommendations are personalized based on a completed check-in or screening
  final bool isPersonalized;

  /// Whether the user has a completed Initial Questionnaire
  final bool hasQuestionnaire;

  /// Whether the user has a completed EPDS screening
  final bool hasEpds;

  /// Greeting adapted by user's Q30 tone preference
  final String greetingEn;
  final String greetingUr;

  const ActivityRecommendationResult({
    required this.topRecommendations,
    this.hasActiveSafetyConcern = false,
    this.safetyMessageEn,
    this.safetyMessageUr,
    this.isPersonalized = false,
    this.hasQuestionnaire = false,
    this.hasEpds = false,
    required this.greetingEn,
    required this.greetingUr,
  });

  String localizedGreeting(bool isUrdu) => isUrdu ? greetingUr : greetingEn;

  /// Human-friendly bilingual subtitle indicating which assessments curated the recommendations
  String curationSubtitle(bool isUrdu) {
    if (hasQuestionnaire && hasEpds) {
      return isUrdu
          ? "آپ کے ابتدائی جائزے اور جذباتی اسکریننگ کی بنیاد پر خاص آپ کے لیے:"
          : "Curated from your initial check-in & wellbeing screening:";
    } else if (hasQuestionnaire) {
      return isUrdu
          ? "آپ کے ابتدائی سوالات کے جوابات کی بنیاد پر آپ کے لیے:"
          : "Curated from your initial check-in profile:";
    } else if (hasEpds) {
      return isUrdu
          ? "آپ کی جذباتی اسکریننگ اور موڈ چیک اِن کے مطابق آپ کے لیے:"
          : "Curated from your recent wellbeing screening:";
    } else {
      return isUrdu
          ? "جب بھی دل چاہے، اپنے سکون کے لیے ان میں سے کچھ آزمائیں:"
          : "Gentle practices you can explore anytime:";
    }
  }
}

/// Production Rule-Based Activity Recommendation and Personalization Engine.
///
/// Clinical framing & Architecture:
/// - Evidence-informed supportive coping suggestions. NOT a clinical diagnosis or treatment.
/// - Uncompromising snapshot safety check: Q34 > 0 or EPDS Item 10 > 0 activates safety pathway.
/// - Product-level suitability filtering based on EPDS risk tier.
/// - Multi-signal rule-based ranking: domains, user goals (Q29), coping preferences (Q27),
///   support needs (Q20), triggers (Q28), context tags, and past helpfulness.
class ActivityRecommendationService {
  final ActivityRepository _activityRepository;
  final InitialQuestionnaireRepository _questionnaireRepository;
  final EpdsRepository _epdsRepository;
  final MoodFetcher? _moodFetcher;
  final String? Function()? _currentUserIdProvider;

  // ---------------------------------------------------------------------------
  // Configurable Product Recommendation Weights
  //
  // NOTE: These are configurable product-ranking heuristics used to personalize
  // supportive content. They are NOT clinical weights, diagnostic coefficients,
  // or medically validated scoring parameters.
  // ---------------------------------------------------------------------------
  double domainMatchWeight = 3.0;
  double goalMatchWeight = 4.0; // High personalization importance (explicit user goal)
  double copingPreferenceMatchWeight = 4.5;
  double supportNeedMatchWeight = 2.0;
  double triggerMatchWeight = 2.0;
  double contextMatchWeight = 1.5;
  double moodMatchWeight = 4.0;
  double energyMatchWeight = 3.0;
  double timeCompatibilityWeight = 3.5;
  double previouslyHelpfulWeight = 1.0;

  /// Recent completion window during which an activity is deprioritized from "For You"
  /// to prevent immediate repetitive recommendations.
  Duration recentRepetitionCooldown = const Duration(hours: 24);

  ActivityRecommendationService({
    ActivityRepository? activityRepository,
    InitialQuestionnaireRepository? questionnaireRepository,
    EpdsRepository? epdsRepository,
    MoodFetcher? moodFetcher,
    String? Function()? currentUserIdProvider,
  })  : _activityRepository = activityRepository ?? LocalActivityRepository(),
        _questionnaireRepository =
            questionnaireRepository ?? LocalInitialQuestionnaireRepository(),
        _epdsRepository = epdsRepository ?? LocalEpdsRepository(),
        _moodFetcher = moodFetcher,
        _currentUserIdProvider = currentUserIdProvider;

  String? _resolveUserId(String? userId) {
    if (userId != null && userId.isNotEmpty) return userId;
    if (_currentUserIdProvider != null) {
      return _currentUserIdProvider();
    }
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  Future<MoodEntry?> _fetchLatestMood({String? userId}) async {
    try {
      if (_moodFetcher != null) {
        return await _moodFetcher(userId: userId);
      }
      return await MoodService.instance.getLatestMood(userId: userId);
    } catch (_) {
      return null;
    }
  }

  /// Evaluates and generates personalized activity recommendations for the user.
  ///
  /// Combines three primary signal groups:
  /// A. Current emotional state ([currentMood], [moodEntry], latest [MoodEntry], EPDS)
  /// B. Current physical and practical capacity ([energyLevel], [availableTimeMinutes], Q8/Q13/Q14)
  /// C. Long-term personal preferences (Initial Questionnaire goals, coping styles,
  ///    social/solo & indoor/outdoor tendencies, triggers, context, interaction style)
  Future<ActivityRecommendationResult> getRecommendations({
    String? userId,
    String? currentMood,
    int? energyLevel,
    int? availableTimeMinutes,
    MoodEntry? moodEntry,
  }) async {
    final effectiveUserId = _resolveUserId(userId);

    // 1. Fetch latest assessment snapshots & mood check-in
    final latestQuestionnaire =
        await _questionnaireRepository.getLatestResult(userId: effectiveUserId);
    final latestEpds =
        await _epdsRepository.getLatestAssessment(userId: effectiveUserId);
    final epdsHistory = await _epdsRepository.getAssessmentHistory(
      userId: effectiveUserId,
    );

    // 1b. Evaluate user's multi-modal state with the trained 8->16->8->1 Postpartum Neural Network
    ExplainableWellnessReport? xaiReport;
    try {
      xaiReport = await ExplainableWellnessService.instance.evaluate(
        epdsHistory: epdsHistory.isNotEmpty
            ? epdsHistory
            : (latestEpds != null ? [latestEpds] : const []),
        questionnaire: latestQuestionnaire,
      );
    } catch (_) {}
    final latestMoodEntry = (moodEntry != null ||
            (currentMood != null &&
                energyLevel != null &&
                availableTimeMinutes != null))
        ? moodEntry
        : (effectiveUserId != null
            ? await _fetchLatestMood(userId: effectiveUserId)
            : null);

    final effectiveMood = (currentMood ?? latestMoodEntry?.mood)?.trim().toLowerCase();
    final effectiveEnergy = energyLevel ??
        latestMoodEntry?.energyLevel ??
        _inferEnergyFromQuestionnaire(latestQuestionnaire);
    final effectiveTime =
        availableTimeMinutes ?? latestMoodEntry?.availableTimeMinutes;

    // 2. Fetch all candidate activities
    final allActivities = await _activityRepository.getAllActivities();

    // 3. User completions & helpfulness
    final completionHistory = await _activityRepository.getCompletionHistory(
      userId: effectiveUserId,
      limit: 20,
    );
    final helpfulIds =
        await _activityRepository.getHelpfulActivityIds(userId: effectiveUserId);

    // Map recent completions to check cooldown
    final now = DateTime.now();
    final recentlyCompletedIds = <String>{};
    for (final comp in completionHistory) {
      if (now.difference(comp.completedAt) < recentRepetitionCooldown) {
        recentlyCompletedIds.add(comp.activityId);
      }
    }

    // 4. Safety Check (Evaluated strictly against latest assessment snapshots & XAI crisis guardrail)
    final hasQuestionnaireSafety =
        latestQuestionnaire?.safetyState.hasSafetyConcern ?? false;
    final hasEpdsSafety = (latestEpds?.item10Score ?? 0) > 0;
    final hasActiveSafetyConcern =
        hasQuestionnaireSafety || hasEpdsSafety || (xaiReport?.isCrisisOverride ?? false);

    // Determine presentation tone (Q30)
    final tonePref =
        latestQuestionnaire?.personalizationSettings.tonePreference ?? 'Soft & comforting';
    final greetings = _generateToneGreeting(tonePref);

    if (hasActiveSafetyConcern) {
      // Uncompromising Safety Override: prioritize safety/crisis pathway
      // Surface 2-3 gentle grounding / non-demanding restorative activities only
      final safeActivities = allActivities.where((a) {
        return a.suitableRiskLevels.contains('CRITICAL') ||
            a.id == 'grounding_54321' ||
            a.id == 'sixty_second_reset' ||
            a.id == 'quiet_time' ||
            a.id == 'hydration_pause';
      }).take(3).map((act) {
        return RecommendedActivity(
          activity: act,
          internalScore: 100.0,
          explanationEn: 'Gentle support to help you feel grounded and safe right now.',
          explanationUr: 'اس وقت دل کو تھوڑا سکون اور سہارا دینے کے لیے ایک ہلکا سا قدم۔',
          isSafeFallback: true,
        );
      }).toList();

      return ActivityRecommendationResult(
        topRecommendations: safeActivities,
        hasActiveSafetyConcern: true,
        safetyMessageEn:
            'We hear you and want you to be supported. Professional support and gentle care are here for you right now.',
        safetyMessageUr:
            'ہم آپ کے ساتھ ہیں اور آپ کا خیال رکھنا چاہتے ہیں۔ آپ اکیلی نہیں ہیں، اس وقت آپ کے لیے مدد اور سہارا موجود ہے۔',
        isPersonalized: true,
        hasQuestionnaire: latestQuestionnaire != null,
        hasEpds: latestEpds != null,
        greetingEn: greetings['en']!,
        greetingUr: greetings['ur']!,
      );
    }

    // 5. If no questionnaire, EPDS, mood, energy, time, or neural signal is available: starter activities
    if (latestQuestionnaire == null &&
        latestEpds == null &&
        effectiveMood == null &&
        effectiveEnergy == null &&
        effectiveTime == null &&
        (xaiReport == null || xaiReport.activeModalities == 0)) {
      final defaultList = [
        allActivities.firstWhere((a) => a.id == 'one_small_thing', orElse: () => allActivities[0]),
        allActivities.firstWhere((a) => a.id == 'sixty_second_reset', orElse: () => allActivities[1]),
        allActivities.firstWhere((a) => a.id == 'quiet_time', orElse: () => allActivities[2]),
      ].map((act) {
        return RecommendedActivity(
          activity: act,
          internalScore: 10.0,
          explanationEn: 'A gentle practice you can explore anytime.',
          explanationUr: 'ایک چھوٹا سا پُرسکون کام جو آپ جب چاہیں کر سکتی ہیں۔',
        );
      }).toList();

      return ActivityRecommendationResult(
        topRecommendations: defaultList,
        hasActiveSafetyConcern: false,
        isPersonalized: false,
        hasQuestionnaire: false,
        hasEpds: false,
        greetingEn: 'Take a gentle moment for yourself today.',
        greetingUr: 'آج تھوڑا سا وقت اپنے لیے بھی نکالیں۔',
      );
    }

    // 6. Suitability Filtering & Practical Constraints
    final epdsRiskLevel = latestEpds != null
        ? latestEpds.riskLevel.name.toUpperCase()
        : 'LOW';
    final hasRelationshipStrain = _hasRelationshipFriction(latestQuestionnaire);
    final rawQ = latestQuestionnaire?.rawResponses ?? const <int, int>{};
    final hasNoPartner = rawQ[21] == 5 ||
        (latestQuestionnaire?.contextFlags.contains('NO_PARTNER_CONTEXT') ?? false);
    final hasPhysicalDiscomfort = (rawQ[13] ?? 0) >= 3 ||
        (rawQ[14] ?? 0) >= 3 ||
        (latestQuestionnaire?.contextFlags.contains('HEALTH_CONTEXT:CHRONIC_PROBLEM') ?? false);

    var suitableActivities = allActivities.where((activity) {
      // Product-level suitability tier check
      if (!activity.suitableRiskLevels.contains(epdsRiskLevel)) {
        return false;
      }

      // Relationship safety filter: suppress partner confrontation/ask activities if relationship is strained
      if (hasRelationshipStrain &&
          activity.safetyRestrictions.contains('unsafe_relationship')) {
        return false;
      }

      // Partner-dependent relationship activities are inappropriate when user has no partner
      if (hasNoPartner && activity.category == ActivityCategory.relationships) {
        return false;
      }

      return true;
    }).toList();

    // Available-time constraint filtering (if >= 3 activities fit within availableTimeMinutes)
    if (effectiveTime != null && effectiveTime > 0) {
      final withinTime = suitableActivities
          .where((a) => a.estimatedMinutes <= effectiveTime)
          .toList();
      if (withinTime.length >= 3) {
        suitableActivities = withinTime;
      }
    }

    // 7. Extract normalized personalization signals from Initial Questionnaire (if available)
    final domainMap = latestQuestionnaire?.domainProfile.toMap() ?? {};
    final normalizedGoals = (latestQuestionnaire?.userGoals ?? [])
        .map(InitialQuestionnaireMappingService.normalizeGoal)
        .toSet();
    final rawCoping = (latestQuestionnaire?.copingPreferences ?? [])
        .map(InitialQuestionnaireMappingService.normalizeCopingPreference)
        .toSet();
    final hasNothingHelps = rawCoping.contains('nothing_helps');
    final normalizedCoping = hasNothingHelps ? <String>{} : rawCoping;

    final normalizedNeeds = (latestQuestionnaire?.supportNeeds ?? [])
        .map(InitialQuestionnaireMappingService.normalizeSupportNeed)
        .toSet();
    final normalizedTriggers = (latestQuestionnaire?.triggers ?? [])
        .map(InitialQuestionnaireMappingService.normalizeTrigger)
        .toSet();
    final contextTags = latestQuestionnaire != null
        ? InitialQuestionnaireMappingService.extractContextTags(latestQuestionnaire).toSet()
        : <String>{};

    // Long-term preference flags derived from Q3, Q18, Q19, Q27, Q29, Q32
    final prefersOutdoor = normalizedCoping.contains('outside');
    final prefersSocial = normalizedCoping.contains('talking') ||
        normalizedGoals.contains('feel_less_alone');
    final prefersSoloOrIndoor = !prefersSocial &&
        (normalizedCoping.contains('quiet') ||
            normalizedCoping.contains('rest') ||
            contextTags.contains('living_alone'));
    final prefersCreative = normalizedCoping.contains('creative');
    final interactionPref =
        latestQuestionnaire?.personalizationSettings.interactionPreference ?? '';

    // 8. Extract EPDS symptom signals (if available)
    final epdsResponses = latestEpds?.responses ?? [];
    final hasEpdsAnxiety = epdsResponses.length >= 5 &&
        (epdsResponses[3] >= 2 || epdsResponses[4] >= 2); // Items 4 & 5
    final hasEpdsOverwhelm = epdsResponses.length >= 6 &&
        epdsResponses[5] >= 2; // Item 6
    final hasEpdsSleep = epdsResponses.length >= 7 &&
        epdsResponses[6] >= 2; // Item 7
    final hasEpdsLowMood = epdsResponses.isNotEmpty &&
        (epdsResponses[0] >= 2 ||
            (epdsResponses.length > 1 && epdsResponses[1] >= 2) ||
            (epdsResponses.length > 7 && epdsResponses[7] >= 2)); // Items 1, 2, 8
    final hasEpdsGuilt = epdsResponses.length >= 3 &&
        epdsResponses[2] >= 2; // Item 3

    // 9. Personalization Ranking & Explainable Reason Calculation
    final topFocusDomains = domainMap.entries
        .where((e) => e.value >= 0.25)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top3DomainKeys = topFocusDomains.take(3).map((e) => e.key).toList();
    final bool lowPhysicalNeed = latestQuestionnaire != null &&
        (domainMap['physical'] ?? 0.0) <= 0.05 &&
        !hasPhysicalDiscomfort;

    ActivityCategory? categoryForDomain(String dom) {
      switch (dom) {
        case 'overwhelm':
          return ActivityCategory.overwhelm;
        case 'mood':
          return ActivityCategory.mood;
        case 'maternal':
          return ActivityCategory.maternalConfidence;
        case 'anxiety':
          return ActivityCategory.anxiety;
        case 'sleep':
          return ActivityCategory.sleep;
        case 'social':
          return ActivityCategory.socialSupport;
        case 'bonding':
          return ActivityCategory.bonding;
        case 'cognitive':
          return ActivityCategory.thoughts;
        case 'relationship':
          return ActivityCategory.relationships;
        case 'physical':
          return ActivityCategory.physicalWellbeing;
        default:
          return null;
      }
    }

    final scoredList = <RecommendedActivity>[];

    for (final activity in suitableActivities) {
      double score = 0.0;
      final matchedReasonsEn = <String>[];
      final matchedReasonsUr = <String>[];

      // Deprioritize Physical Wellbeing activities when Physical Recovery signal is 0%
      if (lowPhysicalNeed && activity.category == ActivityCategory.physicalWellbeing) {
        score -= 12.0;
      }

      // A. Domain Match (strongly weighted toward user's Top 3 Focus Domains)
      for (int dIdx = 0; dIdx < top3DomainKeys.length; dIdx++) {
        final dom = top3DomainKeys[dIdx];
        final signal = domainMap[dom] ?? 0.0;
        final expectedCat = categoryForDomain(dom);
        final matchesCategory = expectedCat != null && activity.category == expectedCat;
        final matchesDomain = activity.domains.contains(dom);
        if (matchesCategory || matchesDomain) {
          final rankBoost = (3 - dIdx) * 2.5; // #1: +7.5, #2: +5.0, #3: +2.5
          score += rankBoost + (signal * 4.5) + (matchesCategory ? 3.5 : 0.0);
          if (matchedReasonsEn.isEmpty) {
            matchedReasonsEn.add(_domainReasonEn(dom));
            matchedReasonsUr.add(_domainReasonUr(dom));
          }
        }
      }

      for (final dom in activity.domains) {
        final signal = domainMap[dom] ?? 0.0;
        if (signal > 0.15 && !top3DomainKeys.contains(dom)) {
          score += signal * domainMatchWeight;
          if (signal > 0.45 && matchedReasonsEn.isEmpty) {
            matchedReasonsEn.add(_domainReasonEn(dom));
            matchedReasonsUr.add(_domainReasonUr(dom));
          }
        }
      }

      // B. Goal Match (High Personalization Weight)
      for (final goal in activity.goals) {
        if (normalizedGoals.contains(goal)) {
          score += goalMatchWeight;
          matchedReasonsEn.add(_goalReasonEn(goal));
          matchedReasonsUr.add(_goalReasonUr(goal));
        }
      }

      // C. Coping Preference Match (Q27)
      for (final pref in activity.copingPreferences) {
        if (normalizedCoping.contains(pref)) {
          score += copingPreferenceMatchWeight;
          if (matchedReasonsEn.length < 2) {
            matchedReasonsEn.add(_copingReasonEn(pref));
            matchedReasonsUr.add(_copingReasonUr(pref));
          }
        }
      }

      // Special Q27 coping preferences ('spiritual', 'humor', 'nothing_helps')
      if (normalizedCoping.contains('spiritual') &&
          const {
            'quiet_time',
            'tiny_win_of_the_day',
            'something_that_still_matters',
            'good_enough_for_today',
          }.contains(activity.id)) {
        score += copingPreferenceMatchWeight * 0.8;
      }
      if (normalizedCoping.contains('humor') &&
          const {
            'one_small_thing',
            'sing_together',
            'five_minutes_for_me',
          }.contains(activity.id)) {
        score += copingPreferenceMatchWeight * 0.8;
      }
      if (hasNothingHelps && activity.estimatedMinutes <= 3) {
        score += 3.0; // Micro, zero-pressure practices
      }

      // D. Support Need Match (Q20)
      for (final need in activity.supportNeeds) {
        if (normalizedNeeds.contains(need)) {
          score += supportNeedMatchWeight;
        }
      }

      // E. Trigger Match (Q28)
      for (final trig in activity.triggers) {
        if (normalizedTriggers.contains(trig)) {
          score += triggerMatchWeight;
          if (matchedReasonsEn.length < 2) {
            matchedReasonsEn.add(_triggerReasonEn(trig));
            matchedReasonsUr.add(_triggerReasonUr(trig));
          }
        }
      }

      // F. Context Match (Q1, Q2, Q3, Q11, Q12, Q18, Q19, Q21, Q22)
      for (final tag in activity.contextTags) {
        if (contextTags.contains(tag)) {
          score += contextMatchWeight;
        }
      }

      // F2. Environment, Social/Solo, Creative & Interaction Style Alignment
      final isTalkingPrimary = activity.copingPreferences.contains('talking') &&
          !activity.copingPreferences.contains('quiet') &&
          !activity.copingPreferences.contains('rest');
      final isOutdoorMovement = activity.id == 'gentle_movement_break' ||
          (activity.copingPreferences.contains('outside') &&
              !activity.copingPreferences.contains('quiet'));

      if (prefersSoloOrIndoor) {
        if (activity.copingPreferences.contains('quiet') ||
            activity.copingPreferences.contains('rest')) {
          score += 2.0;
        }
        if (isTalkingPrimary && effectiveMood != 'lonely') {
          score -= 5.0; // Respect preference for solo/quiet time
        }
        if (!prefersOutdoor && isOutdoorMovement) {
          score -= 4.0; // Avoid outdoor-oriented movement when indoor/quiet is preferred
        }
      }

      if (prefersOutdoor &&
          activity.copingPreferences.contains('outside') &&
          !hasPhysicalDiscomfort &&
          (effectiveEnergy == null || effectiveEnergy >= 2)) {
        score += 2.5;
      }

      if (prefersSocial &&
          (activity.category == ActivityCategory.socialSupport ||
              activity.copingPreferences.contains('talking'))) {
        score += 3.0;
      }

      if (prefersCreative &&
          (activity.copingPreferences.contains('creative') ||
              activity.category == ActivityCategory.creativeExpression ||
              activity.category == ActivityCategory.thoughts)) {
        score += 2.0;
      }

      if (!activity.requiresInternet) {
        score += 0.5; // Gentle offline-first preference
      }

      if (interactionPref == 'Listening' &&
          (activity.requiresAudio || activity.copingPreferences.contains('music'))) {
        score += 1.5;
      } else if ((interactionPref == 'Typing' || interactionPref == 'Chatting') &&
          const {
            'brain_dump',
            'today_later_not_mine',
            'bedtime_mind_unload',
            'send_one_message',
            'worry_parking',
          }.contains(activity.id)) {
        score += 1.5;
      }

      // G. Current Emotional State — Mood Check-in Scoring
      if (effectiveMood != null && effectiveMood.isNotEmpty) {
        final moodDelta = _scoreMoodMatch(activity, effectiveMood);
        score += moodDelta;
        if (moodDelta >= 2.5 && matchedReasonsEn.length < 2) {
          matchedReasonsEn.add(_moodReasonEn(effectiveMood));
          matchedReasonsUr.add(_moodReasonUr(effectiveMood));
        }
      }

      // G2. Current Physical & Practical Capacity — Energy, Time & Physical Constraints
      if (effectiveEnergy != null) {
        score += _scoreEnergyMatch(activity, effectiveEnergy);
      }

      if (hasPhysicalDiscomfort) {
        if (activity.id == 'gentle_movement_break') {
          score -= 8.0; // Avoid strenuous movement when physically uncomfortable
        }
        if (const {
          'body_check_in',
          'hydration_pause',
          'rest_counts_too',
          'sixty_second_reset',
        }.contains(activity.id)) {
          score += 2.5;
        }
      }

      if (effectiveTime != null && effectiveTime > 0) {
        if (activity.estimatedMinutes <= effectiveTime) {
          score += timeCompatibilityWeight;
        } else {
          // Never rank an activity exceeding available time above compatible ones
          score -= 25.0;
        }
      }

      // G3. EPDS Symptom Signal Reinforcement (Dual-Signal Fusion)
      if (hasEpdsAnxiety &&
          (activity.domains.contains('anxiety') || activity.category == ActivityCategory.anxiety)) {
        score += 3.5;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('Recommended to support moments of tension and worry noted in your screening.');
          matchedReasonsUr.add('آپ کے حالیہ چیک اِن میں بے چینی اور گھبراہٹ دیکھ کر دل کے سکون کے لیے چنا گیا۔');
        }
      }

      if (hasEpdsOverwhelm &&
          (activity.domains.contains('overwhelm') ||
              activity.category == ActivityCategory.overwhelm)) {
        score += 3.5;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('A gentle pause to ease the overwhelm highlighted in your recent check-in.');
          matchedReasonsUr.add('حالیہ چیک اِن میں ذہن پر بوجھ محسوس ہوا، اس لیے یہ چھوٹا سا وقفہ آپ کے لیے ہے۔');
        }
      }

      if (hasEpdsSleep &&
          (activity.domains.contains('sleep') || activity.category == ActivityCategory.sleep)) {
        score += 3.5;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('Gentle rest and wind-down practice to support restorative sleep.');
          matchedReasonsUr.add('نیند اور ذہن کے آرام میں مدد کے لیے خاص آپ کے لیے۔');
        }
      }

      if (hasEpdsLowMood &&
          (activity.domains.contains('mood') ||
              activity.category == ActivityCategory.mood)) {
        score += 3.0;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('A warm, gentle practice to support emotional comfort and mood.');
          matchedReasonsUr.add('دل کو ہلکا کرنے اور موڈ بہتر بنانے کے لیے ایک پیارا سا قدم۔');
        }
      }

      if (hasEpdsGuilt &&
          (activity.domains.contains('cognitive') ||
              activity.category == ActivityCategory.thoughts ||
              activity.category == ActivityCategory.maternalConfidence)) {
        score += 3.0;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('Self-compassion practice to soften self-judgment and guilt.');
          matchedReasonsUr.add('خود کو کوسنا کم کرنے اور اپنے ساتھ نرمی برتنے کے لیے۔');
        }
      }

      // G2. Trained Neural Model (PostpartumNeuralModel 8->16->8->1) Counterfactual Attribution Boost
      // Uses live multi-modal risk drivers (EPDS + Journal/Chat NLP + Baby/Sleep strain + Support deficit)
      if (xaiReport != null && xaiReport.activeModalities > 0) {
        final sortedDrivers = List<FactorAttribution>.from(xaiReport.attributions)
          ..sort((a, b) => b.deltaRisk.compareTo(a.deltaRisk));

        for (final driver in sortedDrivers.take(3)) {
          if (driver.deltaRisk <= 0.02 && driver.featureValue < 0.45) continue;
          final weight = 5.5 + (driver.deltaRisk.clamp(0.0, 0.5) * 12.0);

          if (driver.key == 'sleep' &&
              (activity.domains.contains('sleep') ||
                  activity.category == ActivityCategory.sleep ||
                  activity.copingPreferences.contains('rest'))) {
            score += weight;
            matchedReasonsEn.insert(
              0,
              'Picked by your Wellness AI to ease recent sleep & nighttime caregiving strain.',
            );
            matchedReasonsUr.insert(
              0,
              'حالیہ نیند کی کمی اور رات کی دیکھ بھال کے دباؤ کو کم کرنے کے لیے اے آئی کی تجویز۔',
            );
          } else if (driver.key == 'epds' &&
              (activity.domains.contains('mood') ||
                  activity.domains.contains('overwhelm') ||
                  activity.category == ActivityCategory.overwhelm ||
                  activity.category == ActivityCategory.mood)) {
            score += weight;
            matchedReasonsEn.insert(
              0,
              'Picked by your Wellness AI based on your recent emotional screening trend.',
            );
            matchedReasonsUr.insert(
              0,
              'آپ کی حالیہ جذباتی اسکریننگ کو دیکھتے ہوئے دل کے سکون کے لیے منتخب۔',
            );
          } else if (driver.key == 'journal' &&
              (activity.domains.contains('mood') ||
                  activity.domains.contains('anxiety') ||
                  activity.category == ActivityCategory.thoughts ||
                  activity.evidenceFamily == 'self_compassion' ||
                  activity.evidenceFamily == 'breathing')) {
            score += weight;
            matchedReasonsEn.insert(
              0,
              'Matched by your Wellness AI to the feelings expressed in your recent reflections.',
            );
            matchedReasonsUr.insert(
              0,
              'آپ کی حالیہ تحریروں اور گفتگو کے جذباتی انداز کے مطابق منتخب۔',
            );
          } else if (driver.key == 'support' &&
              (activity.domains.contains('social') ||
                  activity.category == ActivityCategory.socialSupport ||
                  activity.category == ActivityCategory.maternalConfidence)) {
            score += weight;
            matchedReasonsEn.insert(
              0,
              'Suggested by your Wellness AI to strengthen connection and ease solo caregiving load.',
            );
            matchedReasonsUr.insert(
              0,
              'تنہائی کم کرنے اور سہارا محسوس کرنے کے لیے اے آئی کی تجویز۔',
            );
          }
        }
      }

      // H. Previous Helpfulness Feedback Boost
      if (helpfulIds.contains(activity.id)) {
        score += previouslyHelpfulWeight;
      }

      // I. Recent Repetition Cooldown & Multi-Day Variety Rotation
      if (recentlyCompletedIds.contains(activity.id)) {
        score -= 22.0; // Strong 24h cooldown so completed activities rotate out
      } else {
        // Gentle deterministic daily rotation (+0.0 .. +2.4) among closely matched activities
        final dayBucket = now.year * 1000 + now.month * 32 + now.day;
        final rotationHash = ((dayBucket * 31 + activity.id.hashCode) & 0xFF) / 255.0;
        score += rotationHash * 2.4;
      }

      // Compile final explainable reason
      final explEn = matchedReasonsEn.isNotEmpty
          ? matchedReasonsEn.first
          : 'Selected to match your daily wellbeing profile.';
      final explUr = matchedReasonsUr.isNotEmpty
          ? matchedReasonsUr.first
          : 'آپ کی روز کی ضرورت کو دیکھتے ہوئے چنا گیا۔';

      scoredList.add(
        RecommendedActivity(
          activity: activity,
          internalScore: score,
          explanationEn: explEn,
          explanationUr: explUr,
        ),
      );
    }

    // 10. Sort by internal ranking score descending
    scoredList.sort((a, b) => b.internalScore.compareTo(a.internalScore));

    // Ensure category diversity and no duplicates in the top 3
    final top3 = <RecommendedActivity>[];
    final selectedCategories = <ActivityCategory>{};
    final selectedIds = <String>{};

    for (final rec in scoredList) {
      if (top3.length >= 3) break;
      if (selectedIds.contains(rec.activity.id)) continue;
      if (!selectedCategories.contains(rec.activity.category) ||
          scoredList.length < 4) {
        top3.add(rec);
        selectedCategories.add(rec.activity.category);
        selectedIds.add(rec.activity.id);
      }
    }

    // If diversity pass yielded fewer than 3, fill in remaining best unique candidates
    if (top3.length < 3) {
      for (final rec in scoredList) {
        if (top3.length >= 3) break;
        if (!selectedIds.contains(rec.activity.id)) {
          top3.add(rec);
          selectedIds.add(rec.activity.id);
        }
      }
    }

    return ActivityRecommendationResult(
      topRecommendations: top3,
      hasActiveSafetyConcern: false,
      isPersonalized: true,
      hasQuestionnaire: latestQuestionnaire != null,
      hasEpds: latestEpds != null,
      greetingEn: greetings['en']!,
      greetingUr: greetings['ur']!,
    );
  }

  // --- Helper: Infer baseline energy (1..5) from Initial Questionnaire Q8 ---
  int? _inferEnergyFromQuestionnaire(InitialQuestionnaireResult? result) {
    final q8 = result?.rawResponses[8];
    if (q8 == null) return null;
    switch (q8) {
      case 0:
        return 5; // Full
      case 1:
        return 4; // Mostly okay
      case 2:
        return 3; // Running low
      case 3:
        return 2; // Barely enough
      case 4:
        return 1; // Completely drained
      default:
        return null;
    }
  }

  // --- Helper: Mood Match Scoring ---
  double _scoreMoodMatch(Activity activity, String mood) {
    if (activity.moodTags.contains(mood)) {
      return mood == 'lonely' || mood == 'isolated'
          ? moodMatchWeight * 1.4
          : moodMatchWeight;
    }
    switch (mood) {
      case 'stressed':
      case 'overwhelmed':
        if (activity.domains.contains('overwhelm') ||
            activity.domains.contains('anxiety') ||
            activity.category == ActivityCategory.overwhelm ||
            activity.evidenceFamily == 'breathing' ||
            activity.evidenceFamily == 'grounding') {
          return moodMatchWeight;
        }
        return 0.0;
      case 'anxious':
      case 'worried':
        if (activity.domains.contains('anxiety') ||
            activity.category == ActivityCategory.anxiety ||
            activity.evidenceFamily == 'grounding' ||
            activity.evidenceFamily == 'breathing') {
          return moodMatchWeight;
        }
        return 0.0;
      case 'sad':
      case 'low':
      case 'down':
        if (activity.domains.contains('mood') ||
            activity.category == ActivityCategory.mood ||
            activity.evidenceFamily == 'self_compassion' ||
            activity.copingPreferences.contains('creative')) {
          return moodMatchWeight;
        }
        return 0.0;
      case 'lonely':
      case 'isolated':
        if (activity.category == ActivityCategory.socialSupport ||
            activity.domains.contains('social') ||
            activity.goals.contains('feel_less_alone')) {
          return moodMatchWeight * 1.4;
        }
        return 0.0;
      case 'tired':
      case 'exhausted':
        if (activity.domains.contains('sleep') ||
            activity.category == ActivityCategory.sleep ||
            activity.copingPreferences.contains('rest') ||
            activity.id == 'hydration_pause' ||
            activity.id == 'body_check_in') {
          return moodMatchWeight;
        }
        return 0.0;
      case 'angry':
      case 'irritated':
      case 'frustrated':
        if (activity.domains.contains('overwhelm') ||
            activity.evidenceFamily == 'breathing' ||
            activity.evidenceFamily == 'grounding' ||
            activity.copingPreferences.contains('quiet')) {
          return moodMatchWeight * 0.85;
        }
        return 0.0;
      case 'calm':
      case 'happy':
      case 'peaceful':
      case 'good':
        if (activity.category == ActivityCategory.bonding ||
            activity.category == ActivityCategory.maternalConfidence ||
            activity.domains.contains('mood') ||
            activity.copingPreferences.contains('creative')) {
          return moodMatchWeight * 0.85;
        }
        return 0.0;
      default:
        return 0.0;
    }
  }

  // --- Helper: Energy Level Suitability Scoring ---
  double _scoreEnergyMatch(Activity activity, int energyLevel) {
    if (energyLevel <= 2) {
      // Low energy: prioritize brief, restorative, low-effort practices
      if (activity.energyRequirement == 'High' ||
          activity.id == 'gentle_movement_break' ||
          activity.estimatedMinutes > 6) {
        return -energyMatchWeight * 1.5;
      }
      if (activity.energyRequirement == 'Low' &&
          activity.estimatedMinutes <= 5 &&
          (activity.copingPreferences.contains('rest') ||
              activity.copingPreferences.contains('quiet') ||
              activity.evidenceFamily == 'breathing' ||
              activity.evidenceFamily == 'grounding' ||
              activity.category == ActivityCategory.sleep)) {
        return energyMatchWeight;
      }
      return 0.0;
    } else if (energyLevel == 3) {
      // Moderate energy: gentle balance
      if (activity.estimatedMinutes <= 7) {
        return energyMatchWeight * 0.4;
      }
      return 0.0;
    } else {
      // High energy (4..5): encourage active engagement, movement, creative, social
      if (activity.energyRequirement == 'Medium' ||
          activity.energyRequirement == 'High' ||
          activity.id == 'gentle_movement_break' ||
          activity.evidenceFamily == 'behavioral_activation' ||
          activity.copingPreferences.contains('creative') ||
          activity.copingPreferences.contains('talking') ||
          activity.copingPreferences.contains('outside')) {
        return energyMatchWeight * 0.85;
      }
      return 0.0;
    }
  }

  String _moodReasonEn(String mood) {
    switch (mood) {
      case 'stressed':
      case 'overwhelmed':
        return 'Chosen to help ease stress and bring a calm pause right now.';
      case 'anxious':
      case 'worried':
        return 'Chosen to gently settle anxious thoughts in this moment.';
      case 'sad':
      case 'low':
      case 'down':
        return 'Chosen to offer warmth and gentle comfort when you feel low.';
      case 'lonely':
      case 'isolated':
        return 'Chosen to help you feel supported and connected right now.';
      case 'tired':
      case 'exhausted':
        return 'Chosen to honor your low energy with gentle, restorative care.';
      default:
        return 'Tailored to support how you are feeling right now.';
    }
  }

  String _moodReasonUr(String mood) {
    switch (mood) {
      case 'stressed':
      case 'overwhelmed':
        return 'اس وقت ذہنی دباؤ کم کرنے اور تھوڑا سکون پانے کے لیے چنا گیا۔';
      case 'anxious':
      case 'worried':
        return 'اس وقت کی گھبراہٹ اور بے چینی کو نرمی سے کم کرنے کے لیے۔';
      case 'sad':
      case 'low':
      case 'down':
        return 'جب دل اداس ہو تو تھوڑا حوصلہ اور سکون دینے کے لیے۔';
      case 'lonely':
      case 'isolated':
        return 'اس وقت آپ کو سہارا اور اپنوں کے ساتھ جڑاؤ محسوس کرانے کے لیے۔';
      case 'tired':
      case 'exhausted':
        return 'آپ کی تھکن کا خیال رکھتے ہوئے ایک ہلکا اور آرام دہ قدم۔';
      default:
        return 'آپ کے اس وقت کے موڈ کو دیکھتے ہوئے چنا گیا۔';
    }
  }

  // --- Helper: Relationship friction detection ---
  bool _hasRelationshipFriction(InitialQuestionnaireResult? result) {
    if (result == null) return false;
    if (result.triggers.contains('RELATIONSHIP_TRIGGER') ||
        result.triggers.contains('relationship_problems')) {
      return true;
    }
    if (result.contextFlags.contains('FAMILY_CONTEXT:PROBLEMS')) {
      return true;
    }
    final raw = result.rawResponses;
    if (raw.containsKey(21) && raw[21]! >= 3 && raw[21]! != 5) {
      // Often difficult or constantly straining relationship with partner
      return true;
    }
    return false;
  }

  // --- Helper: Tone Greetings (Q30) ---
  Map<String, String> _generateToneGreeting(String tone) {
    if (tone.contains('Motivating')) {
      return {
        'en': "You've handled difficult moments before. Let's take one small step.",
        'ur': 'آپ نے پہلے بھی مشکل وقت ہمت سے گزارا ہے۔ چلیں آج بھی ایک چھوٹا سا قدم لیتے ہیں۔',
      };
    }
    if (tone.contains('Practical')) {
      return {
        'en': 'Choose one thing you can do in the next 10 minutes.',
        'ur': 'کوئی ایک ایسا کام چنیں جو آپ اگلے 10 منٹ میں آرام سے کر سکیں۔',
      };
    }
    if (tone.contains('supportive friend') || tone.contains('friend')) {
      return {
        'en': "Okay, let's make today a little easier together.",
        'ur': 'چلیں مل کر آج کے دن کو تھوڑا آسان بناتے ہیں۔',
      };
    }
    // Default: Soft & comforting
    return {
      'en': "Let's take a small, gentle pause together.",
      'ur': 'چلیں تھوڑی دیر رُک کر اپنے لیے ایک پُرسکون سانس لیتے ہیں۔',
    };
  }

  // --- Explainable Reason Builders (English & Urdu) ---
  String _goalReasonEn(String goal) {
    switch (goal) {
      case 'improve_sleep':
        return 'Recommended because you mentioned wanting to improve sleep.';
      case 'calm_anxiety':
        return 'Recommended to support you with calming worry and anxiety.';
      case 'quiet_overthinking':
        return 'Recommended because you mentioned wanting relief from overthinking.';
      case 'lift_mood':
        return 'Recommended to help bring a gentle spark of joy to your day.';
      case 'feel_less_alone':
        return 'Recommended to help you feel connected and supported.';
      case 'maternal_confidence':
        return 'Recommended to strengthen your confidence as a mother.';
      case 'bond_with_baby':
        return 'Recommended for quiet, pressure-free bonding with your baby.';
      case 'more_energy':
        return 'Recommended to restore your natural physical energy.';
      case 'feel_better_about_myself':
        return 'Recommended for gentle self-kindness and appreciation.';
      case 'manage_stress':
        return 'Recommended to help relieve daily stress and tension.';
      case 'understand_feelings':
        return 'Recommended to help you process your emotional state.';
      default:
        return 'Recommended to support your personal goals.';
    }
  }

  String _goalReasonUr(String goal) {
    switch (goal) {
      case 'improve_sleep':
        return 'آپ نے کہا تھا کہ آپ اپنی نیند بہتر کرنا چاہتی ہیں، اس لیے یہ آپ کے لیے ہے۔';
      case 'calm_anxiety':
        return 'آپ کی پریشانی اور گھبراہٹ کم کرنے کے لیے چنا گیا۔';
      case 'quiet_overthinking':
        return 'ہر وقت چلنے والی سوچوں سے ذہن کو تھوڑا آرام دینے کے لیے۔';
      case 'lift_mood':
        return 'آپ کا موڈ اچھا کرنے اور دل کو خوشی دینے کے لیے۔';
      case 'feel_less_alone':
        return 'تاکہ آپ خود کو اکیلا نہ محسوس کریں اور اپنوں سے جڑی رہیں۔';
      case 'maternal_confidence':
        return 'ماں کے طور پر آپ کا حوصلہ اور اعتماد بڑھانے کے لیے۔';
      case 'bond_with_baby':
        return 'بغیر کسی بوجھ کے اپنے بچے کے ساتھ پیار بھرے لمحے گزارنے کے لیے۔';
      case 'more_energy':
        return 'آپ کے جسم کی تھکن اتارنے اور توانائی بحال کرنے کے لیے۔';
      case 'feel_better_about_myself':
        return 'تاکہ آپ اپنے ساتھ نرمی برتیں اور خود کو سراہیں۔';
      case 'manage_stress':
        return 'روز کی ٹینشن اور ذہنی بوجھ کو ہلکا کرنے کے لیے۔';
      case 'understand_feelings':
        return 'اپنے دل کی کیفیت اور جذبات کو بہتر طور پر سمجھنے کے لیے۔';
      default:
        return 'جو بات آپ کے لیے اہم ہے، اسی کو سامنے رکھ کر چنا گیا۔';
    }
  }

  String _copingReasonEn(String pref) {
    switch (pref) {
      case 'quiet':
        return 'You chose quiet time as something that feels restorative.';
      case 'music':
        return 'You selected music and calming sounds as a helpful coping preference.';
      case 'rest':
        return 'You noted resting as something that helps restore your energy.';
      case 'outside':
        return 'You mentioned fresh air or being outside helps you reset.';
      case 'talking':
        return 'You chose talking or connection as a preferred way to cope.';
      case 'self_care':
        return 'You highlighted personal care moments as helpful for you.';
      case 'creative':
        return 'You noted creative reflection as a helpful outlet.';
      case 'baby_time':
        return 'You mentioned gentle time with your baby brings you comfort.';
      default:
        return 'Matched to your preferred coping style.';
    }
  }

  String _copingReasonUr(String pref) {
    switch (pref) {
      case 'quiet':
        return 'آپ نے بتایا تھا کہ خاموشی میں بیٹھنے سے آپ کو سکون ملتا ہے۔';
      case 'music':
        return 'آپ نے بتایا تھا کہ ہلکی آوازیں یا موسیقی سننا آپ کو اچھا لگتا ہے۔';
      case 'rest':
        return 'آپ نے بتایا تھا کہ تھوڑا آرام کرنے سے آپ میں ہمت آتی ہے۔';
      case 'outside':
        return 'آپ نے بتایا تھا کہ کھلی ہوا میں جانے سے ذہن فریش ہو جاتا ہے۔';
      case 'talking':
        return 'آپ نے بتایا تھا کہ کسی اپنے سے بات کر کے دل ہلکا ہوتا ہے۔';
      case 'self_care':
        return 'آپ نے بتایا تھا کہ اپنا تھوڑا خیال رکھنے سے آپ کو اچھا لگتا ہے۔';
      case 'creative':
        return 'آپ نے بتایا تھا کہ لکھنے یا کچھ تخلیقی کرنے سے ذہن ہلکا ہوتا ہے۔';
      case 'baby_time':
        return 'آپ نے بتایا تھا کہ بچے کے ساتھ پُرسکون وقت گزارنے سے دل کو راحت ملتی ہے۔';
      default:
        return 'جس طریقے سے آپ کو سکون ملتا ہے، اسی کے مطابق چنا گیا۔';
    }
  }

  String _triggerReasonEn(String trigger) {
    switch (trigger) {
      case 'overthinking':
        return 'Tailored to provide relief when racing thoughts feel heavy.';
      case 'poor_sleep':
        return 'Tailored to offer gentle support on days when sleep was short.';
      case 'everything_at_once':
        return 'Designed to cut through overwhelm when too much happens at once.';
      case 'being_alone':
        return 'Created to provide warmth and connection during lonely hours.';
      case 'household_work':
        return 'Designed to offer a break from household demands.';
      case 'baby_difficulties':
        return 'Support for moments when baby care feels challenging.';
      default:
        return 'Tailored to bring calm during demanding moments.';
    }
  }

  String _triggerReasonUr(String trigger) {
    switch (trigger) {
      case 'overthinking':
        return 'جب بہت زیادہ سوچیں دماغ تھکا رہی ہوں، تو یہ سکون دے گا۔';
      case 'poor_sleep':
        return 'جن دنوں نیند پوری نہ ہو سکے، ان دنوں میں آرام دینے کے لیے۔';
      case 'everything_at_once':
        return 'جب سارے کام ایک ساتھ سر پر آ پڑیں، تو بوجھ کم کرنے کے لیے۔';
      case 'being_alone':
        return 'جب اکیلا پن محسوس ہو، تو دل کو تسلی اور ساتھ دینے کے لیے۔';
      case 'household_work':
        return 'گھر کے کاموں کی تھکن سے تھوڑا سا بریک لینے کے لیے۔';
      case 'baby_difficulties':
        return 'جب بچے کو سنبھالنا مشکل لگ رہا ہو، تو اس وقت کے سہارے کے لیے۔';
      default:
        return 'مشکل گھڑی میں دل کو تھوڑا پُرسکون رکھنے کے لیے۔';
    }
  }

  String _domainReasonEn(String domain) {
    switch (domain) {
      case 'sleep':
        return 'Selected because sleep and rest have been difficult recently.';
      case 'anxiety':
        return 'Selected to offer calm somatic relief for nervous tension.';
      case 'overwhelm':
        return 'Selected to make today feel a little more manageable.';
      case 'mood':
        return 'Selected to bring gentle warmth and emotional ease.';
      case 'social':
        return 'Selected to support your social connection and community.';
      case 'maternal':
        return 'Selected to support your confidence in your mothering role.';
      case 'bonding':
        return 'Selected to foster gentle closeness with your baby.';
      case 'physical':
        return 'Selected to restore physical comfort and bodily release.';
      default:
        return 'Selected based on your current wellbeing check-in.';
    }
  }

  String _domainReasonUr(String domain) {
    switch (domain) {
      case 'sleep':
        return 'چونکہ آج کل نیند اور آرام مشکل ہو رہا ہے، اس لیے یہ چنا گیا۔';
      case 'anxiety':
        return 'دل کی گھبراہٹ اور جسم کے کھنچاؤ کو کم کرنے کے لیے۔';
      case 'overwhelm':
        return 'ذہن کا بوجھ ہلکا کرنے اور آج کا دن آسان بنانے کے لیے۔';
      case 'mood':
        return 'دل کو سکون اور اچھا احساس دینے کے لیے۔';
      case 'social':
        return 'اپنوں سے جڑے رہنے اور اکیلا پن دور کرنے کے لیے۔';
      case 'maternal':
        return 'ماں کے طور پر آپ کی ہمت اور بھروسہ بڑھانے کے لیے۔';
      case 'bonding':
        return 'بچے کے ساتھ پیار اور سکون بھرا وقت گزارنے کے لیے۔';
      case 'physical':
        return 'جسم کی تھکن اور کھنچاؤ دور کرنے کے لیے۔';
      default:
        return 'آپ کے حالیہ چیک اِن کو دیکھتے ہوئے خاص آپ کے لیے۔';
    }
  }
}
