import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/activity.dart';
import '../models/epds_assessment.dart';
import '../models/initial_questionnaire_result.dart';
import '../models/mood_entry.dart';
import '../repositories/activity_repository.dart';
import '../repositories/epds_repository.dart';
import '../repositories/initial_questionnaire_repository.dart';
import 'epds_service.dart';
import 'initial_questionnaire_mapping_service.dart';
import 'mood_service.dart';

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

  /// Whether the user has a recent logged mood
  final bool hasMood;

  /// Greeting adapted by user's Q30 tone preference or recent mood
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
    this.hasMood = false,
    required this.greetingEn,
    required this.greetingUr,
  });

  String localizedGreeting(bool isUrdu) => isUrdu ? greetingUr : greetingEn;

  /// Human-friendly bilingual subtitle indicating which assessments curated the recommendations
  String curationSubtitle(bool isUrdu) {
    if (hasMood && (hasQuestionnaire || hasEpds)) {
      return isUrdu
          ? "آپ کے حالیہ موڈ اور جذباتی جائزے کی بنیاد پر منتخب کردہ:"
          : "Curated from your recent mood & wellbeing assessment:";
    } else if (hasMood) {
      return isUrdu
          ? "آپ کے حالیہ موڈ کے مطابق منتخب کردہ:"
          : "Curated from your today's mood check-in:";
    } else if (hasQuestionnaire && hasEpds) {
      return isUrdu
          ? "آپ کے ابتدائی جائزے اور جذباتی اسکریننگ کی بنیاد پر منتخب کردہ:"
          : "Curated from your initial check-in & wellbeing screening:";
    } else if (hasQuestionnaire) {
      return isUrdu
          ? "آپ کے ابتدائی جائزے کی بنیاد پر منتخب کردہ:"
          : "Curated from your initial check-in profile:";
    } else if (hasEpds) {
      return isUrdu
          ? "آپ کی جذباتی اسکریننگ کی بنیاد پر منتخب کردہ:"
          : "Curated from your recent wellbeing screening:";
    } else {
      return isUrdu
          ? "آج اپنی ذات کے لیے ایک پرسکون لمحہ منتخب کریں:"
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

  final MoodService _moodService;
  final EpdsService _epdsService;

  double domainMatchWeight = 3.0;
  double goalMatchWeight = 4.0; // High personalization importance (explicit user goal)
  double copingPreferenceMatchWeight = 3.0;
  double supportNeedMatchWeight = 2.0;
  double triggerMatchWeight = 2.0;
  double contextMatchWeight = 1.0;
  double previouslyHelpfulWeight = 1.0;
  double moodMatchWeight = 3.5;
  double energyMatchWeight = 2.5;

  /// Recent completion window during which an activity is deprioritized from "For You"
  /// to prevent immediate repetitive recommendations.
  Duration recentRepetitionCooldown = const Duration(hours: 2);

  ActivityRecommendationService({
    ActivityRepository? activityRepository,
    InitialQuestionnaireRepository? questionnaireRepository,
    EpdsRepository? epdsRepository,
    MoodService? moodService,
    EpdsService? epdsService,
  })  : _activityRepository = activityRepository ?? LocalActivityRepository(),
        _questionnaireRepository =
            questionnaireRepository ?? LocalInitialQuestionnaireRepository(),
        _epdsRepository = epdsRepository ?? LocalEpdsRepository(),
        _moodService = moodService ?? MoodService.instance,
        _epdsService = epdsService ?? EpdsService.instance;

  /// Evaluates and generates personalized activity recommendations for the user.
  Future<ActivityRecommendationResult> getRecommendations({String? userId}) async {
    // 1. Fetch latest assessment snapshots (Prioritize Firestore for current user, fallback to local)
    final latestQuestionnaire =
        await _questionnaireRepository.getLatestResult(userId: userId);

    EpdsAssessment? latestEpds;
    try {
      latestEpds = await _epdsService.getLatestAssessment();
    } catch (_) {}
    latestEpds ??= await _epdsRepository.getLatestAssessment(userId: userId);

    // Fetch user's latest logged mood from MoodService
    MoodEntry? latestMood;
    try {
      latestMood = await _moodService.getLatestMood(userId: userId);
    } catch (_) {}

    // 2. Fetch all candidate activities
    final allActivities = await _activityRepository.getAllActivities();

    // 3. User completions & helpfulness
    final completionHistory =
        await _activityRepository.getCompletionHistory(userId: userId, limit: 20);
    final helpfulIds =
        await _activityRepository.getHelpfulActivityIds(userId: userId);

    // Map recent completions to check cooldown
    final now = DateTime.now();
    final recentlyCompletedIds = <String>{};
    for (final comp in completionHistory) {
      if (now.difference(comp.completedAt) < recentRepetitionCooldown) {
        recentlyCompletedIds.add(comp.activityId);
      }
    }

    // 4. Safety Check (Evaluated strictly against latest assessment snapshots)
    final hasQuestionnaireSafety =
        latestQuestionnaire?.safetyState.hasSafetyConcern ?? false;
    final hasEpdsSafety = (latestEpds?.item10Score ?? 0) > 0;
    final hasActiveSafetyConcern = hasQuestionnaireSafety || hasEpdsSafety;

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
          explanationUr: 'اس وقت پرسکون اور محفوظ محسوس کرنے کے لیے ایک نرم رہنمائی۔',
          isSafeFallback: true,
        );
      }).toList();

      return ActivityRecommendationResult(
        topRecommendations: safeActivities,
        hasActiveSafetyConcern: true,
        safetyMessageEn:
            'We hear you and want you to be supported. Professional support and gentle care are here for you right now.',
        safetyMessageUr:
            'ہم آپ کی بات سمجھتے ہیں اور آپ کی مدد چاہتے ہیں۔ اس وقت پیشہ ورانہ رہنمائی اور نرم دیکھ بھال آپ کے لیے دستیاب ہے۔',
        isPersonalized: true,
        hasQuestionnaire: latestQuestionnaire != null,
        hasEpds: latestEpds != null,
        hasMood: latestMood != null,
        greetingEn: greetings['en']!,
        greetingUr: greetings['ur']!,
      );
    }

    // 5. If neither questionnaire, EPDS, nor mood is completed: fallback starter activities
    if (latestQuestionnaire == null && latestEpds == null && latestMood == null) {
      final defaultList = [
        allActivities.firstWhere((a) => a.id == 'one_small_thing', orElse: () => allActivities[0]),
        allActivities.firstWhere((a) => a.id == 'sixty_second_reset', orElse: () => allActivities[1]),
        allActivities.firstWhere((a) => a.id == 'quiet_time', orElse: () => allActivities[2]),
      ].map((act) {
        return RecommendedActivity(
          activity: act,
          internalScore: 10.0,
          explanationEn: 'A gentle practice you can explore anytime.',
          explanationUr: 'ایک پرسکون عمل جسے آپ کسی بھی وقت آزما سکتی ہیں۔',
        );
      }).toList();

      return ActivityRecommendationResult(
        topRecommendations: defaultList,
        hasActiveSafetyConcern: false,
        isPersonalized: false,
        hasQuestionnaire: false,
        hasEpds: false,
        hasMood: false,
        greetingEn: 'Take a gentle moment for yourself today.',
        greetingUr: 'آج اپنی ذات کے لیے کچھ پرسکون لمحات نکالیں۔',
      );
    }

    // 6. Suitability Filtering & Relationship Safety Filter
    final epdsRiskLevel = latestEpds != null
        ? latestEpds.riskLevel.name.toUpperCase()
        : 'LOW';
    final hasRelationshipStrain = _hasRelationshipFriction(latestQuestionnaire);

    final suitableActivities = allActivities.where((activity) {
      // Product-level suitability tier check
      if (!activity.suitableRiskLevels.contains(epdsRiskLevel)) {
        return false;
      }

      // Hard available time filter: if user stated available time in mood check-in
      if (latestMood?.availableTimeMinutes != null &&
          latestMood!.availableTimeMinutes! > 0) {
        if (activity.estimatedMinutes > latestMood.availableTimeMinutes!) {
          return false;
        }
      }

      // Relationship safety filter: suppress partner confrontation/ask activities if relationship is strained
      if (hasRelationshipStrain &&
          activity.safetyRestrictions.contains('unsafe_relationship')) {
        return false;
      }

      return true;
    }).toList();

    // 7. Extract normalized personalization signals from Initial Questionnaire (if available)
    final domainMap = latestQuestionnaire?.domainProfile.toMap() ?? {};
    final normalizedGoals = (latestQuestionnaire?.userGoals ?? [])
        .map(InitialQuestionnaireMappingService.normalizeGoal)
        .toSet();
    final rawCoping = (latestQuestionnaire?.copingPreferences ?? [])
        .map(InitialQuestionnaireMappingService.normalizeCopingPreference)
        .toSet();
    // If user selected 'nothing_helps', do NOT use as preference match
    final normalizedCoping = rawCoping.contains('nothing_helps')
        ? <String>{}
        : rawCoping;

    final normalizedNeeds = (latestQuestionnaire?.supportNeeds ?? [])
        .map(InitialQuestionnaireMappingService.normalizeSupportNeed)
        .toSet();
    final normalizedTriggers = (latestQuestionnaire?.triggers ?? [])
        .map(InitialQuestionnaireMappingService.normalizeTrigger)
        .toSet();
    final contextTags = latestQuestionnaire != null
        ? InitialQuestionnaireMappingService.extractContextTags(latestQuestionnaire).toSet()
        : <String>{};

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
    final scoredList = <RecommendedActivity>[];

    for (final activity in suitableActivities) {
      double score = 0.0;
      final matchedReasonsEn = <String>[];
      final matchedReasonsUr = <String>[];

      // A. Domain Match (from Initial Questionnaire)
      for (final dom in activity.domains) {
        final signal = domainMap[dom] ?? 0.0;
        if (signal > 0.15) {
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

      // C. Coping Preference Match
      for (final pref in activity.copingPreferences) {
        if (normalizedCoping.contains(pref)) {
          score += copingPreferenceMatchWeight;
          if (matchedReasonsEn.length < 2) {
            matchedReasonsEn.add(_copingReasonEn(pref));
            matchedReasonsUr.add(_copingReasonUr(pref));
          }
        }
      }

      // D. Support Need Match
      for (final need in activity.supportNeeds) {
        if (normalizedNeeds.contains(need)) {
          score += supportNeedMatchWeight;
        }
      }

      // E. Trigger Match
      for (final trig in activity.triggers) {
        if (normalizedTriggers.contains(trig)) {
          score += triggerMatchWeight;
          if (matchedReasonsEn.length < 2) {
            matchedReasonsEn.add(_triggerReasonEn(trig));
            matchedReasonsUr.add(_triggerReasonUr(trig));
          }
        }
      }

      // F. Context Match
      for (final tag in activity.contextTags) {
        if (contextTags.contains(tag)) {
          score += contextMatchWeight;
        }
      }

      // G. EPDS Symptom Signal Reinforcement (Dual-Signal Fusion)
      if (hasEpdsAnxiety &&
          (activity.domains.contains('anxiety') || activity.category == ActivityCategory.anxiety)) {
        score += 3.5;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('Recommended to support moments of tension and worry noted in your screening.');
          matchedReasonsUr.add('حالیہ اسکریننگ میں اضطراب کے پیش نظر پرسکون رہنمائی کے لیے تجویز کردہ۔');
        }
      }

      if (hasEpdsOverwhelm &&
          (activity.domains.contains('overwhelm') ||
              activity.category == ActivityCategory.overwhelm)) {
        score += 3.5;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('A gentle pause to ease the overwhelm highlighted in your recent check-in.');
          matchedReasonsUr.add('حالیہ جائزے میں شدید دباؤ کے احساس کو نرم کرنے کے لیے پرسکون وقفہ۔');
        }
      }

      if (hasEpdsSleep &&
          (activity.domains.contains('sleep') || activity.category == ActivityCategory.sleep)) {
        score += 3.5;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('Gentle rest and wind-down practice to support restorative sleep.');
          matchedReasonsUr.add('پرسکون نیند اور ذہنی آرام کے لیے نرم رہنمائی۔');
        }
      }

      if (hasEpdsLowMood &&
          (activity.domains.contains('mood') ||
              activity.category == ActivityCategory.mood)) {
        score += 3.0;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('A warm, gentle practice to support emotional comfort and mood.');
          matchedReasonsUr.add('جذباتی سکون اور موڈ کی بہتری کے لیے ایک نرم عمل۔');
        }
      }

      if (hasEpdsGuilt &&
          (activity.domains.contains('cognitive') ||
              activity.category == ActivityCategory.thoughts ||
              activity.category == ActivityCategory.maternalConfidence)) {
        score += 3.0;
        if (matchedReasonsEn.length < 2) {
          matchedReasonsEn.add('Self-compassion practice to soften self-judgment and guilt.');
          matchedReasonsUr.add('خود پر الزام تراشی کم کرنے اور نرمی پیدا کرنے کے لیے معاون عمل۔');
        }
      }

      // H. Recent Mood and State Matching (Mood Integration)
      if (latestMood != null) {
        final userMood = latestMood.mood.toLowerCase();

        // 1. Mood category correspondence
        if (userMood == 'calm' && (activity.category == ActivityCategory.mood || activity.category == ActivityCategory.bonding || activity.domains.contains('mindfulness'))) {
          score += moodMatchWeight;
          if (matchedReasonsEn.length < 2) {
            matchedReasonsEn.add('Selected to maintain and celebrate your calm state of mind.');
            matchedReasonsUr.add('آپ کے پرسکون احساس کو برقرار رکھنے کے لیے منتخب کردہ۔');
          }
        } else if ((userMood == 'anxious' || userMood == 'stressed') &&
            (activity.category == ActivityCategory.anxiety || activity.category == ActivityCategory.overwhelm || activity.domains.contains('anxiety') || activity.domains.contains('overwhelm'))) {
          score += moodMatchWeight * 1.2;
          if (matchedReasonsEn.length < 2) {
            matchedReasonsEn.add('Recommended to gently release today\'s tension and stress.');
            matchedReasonsUr.add('آج کے دباؤ اور بے چینی کو دور کرنے کے لیے تجویز کردہ۔');
          }
        } else if ((userMood == 'sad' || userMood == 'tired') &&
            (activity.category == ActivityCategory.sleep || activity.category == ActivityCategory.mood || activity.category == ActivityCategory.physicalWellbeing)) {
          score += moodMatchWeight * 1.1;
          if (matchedReasonsEn.length < 2) {
            matchedReasonsEn.add('Low-effort restorative practice to nourish your emotional energy.');
            matchedReasonsUr.add('آپ کی جذباتی توانائی کی بحالی کے لیے ایک نرم اور آسان عمل۔');
          }
        } else if (userMood == 'happy' && (activity.category == ActivityCategory.bonding || activity.category == ActivityCategory.maternalConfidence || activity.category == ActivityCategory.socialSupport)) {
          score += moodMatchWeight;
          if (matchedReasonsEn.length < 2) {
            matchedReasonsEn.add('A joyful moment to celebrate warmth and connection.');
            matchedReasonsUr.add('خوشی اور محبت کے لمحات کو منانے کے لیے تجویز کردہ۔');
          }
        }

        // 2. Energy Level Scoring
        if (latestMood.energyLevel != null) {
          final energy = latestMood.energyLevel!;
          if (energy <= 2) {
            // Low energy: favor shorter, restful activities (<= 5 min)
            if (activity.estimatedMinutes <= 5) {
              score += energyMatchWeight;
            } else if (activity.estimatedMinutes > 10) {
              score -= 3.0; // Penalize high effort when drained
            }
          } else if (energy >= 4) {
            // High energy: favor active or bonding activities
            if (activity.category == ActivityCategory.bonding || activity.category == ActivityCategory.physicalWellbeing) {
              score += energyMatchWeight;
            }
          }
        }

        // 3. Available Time Scoring
        if (latestMood.availableTimeMinutes != null && latestMood.availableTimeMinutes! > 0) {
          final timeAvail = latestMood.availableTimeMinutes!;
          final timeDiff = (timeAvail - activity.estimatedMinutes).abs();
          if (timeDiff <= 2) {
            score += 2.0; // Sweet spot match
          }
        }
      }

      // I. Previous Helpfulness Feedback Boost
      if (helpfulIds.contains(activity.id)) {
        score += previouslyHelpfulWeight;
      }

      // I. Recent Repetition Cooldown (Deprioritize immediately repeated activities)
      if (recentlyCompletedIds.contains(activity.id)) {
        score -= 15.0; // Pushes it down while allowing it to surface in Explore
      }

      // Compile final explainable reason
      final explEn = matchedReasonsEn.isNotEmpty
          ? matchedReasonsEn.first
          : 'Selected to match your daily wellbeing profile.';
      final explUr = matchedReasonsUr.isNotEmpty
          ? matchedReasonsUr.first
          : 'آپ کی روزمرہ کی ضرورت کے مطابق منتخب کیا گیا۔';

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

    // Ensure category diversity in the top 3 (do not recommend 3 from the exact same category if alternatives exist)
    final top3 = <RecommendedActivity>[];
    final selectedCategories = <ActivityCategory>{};

    for (final rec in scoredList) {
      if (top3.length >= 3) break;
      if (!selectedCategories.contains(rec.activity.category) ||
          scoredList.length < 4) {
        top3.add(rec);
        selectedCategories.add(rec.activity.category);
      }
    }

    // If diversity pass yielded fewer than 3, fill in remaining best candidates
    if (top3.length < 3) {
      for (final rec in scoredList) {
        if (top3.length >= 3) break;
        if (!top3.contains(rec)) {
          top3.add(rec);
        }
      }
    }

    return ActivityRecommendationResult(
      topRecommendations: top3,
      hasActiveSafetyConcern: false,
      isPersonalized: true,
      hasQuestionnaire: latestQuestionnaire != null,
      hasEpds: latestEpds != null,
      hasMood: latestMood != null,
      greetingEn: greetings['en']!,
      greetingUr: greetings['ur']!,
    );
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
        'ur': 'آپ پہلے بھی مشکل لمحات سے گزری ہیں۔ آئیے ایک چھوٹا سا قدم اٹھائیں۔',
      };
    }
    if (tone.contains('Practical')) {
      return {
        'en': 'Choose one thing you can do in the next 10 minutes.',
        'ur': 'کوئی ایک ایسی چیز چنیں جو آپ اگلے 10 منٹ میں کر سکیں۔',
      };
    }
    if (tone.contains('supportive friend') || tone.contains('friend')) {
      return {
        'en': "Okay, let's make today a little easier together.",
        'ur': 'آئیے مل کر آج کے دن کو کچھ آسان بناتے ہیں۔',
      };
    }
    // Default: Soft & comforting
    return {
      'en': "Let's take a small, gentle pause together.",
      'ur': 'آئیے ایک پرسکون اور نرم وقفہ لیتے ہیں۔',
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
        return 'اس لیے تجویز کیا گیا کیونکہ آپ نے نیند کو بہتر بنانے کی خواہش ظاہر کی۔';
      case 'calm_anxiety':
        return 'پریشانی اور بے چینی کو پرسکون کرنے کے لیے تجویز کیا گیا۔';
      case 'quiet_overthinking':
        return 'سوچوں کے ہجوم کو پرسکون کرنے کے لیے تجویز کیا گیا۔';
      case 'lift_mood':
        return 'موڈ کو بہتر بنانے اور خوشگوار احساس کے لیے تجویز کیا گیا۔';
      case 'feel_less_alone':
        return 'تنہائی کا احساس کم کرنے اور اپنائیت کے لیے تجویز کیا گیا۔';
      case 'maternal_confidence':
        return 'ماں کے طور پر آپ کے اعتماد کو بڑھانے کے لیے تجویز کیا گیا۔';
      case 'bond_with_baby':
        return 'بچے کے ساتھ بغیر دباؤ کے پیار بھرے تعلق کے لیے تجویز کیا گیا۔';
      case 'more_energy':
        return 'جسمانی توانائی کو بحال کرنے کے لیے تجویز کیا گیا۔';
      case 'feel_better_about_myself':
        return 'اپنے ساتھ مہربانی اور حوصلہ افزائی کے لیے تجویز کیا گیا۔';
      case 'manage_stress':
        return 'روزمرہ کے تناؤ اور بوجھ کو ہلکا کرنے کے لیے تجویز کیا گیا۔';
      case 'understand_feelings':
        return 'اپنے احساسات کو بہتر سمجھنے کے لیے تجویز کیا گیا۔';
      default:
        return 'آپ کے منتخب کردہ مقصد کی مناسبت سے تجویز کیا گیا۔';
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
        return 'آپ نے خاموشی اور تنہائی کو پرسکون ذریعہ قرار دیا۔';
      case 'music':
        return 'آپ نے موسیقی اور دھیمی آوازوں کو سکون بخش قرار دیا۔';
      case 'rest':
        return 'آپ نے آرام کو توانائی کی بحالی کا ذریعہ منتخب کیا۔';
      case 'outside':
        return 'آپ نے تازہ ہوا کو سکون کا ذریعہ بتایا۔';
      case 'talking':
        return 'آپ نے بات چیت اور رابطے کو پسندیدہ ذریعہ بتایا۔';
      case 'self_care':
        return 'آپ نے اپنی ذات کے خیال کو سکون بخش قرار دیا۔';
      case 'creative':
        return 'آپ نے تخلیقی اظہار کو مفید قرار دیا۔';
      case 'baby_time':
        return 'آپ نے بچے کے ساتھ پرسکون وقت کو تسلی بخش پایا۔';
      default:
        return 'آپ کے پسندیدہ طریقۂ سکون کی مناسبت سے۔';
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
        return 'جب سوچیں بہت زیادہ پریشان کر رہی ہوں تو یہ سکون دیتا ہے۔';
      case 'poor_sleep':
        return 'کم نیند والے دنوں میں پرسکون آرام کے لیے تیار کیا گیا۔';
      case 'everything_at_once':
        return 'جب تمام کام ایک ساتھ سر پر ہوں تو بوجھ کم کرنے کے لیے۔';
      case 'being_alone':
        return 'تنہائی کے لمحات میں تسلی اور ہمدردی کے لیے۔';
      case 'household_work':
        return 'گھریلو کاموں کے دباؤ سے ایک مختصر وقفہ۔';
      case 'baby_difficulties':
        return 'جب بچے کی دیکھ بھال مشکل لگ رہی ہو تو اس وقت کے لیے۔';
      default:
        return 'مشکل لمحات میں پرسکون رہنے کے لیے۔';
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
        return 'نیند اور آرام کی ضرورت کے پیش نظر منتخب کیا گیا۔';
      case 'anxiety':
        return 'اعصابی تناؤ اور بے چینی کو کم کرنے کے لیے منتخب کیا گیا۔';
      case 'overwhelm':
        return 'ذہنی بوجھ کو ہلکا اور دن کو آسان بنانے کے لیے۔';
      case 'mood':
        return 'دل کو نرمی اور خوشگوار تسلی دینے کے لیے۔';
      case 'social':
        return 'سماجی رابطے اور مدد کو فروغ دینے کے لیے۔';
      case 'maternal':
        return 'ماں کے طور پر آپ کے اعتماد کی بحالی کے لیے۔';
      case 'bonding':
        return 'بچے سے پرسکون اور محبت بھرا رشتہ قائم کرنے کے لیے۔';
      case 'physical':
        return 'جسمانی تھکن اور کھنچاؤ دور کرنے کے لیے۔';
      default:
        return 'آپ کے موجودہ جائزے کے مطابق منتخب کیا گیا۔';
    }
  }

  /// Records an activity completion record with feedback to Firestore
  /// under `users/{uid}/recommendation_history/{recommendationId}`
  Future<void> recordActivityCompletion({
    required String activityId,
    String? userId,
    required DateTime startedAt,
    required DateTime completedAt,
    required int durationSeconds,
    String? feedback,
    String? sourceMood,
    String? sourceEpdsSeverity,
  }) async {
    final uid = userId ?? _moodService.currentUserId;
    if (uid != null && uid.isNotEmpty) {
      try {
        final docRef = FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('recommendation_history')
            .doc();

        await docRef.set({
          'recommendationId': docRef.id,
          'activityId': activityId,
          'userId': uid,
          'startedAt': Timestamp.fromDate(startedAt),
          'completedAt': Timestamp.fromDate(completedAt),
          'durationSeconds': durationSeconds,
          'status': 'completed',
          'feedback': feedback,
          'sourceMood': sourceMood,
          'sourceEpdsSeverity': sourceEpdsSeverity,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        // Fallback or offline safe
      }
    }
  }
}
