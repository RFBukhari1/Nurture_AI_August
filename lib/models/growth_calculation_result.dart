/// Result of infant growth calculations and trend analysis.
class GrowthCalculationResult {
  final double currentWeightKg;
  final double currentLengthCm;
  final double currentHeadCircCm;
  final double? previousWeightKg;
  final double? previousLengthCm;
  final double? previousHeadCircCm;

  final double weightChangeKg;
  final double lengthChangeCm;
  final double headCircChangeCm;

  final int totalMeasurements;
  final DateTime? latestMeasurementDate;
  final DateTime? previousMeasurementDate;

  final int currentWeightPercentile;
  final int currentLengthPercentile;
  final int currentHeadCircPercentile;

  const GrowthCalculationResult({
    required this.currentWeightKg,
    required this.currentLengthCm,
    required this.currentHeadCircCm,
    this.previousWeightKg,
    this.previousLengthCm,
    this.previousHeadCircCm,
    required this.weightChangeKg,
    required this.lengthChangeCm,
    required this.headCircChangeCm,
    required this.totalMeasurements,
    this.latestMeasurementDate,
    this.previousMeasurementDate,
    required this.currentWeightPercentile,
    required this.currentLengthPercentile,
    required this.currentHeadCircPercentile,
  });

  /// Factory for empty state when user has no growth records yet
  factory GrowthCalculationResult.empty() {
    return const GrowthCalculationResult(
      currentWeightKg: 0.0,
      currentLengthCm: 0.0,
      currentHeadCircCm: 0.0,
      previousWeightKg: null,
      previousLengthCm: null,
      previousHeadCircCm: null,
      weightChangeKg: 0.0,
      lengthChangeCm: 0.0,
      headCircChangeCm: 0.0,
      totalMeasurements: 0,
      latestMeasurementDate: null,
      previousMeasurementDate: null,
      currentWeightPercentile: 0,
      currentLengthPercentile: 0,
      currentHeadCircPercentile: 0,
    );
  }

  bool get hasRecords => totalMeasurements > 0;
  bool get hasTrend => totalMeasurements >= 2;

  String get weightChangeDisplay {
    if (!hasTrend) return "Initial entry";
    final sign = weightChangeKg >= 0 ? "+" : "";
    return "$sign${weightChangeKg.toStringAsFixed(1)} kg";
  }

  String get lengthChangeDisplay {
    if (!hasTrend) return "Initial entry";
    final sign = lengthChangeCm >= 0 ? "+" : "";
    return "$sign${lengthChangeCm.toStringAsFixed(1)} cm";
  }

  String get headCircChangeDisplay {
    if (!hasTrend) return "Initial entry";
    final sign = headCircChangeCm >= 0 ? "+" : "";
    return "$sign${headCircChangeCm.toStringAsFixed(1)} cm";
  }
}
