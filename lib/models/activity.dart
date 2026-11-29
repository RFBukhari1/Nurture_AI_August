/// Content categories for UI grouping and catalogue exploration in the Explore section.
///
/// NOTE: These are strictly content organization categories, NOT diagnoses.
enum ActivityCategory {
  mood,
  anxiety,
  overwhelm,
  sleep,
  thoughts,
  maternalConfidence,
  bonding,
  socialSupport,
  relationships,
  physicalWellbeing,
  creativeExpression,
  cognitiveLearning,
}

/// Structured Activity Model representing evidence-informed supportive coping content.
///
/// Clinical framing:
/// This model encapsulates gentle, evidence-informed personalized coping support.
/// It is NOT a clinical prescription, medical treatment, or psychotherapy replacement.
class Activity {
  /// Unique stable identifier (e.g., 'one_small_thing', 'grounding_54321')
  final String id;

  /// High-level content category for UI organization (Explore tab)
  final ActivityCategory category;

  /// Bilingual display title
  final String titleEn;
  final String titleUr;

  /// Concise 1-2 sentence preview for cards
  final String shortDescriptionEn;
  final String shortDescriptionUr;

  /// Detailed description and purpose
  final String fullDescriptionEn;
  final String fullDescriptionUr;

  /// Interactive step-by-step guidance
  final List<String> stepsEn;
  final List<String> stepsUr;

  /// Support domains this activity addresses (e.g. ['mood', 'overwhelm'])
  final List<String> domains;

  /// Explicit Q29 user goals this activity helps with (e.g. ['lift_mood', 'manage_stress'])
  final List<String> goals;

  /// Compatible Q27 coping preferences (e.g. ['quiet', 'music', 'rest', 'talking'])
  final List<String> copingPreferences;

  /// Compatible Q20 support needs (e.g. ['emotional_comfort', 'practical_help'])
  final List<String> supportNeeds;

  /// Compatible Q28 triggers (e.g. ['overthinking', 'baby_difficulties'])
  final List<String> triggers;

  /// Non-clinical context tags derived from questionnaire context (e.g. ['first_time_mother', 'limited_support'])
  final List<String> contextTags;

  /// Product-level activity suitability/filtering tiers (['LOW', 'MODERATE', 'HIGH', 'CRITICAL'])
  /// These control whether an activity is appropriate to surface in the app, not medical severity claims.
  final List<String> suitableRiskLevels;

  /// Estimated duration in minutes (e.g. 1, 3, 5, 10)
  final int estimatedMinutes;

  /// Semantic icon identifier for coherent icon mapping (e.g. 'sparkle', 'cloud', 'moon')
  final String iconName;

  /// Whether internet connection is required (offline-first design default: false)
  final bool requiresInternet;

  /// Whether audio playback is needed (default: false)
  final bool requiresAudio;

  /// Academic/documentation evidence family (e.g. 'behavioral_activation', 'grounding')
  final String evidenceFamily;

  /// Academic/clinical notes for documentation purposes (never shown as medical claims in UI)
  final String? evidenceNotes;

  /// Explicit safety restrictions (e.g. ['unsafe_relationship', 'active_safety_concern'])
  final List<String> safetyRestrictions;

  /// Household materials needed, if any (empty = no materials needed)
  final List<String> materials;

  /// Energy requirement: 'Low', 'Medium', or 'High'
  final String energyRequirement;

  /// Suitable mood tags (e.g. ['sad', 'stressed', 'anxious', 'lonely', 'tired'])
  final List<String> moodTags;

  /// Whether the activity is suitable during pregnancy
  final bool pregnancySuitable;

  /// Whether the activity is suitable during postpartum recovery
  final bool postpartumSuitable;

  /// Optional pregnancy/postpartum/infant-safety guidance note
  final String? safetyNotes;

  const Activity({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleUr,
    required this.shortDescriptionEn,
    required this.shortDescriptionUr,
    required this.fullDescriptionEn,
    required this.fullDescriptionUr,
    required this.stepsEn,
    required this.stepsUr,
    required this.domains,
    required this.goals,
    required this.copingPreferences,
    required this.supportNeeds,
    required this.triggers,
    required this.contextTags,
    required this.suitableRiskLevels,
    required this.estimatedMinutes,
    required this.iconName,
    this.requiresInternet = false,
    this.requiresAudio = false,
    required this.evidenceFamily,
    this.evidenceNotes,
    this.safetyRestrictions = const [],
    this.materials = const [],
    this.energyRequirement = 'Low',
    this.moodTags = const [],
    this.pregnancySuitable = true,
    this.postpartumSuitable = true,
    this.safetyNotes,
  });

  /// Localized title based on Urdu toggle
  String localizedTitle(bool isUrdu) => isUrdu ? titleUr : titleEn;

