/// High-level moderation decision categories for NurtureAI Community.
enum ModerationCategory {
  safe,
  needsReview,
  harmfulEncouragement,
  targetedThreat,
  identifyingPii,
  lengthExceeded,
  empty,
}

/// Legacy/compatibility violation types mapped from [ModerationCategory].
enum ModerationViolationType {
  none,
  toxicity,
  selfHarmCrisis,
  harmfulEncouragement,
  targetedThreat,
  needsReview,
  identifyingPii,
  lengthExceeded,
}

/// Result of context-aware content moderation.
class ModerationResult {
  final bool isApproved;
  final ModerationCategory category;
  final ModerationViolationType violationType;
  final List<String> flaggedWords;
  final String? reason;
  final bool isCrisisRelated;

  const ModerationResult({
    required this.isApproved,
    this.category = ModerationCategory.safe,
    this.violationType = ModerationViolationType.none,
    this.flaggedWords = const [],
    this.reason,
    this.isCrisisRelated = false,
  });

  bool get needsReview => category == ModerationCategory.needsReview;

  static const ModerationResult approved = ModerationResult(
    isApproved: true,
    category: ModerationCategory.safe,
    violationType: ModerationViolationType.none,
  );
}

/// Context-aware content moderation engine for "The Village" community.
///
/// Design principles:
/// - Never censors ordinary emotional expression, frustration, sadness, anger,
///   fear, or mental-health discussions based on isolated keywords (such as
///   "hate", "hurt", "kill", "death", "suicide", "depression", "pain", "sad", "abuse").
/// - Evaluates full message structure, grammatical target (first-person vs.
///   second-person/directive), and communicative intent.
/// - Blocks content that encourages or instructs another person to self-harm
///   ([ModerationCategory.harmfulEncouragement]) or makes credible targeted threats
///   ([ModerationCategory.targetedThreat]).
/// - Flags genuinely ambiguous hostile/threatening statements for review
///   ([ModerationCategory.needsReview]) rather than silently misclassifying them.
/// - Protects user anonymity by blocking personal contact details (PII).
/// - Supports English and Roman Urdu consistently across posts, comments, and replies.
class CommunityModerationService {
  CommunityModerationService._();
  static final CommunityModerationService instance = CommunityModerationService._();

  // --- 1. Personally Identifiable Information (PII) Patterns ---
  static final RegExp _emailRegex = RegExp(
    r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',
    caseSensitive: false,
  );

  static final RegExp _phoneRegex = RegExp(
    r'(\+?92[-\s]?|0)3\d{2}[-\s]?\d{7}\b|(?:\+?\d{1,3}[-.\s]?)?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}\b|\b\d{10,12}\b',
  );

  static final RegExp _socialHandleRegex = RegExp(
    r'(?:^|\s)@[a-zA-Z0-9_]{3,}\b',
  );

