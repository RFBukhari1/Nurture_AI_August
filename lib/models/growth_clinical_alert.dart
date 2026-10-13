import 'baby_tracking_models.dart';

/// Clinical decision and triage alert for infant growth per SRDS §3.1.8 & §5.6.2.
///
/// Triggers clinical advisory whenever weight, length, or head circumference
/// deviates beyond standard WHO thresholds (< P3 or > P97).
class GrowthClinicalAlert {
  final GrowthMetric metric;
  final String metricName;
  final double value;
  final String unit;
  final int percentile;
  final bool isUndergrowth;
  final bool isOvergrowth;
  final String title;
  final String message;
  final String clinicalAction;

  const GrowthClinicalAlert({
    required this.metric,
    required this.metricName,
    required this.value,
    required this.unit,
    required this.percentile,
    required this.isUndergrowth,
    required this.isOvergrowth,
    required this.title,
    required this.message,
    required this.clinicalAction,
  });

  bool get isSevere => isUndergrowth || isOvergrowth;
}

/// Evaluator implementing the Clinical Decision Table (SRDS §5.6.2).
class GrowthAlertEvaluator {
  /// Evaluates an existing [BabyGrowthRecord] against WHO thresholds.
  static List<GrowthClinicalAlert> evaluateRecord(BabyGrowthRecord record) {
    return evaluateMeasurements(
      month: record.month,
      weightKg: record.weightKg,
      lengthCm: record.lengthCm,
      headCircumferenceCm: record.headCircumferenceCm,
    );
  }

  /// Evaluates specific raw infant measurements.
  static List<GrowthClinicalAlert> evaluateMeasurements({
    required int month,
    required double weightKg,
    required double lengthCm,
    required double headCircumferenceCm,
  }) {
    final List<GrowthClinicalAlert> alerts = [];

    final safeMonth = month.clamp(0, 12);
    final wP = WhoGrowthStandards.weightPercentiles[safeMonth] ??
        WhoGrowthStandards.weightPercentiles[7]!;
    final lP = WhoGrowthStandards.lengthPercentiles[safeMonth] ??
        WhoGrowthStandards.lengthPercentiles[7]!;
    final hP = WhoGrowthStandards.headCircumferencePercentiles[safeMonth] ??
        WhoGrowthStandards.headCircumferencePercentiles[7]!;

    // 1. Weight Evaluation (Threshold: < P3 or > P97)
    final weightPct = WhoGrowthStandards.calculatePercentile(
        month, weightKg, GrowthMetric.weight);
    if (weightKg < wP[0] || weightPct < 3) {
      alerts.add(GrowthClinicalAlert(
        metric: GrowthMetric.weight,
        metricName: 'Weight',
        value: weightKg,
        unit: 'kg',
        percentile: weightPct,
        isUndergrowth: true,
        isOvergrowth: false,
        title: 'Weight Below 3rd Percentile (< P3)',
        message:
            "Your infant's weight of ${weightKg.toStringAsFixed(1)} kg is below the 3rd percentile for Month $month.",
        clinicalAction:
            'SRDS §5.6.2 Clinical Protocol: Consult your pediatrician or pediatric health worker for an assessment of nutritional intake and weight gain velocity.',
      ));
    } else if (weightKg > wP[4] || weightPct > 97) {
      alerts.add(GrowthClinicalAlert(
        metric: GrowthMetric.weight,
        metricName: 'Weight',
        value: weightKg,
        unit: 'kg',
        percentile: weightPct,
        isUndergrowth: false,
        isOvergrowth: true,
        title: 'Weight Above 97th Percentile (> P97)',
        message:
            "Your infant's weight of ${weightKg.toStringAsFixed(1)} kg is above the 97th percentile for Month $month.",
        clinicalAction:
            'SRDS §5.6.2 Clinical Protocol: Discuss growth trajectory and feeding volume with your pediatrician.',
      ));
    }

    // 2. Length Evaluation (Threshold: < P3 or > P97)
    final lengthPct = WhoGrowthStandards.calculatePercentile(
        month, lengthCm, GrowthMetric.length);
    if (lengthCm < lP[0] || lengthPct < 3) {
      alerts.add(GrowthClinicalAlert(
        metric: GrowthMetric.length,
        metricName: 'Length',
        value: lengthCm,
        unit: 'cm',
        percentile: lengthPct,
        isUndergrowth: true,
        isOvergrowth: false,
        title: 'Length Below 3rd Percentile (< P3)',
        message:
            "Your infant's length of ${lengthCm.toStringAsFixed(1)} cm is below the 3rd percentile for Month $month.",
        clinicalAction:
            'SRDS §5.6.2 Clinical Protocol: Consult your pediatrician to review skeletal and linear growth velocity.',
      ));
    } else if (lengthCm > lP[4] || lengthPct > 97) {
      alerts.add(GrowthClinicalAlert(
        metric: GrowthMetric.length,
        metricName: 'Length',
        value: lengthCm,
        unit: 'cm',
        percentile: lengthPct,
        isUndergrowth: false,
        isOvergrowth: true,
        title: 'Length Above 97th Percentile (> P97)',
        message:
            "Your infant's length of ${lengthCm.toStringAsFixed(1)} cm is above the 97th percentile for Month $month.",
        clinicalAction:
            'SRDS §5.6.2 Clinical Protocol: Review linear developmental milestones with your pediatrician.',
      ));
    }

    // 3. Head Circumference Evaluation (Threshold: < P3 or > P97)
    final headPct = WhoGrowthStandards.calculatePercentile(
        month, headCircumferenceCm, GrowthMetric.headCircumference);
    if (headCircumferenceCm < hP[0] || headPct < 3) {
      alerts.add(GrowthClinicalAlert(
        metric: GrowthMetric.headCircumference,
        metricName: 'Head Circumference',
        value: headCircumferenceCm,
        unit: 'cm',
        percentile: headPct,
        isUndergrowth: true,
        isOvergrowth: false,
        title: 'Head Circumference Below 3rd Percentile (< P3)',
        message:
            "Your infant's head circumference (${headCircumferenceCm.toStringAsFixed(1)} cm) is below the 3rd percentile for Month $month.",
        clinicalAction:
            'SRDS §5.6.2 Clinical Protocol: Early pediatric head circumference evaluation recommended.',
      ));
    } else if (headPct > 97) {
      alerts.add(GrowthClinicalAlert(
        metric: GrowthMetric.headCircumference,
        metricName: 'Head Circumference',
        value: headCircumferenceCm,
        unit: 'cm',
        percentile: headPct,
        isUndergrowth: false,
        isOvergrowth: true,
        title: 'Head Circumference Above 97th Percentile (> P97)',
        message:
            "Your infant's head circumference (${headCircumferenceCm.toStringAsFixed(1)} cm) is above the 97th percentile for Month $month.",
        clinicalAction:
            'SRDS §5.6.2 Clinical Protocol: Pediatric evaluation recommended to assess cranial development.',
      ));
    }

    return alerts;
  }

  /// Returns true if the record triggers any clinical alerts (< P3 or > P97).
  static bool hasClinicalAlert(BabyGrowthRecord record) {
    return evaluateRecord(record).isNotEmpty;
  }
}
