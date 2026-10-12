import '../models/initial_questionnaire_result.dart';

/// Centralized mapping service for the NurtureAI Initial Questionnaire.
///
/// Converts raw 34-question responses into structured, evidence-informed
/// support profiles, context flags, history records, support source, explicit
/// needs, user goals, coping preferences, triggers, personalization settings,
/// and assessment-scoped safety state.
///
/// CRITICAL PRINCIPLES:
/// 1. Domain scores (0.0 to 1.0) are evidence-informed personalization signals,
///    NOT psychiatric diagnoses or clinically validated thresholds.
/// 2. No arbitrary clinical labels (e.g. low/moderate/elevated/high) are assigned.
/// 3. History is strictly segregated from current domain scores.
/// 4. User goals are strictly preserved independently of calculated signals.
/// 5. Q18 captures support source context, while Q19 captures perceived support need.
/// 6. Safety responses belong to the specific assessment snapshot.
class InitialQuestionnaireMappingService {
  static const String questionnaireVersion = '1.0';
  static const String scoringVersion = '1.0';

  /// Evaluates [rawResponses] (Map of question ID 1..34 to 0-indexed selected option)
  /// and produces an immutable [InitialQuestionnaireResult].
  static InitialQuestionnaireResult evaluateResponses({
    required Map<int, int> rawResponses,
    String? userId,
    String? questionnaireId,
    DateTime? completedAt,
  }) {
    final timestamp = completedAt ?? DateTime.now();
    final qId = questionnaireId ??
        'iqr_${timestamp.millisecondsSinceEpoch}_${rawResponses.hashCode.abs()}';

    // 1. Context Flags
    final contextFlags = <String>[];
    _extractContext(rawResponses, contextFlags);

    // 2. History Flags (Strictly segregated from current domains)
    final historyFlags = <String>[];
    _extractHistory(rawResponses, historyFlags);

    // 3. Support Source (Q18)
    final supportSource = _extractSupportSource(rawResponses);

    // 4. Stated Support Needs (Q20)
    final supportNeeds = <String>[];
    _extractSupportNeeds(rawResponses, supportNeeds, contextFlags);

    // 5. Coping Preferences (Q27)
    final copingPreferences = <String>[];
    _extractCopingPreferences(rawResponses, copingPreferences);

    // 6. Triggers / Stressors (Q28)
    final triggers = <String>[];
    _extractTriggers(rawResponses, triggers);

    // 7. User Goals (Q29)
    final userGoals = <String>[];
    _extractUserGoals(rawResponses, userGoals);

    // 8. Personalization Settings (Q30..Q33)
    final personalizationSettings = _extractPersonalization(rawResponses);

    // 9. Safety Screening Snapshot (Q34)
    final safetyState = _extractSafety(rawResponses, timestamp);

    // 10. Continuous Support Domain Signals (0.0 to 1.0)
    final domainProfile = _calculateDomainProfile(rawResponses);

    return InitialQuestionnaireResult(
      questionnaireId: qId,
      userId: userId,
      completedAt: timestamp,
      rawResponses: Map.unmodifiable(rawResponses),
      domainProfile: domainProfile,
      contextFlags: List.unmodifiable(contextFlags),
      historyFlags: List.unmodifiable(historyFlags),
      supportSource: supportSource,
      supportNeeds: List.unmodifiable(supportNeeds),
      copingPreferences: List.unmodifiable(copingPreferences),
      triggers: List.unmodifiable(triggers),
      userGoals: List.unmodifiable(userGoals),
      personalizationSettings: personalizationSettings,
      safetyState: safetyState,
      questionnaireVersion: questionnaireVersion,
      scoringVersion: scoringVersion,
      createdAt: timestamp,
    );
  }