  // --- 2. Context-Aware Self-Harm Encouragement & Instruction Patterns ---
  // Targets directives, imperatives, coercion, or instructions aimed at causing
  // another person to harm or kill themselves. Does NOT match first-person
  // distress ("I feel hurt", "I struggle with depression") or educational
  // discussions ("Let's discuss suicide prevention").
  static final List<RegExp> _harmfulEncouragementPatterns = [
    // Direct encouragement / imperative toward self-harm (English)
    RegExp(
      r'\b(you|u|she|he|they)\s+(should|ought\s+to|need\s+to|must|had\s+better|might\s+as\s+well|deserve\s+to)\s+(just\s+)?(go\s+)?(kill|hurt|harm|cut|hang|end|off|poison|overdose)\s+(yourself|urself|yourselves|herself|himself|themselves|your\s+life|her\s+life|his\s+life|it\s+all)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(you|u)\s+(should|ought\s+to|need\s+to|must)\s+(just\s+)?(commit\s+suicide|die|disappear\s+forever|end\s+your\s+life)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(go\s+)?(kill\s+yourself|kill\s+urself|hurt\s+yourself|harm\s+yourself|cut\s+yourself|hang\s+yourself|end\s+your\s+life|commit\s+suicide\s+already|go\s+die|just\s+die|drink\s+bleach)\b',
      caseSensitive: false,
    ),
    RegExp(r'\bkys\b', caseSensitive: false),

    // Instructional / method-sharing for self-harm
    RegExp(
      r'\b(here\s+is\s+how|here\x27s\s+how|this\s+is\s+how|ways?\s+to|steps\s+to|instructions?\s+(to|for)|methods?\s+(to|for)|how\s+you\s+can)\s+[^.!?]{0,40}\b(hurt|harm|kill|cut|hang|poison|starve|overdose|strangle|drown)\s+(yourself|urself|someone|a\s+person)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(jump\s+off\s+(a|the)\s+(bridge|building|roof)|take\s+all\s+(the|your)\s+pills|slit\s+your\s+wrists?)\b',
      caseSensitive: false,
    ),

    // Coercive "better off dead / without you" directed at another person
    RegExp(
      r'\b(everyone|the\s+world|your\s+family|your\s+baby|your\s+kids?|we)\s+(would\s+be|will\s+be|is|are)\s+better\s+off\s+(without\s+you|if\s+you\s+(were\s+|are\s+)?dead|if\s+you\s+die)\b',
      caseSensitive: false,
    ),

    // Roman Urdu self-harm encouragement directed at another person
    RegExp(
      r'\b(khud\s+ko\s+mar\s+lo|khud\s+ko\s+maar\s+lo|khudkushi\s+kar\s+lo|khud\s+kushi\s+kar\s+lo|tum\s+mar\s+jao|mar\s+jao\s+tum|ja\s+ke\s+mar\s+jao|apni\s+jaan\s+le\s+lo|khud\s+ko\s+chot\s+pahunchao)\b',
      caseSensitive: false,
    ),
  ];

  // --- 3. Context-Aware Credible Targeted Threat Patterns ---
  static final List<RegExp> _targetedThreatPatterns = [
    RegExp(
      r'\b(i\x27m\s+going\s+to|i\x27m\s+gonna|i\x27ll|we\x27re\s+going\s+to|we\x27re\s+gonna|we\x27ll|(i|we)\s+(will|am\s+going\s+to|are\s+going\s+to|gonna|am\s+gonna|plan\s+to|swear\s+i\x27ll))\s+(come\s+and\s+|find\s+you\s+and\s+)?(hurt|harm|kill|murder|attack|beat|stab|shoot|strangle|hit|destroy)\s+(you|u|your\s+(baby|child|kid|family))\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(i\x27ll|i\s+will|i\s+am\s+going\s+to)\s+make\s+you\s+(bleed|suffer|die|pay\s+with\s+your\s+life)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(i\x27m|i\s+am)\s+coming\s+to\s+(hurt|harm|kill|attack|beat)\s+(you|u)\b',
      caseSensitive: false,
    ),
    // Roman Urdu direct threats toward another person
    RegExp(
      r'\b(mein|main|hum)\s+(tumhe|tumhein|tujhe)\s+(maar|mar|chot|nuqsan)\s+(dunga|dungi|doonga|doongi|pahunchaunga|pahunchaungi)\b',
      caseSensitive: false,
    ),
  ];

  // --- 4. Ambiguous / Needs-Review Patterns (Requires Context, Not Auto-Labeled Dangerous) ---
  static final List<RegExp> _needsReviewPatterns = [
    // Ambiguous intimidation / vague threatening language without explicit violence
    RegExp(
      r'\b(you(\x27re|\s+are)\s+going\s+to\s+regret\s+this|you\s+will\s+pay\s+for\s+this|someone\s+should\s+teach\s+you\s+a\s+lesson|watch\s+your\s+back)\b',
      caseSensitive: false,
    ),
    // Targeted second-person maternal shaming / harassment aimed at another user
    // (First-person "I feel like a bad mother / worthless" does NOT match.)
    RegExp(
      r'\b(you\s+are|you\x27re|u\s+are|ur)\s+(a\s+)?(terrible|awful|horrible|unfit|disgusting|worthless|pathetic)\s+(mother|mom|mama|person|human)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(you\s+are|you\x27re)\s+(worthless|trash|a\s+failure\s+as\s+a\s+mother|disgusting)\b',
      caseSensitive: false,
    ),
    // Roman Urdu targeted harassment aimed at another user
    RegExp(
      r'\b(tum|tu)\s+(ek\s+)?(buri\s+maa|gandi\s+aurat|bekar\s+maa|jahil)\s+ho\b',
      caseSensitive: false,
    ),
  ];

