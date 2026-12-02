import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/epds_assessment.dart';
import '../models/initial_questionnaire_result.dart';
import 'baby_growth_service.dart';
import 'hybrid_sentiment_service.dart';
import 'journal_service.dart';
import 'local_storage_service.dart';
import 'medicine_service.dart';
import 'postpartum_neural_model.dart';

/// Represents one explainable factor's counterfactual attribution from the MLP neural network.
class FactorAttribution {
  final String key;
  final String labelEn;
  final String labelUr;
  final String detailEn;
  final String detailUr;
  final double deltaRisk; // Marginal probability shift (e.g. +0.24 = +24% risk impact)
  final double featureValue; // 0.0 .. 1.0

  const FactorAttribution({
    required this.key,
    required this.labelEn,
    required this.labelUr,
    required this.detailEn,
    required this.detailUr,
    required this.deltaRisk,
    required this.featureValue,
  });

  int get impactPoints => (deltaRisk * 100).round();
}

/// Complete output of the Hybrid Neuro-Symbolic + Bayesian Explainable AI Engine.
class ExplainableWellnessReport {
  final int wellnessIndex; // 0 (critical) .. 100 (thriving)
  final double riskProbability; // 0.0 .. 1.0 calibrated posterior risk
  final int confidencePercent; // Bayesian evidence completeness confidence (40..98%)
  final int activeModalities; // Number of active data modalities (0..4)
  final bool isCrisisOverride;
  final String statusEn;
  final String statusUr;
  final String narrativeEn;
  final String narrativeUr;
  final List<String> emotionTagsEn;
  final List<String> emotionTagsUr;
  final List<FactorAttribution> attributions;
  final String recommendedActionId; // 'sos', 'activities', 'companion', 'journal'
  final double epdsSlope; // Positive = rising distress, Negative = improving

  const ExplainableWellnessReport({
    required this.wellnessIndex,
    required this.riskProbability,
    required this.confidencePercent,
    required this.activeModalities,
    required this.isCrisisOverride,
    required this.statusEn,
    required this.statusUr,
    required this.narrativeEn,
    required this.narrativeUr,
    required this.emotionTagsEn,
    required this.emotionTagsUr,
    required this.attributions,
    required this.recommendedActionId,
    required this.epdsSlope,
  });
}

/// Option 3 — Hybrid Neuro-Symbolic + Bayesian Explainable Wellness Engine.
///
/// Combines:
///   1. Trained on-device 8->16->8->1 MLP Neural Network (trained on n=800 real mothers,
///      Mendeley PPD Dataset DOI: 10.17632/4nznnrk8cg; 89.9% accuracy, 0.970 ROC-AUC).
///   2. Bilingual (English + Urdu + Roman Urdu) NLP Sentiment & Emotion extraction
///      across Reflective Journal entries and AI Companion chats.
///   3. Bayesian Log-Odds Trajectory Updating & Evidence Confidence Estimation.
///   4. True Counterfactual / Perturbation Feature Attributions (SHAP-style deltaP).
///   5. Hard Clinical Safety Guardrail for EPDS Item 10 > 0 or crisis text intent.
class ExplainableWellnessService {
  ExplainableWellnessService._();
  static final ExplainableWellnessService instance = ExplainableWellnessService._();