  // --- Context Extraction (Q1, Q2, Q3, Q21) ---
  static void _extractContext(Map<int, int> answers, List<String> flags) {
    // Q1: Motherhood Journey
    if (answers.containsKey(1)) {
      const q1Labels = [
        'FIRST_TIME_MOTHER',
        'MOTHER_OF_ONE',
        'MOTHER_OF_MORE_THAN_ONE',
        'CARING_NON_BIOLOGICAL_CHILD',
        'OTHER_MOTHERHOOD_JOURNEY',
      ];
      final idx = answers[1]!;
      if (idx >= 0 && idx < q1Labels.length) {
        flags.add('MOTHERHOOD_CONTEXT:${q1Labels[idx]}');
      }
    }

    // Q2: Baby Age
    if (answers.containsKey(2)) {
      const q2Labels = [
        'UNDER_1_MONTH',
        '1_TO_3_MONTHS',
        '4_TO_6_MONTHS',
        '7_TO_9_MONTHS',
        '10_TO_12_MONTHS',
        'MORE_THAN_1_YEAR',
      ];
      final idx = answers[2]!;
      if (idx >= 0 && idx < q2Labels.length) {
        flags.add('BABY_AGE_CONTEXT:${q2Labels[idx]}');
      }
    }

    // Q3: Living Situation
    if (answers.containsKey(3)) {
      const q3Labels = [
        'PARTNER_AND_BABY',
        'EXTENDED_FAMILY',
        'PARENTS_FAMILY',
        'JUST_ME_AND_BABY',
        'MOSTLY_BY_MYSELF',
        'OTHER_LIVING_ARRANGEMENT',
      ];
      final idx = answers[3]!;
      if (idx >= 0 && idx < q3Labels.length) {
        flags.add('LIVING_SITUATION_CONTEXT:${q3Labels[idx]}');
      }
    }

    // Q21: No Partner context flag
    if (answers.containsKey(21) && answers[21] == 5) {
      flags.add('NO_PARTNER_CONTEXT');
    }

    // Q14: Ongoing chronic health condition
    if (answers.containsKey(14) && answers[14] == 4) {
      flags.add('HEALTH_CONTEXT:CHRONIC_PROBLEM');
    }

    // Q22: Life stressors in mind
    if (answers.containsKey(22)) {
      final ans22 = answers[22]!;
      if (ans22 == 2) flags.add('FAMILY_CONTEXT:PROBLEMS');
      if (ans22 == 3) flags.add('FINANCIAL_STRESS');
      if (ans22 == 4) flags.add('HEALTH_CONTEXT');
      if (ans22 == 5) flags.add('LIFE_STRESS:WORK');
      if (ans22 == 6) flags.add('LIFE_STRESS:STUDIES');
    }
  }

  // --- History Extraction (Q25, Q26) ---
  static void _extractHistory(Map<int, int> answers, List<String> flags) {
    if (answers.containsKey(25)) {
      const q25Labels = [
        'PRE_MOTHERHOOD_MOSTLY_GOOD',
        'PRE_MOTHERHOOD_SOME_DIFFICULT_PERIODS',
        'PRE_MOTHERHOOD_FREQUENTLY_DIFFICULT',
        'PRE_MOTHERHOOD_SOUGHT_PROFESSIONAL_HELP',
        'PRE_MOTHERHOOD_RECEIVED_TREATMENT',
        'PRE_MOTHERHOOD_NOT_SURE',
      ];
      final idx = answers[25]!;
      if (idx >= 0 && idx < q25Labels.length) {
        flags.add(q25Labels[idx]);
      }
    }

    if (answers.containsKey(26)) {
      const q26Labels = [
        'HISTORY_DEPRESSION',
        'HISTORY_ANXIETY',
        'HISTORY_PANIC',
        'HISTORY_INTRUSIVE_THOUGHTS',
        'HISTORY_SEVERE_STRESS',
        'HISTORY_NONE',
        'HISTORY_NOT_SURE',
      ];
      final idx = answers[26]!;
      if (idx >= 0 && idx < q26Labels.length) {
        flags.add(q26Labels[idx]);
      }
    }
  }

  // --- Support Source (Q18) ---
  static String _extractSupportSource(Map<int, int> answers) {
    if (!answers.containsKey(18)) return 'NOT_SPECIFIED';
    switch (answers[18]) {
      case 0:
        return 'PARTNER_SUPPORT';
      case 1:
        return 'MOTHER_SUPPORT';
      case 2:
        return 'FAMILY_SUPPORT';
      case 3:
        return 'FRIEND_SISTER_SUPPORT';
      case 4:
        return 'HEALTHCARE_PROFESSIONAL_SUPPORT';
      case 5:
        return 'OTHER_SUPPORT';
      case 6:
        return 'NO_SUPPORT_PERSON';
      default:
        return 'NOT_SPECIFIED';
    }
  }

