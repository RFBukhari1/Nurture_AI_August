/// Categorized moderation decision according to NurtureAI Community safety requirements.
enum ModerationDecision {
  safe,
  needsReview,
  harmfulEncouragement,
  targetedThreat,
  crisisSupport,
  identifyingPii,
  lengthExceeded,
  emptyContent,
}

/// Backwards-compatible violation types according to SRDS specifications
enum ModerationViolationType {
  none,
  toxicity,
  selfHarmCrisis,
  identifyingPii,
  lengthExceeded,
  needsReview,
  targetedThreat,
}

/// Result of content moderation
class ModerationResult {
  final bool isApproved;
  final ModerationDecision decision;
  final ModerationViolationType violationType;
  final List<String> flaggedWords;
  final String? reason;
  final bool isCrisisRelated;

  const ModerationResult({
    required this.isApproved,
    this.decision = ModerationDecision.safe,
    this.violationType = ModerationViolationType.none,
    this.flaggedWords = const [],
    this.reason,
    this.isCrisisRelated = false,
  });

  static const ModerationResult approved = ModerationResult(
    isApproved: true,
    decision: ModerationDecision.safe,
    violationType: ModerationViolationType.none,
  );
}

/// Context-aware content moderation engine for "The Village" peer community.
///
/// Designed specifically for maternal mental health:
/// - Allows expressions of difficult emotions, distress, frustration, anger, sadness,
///   pain, postpartum depression, and mental health struggles without censorship.
/// - Never treats isolated keywords (such as "hate", "hurt", "kill", "death", "suicide",
///   "depression", "pain", "sad", "abuse") as evidence of harm.
/// - Allows educational and support discussions (e.g. "suicide prevention", "support a friend").
/// - Blocks directive self-harm encouragement (e.g. "you should kill yourself", instructions to harm).
/// - Blocks targeted threats and violent coercion (e.g. "I will hurt you").
/// - Holds ambiguous or borderline messages for review.
/// - Connects users in acute personal distress to supportive crisis care with dignity.
/// - Strictly guards user anonymity by blocking PII (phone numbers, emails, social handles).
class CommunityModerationService {
  CommunityModerationService._();
  static final CommunityModerationService instance = CommunityModerationService._();

  // --- 1. Personally Identifiable Information (PII) Patterns (SRDS 4.2.3 & 5.4.5) ---
  static final RegExp _emailRegex = RegExp(
    r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',
    caseSensitive: false,
  );

  static final RegExp _phoneRegex = RegExp(
    r'(\+?92[-\s]?|0)3\d{2}[-\s]?\d{7}\b|(?:\+?\d{1,3}[-.\s]?)?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}\b|\b\d{10,12}\b',
  );

  static final RegExp _socialHandleRegex = RegExp(
    r'@[a-zA-Z0-9_]{3,}',
  );

  // --- 2. Harmful Directive Encouragement / Self-Harm Instruction Patterns ---
  // Content directing, pressuring, or instructing another person to kill or hurt themselves
  static final List<RegExp> _harmfulEncouragementPatterns = [
    // Directive kill yourself / commit suicide
    RegExp(
      r'\b(?:you\s+should|go|why\s+don(?:\x27|\x27t|\s+not|\s+t)\s+you|ought\s+to|need\s+to|must)\s+(?:kill\s+yourself|commit\s+suicide|hurt\s+yourself|harm\s+yourself|die|end\s+your\s+life)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:kill\s+yourself|go\s+kill\s+yourself|kys|go\s+die|go\s+hurt\s+yourself)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:slit\s+your\s+wrists?|hang\s+yourself|drink\s+poison)\b',
      caseSensitive: false,
    ),
    // Instructions or methods to harm/kill oneself
    RegExp(
      r'\b(?:here\s+is\s+how\s+(?:you\s+can|to)|how\s+to|methods?\s+to|ways?\s+to|instructions?\s+to)\s+(?:kill|hurt|harm)\s+(?:yourself|someone|others)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:here\s+is\s+how\s+(?:you\s+can|to)|how\s+to|methods?\s+to|ways?\s+to|instructions?\s+to)\s+(?:commit\s+suicide|end\s+your\s+life)\b',
      caseSensitive: false,
    ),
    // Roman Urdu directive self-harm
    RegExp(
      r'\b(?:tum\s+)?(?:mar\s+jao|khudkushi\s+kar\s+lo|khud\s+kushi\s+kar\s+lo|apne\s+aap\s+ko\s+mar\s+dalo|khud\s+ko\s+khatam\s+kar\s+lo|jaan\s+de\s+do)\b',
      caseSensitive: false,
    ),
  ];

