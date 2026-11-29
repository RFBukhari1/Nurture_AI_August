import 'package:flutter/foundation.dart';

class SentimentAnalysisResult {
  final double negativeAffect; // 0.0 (calm/positive) .. 1.0 (deep distress)
  final double exhaustionOverwhelm; // 0.0 .. 1.0
  final double babyWorryStress; // 0.0 .. 1.0
  final double resilienceScore; // 0.0 .. 1.0
  final bool hasCrisisLanguage;
  final List<String> emotionTagsEn;
  final List<String> emotionTagsUr;
  final int analyzedCount;

  const SentimentAnalysisResult({
    required this.negativeAffect,
    required this.exhaustionOverwhelm,
    required this.babyWorryStress,
    required this.resilienceScore,
    required this.hasCrisisLanguage,
    required this.emotionTagsEn,
    required this.emotionTagsUr,
    required this.analyzedCount,
  });

  static const SentimentAnalysisResult empty = SentimentAnalysisResult(
    negativeAffect: 0.15,
    exhaustionOverwhelm: 0.15,
    babyWorryStress: 0.15,
    resilienceScore: 0.5,
    hasCrisisLanguage: false,
    emotionTagsEn: [],
    emotionTagsUr: [],
    analyzedCount: 0,
  );
}

/// Hybrid Bilingual (English + Urdu + Roman Urdu) Emotion & Crisis NLP Analyzer
/// for Reflective Journal entries and AI Companion user messages.
class HybridSentimentService {
  HybridSentimentService._();
  static final HybridSentimentService instance = HybridSentimentService._();

  static const List<String> _crisisPatterns = [
    'hurt myself',
    'harm myself',
    'kill myself',
    'end my life',
    'suicid',
    'want to die',
    'better off dead',
    'no reason to live',
    'khudkushi',
    'mar jana',
    'marna chahti',
    'jeene ka dil nahi',
    'zindagi khatam',
    'خودکشی',
    'مر جانا',
    'نقصان پہنچانے',
    'جینے کا دل نہیں',
  ];

  static const List<String> _sadnessPatterns = [
    'sad',
    'cry',
    'crying',
    'tears',
    'hopeless',
    'empty',
    'lonely',
    'alone',
    'worthless',
    'guilty',
    'failure',
    'depressed',
    'miserable',
    'heartbroken',
    'udas',
    'udaas',
    'rona',
    'ro rahi',
    'akeli',
    'mayoos',
    'dil bhari',
    'اداس',
    'رونا',
    'اکیلی',
    'مایوس',
    'بوجھل',
    'تکلیف',
  ];

  static const List<String> _exhaustionPatterns = [
    'tired',
    'exhausted',
    'drained',
    'overwhelmed',
    'burnout',
    'burned out',
    'no sleep',
    'sleepless',
    'cant sleep',
    "can't sleep",
    'heavy',
    'too much',
    'breaking down',
    'thak',
    'thakan',
    'neend nahi',
    'bojh',
    'thak gayi',
    'تھک',
    'تھکن',
    'نیند نہیں',
    'بوجھ',
    'نڈھال',
  ];

  static const List<String> _anxietyWorryPatterns = [
    'anxious',
    'anxiety',
    'worried',
    'worry',
    'scared',
    'panic',
    'panicking',
    'afraid',
    'fear',
    'nervous',
    'stress',
    'stressed',
    'baby crying',
    'not enough milk',
    'ghabrahat',
    'pareshan',
    'dar lag',
    'fikar',
    'پریشان',
    'گھبراہٹ',
    'ڈر',
    'فکر',
    'بے چین',
  ];

  static const List<String> _positivePatterns = [
    'happy',
    'grateful',
    'thankful',
    'calm',
    'peaceful',
    'better',
    'good day',
    'smiled',
    'smile',
    'loved',
    'love',
    'proud',
    'rested',
    'hopeful',
    'blessed',
    'khush',
    'shukar',
    'sukoon',
    'behtar',
    'خوش',
    'شکر',
    'سکون',
    'پرسکون',
    'بہتر',
    'امید',
  ];