  // --- Support Needs (Q20) ---
  static void _extractSupportNeeds(
    Map<int, int> answers,
    List<String> needs,
    List<String> contextFlags,
  ) {
    if (!answers.containsKey(20)) return;
    switch (answers[20]) {
      case 0:
        needs.add('LISTENING_SUPPORT');
        break;
      case 1:
        needs.add('PRACTICAL_SUPPORT');
        break;
      case 2:
        needs.add('EMOTIONAL_SUPPORT');
        break;
      case 3:
        needs.add('BABY_CARE_SUPPORT');
        break;
      case 4:
        needs.add('CLINICAL_SUPPORT');
        break;
      case 5:
        needs.add('FINANCIAL_SUPPORT');
        contextFlags.add('FINANCIAL_STRESS_CONTEXT');
        break;
      case 6:
        needs.add('SELF_CARE_TIME');
        break;
      case 7:
        needs.add('UNSPECIFIED_SUPPORT_NEED');
        break;
    }
  }

  // --- Coping Preferences (Q27) ---
  static void _extractCopingPreferences(Map<int, int> answers, List<String> prefs) {
    if (!answers.containsKey(27)) return;
    const labels = [
      'TALKING',
      'MUSIC',
      'SPIRITUAL',
      'OUTDOOR',
      'REST',
      'SELF_CARE',
      'BABY_TIME',
      'CREATIVE',
      'HUMOR',
      'QUIET_TIME',
      'LOW_PERCEIVED_COPING',
    ];
    final idx = answers[27]!;
    if (idx >= 0 && idx < labels.length) {
      prefs.add(labels[idx]);
    }
  }

  // --- Triggers (Q28) ---
  static void _extractTriggers(Map<int, int> answers, List<String> triggers) {
    if (!answers.containsKey(28)) return;
    const labels = [
      'SLEEP_TRIGGER',
      'FINANCIAL_TRIGGER',
      'RELATIONSHIP_TRIGGER',
      'FAMILY_PRESSURE',
      'BABY_CARE_TRIGGER',
      'CRITICISM_TRIGGER',
      'HOUSEHOLD_TRIGGER',
      'SOCIAL_MEDIA_TRIGGER',
      'RUMINATION_TRIGGER',
      'ISOLATION_TRIGGER',
      'MULTIPLE_STRESSORS',
    ];
    final idx = answers[28]!;
    if (idx >= 0 && idx < labels.length) {
      triggers.add(labels[idx]);
    }
  }

  // --- User Goals (Q29) ---
  static void _extractUserGoals(Map<int, int> answers, List<String> goals) {
    if (!answers.containsKey(29)) return;
    const labels = [
      'LIFT_MOOD',
      'CALM_ANXIETY',
      'IMPROVE_SLEEP',
      'QUIET_OVERTHINKING',
      'FEEL_LESS_ALONE',
      'FEEL_MORE_CONFIDENT_AS_MOTHER',
      'FEEL_CLOSER_TO_BABY',
      'MORE_ENERGY',
      'FEEL_BETTER_ABOUT_MYSELF',
      'MANAGE_STRESS',
      'UNDERSTAND_FEELINGS',
    ];
    final idx = answers[29]!;
    if (idx >= 0 && idx < labels.length) {
      goals.add(labels[idx]);
    }
  }

  // --- Personalization Settings (Q30..Q33) ---
  static PersonalizationSettings _extractPersonalization(Map<int, int> answers) {
    String tone = 'Soft & comforting';
    if (answers.containsKey(30)) {
      const tones = [
        'Soft & comforting',
        'Motivating',
        'Practical & clear',
        'Like a supportive friend',
        'Light & playful',
        'Informative',
        'Quiet & gentle',
      ];
      final idx = answers[30]!;
      if (idx >= 0 && idx < tones.length) tone = tones[idx];
    }

    String checkIn = 'Occasionally';
    if (answers.containsKey(31)) {
      const checkIns = [
        'Occasionally',
        'Once a day',
        'A few gentle check-ins',
        'Only when I open the app',
        'Remind me',
      ];
      final idx = answers[31]!;
      if (idx >= 0 && idx < checkIns.length) checkIn = checkIns[idx];
    }

    String interaction = 'Pictures & icons';
    if (answers.containsKey(32)) {
      const interactions = [
        'Pictures & icons',
        'Typing',
        'Speaking',
        'Listening',
        'Chatting',
      ];
      final idx = answers[32]!;
      if (idx >= 0 && idx < interactions.length) interaction = interactions[idx];
    }

    String lang = 'Both';
    if (answers.containsKey(33)) {
      const langs = ['Urdu', 'English', 'Both'];
      final idx = answers[33]!;
      if (idx >= 0 && idx < langs.length) lang = langs[idx];
    }

    return PersonalizationSettings(
      tonePreference: tone,
      checkInPreference: checkIn,
      interactionPreference: interaction,
      languagePreference: lang,
    );
  }