  /// Localized short description
  String localizedShortDescription(bool isUrdu) =>
      isUrdu ? shortDescriptionUr : shortDescriptionEn;

  /// Localized full description
  String localizedFullDescription(bool isUrdu) =>
      isUrdu ? fullDescriptionUr : fullDescriptionEn;

  /// Localized steps list
  List<String> localizedSteps(bool isUrdu) => isUrdu ? stepsUr : stepsEn;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category.name,
      'title_en': titleEn,
      'title_ur': titleUr,
      'short_desc_en': shortDescriptionEn,
      'short_desc_ur': shortDescriptionUr,
      'full_desc_en': fullDescriptionEn,
      'full_desc_ur': fullDescriptionUr,
      'steps_en': stepsEn.join('||'),
      'steps_ur': stepsUr.join('||'),
      'domains': domains.join(','),
      'goals': goals.join(','),
      'coping_preferences': copingPreferences.join(','),
      'support_needs': supportNeeds.join(','),
      'triggers': triggers.join(','),
      'context_tags': contextTags.join(','),
      'suitable_risk_levels': suitableRiskLevels.join(','),
      'estimated_minutes': estimatedMinutes,
      'icon_name': iconName,
      'requires_internet': requiresInternet ? 1 : 0,
      'requires_audio': requiresAudio ? 1 : 0,
      'evidence_family': evidenceFamily,
      'evidence_notes': evidenceNotes,
      'safety_restrictions': safetyRestrictions.join(','),
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'] as String,
      category: ActivityCategory.values.firstWhere(
        (c) => c.name == map['category'],
        orElse: () => ActivityCategory.mood,
      ),
      titleEn: map['title_en'] as String,
      titleUr: map['title_ur'] as String,
      shortDescriptionEn: map['short_desc_en'] as String,
      shortDescriptionUr: map['short_desc_ur'] as String,
      fullDescriptionEn: map['full_desc_en'] as String,
      fullDescriptionUr: map['full_desc_ur'] as String,
      stepsEn: (map['steps_en'] as String).split('||'),
      stepsUr: (map['steps_ur'] as String).split('||'),
      domains: (map['domains'] as String).split(',').where((s) => s.isNotEmpty).toList(),
      goals: (map['goals'] as String).split(',').where((s) => s.isNotEmpty).toList(),
      copingPreferences: (map['coping_preferences'] as String).split(',').where((s) => s.isNotEmpty).toList(),
      supportNeeds: (map['support_needs'] as String).split(',').where((s) => s.isNotEmpty).toList(),
      triggers: (map['triggers'] as String).split(',').where((s) => s.isNotEmpty).toList(),
      contextTags: (map['context_tags'] as String).split(',').where((s) => s.isNotEmpty).toList(),
      suitableRiskLevels: (map['suitable_risk_levels'] as String).split(',').where((s) => s.isNotEmpty).toList(),
      estimatedMinutes: map['estimated_minutes'] as int,
      iconName: map['icon_name'] as String,
      requiresInternet: (map['requires_internet'] as int? ?? 0) == 1,
      requiresAudio: (map['requires_audio'] as int? ?? 0) == 1,
      evidenceFamily: map['evidence_family'] as String? ?? 'general_support',
      evidenceNotes: map['evidence_notes'] as String?,
      safetyRestrictions: (map['safety_restrictions'] as String? ?? '')
          .split(',')
          .where((s) => s.isNotEmpty)
          .toList(),
    );
  }
}

/// Represents a completed activity session with optional recommendation feedback.
class ActivityCompletion {
  final String completionId;
  final String activityId;
  final String? userId;
  final DateTime startedAt;
  final DateTime completedAt;
  final int durationSeconds;

  /// User feedback: 'yes' (helpful), 'a_little' (slightly helpful), 'not_really' (not helpful)
  final String? feedback;
  final DateTime createdAt;

  const ActivityCompletion({
    required this.completionId,
    required this.activityId,
    this.userId,
    required this.startedAt,
    required this.completedAt,
    required this.durationSeconds,
    this.feedback,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'completion_id': completionId,
      'activity_id': activityId,
      'user_id': userId,
      'started_at': startedAt.toIso8601String(),
      'completed_at': completedAt.toIso8601String(),
      'duration_seconds': durationSeconds,
      'feedback': feedback,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ActivityCompletion.fromMap(Map<String, dynamic> map) {
    return ActivityCompletion(
      completionId: map['completion_id'] as String,
      activityId: map['activity_id'] as String,
      userId: map['user_id'] as String?,
      startedAt: DateTime.parse(map['started_at'] as String),
      completedAt: DateTime.parse(map['completed_at'] as String),
      durationSeconds: map['duration_seconds'] as int,
      feedback: map['feedback'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