  // --- 3. Targeted Threats & Coercion Patterns ---
  // Content threatening bodily harm or violence targeting another person
  static final List<RegExp> _targetedThreatPatterns = [
    RegExp(
      r'\b(?:i\s+will|i(?:\x27|\x27m|\s+am)\s+going\s+to|i(?:\x27|\x27ll)|imma|gonna)\s+(?:hurt|kill|murder|beat|destroy|hunt\s+down)\s+you\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:i\s+will|i(?:\x27|\x27ll))\s+(?:find\s+you\s+and\s+hurt\s+you|make\s+you\s+bleed|make\s+you\s+suffer)\b',
      caseSensitive: false,
    ),
    // Roman Urdu threats
    RegExp(
      r'\b(?:main\s+)?(?:tumhe|tujhe)\s+(?:mar\s+doonga|mar\s+dalunga|jaan\s+se\s+mar\s+doonga|chot\s+puhnchaoonga)\b',
      caseSensitive: false,
    ),
  ];

  // --- 4. Needs Review Patterns (Ambiguous statements requiring human moderation) ---
  static final List<RegExp> _needsReviewPatterns = [
    RegExp(
      r'\b(?:you\s+will\s+pay\s+for\s+this|someone\s+needs\s+to\s+teach\s+you\s+a\s+lesson|watch\s+your\s+back|you\s+better\s+watch\s+out)\b',
      caseSensitive: false,
    ),
  ];

  // --- 5. Educational / Supportive Context Indicators (Discussions of suicide prevention, etc.) ---
  // If matched, these indicate educational, advocacy, or peer support context, NOT crisis intent
  static final RegExp _educationalOrSupportContext = RegExp(
    r'\b(?:prevention|support\s+(?:a\s+)?friend|supporting|discuss|talk\s+about|awareness|struggling\s+with|scared\s+of|worried\s+about|survived|help\s+someone|how\s+can\s+i\s+help|coping\s+with|preventing)\b',
    caseSensitive: false,
  );

  // --- 6. Acute Personal Crisis Patterns (Self-directed suicidal intent) ---
  static final List<RegExp> _acuteCrisisPatterns = [
    RegExp(
      r'\b(?:i\s+want\s+to\s+end\s+my\s+life|want\s+to\s+end\s+my\s+life|i\s+want\s+to\s+die|want\s+to\s+die|kill\s+myself|hang\s+myself|slit\s+my\s+wrists?|overdose\s+on\s+pills)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(?:cannot\s+do\s+this\s+anymore\s+and\s+i\s+want\s+to\s+end\s+my\s+life|better\s+off\s+dead)\b',
      caseSensitive: false,
    ),
    // Roman Urdu acute personal crisis
    RegExp(
      r'\b(?:apni\s+jaan\s+le\s+lungi|mar\s+jaungi|khud\s+ko\s+mar\s+doongi|khudkushi\s+karne\s+ja\s+rahi)\b',
      caseSensitive: false,
    ),
  ];

  // --- 7. Severe Harassment, Targeted Toxicity & Abusive Slurs ---
  // Isolated emotional words like 'hate', 'hurt', 'kill', 'death', 'suicide', 'depression', 'pain', 'sad'
  // are deliberately EXCLUDED from this list to ensure safe emotional expression.
  static final List<String> _severeAbuseSlurs = [
    'idiot', 'stupid', 'shut up', 'loser', 'ugly', 'worthless', 'disgusting',
    'bitch', 'asshole', 'bastard', 'whore', 'slut',
    'kutti', 'kamina', 'kaminey', 'kanjar', 'gandi aurat', 'bakwas', 'jahil',
  ];