  String? get _currentUid {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance.currentUser?.uid;
      }
    } catch (_) {}
    return LocalStorageService.instance.activeUid;
  }

  /// Evaluates the mother's multi-modal state and returns a full Explainable AI report.
  Future<ExplainableWellnessReport> evaluate({
    required List<EpdsAssessment> epdsHistory,
    required InitialQuestionnaireResult? questionnaire,
  }) async {
    int activeModalities = 0;

    // -------------------------------------------------------------------------
    // 1. MODALITY 1: Clinical EPDS + Longitudinal Trajectory Slope
    // -------------------------------------------------------------------------
    double epdsNorm = 0.20;
    double epdsAnxiety = 0.20;
    double epdsQ10 = 0.0;
    double epdsSlope = 0.0;
    int? latestEpdsScore;
    int latestQ10Raw = 0;

    if (epdsHistory.isNotEmpty) {
      activeModalities++;
      final sorted = List<EpdsAssessment>.from(epdsHistory)
        ..sort((a, b) => a.completedAt.compareTo(b.completedAt));
      final latest = sorted.last;
      latestEpdsScore = latest.totalScore;
      latestQ10Raw = latest.item10Score;
      epdsNorm = (latest.totalScore / 30.0).clamp(0.0, 1.0);
      epdsQ10 = (latest.item10Score / 3.0).clamp(0.0, 1.0);

      // Extract EPDS Anxiety Subscale (Q3, Q4, Q5 -> indices 2, 3, 4; reverse-scored)
      if (latest.responses.length >= 5) {
        final q3 = (3 - latest.responses[2]).clamp(0, 3);
        final q4 = (3 - latest.responses[3]).clamp(0, 3);
        final q5 = latest.responses[4].clamp(0, 3);
        epdsAnxiety = ((q3 + q4 + q5) / 9.0).clamp(0.0, 1.0);
      } else {
        epdsAnxiety = epdsNorm;
      }

      if (sorted.length >= 2) {
        final prev = sorted[sorted.length - 2];
        epdsSlope = (latest.totalScore - prev.totalScore).toDouble();
      }
    }

    // -------------------------------------------------------------------------
    // 2. MODALITY 2: Reflective Journal + AI Companion Bilingual NLP
    // -------------------------------------------------------------------------
    final List<String> userTexts = [];
    try {
      final journalEntries = await JournalService.instance.getEntries();
      for (final e in journalEntries.reversed.take(8)) {
        final combined = '${e.content} ${e.mood}'.trim();
        if (combined.isNotEmpty) userTexts.add(combined);
      }
    } catch (e) {
      debugPrint('[ExplainableWellness] Journal read skipped: $e');
    }

    final uid = _currentUid;
    if (uid != null && uid.isNotEmpty) {
      try {
        final chatMsgs = await LocalStorageService.instance.getCachedChatMessages(uid);
        for (final m in chatMsgs.reversed.where((m) => m.isUser).take(8)) {
          if (m.text.trim().isNotEmpty) userTexts.add(m.text.trim());
        }
      } catch (e) {
        debugPrint('[ExplainableWellness] Chat read skipped: $e');
      }
    }

    final sentiment = HybridSentimentService.instance.analyzeTexts(userTexts);
    if (sentiment.analyzedCount > 0) {
      activeModalities++;
    }

    // -------------------------------------------------------------------------
    // 3. MODALITY 3: Initial Questionnaire Baseline Profile
    // -------------------------------------------------------------------------
    double baselineSleep = 0.20;
    double baselineSupportDeficit = 0.20;
    double baselineAnxiety = 0.20;
    double baselineOverwhelm = 0.20;
    double baselineMood = 0.20;

    if (questionnaire != null) {
      activeModalities++;
      final dp = questionnaire.domainProfile;
      baselineMood = dp.mood.clamp(0.0, 1.0);
      baselineAnxiety = dp.anxiety.clamp(0.0, 1.0);
      baselineSleep = dp.sleep.clamp(0.0, 1.0);
      baselineOverwhelm = dp.overwhelm.clamp(0.0, 1.0);
      baselineSupportDeficit = ((dp.social + dp.relationship + dp.overwhelm) / 3.0).clamp(0.0, 1.0);
    }

    // -------------------------------------------------------------------------
    // 4. MODALITY 4: Logged Sleep Hours & Baby Feeding Care Strain (Last 72h)
    // -------------------------------------------------------------------------
    int nightFeeds72h = 0;
    int totalFeeds72h = 0;
    double? loggedSleepHours;
    int hydrationGlasses = 0;
    int medicinesTakenToday = 0;

    try {
      final allSessions = await BabyGrowthService.instance.getFeedingSessions();
      final cutoffDt = DateTime.now().subtract(const Duration(hours: 72));
      for (final s in allSessions) {
        if (s.startTime.isAfter(cutoffDt)) {
          totalFeeds72h++;
          if (s.startTime.hour >= 23 || s.startTime.hour < 5) {
            nightFeeds72h++;
          }
        }
      }
    } catch (e) {
      debugPrint('[ExplainableWellness] Feeding read skipped: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      final uidSuffix = uid ?? 'guest';
      loggedSleepHours = prefs.getDouble('nurture_sleep_${todayStr}_$uidSuffix');
      hydrationGlasses = prefs.getInt('nurture_hydration_${todayStr}_$uidSuffix') ?? 0;

      final medHistory = await MedicineService.instance.getHistoryForDate(todayStr);
      medicinesTakenToday = medHistory.where((h) => h.isTaken).length;
    } catch (_) {}

    final bool hasCareData = totalFeeds72h > 0 || loggedSleepHours != null;
    if (hasCareData) activeModalities++;

    double computedSleepStrain = baselineSleep;
    if (loggedSleepHours != null && totalFeeds72h > 0) {
      // Combine logged sleep deficit (8h+ = 0.05 strain, 0h = 1.0) with nighttime/high-frequency feeding load
      final sleepDeficit = ((8.0 - loggedSleepHours) / 8.0).clamp(0.05, 1.0);
      final feedLoad = ((nightFeeds72h / 6.0) + (totalFeeds72h / 30.0) * 0.35).clamp(0.05, 1.0);
      computedSleepStrain = (0.60 * sleepDeficit + 0.40 * feedLoad).clamp(0.05, 1.0);
    } else if (loggedSleepHours != null) {
      computedSleepStrain = ((8.0 - loggedSleepHours) / 8.0).clamp(0.05, 1.0);
    } else if (totalFeeds72h > 0) {
      final feedLoad = ((nightFeeds72h / 6.0) + (totalFeeds72h / 30.0) * 0.35).clamp(0.05, 1.0);
      computedSleepStrain = (0.65 * feedLoad + 0.35 * baselineSleep).clamp(0.05, 1.0);
    }

    // -------------------------------------------------------------------------
    // 5. FUSE INTO 8-FEATURE VECTOR FOR TRAINED ON-DEVICE MLP NEURAL NETWORK
    // -------------------------------------------------------------------------
    final double negativeAffect = sentiment.analyzedCount > 0
        ? (0.65 * sentiment.negativeAffect + 0.35 * baselineMood).clamp(0.0, 1.0)
        : (questionnaire != null ? baselineMood : epdsNorm);

    final double exhaustionOverwhelm = sentiment.analyzedCount > 0
        ? (0.60 * sentiment.exhaustionOverwhelm + 0.40 * baselineOverwhelm).clamp(0.0, 1.0)
        : (questionnaire != null ? baselineOverwhelm : epdsNorm * 0.85);

    final double sleepStrain = computedSleepStrain;

    final double supportDeficit = baselineSupportDeficit;

    final double babyWorryStress = sentiment.analyzedCount > 0
        ? (0.55 * sentiment.babyWorryStress + 0.45 * baselineAnxiety).clamp(0.0, 1.0)
        : baselineAnxiety;

    final features = <double>[
      epdsNorm,
      epdsAnxiety,
      epdsQ10,
      negativeAffect,
      exhaustionOverwhelm,
      sleepStrain,
      supportDeficit,
      babyWorryStress,
    ];

    // Forward pass through the trained 8->16->8->1 MLP Neural Network
    double mlpProb = PostpartumNeuralModel.instance.predictRiskProbability(features);

    // -------------------------------------------------------------------------
    // 6. BAYESIAN LOG-ODDS TRAJECTORY & SELF-CARE PROTECTIVE UPDATE
    // -------------------------------------------------------------------------
    final clampedP = mlpProb.clamp(0.02, 0.98);
    double logOdds = math.log(clampedP / (1.0 - clampedP));
    if (epdsSlope >= 3.0) {
      logOdds += 0.45; // Rising clinical distress trajectory
    } else if (epdsSlope <= -3.0) {
      logOdds -= 0.35; // Improving recovery trajectory
    }
    // Protective self-care signals: hydration & taking scheduled medicines reduce strain
    if (hydrationGlasses >= 6) {
      logOdds -= 0.22;
    } else if (hydrationGlasses >= 3) {
      logOdds -= 0.10;
    }
    if (medicinesTakenToday > 0) {
      logOdds -= 0.18;
    }
    double posteriorRisk = 1.0 / (1.0 + math.exp(-logOdds));

    // Hard Clinical Safety Guardrail
    final bool isCrisisOverride = latestQ10Raw > 0 || sentiment.hasCrisisLanguage;
    if (isCrisisOverride && posteriorRisk < 0.88) {
      posteriorRisk = 0.92;
    }

    final int wellnessIndex = ((1.0 - posteriorRisk) * 100.0).round().clamp(5, 98);

    // Bayesian evidence confidence based on active modalities (1..4)
    final int confidencePercent = switch (activeModalities) {
      0 => 42,
      1 => 62,
      2 => 76,
      3 => 88,
      _ => 95,
    };

    // -------------------------------------------------------------------------
    // 7. TRUE COUNTERFACTUAL PERTURBATION XAI (SHAP-STYLE MARGINAL ATTRIBUTIONS)
    // -------------------------------------------------------------------------
    final rawDeltas = PostpartumNeuralModel.instance.computeCounterfactualAttributions(features);

    // Group the 8 neural feature attributions into 4 clear maternal domains
    final clinicalDelta = (rawDeltas[0] + rawDeltas[1] + rawDeltas[2]).clamp(-0.6, 0.9);
    final emotionDelta = (rawDeltas[3] + rawDeltas[4]).clamp(-0.6, 0.9);
    final sleepDelta = rawDeltas[5].clamp(-0.5, 0.9);
    final supportStressDelta = (rawDeltas[6] + rawDeltas[7]).clamp(-0.5, 0.9);

    final attributions = <FactorAttribution>[
      FactorAttribution(
        key: 'epds',
        labelEn: 'Clinical EPDS Screening',
        labelUr: 'ای پی ڈی ایس طبی جائزہ',
        detailEn: latestEpdsScore != null
            ? (latestQ10Raw > 0
                ? 'Score $latestEpdsScore/30 • Safety Item 10 flagged'
                : 'Latest score $latestEpdsScore/30${epdsSlope >= 3 ? " (rising trend)" : epdsSlope <= -3 ? " (improving)" : ""}')
            : 'No EPDS completed yet (using neutral prior)',
        detailUr: latestEpdsScore != null
            ? (latestQ10Raw > 0
                ? 'اسکور $latestEpdsScore/30 • فوری حفاظتی توجہ'
                : 'تازہ اسکور $latestEpdsScore/30')
            : 'ابھی کوئی جائزہ مکمل نہیں ہوا',
        deltaRisk: isCrisisOverride && latestQ10Raw > 0
            ? math.max(clinicalDelta, 0.35)
            : clinicalDelta,
        featureValue: epdsNorm,
      ),
      FactorAttribution(
        key: 'sentiment',
        labelEn: 'Journal & Chat Emotions',
        labelUr: 'جرنل اور چیٹ کے جذبات',
        detailEn: sentiment.analyzedCount > 0
            ? '${sentiment.analyzedCount} reflections analyzed • ${sentiment.emotionTagsEn.join(", ")}'
            : 'Log a reflection or chat to personalize NLP',
        detailUr: sentiment.analyzedCount > 0
            ? '${sentiment.analyzedCount} تحریروں کا تجزیہ • ${sentiment.emotionTagsUr.join("، ")}'
            : 'بہتر تجزیے کے لیے جرنل یا چیٹ میں لکھیں',
        deltaRisk: sentiment.hasCrisisLanguage
            ? math.max(emotionDelta, 0.35)
            : emotionDelta,
        featureValue: (negativeAffect + exhaustionOverwhelm) / 2.0,
      ),
      FactorAttribution(
        key: 'sleep',
        labelEn: 'Sleep & Nighttime Care',
        labelUr: 'نیند اور رات کی دیکھ بھال',
        detailEn: hasCareData
            ? [
                if (loggedSleepHours != null)
                  '${loggedSleepHours.toStringAsFixed(1)}h sleep logged today',
                if (totalFeeds72h > 0)
                  '$totalFeeds72h feeds ($nightFeeds72h late-night) in 72h',
              ].join(' • ')
            : (questionnaire != null
                ? 'Baseline sleep strain ${(baselineSleep * 100).round()}%'
                : 'Log sleep or baby feeds for correlation'),
        detailUr: hasCareData
            ? [
                if (loggedSleepHours != null)
                  'آج ${loggedSleepHours.toStringAsFixed(1)} گھنٹے نیند',
                if (totalFeeds72h > 0)
                  '72 گھنٹوں میں $totalFeeds72h فیڈز ($nightFeeds72h رات کے)',
              ].join(' • ')
            : 'نیند کے دباؤ کا اندازہ ${(baselineSleep * 100).round()}%',
        deltaRisk: sleepDelta,
        featureValue: sleepStrain,
      ),
      FactorAttribution(
        key: 'support',
        labelEn: 'Support & Caregiving Stress',
        labelUr: 'سہارا اور ذہنی دباؤ',
        detailEn: questionnaire != null
            ? 'Baseline support & worry signals integrated'
            : 'Complete initial check-in for baseline calibration',
        detailUr: questionnaire != null
            ? 'بنیادی سوالنامے کے اشارے شامل ہیں'
            : 'مکمل تجزیے کے لیے ابتدائی سوالنامہ پُر کریں',
        deltaRisk: supportStressDelta,
        featureValue: (supportDeficit + babyWorryStress) / 2.0,
      ),
    ]..sort((a, b) => b.deltaRisk.compareTo(a.deltaRisk));

    // -------------------------------------------------------------------------
    // 8. HUMAN-READABLE EXPLANATION & RECOMMENDED ACTION
    // -------------------------------------------------------------------------
    final String statusEn;
    final String statusUr;
    final String recommendedActionId;

    if (isCrisisOverride) {
      statusEn = 'Needs Immediate Support';
      statusUr = 'فوری سہارا درکار ہے';
      recommendedActionId = 'sos';
    } else if (wellnessIndex < 45) {
      statusEn = 'Elevated Distress Signal';
      statusUr = 'کافی ذہنی دباؤ کے آثار';
      recommendedActionId = 'companion';
    } else if (wellnessIndex < 70) {
      statusEn = 'Moderate Strain — Gentle Care';
      statusUr = 'درمیانہ دباؤ — آرام کی ضرورت';
      recommendedActionId = 'activities';
    } else {
      statusEn = 'Steady & Supported';
      statusUr = 'پرسکون اور متوازن کیفیت';
      recommendedActionId = 'journal';
    }

    final topFactor = attributions.first;
    final secondFactor = attributions[1];

    final String narrativeEn = isCrisisOverride
        ? 'Safety guardrail activated due to sensitive self-harm indicators. Please reach out to immediate compassionate support right away — you do not have to carry this alone.'
        : wellnessIndex < 70
            ? 'Your Wellness Index ($wellnessIndex/100) is most influenced by ${topFactor.labelEn} (${topFactor.detailEn}) alongside ${secondFactor.labelEn}.'
            : 'Your Wellness Index ($wellnessIndex/100) looks steady across $activeModalities/4 active data sources. Keep nurturing yourself with rest and daily reflections.';

    final String narrativeUr = isCrisisOverride
        ? 'آپ کی تحریر یا جوابات میں شدید تکلیف کے آثار ملے ہیں۔ براہِ کرم فوری طور پر مدد حاصل کریں — پیاری امی، آپ اکیلی نہیں ہیں۔'
        : wellnessIndex < 70
            ? 'آپ کا ویلنیس انڈیکس ($wellnessIndex/100) بنیادی طور پر ${topFactor.labelUr} اور ${secondFactor.labelUr} کے اثرات کو ظاہر کر رہا ہے۔'
            : 'ماشاءاللہ، آپ کا ویلنیس انڈیکس ($wellnessIndex/100) متوازن ہے۔ اپنے آرام اور روزانہ کی خود نگہداشت جاری رکھیں۔';

    return ExplainableWellnessReport(
      wellnessIndex: wellnessIndex,
      riskProbability: posteriorRisk,
      confidencePercent: confidencePercent,
      activeModalities: activeModalities,
      isCrisisOverride: isCrisisOverride,
      statusEn: statusEn,
      statusUr: statusUr,
      narrativeEn: narrativeEn,
      narrativeUr: narrativeUr,
      emotionTagsEn: sentiment.emotionTagsEn,
      emotionTagsUr: sentiment.emotionTagsUr,
      attributions: attributions,
      recommendedActionId: recommendedActionId,
      epdsSlope: epdsSlope,
    );
  }
}
