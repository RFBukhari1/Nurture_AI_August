/// Evidence-informed personalization scores across 10 support domains.
///
/// NOTE: These are continuous personalization signals (0.0 to 1.0) used by NurtureAI
/// to tailor emotional and lifestyle support. They are NOT clinical diagnoses or
/// validated diagnostic scores.
class SupportDomainProfile {
  final double mood;
  final double anxiety;
  final double overwhelm;
  final double sleep;
  final double cognitive;
  final double maternal;
  final double bonding;
  final double social;
  final double relationship;
  final double physical;

  const SupportDomainProfile({
    this.mood = 0.0,
    this.anxiety = 0.0,
    this.overwhelm = 0.0,
    this.sleep = 0.0,
    this.cognitive = 0.0,
    this.maternal = 0.0,
    this.bonding = 0.0,
    this.social = 0.0,
    this.relationship = 0.0,
    this.physical = 0.0,
  });

  /// Map of domain names to their continuous signals (0.0 to 1.0).
  Map<String, double> toMap() {
    return {
      'mood': _round(mood),
      'anxiety': _round(anxiety),
      'overwhelm': _round(overwhelm),
      'sleep': _round(sleep),
      'cognitive': _round(cognitive),
      'maternal': _round(maternal),
      'bonding': _round(bonding),
      'social': _round(social),
      'relationship': _round(relationship),
      'physical': _round(physical),
    };
  }