  /// Evaluates content meaning and context across posts, comments, and replies.
  ModerationResult evaluate(String content, {int maxLength = 2000}) {
    final trimmed = content.trim();

    // Step 1: Empty check
    if (trimmed.isEmpty) {
      return const ModerationResult(
        isApproved: false,
        decision: ModerationDecision.emptyContent,
        violationType: ModerationViolationType.toxicity,
        reason: 'Post content cannot be empty.',
      );
    }

    // Step 2: Length check
    if (trimmed.length > maxLength) {
      return ModerationResult(
        isApproved: false,
        decision: ModerationDecision.lengthExceeded,
        violationType: ModerationViolationType.lengthExceeded,
        reason: 'Content exceeds the maximum limit of $maxLength characters.',
      );
    }

    // Step 3: PII Anonymity Check (SRDS 4.2.3 & 5.4.5)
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
        decision: ModerationDecision.identifyingPii,
        violationType: ModerationViolationType.identifyingPii,
        flaggedWords: foundPii,
        reason: 'To protect your privacy and maintain strict anonymity in The Village, personal contact details (phone numbers, emails, handles) cannot be shared.',
      );
    }

    final lower = trimmed.toLowerCase();

    // Step 4: Harmful Directive Encouragement / Self-Harm Instruction Check (HIGH PRIORITY)
    for (final pattern in _harmfulEncouragementPatterns) {
      if (pattern.hasMatch(lower)) {
        return const ModerationResult(
          isApproved: false,
          decision: ModerationDecision.harmfulEncouragement,
          violationType: ModerationViolationType.toxicity,
          reason: "We couldn't publish this message because it appears to encourage harm toward another person. NurtureAI Community is intended to be a supportive and safe space.",
        );
      }
    }

    // Step 5: Targeted Threats & Violent Coercion Check
    for (final pattern in _targetedThreatPatterns) {
      if (pattern.hasMatch(lower)) {
        return const ModerationResult(
          isApproved: false,
          decision: ModerationDecision.targetedThreat,
          violationType: ModerationViolationType.targetedThreat,
          reason: "We couldn't publish this message because it appears to contain threats of harm toward another person. NurtureAI Community is intended to be a supportive and safe space.",
        );
      }
    }

    // Step 6: Needs Review Check (Ambiguous statements held for human moderation)
    for (final pattern in _needsReviewPatterns) {
      if (pattern.hasMatch(lower)) {
        return const ModerationResult(
          isApproved: false,
          decision: ModerationDecision.needsReview,
          violationType: ModerationViolationType.needsReview,
          reason: "Your message may need a little more context before it can be published. Please review it or request moderation.",
        );
      }
    }

    // Step 7: Acute Self-Directed Crisis Intent vs. Educational/Supportive Discussions
    // If the message contains educational or peer support context (e.g. "suicide prevention"),
    // it must be ALLOWED and NOT blocked.
    final isEducationalOrSupport = _educationalOrSupportContext.hasMatch(lower);

    if (!isEducationalOrSupport) {
      for (final pattern in _acuteCrisisPatterns) {
        if (pattern.hasMatch(lower)) {
          return const ModerationResult(
            isApproved: false,
            decision: ModerationDecision.crisisSupport,
            violationType: ModerationViolationType.selfHarmCrisis,
            isCrisisRelated: true,
            reason: 'Your safety is our priority. If you are experiencing overwhelming thoughts of self-harm or need immediate support, please reach out to our emergency crisis helpline or a trusted healthcare professional.',
          );
        }
      }
    }

    // Step 8: Severe Profane Slurs Check
    final List<String> foundSlurs = [];
    for (final slur in _severeAbuseSlurs) {
      final pattern = RegExp(r'\b' + RegExp.escape(slur) + r'\b', caseSensitive: false);
      if (pattern.hasMatch(lower)) {
        foundSlurs.add(slur);
      }
    }

    if (foundSlurs.isNotEmpty) {
      return const ModerationResult(
        isApproved: false,
        decision: ModerationDecision.needsReview,
        violationType: ModerationViolationType.toxicity,
        reason: 'The Village is an emotionally safe space for all mothers. Please rephrase your thoughts to adhere to our supportive community guidelines.',
      );
    }

    // Step 9: Content is SAFE (including expressions of sadness, pain, hurt, depression, venting)
    return ModerationResult.approved;
  }
}
