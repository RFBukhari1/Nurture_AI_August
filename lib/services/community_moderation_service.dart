/// Categorized violation types according to Clinical Protocolspecifications
enum ModerationViolationType {
  none,
  toxicity,
  selfHarmCrisis,
  identifyingPii,
  lengthExceeded,
}

/// Result of content moderation
class ModerationResult {
  final bool isApproved;
  final ModerationViolationType violationType;
  final List<String> flaggedWords;
  final String? reason;
  final bool isCrisisRelated;

  const ModerationResult({
    required this.isApproved,
    this.violationType = ModerationViolationType.none,
    this.flaggedWords = const [],
    this.reason,
    this.isCrisisRelated = false,
  });

  static const ModerationResult approved = ModerationResult(isApproved: true);
}

/// Automated string-matching moderation engine for "The Village" community feed.
/// 
/// Complies with:
/// - Clinical Protocol: Predefined list of prohibited terms before publishing.
/// - Clinical Protocol: Identity Anonymization (strict prohibition of PII / personal identifying info).
/// - Clinical Protocol: Pattern matching for Toxic & Identifying terms.
/// - Bilingual support: English and Roman Urdu cultural terms.
class CommunityModerationService {
  CommunityModerationService._();
  static final CommunityModerationService instance = CommunityModerationService._();

  // --- 1. Personally Identifiable Information (PII) Patterns (Clinical Protocol4.2.3 & 5.4.5) ---
  static final RegExp _emailRegex = RegExp(
    r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',
    caseSensitive: false,
  );

  // Pakistan & International phone numbers (03xx-xxxxxxx, +92xxxxxxxxxx, standard xxx-xxx-xxxx, 10-12 digit sequences)
  static final RegExp _phoneRegex = RegExp(
    r'(\+?92[-\s]?|0)3\d{2}[-\s]?\d{7}\b|(?:\+?\d{1,3}[-.\s]?)?\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}\b|\b\d{10,12}\b',
  );

  static final RegExp _socialHandleRegex = RegExp(
    r'@[a-zA-Z0-9_]{3,}',
  );

  // --- 2. Crisis & Self-Harm Patterns (English & Roman Urdu) ---
  static final List<String> _crisisKeywords = [
    'suicide', 'hang myself', 'end my life', 'overdose', 'kill myself',
    'cut myself', 'slit my wrist', 'want to die', 'better off dead',
    // Roman Urdu
    'khudkushi', 'khud kushi', 'mar jaungi', 'mar jaunga', 'jaan le lungi',
    'khud ko mar', 'khud ko khatam',
  ];

  // --- 3. Toxicity, Harassment, & Abusive Terms (English & Roman Urdu) ---
  static final List<String> _toxicKeywords = [
    // English harassment & maternal shaming
    'hate', 'ugly', 'stupid', 'idiot', 'shut up', 'loser', 'kill yourself',
    'worthless', 'disgusting', 'awful mother', 'bad mother', 'terrible mom',
    'failure as a mother', 'horrible mom', 'unfit mother', 'trash',
    'bitch', 'asshole', 'bastard', 'crap', 'shit', 'fuck', 'whore', 'slut',

    // Roman Urdu toxicity
    'bakwas', 'pagal', 'jahil', 'kutti', 'kamina', 'kaminey', 'kanjar',
    'sharam karo', 'buri maa', 'gandi aurat', 'lanat', 'mar jao',
  ];

  /// Checks if the provided text adheres to community safety and anonymization rules.
  ModerationResult evaluate(String content, {int maxLength = 2000}) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      return const ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.toxicity,
        reason: 'Post content cannot be empty.',
      );
    }

    if (trimmed.length > maxLength) {
      return ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.lengthExceeded,
        reason: 'Content exceeds the maximum limit of $maxLength characters.',
      );
    }

    // Step 1: Scan for Personally Identifiable Information (PII) per Clinical Protocol4.2.3 & 5.4.5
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
        violationType: ModerationViolationType.identifyingPii,
        flaggedWords: foundPii,
        reason: 'To protect your privacy and maintain strict anonymity in The Village, personal contact details (phone numbers, emails, handles) cannot be shared.',
      );
    }

    final lower = trimmed.toLowerCase();

    // Step 2: Scan for Crisis & Self-Harm Indicators
    final List<String> foundCrisis = [];
    for (final word in _crisisKeywords) {
      if (lower.contains(word)) {
        foundCrisis.add(word);
      }
    }

    if (foundCrisis.isNotEmpty) {
      return ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.selfHarmCrisis,
        isCrisisRelated: true,
        flaggedWords: foundCrisis,
        reason: 'Your post mentions thoughts of self-harm. We care about your safety—please reach out to our emergency crisis support.',
      );
    }

    // Step 3: Scan for Toxic / Harassing / Prohibited Terms (English & Roman Urdu)
    final List<String> foundToxic = [];
    for (final word in _toxicKeywords) {
      final pattern = RegExp(r'\b' + RegExp.escape(word) + r'\b', caseSensitive: false);
      if (pattern.hasMatch(lower) || lower.contains(word)) {
        if (!foundToxic.contains(word)) {
          foundToxic.add(word);
        }
      }
    }

    if (foundToxic.isNotEmpty) {
      return ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.toxicity,
        flaggedWords: foundToxic,
        reason: 'Your post contains terms that may violate community safety and respect guidelines.',
      );
    }

    return ModerationResult.approved;
  }
}
