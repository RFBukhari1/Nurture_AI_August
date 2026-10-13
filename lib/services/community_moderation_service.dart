/// Result of content moderation
class ModerationResult {
  final bool isApproved;
  final List<String> flaggedWords;
  final String? reason;

  const ModerationResult({
    required this.isApproved,
    this.flaggedWords = const [],
    this.reason,
  });

  static const ModerationResult approved = ModerationResult(isApproved: true);
}

/// Automated string-matching moderation engine for "The Village" community feed.
/// 
/// Complies with SRDS Section 3.1.5 and Section 5.4.5:
/// - Scans user-submitted text against a predefined lexicon of prohibited, toxic,
///   harassing, or clinically unsafe terms.
/// - Blocks submission if any prohibited term is detected and returns the offending keywords.
/// - Operates fully client-side / offline with zero external dependencies.
class CommunityModerationService {
  CommunityModerationService._();
  static final CommunityModerationService instance = CommunityModerationService._();

  /// Predefined dictionary of prohibited terms (toxic, hateful, abusive, or dangerous content)
  /// Case-insensitive matching with boundary awareness.
  static final List<String> _prohibitedKeywords = [
    // Harassment and abuse
    'hate', 'ugly', 'stupid', 'idiot', 'shut up', 'loser', 'kill yourself',
    'worthless', 'disgusting', 'awful mother', 'bad mother', 'terrible mom',
    'failure as a mother', 'horrible mom',

    // Dangerous / self-harm triggers (redirect to crisis intervention)
    'suicide', 'hang myself', 'end my life', 'overdose', 'poison',
    'cut myself', 'slit',

    // Vulgarity & explicit terms
    'bitch', 'asshole', 'bastard', 'crap', 'shit', 'fuck', 'whore', 'slut',
  ];

  /// Checks if the provided text adheres to community guidelines.
  /// 
  /// Returns a [ModerationResult] indicating whether the post is approved
  /// or flagged, along with the offending words.
  ModerationResult evaluate(String content) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      return const ModerationResult(
        isApproved: false,
        reason: 'Post content cannot be empty.',
      );
    }

    if (trimmed.length > 500) {
      return const ModerationResult(
        isApproved: false,
        reason: 'Post exceeds the maximum limit of 500 characters.',
      );
    }

    final lower = trimmed.toLowerCase();
    final List<String> foundFlagged = [];

    for (final word in _prohibitedKeywords) {
      // Use RegExp with word boundary or substring match for safety
      final pattern = RegExp(r'\b' + RegExp.escape(word) + r'\b', caseSensitive: false);
      if (pattern.hasMatch(lower) || lower.contains(word)) {
        if (!foundFlagged.contains(word)) {
          foundFlagged.add(word);
        }
      }
    }

    if (foundFlagged.isNotEmpty) {
      return ModerationResult(
        isApproved: false,
        flaggedWords: foundFlagged,
        reason: 'Your post contains terms that may violate community safety guidelines.',
      );
    }

    return ModerationResult.approved;
  }
}