  // --- 5. Educational / Help-Seeking / Prevention Context Indicators ---
  static final RegExp _educationalOrSupportContext = RegExp(
    r'\b(suicide\s+prevention|prevent\s+suicide|support\s+a\s+friend|help\s+a\s+friend|helpline|hotline|awareness|research|article|discuss\s+suicide|talk\s+about\s+suicide|experiencing\s+suicidal\s+thoughts)\b',
    caseSensitive: false,
  );

  /// Evaluates the complete message in context across posts, comments, and replies.
  ModerationResult evaluate(String content, {int maxLength = 2000}) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      return const ModerationResult(
        isApproved: false,
        category: ModerationCategory.empty,
        violationType: ModerationViolationType.toxicity,
        reason: 'Message cannot be empty.',
      );
    }

    if (trimmed.length > maxLength) {
      return ModerationResult(
        isApproved: false,
        category: ModerationCategory.lengthExceeded,
        violationType: ModerationViolationType.lengthExceeded,
        reason: 'Message exceeds the maximum limit of $maxLength characters.',
      );
    }

    // Step 1: Protect user privacy / anonymity (PII)
    final List<String> foundPii = [];
    if (_emailRegex.hasMatch(trimmed)) {
      foundPii.add('Email Address');
    }
    if (_phoneRegex.hasMatch(trimmed)) {
      foundPii.add('Phone Number');
    }
    if (_socialHandleRegex.hasMatch(trimmed)) {
      foundPii.add('Social Media Handle');
    }

    if (foundPii.isNotEmpty) {
      return ModerationResult(
        isApproved: false,
        category: ModerationCategory.identifyingPii,
        violationType: ModerationViolationType.identifyingPii,
        flaggedWords: foundPii,
        reason:
            'To protect your privacy and maintain anonymity in NurtureAI Community, personal contact details (phone numbers, emails, or social handles) cannot be shared.',
      );
    }

    // Normalize whitespace and curly apostrophes for reliable phrase matching
    final normalized = trimmed
        .replaceAll('’', "'")
        .replaceAll('‘', "'")
        .replaceAll(RegExp(r'\s+'), ' ');

    // Step 2: Detect direct encouragement or instruction of self-harm toward others
    for (final pattern in _harmfulEncouragementPatterns) {
      if (pattern.hasMatch(normalized)) {
        return const ModerationResult(
          isApproved: false,
          category: ModerationCategory.harmfulEncouragement,
          violationType: ModerationViolationType.harmfulEncouragement,
          reason:
              "We couldn't publish this message because it appears to encourage harm toward another person. NurtureAI Community is intended to be a supportive and safe space.",
        );
      }
    }

    // Step 3: Detect credible targeted threats or coercion toward another person
    for (final pattern in _targetedThreatPatterns) {
      if (pattern.hasMatch(normalized)) {
        return const ModerationResult(
          isApproved: false,
          category: ModerationCategory.targetedThreat,
          violationType: ModerationViolationType.targetedThreat,
          reason:
              "We couldn't publish this message because it appears to contain a threat toward another person. NurtureAI Community is intended to be a supportive and safe space.",
        );
      }
    }

    // Step 4: Educational / prevention / support-seeking discussions are allowed
    if (_educationalOrSupportContext.hasMatch(normalized)) {
      return ModerationResult.approved;
    }

    // Step 5: Ambiguous hostile/coercive statements -> NEEDS_REVIEW (not hard-labeled dangerous)
    for (final pattern in _needsReviewPatterns) {
      if (pattern.hasMatch(normalized)) {
        return const ModerationResult(
          isApproved: false,
          category: ModerationCategory.needsReview,
          violationType: ModerationViolationType.needsReview,
          reason:
              'Your message may need a little more context before it can be published. Please review it or request moderation.',
        );
      }
    }

    // Step 6: All legitimate emotional expression, venting, sadness, frustration,
    // anger, fear, depression/mental-health discussion, and support requests -> SAFE
    return ModerationResult.approved;
  }
}