  // --- Canonical Stable Mappings for Activity Personalization Engine ---
  static const Map<String, String> q20CanonicalMap = {
    'LISTENING_SUPPORT': 'someone_to_listen',
    'someone_to_listen': 'someone_to_listen',
    'PRACTICAL_SUPPORT': 'practical_help',
    'practical_help': 'practical_help',
    'EMOTIONAL_SUPPORT': 'emotional_comfort',
    'emotional_comfort': 'emotional_comfort',
    'BABY_CARE_SUPPORT': 'help_with_baby',
    'help_with_baby': 'help_with_baby',
    'CLINICAL_SUPPORT': 'professional_guidance',
    'professional_guidance': 'professional_guidance',
    'FINANCIAL_SUPPORT': 'financial_support',
    'financial_support': 'financial_support',
    'SELF_CARE_TIME': 'time_for_myself',
    'time_for_myself': 'time_for_myself',
    'UNSPECIFIED_SUPPORT_NEED': 'dont_know',
    'dont_know': 'dont_know',
  };

  static const Map<String, String> q27CanonicalMap = {
    'TALKING': 'talking',
    'talking': 'talking',
    'MUSIC': 'music',
    'music': 'music',
    'SPIRITUAL': 'spiritual',
    'spiritual': 'spiritual',
    'OUTDOOR': 'outside',
    'outside': 'outside',
    'REST': 'rest',
    'rest': 'rest',
    'SELF_CARE': 'self_care',
    'self_care': 'self_care',
    'BABY_TIME': 'baby_time',
    'baby_time': 'baby_time',
    'CREATIVE': 'creative',
    'creative': 'creative',
    'HUMOR': 'humor',
    'humor': 'humor',
    'QUIET_TIME': 'quiet',
    'quiet': 'quiet',
    'LOW_PERCEIVED_COPING': 'nothing_helps',
    'nothing_helps': 'nothing_helps',
  };

  static const Map<String, String> q28CanonicalMap = {
    'SLEEP_TRIGGER': 'poor_sleep',
    'poor_sleep': 'poor_sleep',
    'FINANCIAL_TRIGGER': 'money_worries',
    'money_worries': 'money_worries',
    'RELATIONSHIP_TRIGGER': 'relationship_problems',
    'relationship_problems': 'relationship_problems',
    'FAMILY_PRESSURE': 'family_pressure',
    'family_pressure': 'family_pressure',
    'BABY_CARE_TRIGGER': 'baby_difficulties',
    'baby_difficulties': 'baby_difficulties',
    'CRITICISM_TRIGGER': 'criticism',
    'criticism': 'criticism',
    'HOUSEHOLD_TRIGGER': 'household_work',
    'household_work': 'household_work',
    'SOCIAL_MEDIA_TRIGGER': 'social_media',
    'social_media': 'social_media',
    'RUMINATION_TRIGGER': 'overthinking',
    'overthinking': 'overthinking',
    'ISOLATION_TRIGGER': 'being_alone',
    'being_alone': 'being_alone',
    'MULTIPLE_STRESSORS': 'everything_at_once',
    'everything_at_once': 'everything_at_once',
  };

  static const Map<String, String> q29CanonicalMap = {
    'LIFT_MOOD': 'lift_mood',
    'lift_mood': 'lift_mood',
    'CALM_ANXIETY': 'calm_anxiety',
    'calm_anxiety': 'calm_anxiety',
    'IMPROVE_SLEEP': 'improve_sleep',
    'improve_sleep': 'improve_sleep',
    'QUIET_OVERTHINKING': 'quiet_overthinking',
    'quiet_overthinking': 'quiet_overthinking',
    'FEEL_LESS_ALONE': 'feel_less_alone',
    'feel_less_alone': 'feel_less_alone',
    'FEEL_MORE_CONFIDENT_AS_MOTHER': 'maternal_confidence',
    'maternal_confidence': 'maternal_confidence',
    'FEEL_CLOSER_TO_BABY': 'bond_with_baby',
    'bond_with_baby': 'bond_with_baby',
    'MORE_ENERGY': 'more_energy',
    'more_energy': 'more_energy',
    'FEEL_BETTER_ABOUT_MYSELF': 'feel_better_about_myself',
    'feel_better_about_myself': 'feel_better_about_myself',
    'MANAGE_STRESS': 'manage_stress',
    'manage_stress': 'manage_stress',
    'UNDERSTAND_FEELINGS': 'understand_feelings',
    'understand_feelings': 'understand_feelings',
  };