  factory SupportDomainProfile.fromMap(Map<String, dynamic> map) {
    return SupportDomainProfile(
      mood: (map['mood'] as num?)?.toDouble() ?? 0.0,
      anxiety: (map['anxiety'] as num?)?.toDouble() ?? 0.0,
      overwhelm: (map['overwhelm'] as num?)?.toDouble() ?? 0.0,
      sleep: (map['sleep'] as num?)?.toDouble() ?? 0.0,
      cognitive: (map['cognitive'] as num?)?.toDouble() ?? 0.0,
      maternal: (map['maternal'] as num?)?.toDouble() ?? 0.0,
      bonding: (map['bonding'] as num?)?.toDouble() ?? 0.0,
      social: (map['social'] as num?)?.toDouble() ?? 0.0,
      relationship: (map['relationship'] as num?)?.toDouble() ?? 0.0,
      physical: (map['physical'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Returns domains ranked by signal magnitude in descending order.
  List<MapEntry<String, double>> topDomainSignals({int limit = 3}) {
    final entries = toMap().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(limit).toList();
  }

  static double _round(double val) => double.parse(val.clamp(0.0, 1.0).toStringAsFixed(2));

  @override
  String toString() => 'SupportDomainProfile(${toMap()})';
}

/// Safety screening snapshot for an individual assessment instance.
///
/// NOTE: Safety records are tied to their original assessment date. A positive
/// historical safety response remains historically documented, but does NOT imply
/// that the user is in a permanent active critical state indefinitely.
class InitialQuestionnaireSafetyState {
  final int selectedOption;
  final String safetyLevel; // 'noConcern', 'safetyConcern', 'seriousSafetyConcern', 'urgentSafetyConcern'
  final bool hasSafetyConcern;
  final DateTime assessedAt;
  final String source;

  const InitialQuestionnaireSafetyState({
    required this.selectedOption,
    required this.safetyLevel,
    required this.hasSafetyConcern,
    required this.assessedAt,
    this.source = 'initial_questionnaire_q34',
  });

  Map<String, dynamic> toMap() {
    return {
      'selectedOption': selectedOption,
      'safetyLevel': safetyLevel,
      'hasSafetyConcern': hasSafetyConcern,
      'assessedAt': assessedAt.toIso8601String(),
      'source': source,
    };
  }

  factory InitialQuestionnaireSafetyState.fromMap(Map<String, dynamic> map) {
    return InitialQuestionnaireSafetyState(
      selectedOption: map['selectedOption'] as int? ?? 0,
      safetyLevel: map['safetyLevel'] as String? ?? 'noConcern',
      hasSafetyConcern: map['hasSafetyConcern'] as bool? ?? false,
      assessedAt: map['assessedAt'] != null
          ? DateTime.parse(map['assessedAt'] as String)
          : DateTime.now(),
      source: map['source'] as String? ?? 'initial_questionnaire_q34',
    );
  }

  @override
  String toString() => 'InitialQuestionnaireSafetyState(level: $safetyLevel, concern: $hasSafetyConcern, at: $assessedAt)';
}

/// User personalization and interaction preferences.
class PersonalizationSettings {
  final String tonePreference;
  final String checkInPreference;
  final String interactionPreference;
  final String languagePreference;

  const PersonalizationSettings({
    this.tonePreference = 'Soft & comforting',
    this.checkInPreference = 'Occasionally',
    this.interactionPreference = 'Pictures & icons',
    this.languagePreference = 'Both',
  });

  Map<String, dynamic> toMap() {
    return {
      'tonePreference': tonePreference,
      'checkInPreference': checkInPreference,
      'interactionPreference': interactionPreference,
      'languagePreference': languagePreference,
    };
  }

  factory PersonalizationSettings.fromMap(Map<String, dynamic> map) {
    return PersonalizationSettings(
      tonePreference: map['tonePreference'] as String? ?? 'Soft & comforting',
      checkInPreference: map['checkInPreference'] as String? ?? 'Occasionally',
      interactionPreference: map['interactionPreference'] as String? ?? 'Pictures & icons',
      languagePreference: map['languagePreference'] as String? ?? 'Both',
    );
  }

  @override
  String toString() => 'PersonalizationSettings(${toMap()})';
}

/// Complete domain model for a single completed Initial Questionnaire assessment.
///
/// Encapsulates raw answers alongside separated, evidence-informed support profiles,
/// context tags, history flags, stated support needs, user goals, coping preferences,
/// triggers, personalization settings, and assessment-scoped safety state.
class InitialQuestionnaireResult {
  final String questionnaireId;
  final String? userId;
  final DateTime completedAt;

  /// Exact raw answers matching the question index (e.g. {1: 0, 2: 1, ... 34: 0})
  final Map<int, int> rawResponses;

  /// Evidence-informed support domain signals (0.0 to 1.0)
  final SupportDomainProfile domainProfile;

  /// Context tags (e.g. MOTHERHOOD_CONTEXT, BABY_AGE_CONTEXT, LIVING_SITUATION_CONTEXT, NO_PARTNER_CONTEXT)
  final List<String> contextFlags;

  /// Historical wellbeing flags (e.g. PRE_MOTHERHOOD_WELLBEING_HISTORY, HISTORY_DEPRESSION)
  final List<String> historyFlags;

  /// Stated support source from Q18 (e.g. PARTNER_SUPPORT, MOTHER_SUPPORT, NO_SUPPORT_PERSON)
  final String supportSource;

  /// Stated explicit support needs from Q20 (e.g. LISTENING_SUPPORT, PRACTICAL_SUPPORT)
  final List<String> supportNeeds;

  /// Stated coping preferences from Q27 (e.g. TALKING, MUSIC, REST)
  final List<String> copingPreferences;

  /// Life stressors and triggers from Q28 (e.g. SLEEP_TRIGGER, FINANCIAL_TRIGGER)
  final List<String> triggers;

  /// User explicit goals from Q29 (e.g. LIFT_MOOD, CALM_ANXIETY, IMPROVE_SLEEP)
  final List<String> userGoals;

  /// User communication and check-in preferences from Q30-Q33
  final PersonalizationSettings personalizationSettings;

  /// Safety screening snapshot for this specific assessment
  final InitialQuestionnaireSafetyState safetyState;

  /// Questionnaire structural version
  final String questionnaireVersion;

  /// Scoring and mapping algorithm version
  final String scoringVersion;

  final DateTime createdAt;

  const InitialQuestionnaireResult({
    required this.questionnaireId,
    this.userId,
    required this.completedAt,
    required this.rawResponses,
    required this.domainProfile,
    required this.contextFlags,
    required this.historyFlags,
    required this.supportSource,
    required this.supportNeeds,
    required this.copingPreferences,
    required this.triggers,
    required this.userGoals,
    required this.personalizationSettings,
    required this.safetyState,
    this.questionnaireVersion = '1.0',
    this.scoringVersion = '1.0',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'questionnaireId': questionnaireId,
      'userId': userId,
      'completedAt': completedAt.toIso8601String(),
      'rawResponses': rawResponses.map((k, v) => MapEntry(k.toString(), v)),
      'domainProfile': domainProfile.toMap(),
      'contextFlags': contextFlags,
      'historyFlags': historyFlags,
      'supportSource': supportSource,
      'supportNeeds': supportNeeds,
      'copingPreferences': copingPreferences,
      'triggers': triggers,
      'userGoals': userGoals,
      'personalizationSettings': personalizationSettings.toMap(),
      'safetyState': safetyState.toMap(),
      'questionnaireVersion': questionnaireVersion,
      'scoringVersion': scoringVersion,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory InitialQuestionnaireResult.fromJson(Map<dynamic, dynamic> rawJson) {
    final json = Map<String, dynamic>.from(rawJson);
    final rawMap = json['rawResponses'] is Map
        ? Map<String, dynamic>.from(json['rawResponses'] as Map)
        : <String, dynamic>{};
    final parsedRawResponses = <int, int>{};
    rawMap.forEach((k, v) {
      final keyInt = int.tryParse(k.toString());
      if (keyInt != null && v is num) {
        parsedRawResponses[keyInt] = v.toInt();
      }
    });

    Map<String, dynamic> asStringMap(dynamic value) {
      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
      return <String, dynamic>{};
    }

    return InitialQuestionnaireResult(
      questionnaireId: json['questionnaireId'] as String,
      userId: json['userId'] as String?,
      completedAt: DateTime.parse(json['completedAt'] as String),
      rawResponses: parsedRawResponses,
      domainProfile: SupportDomainProfile.fromMap(
        asStringMap(json['domainProfile']),
      ),
      contextFlags: (json['contextFlags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      historyFlags: (json['historyFlags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      supportSource: json['supportSource'] as String? ?? 'NOT_SPECIFIED',
      supportNeeds: (json['supportNeeds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      copingPreferences: (json['copingPreferences'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      triggers: (json['triggers'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      userGoals: (json['userGoals'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      personalizationSettings: PersonalizationSettings.fromMap(
        asStringMap(json['personalizationSettings']),
      ),
      safetyState: InitialQuestionnaireSafetyState.fromMap(
        asStringMap(json['safetyState']),
      ),
      questionnaireVersion: json['questionnaireVersion'] as String? ?? '1.0',
      scoringVersion: json['scoringVersion'] as String? ?? '1.0',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'InitialQuestionnaireResult(id: $questionnaireId, user: $userId, date: $completedAt, goals: $userGoals, safety: ${safetyState.safetyLevel})';
  }
}
