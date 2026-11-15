import 'package:cloud_firestore/cloud_firestore.dart';

/// Supported types of feeding sessions
enum FeedingType {
  breastfeeding,
  bottle,
}

/// Nursing side for breastfeeding sessions
enum BreastfeedingSide {
  left,
  right,
  both,
}

/// Bottle milk type
enum BottleContent {
  breastMilk,
  formula,
}

/// Category of developmental milestones
enum MilestoneCategory {
  motor,
  languageSocial,
  cognitive,
  sensory,
}

/// Growth measurement record for infant (Weight, Length & Head Circumference)
class BabyGrowthRecord {
  final String id;
  final String? userId;
  final int month; // Month 0 to 12+
  final DateTime date;
  final double weightKg;
  final double lengthCm;
  final double headCircumferenceCm;
  final String notes;

  const BabyGrowthRecord({
    this.id = '',
    this.userId,
    required this.month,
    required this.date,
    required this.weightKg,
    required this.lengthCm,
    required this.headCircumferenceCm,
    this.notes = '',
  });

  /// Calculate WHO percentile for weight
  int get weightPercentile =>
      WhoGrowthStandards.calculatePercentile(month, weightKg, GrowthMetric.weight);

  /// Calculate WHO percentile for length
  int get lengthPercentile =>
      WhoGrowthStandards.calculatePercentile(month, lengthCm, GrowthMetric.length);

  /// Calculate WHO percentile for head circumference
  int get headCircumferencePercentile =>
      WhoGrowthStandards.calculatePercentile(
          month, headCircumferenceCm, GrowthMetric.headCircumference);