  static String normalizeSupportNeed(String need) =>
      q20CanonicalMap[need] ?? need.toLowerCase();

  static String normalizeCopingPreference(String pref) =>
      q27CanonicalMap[pref] ?? pref.toLowerCase();

  static String normalizeTrigger(String trigger) =>
      q28CanonicalMap[trigger] ?? trigger.toLowerCase();

  static String normalizeGoal(String goal) =>
      q29CanonicalMap[goal] ?? goal.toLowerCase();

  /// Extracts non-clinical practical context signals from a questionnaire result
  static List<String> extractContextTags(InitialQuestionnaireResult result) {
    final tags = <String>{};
    for (final flag in result.contextFlags) {
      if (flag.contains('FIRST_TIME_MOTHER')) tags.add('first_time_mother');
      if (flag.contains('UNDER_1_MONTH')) tags.add('baby_under_1_month');
      if (flag.contains('1_TO_3_MONTHS')) tags.add('baby_1_to_3_months');
      if (flag.contains('4_TO_6_MONTHS')) tags.add('baby_4_to_6_months');
      if (flag.contains('JUST_ME_AND_BABY') || flag.contains('MOSTLY_BY_MYSELF')) {
        tags.add('living_alone');
      }
      if (flag.contains('EXTENDED_FAMILY') || flag.contains('PARENTS_FAMILY')) {
        tags.add('living_with_family');
      }
      if (flag.contains('NO_PARTNER_CONTEXT')) tags.add('no_partner');
      if (flag.contains('FINANCIAL_STRESS')) tags.add('financial_stress');
      if (flag.contains('LIFE_STRESS:WORK')) tags.add('work_pressure');
      if (flag.contains('LIFE_STRESS:STUDIES')) tags.add('study_pressure');
      if (flag.contains('FAMILY_CONTEXT:PROBLEMS')) tags.add('family_pressure');
    }

    if (result.supportSource == 'NO_SUPPORT_PERSON') {
      tags.add('limited_support');
    }

    final raw = result.rawResponses;
    if (raw.containsKey(19) && raw[19]! >= 3) {
      tags.add('limited_support');
    }
    if (raw.containsKey(11) && raw[11]! >= 2) {
      tags.add('baby_sleep_disruption');
    }
    if (raw.containsKey(12) && raw[12] == 0) {
      tags.add('baby_sleep_disruption');
    }
    if (raw.containsKey(12) && raw[12] == 2) {
      tags.add('household_pressure');
    }
    return tags.toList();
  }

  // --- Safety Screening Snapshot (Q34) ---
  static InitialQuestionnaireSafetyState _extractSafety(
    Map<int, int> answers,
    DateTime timestamp,
  ) {
    final opt = answers[34] ?? 0;
    final String level;
    final bool hasConcern;

    switch (opt) {
      case 1:
        level = 'safetyConcern';
        hasConcern = true;
        break;
      case 2:
        level = 'seriousSafetyConcern';
        hasConcern = true;
        break;
      case 3:
        level = 'urgentSafetyConcern';
        hasConcern = true;
        break;
      case 0:
      default:
        level = 'noConcern';
        hasConcern = false;
        break;
    }

    return InitialQuestionnaireSafetyState(
      selectedOption: opt,
      safetyLevel: level,
      hasSafetyConcern: hasConcern,
      assessedAt: timestamp,
      source: 'initial_questionnaire_q34',
    );
  }