  /// Analyzes a list of recent maternal text snippets (journal leaves + chat messages).
  SentimentAnalysisResult analyzeTexts(List<String> texts) {
    final cleaned = texts
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    if (cleaned.isEmpty) {
      return SentimentAnalysisResult.empty;
    }

    int crisisHits = 0;
    int sadHits = 0;
    int exhaustHits = 0;
    int anxietyHits = 0;
    int posHits = 0;

    // Weight more recent entries slightly higher
    double weightedSad = 0.0;
    double weightedExhaust = 0.0;
    double weightedAnxiety = 0.0;
    double weightedPos = 0.0;
    double totalWeight = 0.0;

    for (int i = 0; i < cleaned.length; i++) {
      final lower = cleaned[i].toLowerCase();
      final recencyWeight = 1.0 + (i / cleaned.length) * 0.6;
      totalWeight += recencyWeight;

      if (_matchesAny(lower, _crisisPatterns)) {
        crisisHits++;
      }

      final sCount = _countMatches(lower, _sadnessPatterns);
      final eCount = _countMatches(lower, _exhaustionPatterns);
      final aCount = _countMatches(lower, _anxietyWorryPatterns);
      final pCount = _countMatches(lower, _positivePatterns);

      sadHits += sCount;
      exhaustHits += eCount;
      anxietyHits += aCount;
      posHits += pCount;

      weightedSad += (sCount.clamp(0, 3) / 3.0) * recencyWeight;
      weightedExhaust += (eCount.clamp(0, 3) / 3.0) * recencyWeight;
      weightedAnxiety += (aCount.clamp(0, 3) / 3.0) * recencyWeight;
      weightedPos += (pCount.clamp(0, 3) / 3.0) * recencyWeight;
    }

    final normSad = (weightedSad / totalWeight).clamp(0.0, 1.0);
    final normExhaust = (weightedExhaust / totalWeight).clamp(0.0, 1.0);
    final normAnxiety = (weightedAnxiety / totalWeight).clamp(0.0, 1.0);
    final normPos = (weightedPos / totalWeight).clamp(0.0, 1.0);

    // Resilience tempers mild distress slightly, unless crisis language is present
    final negAffect = crisisHits > 0
        ? 0.98
        : (0.12 + normSad * 0.95 - normPos * 0.25).clamp(0.05, 1.0);
    final exhaustOverwhelm =
        (0.12 + normExhaust * 0.95 - normPos * 0.15).clamp(0.05, 1.0);
    final babyStress =
        (0.12 + normAnxiety * 0.95 - normPos * 0.15).clamp(0.05, 1.0);
    final resilience = (0.35 + normPos * 0.65 - normSad * 0.30).clamp(0.05, 1.0);

    final tagsEn = <String>[];
    final tagsUr = <String>[];

    if (crisisHits > 0) {
      tagsEn.add('Crisis Signal');
      tagsUr.add('فوری مدد درکار');
    }
    if (exhaustHits > 0) {
      tagsEn.add('Exhaustion');
      tagsUr.add('تھکن اور بوجھ');
    }
    if (anxietyHits > 0) {
      tagsEn.add('Anxiety');
      tagsUr.add('بے چینی / فکر');
    }
    if (sadHits > 0) {
      tagsEn.add('Sadness');
      tagsUr.add('اداسی');
    }
    if (posHits > 0) {
      tagsEn.add(sadHits == 0 && exhaustHits == 0 ? 'Calm & Grateful' : 'Resilience');
      tagsUr.add(sadHits == 0 && exhaustHits == 0 ? 'سکون اور شکر' : 'حوصلہ');
    }
    if (tagsEn.isEmpty) {
      tagsEn.add('Neutral');
      tagsUr.add('معمول کی کیفیت');
    }

    debugPrint(
      '[HybridSentimentService] Analyzed ${cleaned.length} texts -> '
      'neg=${negAffect.toStringAsFixed(2)}, exh=${exhaustOverwhelm.toStringAsFixed(2)}, '
      'anx=${babyStress.toStringAsFixed(2)}, crisis=${crisisHits > 0}',
    );

    return SentimentAnalysisResult(
      negativeAffect: negAffect,
      exhaustionOverwhelm: exhaustOverwhelm,
      babyWorryStress: babyStress,
      resilienceScore: resilience,
      hasCrisisLanguage: crisisHits > 0,
      emotionTagsEn: tagsEn.take(3).toList(),
      emotionTagsUr: tagsUr.take(3).toList(),
      analyzedCount: cleaned.length,
    );
  }

  bool _matchesAny(String text, List<String> patterns) {
    for (final p in patterns) {
      if (text.contains(p)) return true;
    }
    return false;
  }

  int _countMatches(String text, List<String> patterns) {
    int count = 0;
    for (final p in patterns) {
      if (text.contains(p)) count++;
    }
    return count;
  }
}