  BabyGrowthRecord copyWith({
    String? id,
    String? userId,
    int? month,
    DateTime? date,
    double? weightKg,
    double? lengthCm,
    double? headCircumferenceCm,
    String? notes,
  }) {
    return BabyGrowthRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      month: month ?? this.month,
      date: date ?? this.date,
      weightKg: weightKg ?? this.weightKg,
      lengthCm: lengthCm ?? this.lengthCm,
      headCircumferenceCm: headCircumferenceCm ?? this.headCircumferenceCm,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'recordId': id,
      'userId': userId,
      'month': month,
      'date': Timestamp.fromDate(date),
      'weightKg': weightKg,
      'weight': weightKg,
      'lengthCm': lengthCm,
      'height': lengthCm,
      'headCircumferenceCm': headCircumferenceCm,
      'headCircumference': headCircumferenceCm,
      'notes': notes,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory BabyGrowthRecord.fromFirestore(Map<String, dynamic> data, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    final weight = (data['weightKg'] ?? data['weight'] ?? 0.0) is num
        ? (data['weightKg'] ?? data['weight'] as num).toDouble()
        : 0.0;
    final length = (data['lengthCm'] ?? data['height'] ?? 0.0) is num
        ? (data['lengthCm'] ?? data['height'] as num).toDouble()
        : 0.0;
    final head = (data['headCircumferenceCm'] ?? data['headCircumference'] ?? 0.0) is num
        ? (data['headCircumferenceCm'] ?? data['headCircumference'] as num).toDouble()
        : 0.0;

    return BabyGrowthRecord(
      id: docId.isNotEmpty ? docId : (data['recordId'] as String? ?? ''),
      userId: data['userId'] as String?,
      month: (data['month'] as num?)?.toInt() ?? 0,
      date: parseDate(data['date']),
      weightKg: weight,
      lengthCm: length,
      headCircumferenceCm: head,
      notes: data['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'record_id': id,
      'user_id': userId,
      'month': month,
      'date': date.toIso8601String(),
      'weight_kg': weightKg,
      'length_cm': lengthCm,
      'head_circumference_cm': headCircumferenceCm,
      'notes': notes,
      'created_at': date.toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  factory BabyGrowthRecord.fromMap(Map<String, dynamic> map) {
    return BabyGrowthRecord(
      id: map['record_id'] as String? ?? '',
      userId: map['user_id'] as String?,
      month: (map['month'] as num?)?.toInt() ?? 0,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      weightKg: (map['weight_kg'] as num?)?.toDouble() ?? 0.0,
      lengthCm: (map['length_cm'] as num?)?.toDouble() ?? 0.0,
      headCircumferenceCm: (map['head_circumference_cm'] as num?)?.toDouble() ?? 0.0,
      notes: map['notes'] as String? ?? '',
    );
  }
}

/// Individual feeding session record
class FeedingSession {
  final String id;
  final String? userId;
  final FeedingType type;
  final DateTime startTime;
  final int durationMinutes;
  final BreastfeedingSide? breastfeedingSide;
  final int? leftDurationMinutes;
  final int? rightDurationMinutes;
  final double? bottleAmountMl;
  final BottleContent? bottleContent;
  final String notes;

  const FeedingSession({
    required this.id,
    this.userId,
    required this.type,
    required this.startTime,
    required this.durationMinutes,
    this.breastfeedingSide,
    this.leftDurationMinutes,
    this.rightDurationMinutes,
    this.bottleAmountMl,
    this.bottleContent,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'session_id': id,
      'user_id': userId,
      'type': type.name,
      'start_time': startTime.toIso8601String(),
      'duration_minutes': durationMinutes,
      'breastfeeding_side': breastfeedingSide?.name,
      'left_duration_minutes': leftDurationMinutes,
      'right_duration_minutes': rightDurationMinutes,
      'bottle_amount_ml': bottleAmountMl,
      'bottle_content': bottleContent?.name,
      'notes': notes,
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  factory FeedingSession.fromMap(Map<String, dynamic> map) {
    FeedingType parseType(String? val) {
      if (val == 'bottle') return FeedingType.bottle;
      return FeedingType.breastfeeding;
    }

    BreastfeedingSide? parseSide(String? val) {
      if (val == 'left') return BreastfeedingSide.left;
      if (val == 'right') return BreastfeedingSide.right;
      if (val == 'both') return BreastfeedingSide.both;
      return null;
    }

    BottleContent? parseContent(String? val) {
      if (val == 'formula') return BottleContent.formula;
      if (val == 'breastMilk') return BottleContent.breastMilk;
      return null;
    }

    return FeedingSession(
      id: map['session_id'] as String? ?? '',
      userId: map['user_id'] as String?,
      type: parseType(map['type'] as String?),
      startTime: DateTime.tryParse(map['start_time'] as String? ?? '') ?? DateTime.now(),
      durationMinutes: (map['duration_minutes'] as num?)?.toInt() ?? 0,
      breastfeedingSide: parseSide(map['breastfeeding_side'] as String?),
      leftDurationMinutes: (map['left_duration_minutes'] as num?)?.toInt(),
      rightDurationMinutes: (map['right_duration_minutes'] as num?)?.toInt(),
      bottleAmountMl: (map['bottle_amount_ml'] as num?)?.toDouble(),
      bottleContent: parseContent(map['bottle_content'] as String?),
      notes: map['notes'] as String? ?? '',
    );
  }

  String get sideDisplay {
    if (type == FeedingType.bottle) {
      final contentStr =
          bottleContent == BottleContent.formula ? "Formula" : "Breast Milk";
      return "${bottleAmountMl?.toStringAsFixed(0) ?? '120'} ml ($contentStr)";
    }
    switch (breastfeedingSide) {
      case BreastfeedingSide.left:
        return "Left Breast ($durationMinutes min)";
      case BreastfeedingSide.right:
        return "Right Breast ($durationMinutes min)";
      case BreastfeedingSide.both:
        final left = leftDurationMinutes ?? (durationMinutes ~/ 2);
        final right = rightDurationMinutes ?? (durationMinutes - left);
        return "Both Sides (L: ${left}m, R: ${right}m)";
      default:
        return "Breastfeed ($durationMinutes min)";
    }
  }

  String get timeFormatted {
    final hour = startTime.hour % 12 == 0 ? 12 : startTime.hour % 12;
    final minute = startTime.minute.toString().padLeft(2, '0');
    final amPm = startTime.hour >= 12 ? 'PM' : 'AM';
    return "$hour:$minute $amPm";
  }
}

/// Developmental milestone definition
class DevelopmentalMilestone {
  final String id;
  final String title;
  final String description;
  final String ageBracket; // e.g. "0 - 3 Months", "4 - 6 Months", "7 - 9 Months", "10 - 12 Months"
  final MilestoneCategory category;
  final bool isAchieved;
  final DateTime? achievedDate;

  const DevelopmentalMilestone({
    required this.id,
    required this.title,
    required this.description,
    required this.ageBracket,
    required this.category,
    this.isAchieved = false,
    this.achievedDate,
  });

  DevelopmentalMilestone copyWith({
    bool? isAchieved,
    DateTime? achievedDate,
  }) {
    return DevelopmentalMilestone(
      id: id,
      title: title,
      description: description,
      ageBracket: ageBracket,
      category: category,
      isAchieved: isAchieved ?? this.isAchieved,
      achievedDate: achievedDate ?? this.achievedDate,
    );
  }

  String get categoryName {
    switch (category) {
      case MilestoneCategory.motor:
        return "Motor Skills";
      case MilestoneCategory.languageSocial:
        return "Language & Social";
      case MilestoneCategory.cognitive:
        return "Cognitive & Play";
      case MilestoneCategory.sensory:
        return "Sensory & Vision";
    }
  }
}

/// Growth metric enum for WHO charts
enum GrowthMetric {
  weight,
  length,
  headCircumference,
}

/// World Health Organization (WHO) Child Growth Standards (0 to 12 Months)
class WhoGrowthStandards {
  // WHO Percentiles: [P3, P15, P50 (median), P85, P97]

  // Weight-for-Age (kg) by month (0 to 12)
  static const Map<int, List<double>> weightPercentiles = {
    0: [2.5, 2.9, 3.3, 3.9, 4.4],
    1: [3.4, 3.9, 4.5, 5.1, 5.8],
    2: [4.4, 4.9, 5.6, 6.3, 7.1],
    3: [5.1, 5.7, 6.4, 7.2, 8.0],
    4: [5.6, 6.2, 7.0, 7.9, 8.7],
    5: [6.1, 6.7, 7.5, 8.4, 9.3],
    6: [6.4, 7.1, 7.9, 8.9, 9.8],
    7: [6.7, 7.4, 8.3, 9.3, 10.3],
    8: [7.0, 7.7, 8.6, 9.6, 10.7],
    9: [7.2, 8.0, 8.9, 10.0, 11.0],
    10: [7.5, 8.2, 9.2, 10.3, 11.4],
    11: [7.7, 8.4, 9.4, 10.5, 11.7],
    12: [7.8, 8.6, 9.6, 10.8, 12.0],
  };

  // Length-for-Age (cm) by month (0 to 12)
  static const Map<int, List<double>> lengthPercentiles = {
    0: [46.1, 47.9, 49.9, 51.8, 53.7],
    1: [50.8, 52.8, 54.7, 56.7, 58.6],
    2: [54.4, 56.4, 58.4, 60.4, 62.4],
    3: [57.3, 59.4, 61.4, 63.5, 65.5],
    4: [59.8, 61.9, 63.9, 66.0, 68.0],
    5: [61.7, 63.9, 65.9, 68.0, 70.1],
    6: [63.3, 65.5, 67.6, 69.8, 71.9],
    7: [64.8, 67.0, 69.2, 71.4, 73.5],
    8: [66.2, 68.5, 70.6, 72.8, 75.0],
    9: [67.5, 69.7, 72.0, 74.2, 76.5],
    10: [68.7, 71.0, 73.3, 75.6, 77.9],
    11: [69.9, 72.2, 74.5, 76.9, 79.2],
    12: [71.0, 73.4, 75.7, 78.1, 80.5],
  };

  // Head Circumference-for-Age (cm) by month (0 to 12)
  static const Map<int, List<double>> headCircumferencePercentiles = {
    0: [32.1, 33.3, 34.5, 35.7, 36.9],
    1: [35.1, 36.2, 37.3, 38.5, 39.5],
    2: [37.0, 38.1, 39.1, 40.2, 41.3],
    3: [38.3, 39.4, 40.5, 41.6, 42.7],
    4: [39.4, 40.5, 41.6, 42.7, 43.8],
    5: [40.3, 41.4, 42.5, 43.6, 44.7],
    6: [41.0, 42.1, 43.3, 44.4, 45.5],
    7: [41.7, 42.8, 43.9, 45.1, 46.2],
    8: [42.2, 43.3, 44.5, 45.7, 46.8],
    9: [42.6, 43.8, 45.0, 46.2, 47.3],
    10: [43.0, 44.2, 45.4, 46.6, 47.8],
    11: [43.4, 44.6, 45.8, 47.0, 48.2],
    12: [43.7, 44.9, 46.1, 47.3, 48.5],
  };

  /// Calculates percentile (1 to 99) using WHO standards
  static int calculatePercentile(int month, double value, GrowthMetric metric) {
    final safeMonth = month.clamp(0, 12);
    final List<double> p;
    switch (metric) {
      case GrowthMetric.weight:
        p = weightPercentiles[safeMonth] ?? weightPercentiles[7]!;
        break;
      case GrowthMetric.length:
        p = lengthPercentiles[safeMonth] ?? lengthPercentiles[7]!;
        break;
      case GrowthMetric.headCircumference:
        p = headCircumferencePercentiles[safeMonth] ??
            headCircumferencePercentiles[7]!;
        break;
    }

    final p3 = p[0];
    final p15 = p[1];
    final p50 = p[2];
    final p85 = p[3];
    final p97 = p[4];

    if (value <= p3) {
      return ((value / (p3 == 0 ? 1 : p3)) * 3).round().clamp(1, 3);
    } else if (value < p15) {
      final ratio = (value - p3) / (p15 - p3);
      return (3 + ratio * 12).round().clamp(3, 15);
    } else if (value < p50) {
      final ratio = (value - p15) / (p50 - p15);
      return (15 + ratio * 35).round().clamp(15, 50);
    } else if (value < p85) {
      final ratio = (value - p50) / (p85 - p50);
      return (50 + ratio * 35).round().clamp(50, 85);
    } else if (value < p97) {
      final ratio = (value - p85) / (p97 - p85);
      return (85 + ratio * 12).round().clamp(85, 97);
    } else {
      final ratio = (value - p97) / (p97 * 0.1);
      return (97 + ratio * 2).round().clamp(97, 99);
    }
  }

  /// Initial sample growth history for baby Zayn (Month 0 to Month 7)
  static List<BabyGrowthRecord> getInitialGrowthHistory() {
    final now = DateTime.now();
    return [
      BabyGrowthRecord(
        month: 0,
        date: now.subtract(const Duration(days: 210)),
        weightKg: 3.4,
        lengthCm: 50.2,
        headCircumferenceCm: 34.6,
        notes: "Birth measurements at hospital",
      ),
      BabyGrowthRecord(
        month: 1,
        date: now.subtract(const Duration(days: 180)),
        weightKg: 4.4,
        lengthCm: 54.8,
        headCircumferenceCm: 37.2,
        notes: "1-Month well-child visit",
      ),
      BabyGrowthRecord(
        month: 2,
        date: now.subtract(const Duration(days: 150)),
        weightKg: 5.5,
        lengthCm: 58.5,
        headCircumferenceCm: 39.0,
        notes: "Immunizations & checkup",
      ),
      BabyGrowthRecord(
        month: 3,
        date: now.subtract(const Duration(days: 120)),
        weightKg: 6.3,
        lengthCm: 61.8,
        headCircumferenceCm: 40.6,
        notes: "Smiling and lifting head",
      ),
      BabyGrowthRecord(
        month: 4,
        date: now.subtract(const Duration(days: 90)),
        weightKg: 6.8,
        lengthCm: 64.2,
        headCircumferenceCm: 41.8,
        notes: "Rolling from tummy to back",
      ),
      BabyGrowthRecord(
        month: 5,
        date: now.subtract(const Duration(days: 60)),
        weightKg: 7.2,
        lengthCm: 66.5,
        headCircumferenceCm: 42.6,
        notes: "Starting solid purees tasting",
      ),
      BabyGrowthRecord(
        month: 6,
        date: now.subtract(const Duration(days: 30)),
        weightKg: 7.7,
        lengthCm: 68.4,
        headCircumferenceCm: 43.2,
        notes: "Sitting with hand support",
      ),
      BabyGrowthRecord(
        month: 7,
        date: now,
        weightKg: 8.2,
        lengthCm: 70.8,
        headCircumferenceCm: 44.0,
        notes: "Current month milestone check",
      ),
    ];
  }

  /// Initial sample feeding sessions
  static List<FeedingSession> getInitialFeedingSessions() {
    final now = DateTime.now();
    return [
      FeedingSession(
        id: "feed-1",
        type: FeedingType.breastfeeding,
        startTime: now.subtract(const Duration(hours: 1, minutes: 45)),
        durationMinutes: 18,
        breastfeedingSide: BreastfeedingSide.right,
        notes: "Calm nursing session, good latch",
      ),
      FeedingSession(
        id: "feed-2",
        type: FeedingType.breastfeeding,
        startTime: now.subtract(const Duration(hours: 4, minutes: 20)),
        durationMinutes: 22,
        breastfeedingSide: BreastfeedingSide.both,
        leftDurationMinutes: 12,
        rightDurationMinutes: 10,
        notes: "Nursed on both sides before afternoon nap",
      ),
      FeedingSession(
        id: "feed-3",
        type: FeedingType.bottle,
        startTime: now.subtract(const Duration(hours: 7, minutes: 15)),
        durationMinutes: 15,
        bottleAmountMl: 140,
        bottleContent: BottleContent.breastMilk,
        notes: "Pumped bottle fed by dad",
      ),
      FeedingSession(
        id: "feed-4",
        type: FeedingType.breastfeeding,
        startTime: now.subtract(const Duration(hours: 10, minutes: 30)),
        durationMinutes: 16,
        breastfeedingSide: BreastfeedingSide.left,
        notes: "Morning wake-up feed",
      ),
      FeedingSession(
        id: "feed-5",
        type: FeedingType.breastfeeding,
        startTime: now.subtract(const Duration(hours: 14, minutes: 0)),
        durationMinutes: 20,
        breastfeedingSide: BreastfeedingSide.right,
        notes: "Night feed, fell asleep peacefully",
      ),
    ];
  }

  /// Initial developmental milestones catalog
  static List<DevelopmentalMilestone> getInitialMilestones() {
    final now = DateTime.now();
    return [
      // 0 - 3 Months
      DevelopmentalMilestone(
        id: "m-0-1",
        title: "Social Smile",
        description: "Smiles spontaneously in response to voice and smiling faces.",
        ageBracket: "0 - 3 Months",
        category: MilestoneCategory.languageSocial,
        isAchieved: true,
        achievedDate: now.subtract(const Duration(days: 160)),
      ),
      DevelopmentalMilestone(
        id: "m-0-2",
        title: "Lifts Head During Tummy Time",
        description: "Holds head up 45 degrees steadily when lying on tummy.",
        ageBracket: "0 - 3 Months",
        category: MilestoneCategory.motor,
        isAchieved: true,
        achievedDate: now.subtract(const Duration(days: 145)),
      ),
      DevelopmentalMilestone(
        id: "m-0-3",
        title: "Visual Tracking",
        description: "Follows moving faces and high-contrast objects across midline.",
        ageBracket: "0 - 3 Months",
        category: MilestoneCategory.sensory,
        isAchieved: true,
        achievedDate: now.subtract(const Duration(days: 150)),
      ),

      // 4 - 6 Months
      DevelopmentalMilestone(
        id: "m-4-1",
        title: "Rolls Over (Tummy to Back)",
        description: "Can roll smoothly from tummy onto their back.",
        ageBracket: "4 - 6 Months",
        category: MilestoneCategory.motor,
        isAchieved: true,
        achievedDate: now.subtract(const Duration(days: 85)),
      ),
      DevelopmentalMilestone(
        id: "m-4-2",
        title: "Vocalizes with Consonants",
        description: "Babbles with vowel-consonant sounds like 'ba-ba', 'ma-ma'.",
        ageBracket: "4 - 6 Months",
        category: MilestoneCategory.languageSocial,
        isAchieved: true,
        achievedDate: now.subtract(const Duration(days: 70)),
      ),
      DevelopmentalMilestone(
        id: "m-4-3",
        title: "Reaches for Toys with Both Hands",
        description: "Coordinates eye-hand movement to grasp hanging rattles.",
        ageBracket: "4 - 6 Months",
        category: MilestoneCategory.motor,
        isAchieved: true,
        achievedDate: now.subtract(const Duration(days: 65)),
      ),

      // 7 - 9 Months (Current Stage)
      DevelopmentalMilestone(
        id: "m-7-1",
        title: "Sits Without Support",
        description: "Sits independently for several minutes with straight back.",
        ageBracket: "7 - 9 Months",
        category: MilestoneCategory.motor,
        isAchieved: true,
        achievedDate: now.subtract(const Duration(days: 14)),
      ),
      DevelopmentalMilestone(
        id: "m-7-2",
        title: "Transfers Objects Between Hands",
        description: "Passes a toy smoothly from one hand to the other.",
        ageBracket: "7 - 9 Months",
        category: MilestoneCategory.motor,
        isAchieved: true,
        achievedDate: now.subtract(const Duration(days: 7)),
      ),
      DevelopmentalMilestone(
        id: "m-7-3",
        title: "Responds to Name",
        description: "Turns head and looks immediately when parent speaks their name.",
        ageBracket: "7 - 9 Months",
        category: MilestoneCategory.languageSocial,
        isAchieved: true,
        achievedDate: now.subtract(const Duration(days: 5)),
      ),
      DevelopmentalMilestone(
        id: "m-7-4",
        title: "Object Permanence (Peek-a-Boo)",
        description: "Looks for partially hidden toys and laughs during peek-a-boo.",
        ageBracket: "7 - 9 Months",
        category: MilestoneCategory.cognitive,
        isAchieved: false,
      ),
      DevelopmentalMilestone(
        id: "m-7-5",
        title: "Pincer Grasp (Thumb & Index)",
        description: "Begins picking up small cereal puffs using thumb and finger.",
        ageBracket: "7 - 9 Months",
        category: MilestoneCategory.motor,
        isAchieved: false,
      ),

      // 10 - 12 Months
      DevelopmentalMilestone(
        id: "m-10-1",
        title: "Pulls Up to Stand",
        description: "Pulls themselves up to standing holding onto furniture.",
        ageBracket: "10 - 12 Months",
        category: MilestoneCategory.motor,
        isAchieved: false,
      ),
      DevelopmentalMilestone(
        id: "m-10-2",
        title: "First Meaningful Words",
        description: "Uses 'mama', 'dada', or 'baba' with specific meaning.",
        ageBracket: "10 - 12 Months",
        category: MilestoneCategory.languageSocial,
        isAchieved: false,
      ),
      DevelopmentalMilestone(
        id: "m-10-3",
        title: "Waves 'Bye-Bye'",
        description: "Imitates hand waving or clapping during social interactions.",
        ageBracket: "10 - 12 Months",
        category: MilestoneCategory.languageSocial,
        isAchieved: false,
      ),
    ];
  }
}