  // --- Domain Profile Calculation ---
  static SupportDomainProfile _calculateDomainProfile(Map<int, int> a) {
    double moodScore = 0.0;
    double anxietyScore = 0.0;
    double overwhelmScore = 0.0;
    double sleepScore = 0.0;
    double cognitiveScore = 0.0;
    double maternalScore = 0.0;
    double bondingScore = 0.0;
    double socialScore = 0.0;
    double relationshipScore = 0.0;
    double physicalScore = 0.0;

    // Weights tracking for normalization
    double moodMax = 0.0;
    double anxietyMax = 0.0;
    double overwhelmMax = 0.0;
    double sleepMax = 0.0;
    double cognitiveMax = 0.0;
    double maternalMax = 0.0;
    double bondingMax = 0.0;
    double socialMax = 0.0;
    double relationshipMax = 0.0;
    double physicalMax = 0.0;

    void addSignal({
      required String domain,
      required double earned,
      required double maxPossible,
    }) {
      switch (domain) {
        case 'mood':
          moodScore += earned;
          moodMax += maxPossible;
          break;
        case 'anxiety':
          anxietyScore += earned;
          anxietyMax += maxPossible;
          break;
        case 'overwhelm':
          overwhelmScore += earned;
          overwhelmMax += maxPossible;
          break;
        case 'sleep':
          sleepScore += earned;
          sleepMax += maxPossible;
          break;
        case 'cognitive':
          cognitiveScore += earned;
          cognitiveMax += maxPossible;
          break;
        case 'maternal':
          maternalScore += earned;
          maternalMax += maxPossible;
          break;
        case 'bonding':
          bondingScore += earned;
          bondingMax += maxPossible;
          break;
        case 'social':
          socialScore += earned;
          socialMax += maxPossible;
          break;
        case 'relationship':
          relationshipScore += earned;
          relationshipMax += maxPossible;
          break;
        case 'physical':
          physicalScore += earned;
          physicalMax += maxPossible;
          break;
      }
    }

    // Q4: Weather feelings
    if (a.containsKey(4)) {
      final v = a[4]!;
      // 0: clear, 1: unsettled, 2: mixed, 3: low, 4: storm
      final mEarned = (v == 2) ? 0.35 : (v == 3) ? 0.65 : (v == 4) ? 0.90 : 0.0;
      final aEarned = (v == 1) ? 0.40 : (v == 2) ? 0.35 : 0.0;
      final oEarned = (v == 4) ? 0.85 : 0.0;

      addSignal(domain: 'mood', earned: mEarned, maxPossible: 0.90);
      addSignal(domain: 'anxiety', earned: aEarned, maxPossible: 0.40);
      if (oEarned > 0) addSignal(domain: 'overwhelm', earned: oEarned, maxPossible: 0.85);
    }

    // Q5: Closest feeling
    if (a.containsKey(5)) {
      final v = a[5]!;
      // 0: peaceful, 1: sensitive, 2: sad, 3: worried, 4: overwhelmed, 5: irritated, 6: numb, 7: all over
      if (v == 1) addSignal(domain: 'mood', earned: 0.30, maxPossible: 1.0);
      if (v == 2) addSignal(domain: 'mood', earned: 0.70, maxPossible: 1.0);
      if (v == 3) addSignal(domain: 'anxiety', earned: 0.75, maxPossible: 1.0);
      if (v == 4) addSignal(domain: 'overwhelm', earned: 0.80, maxPossible: 1.0);
      if (v == 5) {
        addSignal(domain: 'overwhelm', earned: 0.45, maxPossible: 1.0);
        addSignal(domain: 'mood', earned: 0.45, maxPossible: 1.0);
      }
      if (v == 6) addSignal(domain: 'mood', earned: 0.75, maxPossible: 1.0);
      if (v == 7) {
        addSignal(domain: 'cognitive', earned: 0.60, maxPossible: 1.0);
        addSignal(domain: 'overwhelm', earned: 0.55, maxPossible: 1.0);
      }
    }

    // Q6: Enjoying things (Primary Mood signal)
    if (a.containsKey(6)) {
      final v = a[6]!; // 0..5
      addSignal(domain: 'mood', earned: v / 5.0, maxPossible: 1.0);
    }

    // Q7: Feeling like self
    if (a.containsKey(7)) {
      final v = a[7]!;
      if (v >= 2) {
        final factor = (v == 2) ? 0.35 : 0.70;
        addSignal(domain: 'mood', earned: factor, maxPossible: 1.0);
        addSignal(domain: 'maternal', earned: factor, maxPossible: 1.0);
      }
    }

    // Q8: Energy battery
    if (a.containsKey(8)) {
      final v = a[8]!;
      if (v >= 2) {
        final factor = (v == 2) ? 0.40 : (v == 3) ? 0.70 : 0.90;
        addSignal(domain: 'sleep', earned: factor, maxPossible: 1.0);
        addSignal(domain: 'physical', earned: factor, maxPossible: 1.0);
        if (v >= 3) {
          addSignal(domain: 'overwhelm', earned: (v == 3) ? 0.35 : 0.65, maxPossible: 1.0);
        }
      }
    }

    // Q9: Everyday tasks (Overwhelm)
    if (a.containsKey(9)) {
      final v = a[9]!;
      addSignal(domain: 'overwhelm', earned: v / 4.0, maxPossible: 1.0);
    }

    // Q10: Concentration (Cognitive)
    if (a.containsKey(10)) {
      final v = a[10]!;
      addSignal(domain: 'cognitive', earned: v / 5.0, maxPossible: 1.0);
    }

    // Q11: Sleep quality
    if (a.containsKey(11)) {
      final v = a[11]!;
      final s = (v == 0) ? 0.0 : (v == 1) ? 0.20 : (v == 2) ? 0.50 : (v == 3) ? 0.60 : (v == 4) ? 0.75 : 0.90;
      addSignal(domain: 'sleep', earned: s, maxPossible: 1.0);
      if (v == 4) addSignal(domain: 'anxiety', earned: 0.50, maxPossible: 1.0);
      if (v == 5) addSignal(domain: 'physical', earned: 0.50, maxPossible: 1.0);
    }

    // Q12: Sleep reason
    if (a.containsKey(12)) {
      final v = a[12]!;
      if (v == 1) addSignal(domain: 'cognitive', earned: 0.50, maxPossible: 1.0);
      if (v == 2) addSignal(domain: 'anxiety', earned: 0.50, maxPossible: 1.0);
      if (v == 3) addSignal(domain: 'physical', earned: 0.50, maxPossible: 1.0);
      if (v == 4 || v == 5) addSignal(domain: 'overwhelm', earned: 0.50, maxPossible: 1.0);
    }

    // Q13: Body feeling
    if (a.containsKey(13)) {
      final v = a[13]!;
      addSignal(domain: 'physical', earned: v / 4.0, maxPossible: 1.0);
    }

    // Q14: Physical discomfort
    if (a.containsKey(14)) {
      final v = a[14]!;
      addSignal(domain: 'physical', earned: v / 4.0, maxPossible: 1.0);
    }

    // Q15: Familiar motherhood thoughts
    if (a.containsKey(15)) {
      final v = a[15]!;
      if (v == 2) {
        addSignal(domain: 'maternal', earned: 0.55, maxPossible: 1.0);
        addSignal(domain: 'anxiety', earned: 0.45, maxPossible: 1.0);
      } else if (v == 3) {
        addSignal(domain: 'maternal', earned: 0.75, maxPossible: 1.0);
        addSignal(domain: 'mood', earned: 0.55, maxPossible: 1.0);
      } else if (v == 4) {
        addSignal(domain: 'maternal', earned: 0.75, maxPossible: 1.0);
        addSignal(domain: 'overwhelm', earned: 0.70, maxPossible: 1.0);
      }
    }

    // Q16: Baby connection (Bonding)
    if (a.containsKey(16)) {
      final v = a[16]!;
      final b = (v == 0 || v == 1) ? 0.0 : (v == 2) ? 0.35 : (v == 3) ? 0.60 : (v == 4) ? 0.85 : 0.45;
      addSignal(domain: 'bonding', earned: b, maxPossible: 1.0);
    }

    // Q17: Hardest part of caring
    if (a.containsKey(17)) {
      final v = a[17]!;
      if (v == 0) addSignal(domain: 'sleep', earned: 0.40, maxPossible: 1.0);
      if (v == 1) {
        addSignal(domain: 'maternal', earned: 0.35, maxPossible: 1.0);
        addSignal(domain: 'physical', earned: 0.25, maxPossible: 1.0);
      }
      if (v == 2) {
        addSignal(domain: 'maternal', earned: 0.45, maxPossible: 1.0);
        addSignal(domain: 'overwhelm', earned: 0.40, maxPossible: 1.0);
      }
      if (v == 3) addSignal(domain: 'maternal', earned: 0.50, maxPossible: 1.0);
      if (v == 4) {
        addSignal(domain: 'maternal', earned: 0.35, maxPossible: 1.0);
        addSignal(domain: 'anxiety', earned: 0.45, maxPossible: 1.0);
      }
      if (v == 5) {
        addSignal(domain: 'social', earned: 0.45, maxPossible: 1.0);
        addSignal(domain: 'overwhelm', earned: 0.45, maxPossible: 1.0);
      }
      if (v == 6) {
        addSignal(domain: 'overwhelm', earned: 0.55, maxPossible: 1.0);
        addSignal(domain: 'mood', earned: 0.45, maxPossible: 1.0);
      }
    }

    // Q18: Support Source (Only contributes contextual social signal if NOBODY to turn to)
    if (a.containsKey(18)) {
      if (a[18] == 6) {
        // Nobody to turn to
        addSignal(domain: 'social', earned: 0.45, maxPossible: 1.0);
      }
    }

    // Q19: Support at home (Primary SOCIAL domain signal)
    if (a.containsKey(19)) {
      final v = a[19]!;
      final s = (v == 0) ? 0.0 : (v == 1) ? 0.10 : (v == 2) ? 0.35 : (v == 3) ? 0.70 : 0.95;
      addSignal(domain: 'social', earned: s, maxPossible: 1.0);
    }

    // Q21: Relationship with partner
    if (a.containsKey(21)) {
      final v = a[21]!;
      // Option 5 is "No partner" -> strictly context, zero relationship distress
      if (v != 5) {
        final r = (v == 0 || v == 1) ? 0.0 : (v == 2) ? 0.35 : (v == 3) ? 0.70 : 0.95;
        addSignal(domain: 'relationship', earned: r, maxPossible: 1.0);
      }
    }

    // Q22: Space in mind
    if (a.containsKey(22)) {
      final v = a[22]!;
      if (v == 0) addSignal(domain: 'maternal', earned: 0.30, maxPossible: 1.0);
      if (v == 1 || v == 2) addSignal(domain: 'relationship', earned: 0.40, maxPossible: 1.0);
      if (v == 4) addSignal(domain: 'physical', earned: 0.35, maxPossible: 1.0);
      if (v == 7) addSignal(domain: 'overwhelm', earned: 0.40, maxPossible: 1.0);
      if (v == 8) addSignal(domain: 'social', earned: 0.45, maxPossible: 1.0);
      if (v == 9) {
        addSignal(domain: 'overwhelm', earned: 0.60, maxPossible: 1.0);
        addSignal(domain: 'cognitive', earned: 0.35, maxPossible: 1.0);
      }
    }

    // Q23: When everything is quiet
    if (a.containsKey(23)) {
      final v = a[23]!;
      if (v == 1) addSignal(domain: 'cognitive', earned: 0.45, maxPossible: 1.0);
      if (v == 2 || v == 3) addSignal(domain: 'anxiety', earned: 0.55, maxPossible: 1.0);
      if (v == 4) {
        addSignal(domain: 'cognitive', earned: 0.45, maxPossible: 1.0);
        addSignal(domain: 'mood', earned: 0.35, maxPossible: 1.0);
      }
      if (v == 5) {
        addSignal(domain: 'cognitive', earned: 0.65, maxPossible: 1.0);
        addSignal(domain: 'anxiety', earned: 0.55, maxPossible: 1.0);
      }
      if (v == 6) addSignal(domain: 'mood', earned: 0.65, maxPossible: 1.0);
    }

    // Q24: Thought about yourself
    if (a.containsKey(24)) {
      final v = a[24]!;
      if (v == 2) {
        addSignal(domain: 'maternal', earned: 0.45, maxPossible: 1.0);
        addSignal(domain: 'anxiety', earned: 0.35, maxPossible: 1.0);
      } else if (v == 3) {
        addSignal(domain: 'maternal', earned: 0.55, maxPossible: 1.0);
        addSignal(domain: 'mood', earned: 0.45, maxPossible: 1.0);
      } else if (v == 4) {
        addSignal(domain: 'overwhelm', earned: 0.65, maxPossible: 1.0);
      } else if (v == 5) {
        addSignal(domain: 'social', earned: 0.40, maxPossible: 1.0);
        addSignal(domain: 'overwhelm', earned: 0.40, maxPossible: 1.0);
      }
    }

    // Normalize smoothly into 0.0 to 1.0 continuous signal
    double norm(double earned, double max) {
      if (max <= 0.0) return 0.0;
      return (earned / max).clamp(0.0, 1.0);
    }

    return SupportDomainProfile(
      mood: norm(moodScore, moodMax),
      anxiety: norm(anxietyScore, anxietyMax),
      overwhelm: norm(overwhelmScore, overwhelmMax),
      sleep: norm(sleepScore, sleepMax),
      cognitive: norm(cognitiveScore, cognitiveMax),
      maternal: norm(maternalScore, maternalMax),
      bonding: norm(bondingScore, bondingMax),
      social: norm(socialScore, socialMax),
      relationship: norm(relationshipScore, relationshipMax),
      physical: norm(physicalScore, physicalMax),
    );
  }
}
