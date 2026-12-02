import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'activities_screen.dart';
import 'companion_screen.dart';
import 'epds_quiz_screen.dart';
import 'epds_result_screen.dart';
import 'progress_dashboard_screen.dart';
import 'profile_screen.dart';
import 'baby_growth_screen.dart';
import 'community_screen.dart';
import 'journal_screen.dart';
import 'sos_emergency_screen.dart';
import '../models/activity.dart';
import '../models/baby_tracking_models.dart';
import '../models/epds_assessment.dart';
import '../models/medicine_model.dart';
import '../repositories/activity_repository.dart';
import '../repositories/epds_repository.dart';
import '../services/activity_recommendation_service.dart';
import '../services/baby_growth_service.dart';
import '../services/epds_service.dart';
import '../services/medicine_service.dart';
import '../services/progress_pdf_service.dart';
import '../widgets/language_toggle_pill.dart';
import '../services/app_language_service.dart';
import '../localization/app_strings.dart';

/// Screen: Home Dashboard
/// Cohesive Nurture AI Pink & Green Theme:
/// - Header: Softer, lush botanical matcha green (#4A7250)
/// - Toolkit: Rich, warm, vibrant rose-pink (#EE8E98)
/// - Next Medication: Deep Forest Pine (#2C3E2D)
/// - My Progress: Matcha Sage Green (#638466)
/// - Baby's Vitals: Warm Petal Linen (#F7EFE8)
/// - Export Data: Dusty Rose Bloom (#CE757C)
/// - Status Card: Soft Rose Mist (#FDF1F2) with Coral Rose badge (#DC6A73)
/// - Mood Analysis: Pure white card with Coral Rose curve & soft gradient
/// - Bottom Nav: Lush botanical green (#4A7250) with Coral Rose active capsule
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _ScheduledDoseCandidate {
  final MedicineModel medicine;
  final String timeStr;
  final int totalMinutes;
  final bool isTaken;

  _ScheduledDoseCandidate({
    required this.medicine,
    required this.timeStr,
    required this.totalMinutes,
    required this.isTaken,
  });
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _activeNavIndex = 0;
  bool _isMedicationTaken = false;
  bool _isToolkitDone = false;
  EpdsAssessment? _latestEpdsAssessment;
  List<EpdsAssessment> _epdsHistory = [];
  MedicineModel? _upcomingMedicine;
  String _upcomingMedicineTime = "";
  bool _isUpcomingForTomorrow = false;
  List<_ScheduledDoseCandidate> _todayDoses = [];
  BabyGrowthRecord? _latestGrowthRecord;
  FeedingSession? _latestFeedingSession;
  RecommendedActivity? _topRecommendedActivity;
  Timer? _clockTimer;

  int? _parseTimeToMinutes(String raw) {
    final clean = raw.trim();
    if (clean.isEmpty) return null;

    final match12 = RegExp(
      r'^(\d{1,2}):(\d{2})\s*([aApP][mM])$',
    ).firstMatch(clean);
    if (match12 != null) {
      int hour = int.parse(match12.group(1)!);
      final minute = int.parse(match12.group(2)!);
      final period = match12.group(3)!.toUpperCase();

      if (period == 'PM' && hour < 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }
      return hour * 60 + minute;
    }

    final match24 = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(clean);
    if (match24 != null) {
      final hour = int.parse(match24.group(1)!);
      final minute = int.parse(match24.group(2)!);
      return hour * 60 + minute;
    }

    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadLatestEpds();
    _loadUpcomingMedication();
    _loadBabyVitals();
    _loadRecommendedActivity();
    _clockTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        _loadUpcomingMedication();
      }
    });
  }

  Future<void> _loadRecommendedActivity() async {
    try {
      final result = await ActivityRecommendationService().getRecommendations();
      if (mounted && result.topRecommendations.isNotEmpty) {
        setState(() {
          _topRecommendedActivity = result.topRecommendations.first;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadBabyVitals() async {
    try {
      final growth = await BabyGrowthService.instance.getLatestGrowthRecord();
      final feeding = await BabyGrowthService.instance
          .getLatestFeedingSession();
      if (mounted) {
        setState(() {
          _latestGrowthRecord =
              (growth != null && !BabyGrowthService.isDummyRecord(growth))
              ? growth
              : null;
          _latestFeedingSession =
              (feeding != null &&
                  !BabyGrowthService.isDummyFeedingSession(feeding))
              ? feeding
              : null;
        });
      }
    } catch (e) {
      debugPrint('[HomeDashboardScreen] Error loading baby vitals: $e');
    }
  }

  Future<void> _loadUpcomingMedication() async {
    try {
      final meds = await MedicineService.instance.getMedicines();
      if (meds.isEmpty) {
        if (mounted) {
          setState(() {
            _todayDoses = [];
            _upcomingMedicine = null;
            _upcomingMedicineTime = "";
            _isMedicationTaken = false;
            _isUpcomingForTomorrow = false;
          });
        }
        return;
      }

      final now = DateTime.now();
      final todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      final currentMinutes = now.hour * 60 + now.minute;

      List<MedicineHistoryEntry> history = [];
      try {
        history = await MedicineService.instance.getHistoryForDate(todayStr);
      } catch (_) {}

      // Collect all candidate doses
      final List<_ScheduledDoseCandidate> allDoses = [];
      for (final med in meds) {
        final times = med.scheduledTimes.isNotEmpty
            ? med.scheduledTimes
            : ["08:00 AM"];
        for (final t in times) {
          final mins = _parseTimeToMinutes(t) ?? 480;
          final isTaken = history.any(
            (h) =>
                h.medicineId == med.medicineId &&
                h.scheduledTime == t &&
                h.isTaken,
          );
          allDoses.add(
            _ScheduledDoseCandidate(
              medicine: med,
              timeStr: t,
              totalMinutes: mins,
              isTaken: isTaken,
            ),
          );
        }
      }

      allDoses.sort((a, b) => a.totalMinutes.compareTo(b.totalMinutes));

      if (allDoses.isEmpty) {
        if (mounted) {
          setState(() {
            _todayDoses = [];
            _upcomingMedicine = null;
            _upcomingMedicineTime = "";
            _isMedicationTaken = false;
            _isUpcomingForTomorrow = false;
          });
        }
        return;
      }

      // Priority 1: Check untaken doses for today
      final untakenToday = allDoses.where((d) => !d.isTaken).toList();
      if (untakenToday.isNotEmpty) {
        // Find upcoming untaken doses (time >= currentMinutes)
        final upcomingUntaken = untakenToday
            .where((d) => d.totalMinutes >= currentMinutes)
            .toList();

        // If there is an upcoming untaken dose, take the earliest.
        // Otherwise, take the earliest untaken dose from earlier today (pending/due).
        final nextDose = upcomingUntaken.isNotEmpty
            ? upcomingUntaken.first
            : untakenToday.first;

        if (mounted) {
          setState(() {
            _todayDoses = allDoses;
            _upcomingMedicine = nextDose.medicine;
            _upcomingMedicineTime = nextDose.timeStr;
            _isMedicationTaken = false;
            _isUpcomingForTomorrow = false;
          });
        }
        return;
      }

      // Priority 2: All doses for today have been taken!
      // The next dose is the earliest dose of tomorrow
      final tomorrowDose = allDoses.first;

      if (mounted) {
        setState(() {
          _todayDoses = allDoses;
          _upcomingMedicine = tomorrowDose.medicine;
          _upcomingMedicineTime = tomorrowDose.timeStr;
          _isMedicationTaken = false;
          _isUpcomingForTomorrow = true;
        });
      }
    } catch (e) {
      debugPrint('[HomeDashboardScreen] Error loading medications: $e');
    }
  }

  Future<void> _loadLatestEpds() async {
    try {
      final repo = LocalEpdsRepository();
      List<EpdsAssessment> history = [];

      // Fetch authoritative history from Firestore first so cross-device logins work seamlessly
      try {
        history = await EpdsService.instance.getAssessmentHistory();
        for (final item in history) {
          await repo.saveAssessment(item);
        }
      } catch (firestoreError) {
        debugPrint('[HomeDashboard] Firestore EPDS fetch: $firestoreError');
      }

      if (history.isEmpty) {
        history = await repo.getAssessmentHistory();
      }

      final latest = history.isNotEmpty
          ? history.first
          : await repo.getLatestAssessment();

      if (mounted) {
        setState(() {
          _latestEpdsAssessment = latest;
          _epdsHistory = history;
        });
      }
    } catch (e) {
      debugPrint('Error loading latest EPDS assessment: $e');
    }
  }

  // Harmonious Pink & Green Palette
  static const Color headerGreen = Color(
    0xFF4A7250,
  ); // Softer, lush botanical green
  static const Color forestGreen = Color(0xFF2C3E2D); // Deep forest green
  static const Color matchaGreen = Color(0xFF638466); // Mid sage / matcha
  static const Color toolkitPink = Color(0xFFEE8E98); // Richer, warm rose pink
  static const Color dustyRose = Color(0xFFCE757C); // Elegant dusty rose
  static const Color coralRose = Color(0xFFDC6A73); // Brand coral rose
  static const Color roseMist = Color(0xFFFDF1F2); // Delicate status card mist
  static const Color petalLinen = Color(0xFFF7EFE8); // Warm nature neutral
  static const Color navBeige = Color(
    0xFFF7EEDB,
  ); // Soft luminous botanical beige highlight
  static const Color pageCanvas = Color(0xFFFAF6EE); // Warm ivory canvas
  static const Color outerCanvas = Color(0xFFECE7DF); // Soft outer canvas

  String _formatRisk(EpdsRiskLevel level, {bool isUrdu = false}) {
    if (isUrdu) {
      switch (level) {
        case EpdsRiskLevel.low:
          return "پرسکون / معمول";
        case EpdsRiskLevel.moderate:
          return "درمیانہ اثر";
        case EpdsRiskLevel.high:
          return "زیادہ اثر";
        case EpdsRiskLevel.critical:
          return "فوری توجہ درکار";
      }
    }
    switch (level) {
      case EpdsRiskLevel.low:
        return "Low";
      case EpdsRiskLevel.moderate:
        return "Moderate";
      case EpdsRiskLevel.high:
        return "High";
      case EpdsRiskLevel.critical:
        return "Critical";
    }
  }

  int? _selectedMoodAssessmentIndex;

  String _getSmileyEmoji(EpdsRiskLevel level) {
    switch (level) {
      case EpdsRiskLevel.low:
        return "😊";
      case EpdsRiskLevel.moderate:
        return "🙂";
      case EpdsRiskLevel.high:
        return "😟";
      case EpdsRiskLevel.critical:
        return "😢";
    }
  }

  String _getMoodLabel(EpdsRiskLevel level, {bool isUrdu = false}) {
    if (isUrdu) {
      switch (level) {
        case EpdsRiskLevel.low:
          return "پرسکون 😊";
        case EpdsRiskLevel.moderate:
          return "متوازن 🙂";
        case EpdsRiskLevel.high:
          return "پریشان 😟";
        case EpdsRiskLevel.critical:
          return "بے چینی / دباؤ 😢";
      }
    }
    switch (level) {
      case EpdsRiskLevel.low:
        return "Calm 😊";
      case EpdsRiskLevel.moderate:
        return "Balanced 🙂";
      case EpdsRiskLevel.high:
        return "Stressed 😟";
      case EpdsRiskLevel.critical:
        return "Overwhelmed 😢";
    }
  }

  String _getRecommendationForRisk(EpdsRiskLevel level, {bool isUrdu = false}) {
    if (isUrdu) {
      switch (level) {
        case EpdsRiskLevel.low:
          return "آپ کا اسکور بتاتا ہے کہ آپ جذباتی طور پر پرسکون ہیں۔ روزانہ اپنے لیے چند لمحات ضرور نکالیں۔";
        case EpdsRiskLevel.moderate:
          return "ہماری تجویز ہے کہ ٹول کٹ میں سے کوئی آسان اور پرسکون کرنے والی سرگرمی آزمائیں۔";
        case EpdsRiskLevel.high:
          return "آپ پر تھوڑا سا دباؤ محسوس ہو رہا ہے۔ آرام کے لیے وقت نکالیں اور اپنے پیاروں سے بات کریں۔";
        case EpdsRiskLevel.critical:
          return "ہم مشورہ دیتے ہیں کہ اپنے ڈاکٹر یا کسی قریبی معتمد شخص سے بات کریں، یا ہیلپ لائن سے رابطہ کریں۔";
      }
    }
    switch (level) {
      case EpdsRiskLevel.low:
        return "Your score indicates low emotional distress. Keep up with your gentle daily self-care habits.";
      case EpdsRiskLevel.moderate:
        return "Based on your score, we recommend a calming activity from your toolkit.";
      case EpdsRiskLevel.high:
        return "Your score indicates elevated emotional strain. Consider taking time for guided rest and sharing how you feel.";
      case EpdsRiskLevel.critical:
        return "Based on your score, we recommend speaking with your healthcare provider or reaching out to a support contact.";
    }
  }

  String _formatWeekday(DateTime dt, {bool isUrdu = false}) {
    if (isUrdu) {
      const urduDays = [
        "پیر",
        "منگل",
        "بدھ",
        "جمعرات",
        "جمعہ",
        "ہفتہ",
        "اتوار",
      ];
      return urduDays[dt.weekday - 1];
    }
    const days = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"];
    return days[dt.weekday - 1];
  }

  String _formatShortDate(DateTime dt, {bool isUrdu = false}) {
    if (isUrdu) {
      const urduMonths = [
        "جنوری",
        "فروری",
        "مارچ",
        "اپریل",
        "مئی",
        "جون",
        "جولائی",
        "اگست",
        "ستمبر",
        "اکتوبر",
        "نومبر",
        "دسمبر",
      ];
      return "${dt.day} ${urduMonths[dt.month - 1]}";
    }
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${months[dt.month - 1]} ${dt.day}";
  }

  void _showMoodAssessmentStatsModal(EpdsAssessment assessment) {
    final isUrdu = AppLanguageService.instance.isUrdu;
    final emoji = _getSmileyEmoji(assessment.riskLevel);
    final status = _formatRisk(assessment.riskLevel, isUrdu: isUrdu);
    final recommendation = _getRecommendationForRisk(
      assessment.riskLevel,
      isUrdu: isUrdu,
    );
    final dayName = _formatWeekday(assessment.completedAt, isUrdu: isUrdu);
    final formattedDate = _formatShortDate(
      assessment.completedAt,
      isUrdu: isUrdu,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            decoration: const BoxDecoration(
              color: pageCanvas,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle in soft nature beige
                Center(
                  child: Container(
                    width: 40,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD6CFC4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Header: Icon + Day Title + Subtitle
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: coralRose.withValues(alpha: 0.14),
                        border: Border.all(
                          color: coralRose.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              dayName,
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: forestGreen,
                                      height: 1.4,
                                    )
                                  : GoogleFonts.cormorantGaramond(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: forestGreen,
                                    ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "• $formattedDate",
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF7A827B),
                                    )
                                  : GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF7A827B),
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isUrdu
                              ? "موڈ تجزیہ کے نتائج"
                              : "Mood Analysis Result",
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF7A827B),
                                  height: 1.3,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF7A827B),
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Elevated Card in App Colors: Forest Green
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: forestGreen,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: forestGreen.withValues(alpha: 0.25),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Column 1: EPDS Score
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUrdu ? "ای پی ڈی ایس اسکور" : "EPDS Score",
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFD6E6D8),
                                      height: 1.3,
                                    )
                                  : GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFD6E6D8),
                                    ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${assessment.totalScore}",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 44,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      // Column 2: Status
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isUrdu ? "حالت" : "Status",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFD6E6D8),
                                        height: 1.3,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFD6E6D8),
                                      ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "$status $emoji",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFFFDECEE),
                                        height: 1.3,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFFFDECEE),
                                        height: 1.0,
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Recommendation text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    recommendation,
                    textAlign: TextAlign.center,
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 12,
                            color: forestGreen,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: forestGreen,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showNotAssessedModal() {
    final isUrdu = AppLanguageService.instance.isUrdu;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: const BoxDecoration(
              color: pageCanvas,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6CFC4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isUrdu
                      ? "ابھی تک کوئی جائزہ مکمل نہیں ہوا"
                      : "No EPDS Assessment Yet",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: forestGreen,
                          height: 1.4,
                        )
                      : GoogleFonts.cormorantGaramond(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: forestGreen,
                        ),
                ),
                const SizedBox(height: 8),
                Text(
                  isUrdu
                      ? "اپنے موڈ اور جذباتی صحت کو ٹریک کرنے کے لیے ای پی ڈی ایس اسکریننگ مکمل کریں۔"
                      : "Complete your EPDS screening to track your mood and emotional wellbeing trends.",
                  textAlign: TextAlign.center,
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 11.5,
                          color: const Color(0xFF6B726E),
                          height: 1.4,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: const Color(0xFF6B726E),
                          height: 1.4,
                        ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _navigateTo(const EpdsQuizScreen());
                  },
                  icon: const Icon(Icons.psychology_alt_rounded, size: 18),
                  label: Text(
                    isUrdu ? "جائزہ شروع کریں" : "Take EPDS Screening",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          )
                        : null,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: forestGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAssessmentOptionsModal() {
    final isUrdu = AppLanguageService.instance.isUrdu;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
            decoration: const BoxDecoration(
              color: pageCanvas,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6CFC4),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  isUrdu ? "ای پی ڈی ایس جائزہ" : "EPDS Assessment",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: forestGreen,
                          height: 1.4,
                        )
                      : GoogleFonts.cormorantGaramond(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: forestGreen,
                        ),
                ),
                const SizedBox(height: 6),
                Text(
                  isUrdu
                      ? "نیا 10 سوالات کا جائزہ لیں یا اپنے حالیہ طبی نتائج دیکھیں۔"
                      : "Take a new 10-question check-in or view your latest clinical results.",
                  textAlign: TextAlign.center,
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 11,
                          color: const Color(0xFF6B726E),
                          height: 1.4,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: const Color(0xFF6B726E),
                        ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _navigateTo(const EpdsQuizScreen());
                    },
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      size: 18,
                    ),
                    label: Text(
                      isUrdu ? "نیا جائزہ شروع کریں" : "Take New Assessment",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            )
                          : null,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: forestGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      if (_latestEpdsAssessment != null) {
                        _navigateTo(
                          EpdsResultScreen(
                            assessment: _latestEpdsAssessment,
                            totalScore: _latestEpdsAssessment!.totalScore,
                            anxietyScore: 0,
                            q10Score: _latestEpdsAssessment!.item10Score,
                          ),
                        );
                      }
                    },
                    icon: const Icon(
                      Icons.insights_rounded,
                      size: 18,
                      color: forestGreen,
                    ),
                    label: Text(
                      isUrdu
                          ? "حالیہ نتیجہ دیکھیں (${_latestEpdsAssessment?.totalScore ?? 0}/30)"
                          : "View Latest Result (${_latestEpdsAssessment?.totalScore ?? 0}/30)",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: forestGreen,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              color: forestGreen,
                            ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: forestGreen, width: 1.2),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _navigateTo(Widget screen, {int? highlightIndex}) async {
    if (highlightIndex != null) {
      setState(() {
        _activeNavIndex = highlightIndex;
      });
      await Future.delayed(const Duration(milliseconds: 180));
    }
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => screen));
    // When returning back to Home Dashboard, refresh EPDS status, medication, baby vitals, and highlight Home tab
    if (mounted) {
      _loadLatestEpds();
      _loadUpcomingMedication();
      _loadBabyVitals();
      setState(() {
        _activeNavIndex = 0;
      });
    }
  }

  Future<void> _onBottomNavTap(int index) async {
    if (index == 0) {
      setState(() {
        _activeNavIndex = 0;
      });
      _loadUpcomingMedication();
      _loadBabyVitals();
      return;
    }

    if (index == 4) {
      // "More" tab -> trigger highlight & open bottom sheet
      setState(() {
        _activeNavIndex = 4;
      });
      _showMoreBottomSheet();
      return;
    }

    // 1. First highlight the icon in beige
    setState(() {
      _activeNavIndex = index;
    });

    // 2. Brief pause so the user perceives the beige highlight before transition
    await Future.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;

    // 3. Navigate to the related screen
    Widget? targetScreen;
    switch (index) {
      case 1:
        targetScreen = const CompanionScreen();
        break;
      case 2:
        targetScreen = const CommunityScreen();
        break;
      case 3:
        targetScreen = const ActivitiesScreen();
        break;
    }

    if (targetScreen != null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => targetScreen!));
      // 4. Whenever the user clicks back, highlight the Home tab in the menu and refresh
      if (mounted) {
        _loadLatestEpds();
        _loadUpcomingMedication();
        _loadBabyVitals();
        setState(() {
          _activeNavIndex = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;
        return Scaffold(
          backgroundColor: outerCanvas,
          body: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 430, maxHeight: 932),
              width: double.infinity,
              height: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: pageCanvas,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // --- SCROLLABLE MAIN CONTENT ---
                  SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- TOP LUSH BOTANICAL MATCHA GREEN HEADER ---
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                          decoration: const BoxDecoration(
                            color: headerGreen,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(32),
                            ),
                          ),
                          child: SafeArea(
                            bottom: false,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top Bar: Brand Title (left), Actions (right)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Brand Title
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          "Nurture AI",
                                          style: GoogleFonts.cormorantGaramond(
                                            fontSize: 25,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        const Text(
                                          "🌿",
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      ],
                                    ),

                                    // Top Right Actions: Emergency SOS & Profile
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Bilingual Language Toggle Pill (EN / اردو)
                                        const LanguageTogglePill(
                                          isDarkHeader: true,
                                        ),
                                        const SizedBox(width: 8),

                                        // 1-Tap Emergency SOS Quick Action Pill
                                        GestureDetector(
                                          onTap: () =>
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      const SosEmergencyScreen(),
                                                ),
                                              ),
                                          behavior: HitTestBehavior.opaque,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 7,
                                            ),
                                            decoration: BoxDecoration(
                                              color: coralRose,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: coralRose.withValues(
                                                    alpha: 0.4,
                                                  ),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.emergency_rounded,
                                                  color: Colors.white,
                                                  size: 15,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  context.tr('sos_button'),
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: Colors.white,
                                                        letterSpacing: 0.4,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),

                                        // Profile Icon Button
                                        GestureDetector(
                                          onTap: () => _navigateTo(
                                            const ProfileScreen(),
                                          ),
                                          behavior: HitTestBehavior.opaque,
                                          child: Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF3B6040),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: const Color(0xFF5E8B65),
                                                width: 1.2,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.person_rounded,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 22),

                                // Greeting with Soft Petal Pink Highlight
                                Row(
                                  children: [
                                    Text(
                                      context.tr('greeting_subtitle'),
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFFFDECEE),
                                              height: 1.5,
                                            )
                                          : GoogleFonts.plusJakartaSans(
                                              fontSize: 13.5,
                                              fontStyle: FontStyle.italic,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFFFDECEE),
                                            ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Text(
                                      "🌸",
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  context.tr('greeting_title'),
                                  style: isUrdu
                                      ? GoogleFonts.notoNastaliqUrdu(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          height: 1.5,
                                          color: Colors.white,
                                        )
                                      : GoogleFonts.cormorantGaramond(
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                          height: 1.15,
                                          color: Colors.white,
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // --- BODY CONTENT ON WARM CANVAS ---
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // --- HERO STATUS CARD (Soft Rose Mist with Coral Rose Badge) ---
                              GestureDetector(
                                onTap: () {
                                  if (_latestEpdsAssessment != null) {
                                    _showAssessmentOptionsModal();
                                  } else {
                                    _navigateTo(const EpdsQuizScreen());
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 18,
                                  ),
                                  decoration: BoxDecoration(
                                    color: roseMist,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: const Color(0xFFF5D6D9),
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: coralRose.withValues(
                                          alpha: 0.06,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isUrdu
                                                  ? "موجودہ جذباتی کیفیت"
                                                  : "Current EPDS Status",
                                              style: isUrdu
                                                  ? GoogleFonts.notoNastaliqUrdu(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFF8A6E72,
                                                      ),
                                                      height: 1.4,
                                                    )
                                                  : GoogleFonts.plusJakartaSans(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFF8A6E72,
                                                      ),
                                                    ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _latestEpdsAssessment == null
                                                  ? (isUrdu
                                                        ? "ابھی جائزہ نہیں لیا گیا"
                                                        : "Not Assessed")
                                                  : _formatRisk(
                                                      _latestEpdsAssessment!
                                                          .riskLevel,
                                                      isUrdu: isUrdu,
                                                    ),
                                              style: isUrdu
                                                  ? GoogleFonts.notoNastaliqUrdu(
                                                      fontSize: 16.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: forestGreen,
                                                      height: 1.4,
                                                    )
                                                  : GoogleFonts.plusJakartaSans(
                                                      fontSize: 21,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: forestGreen,
                                                    ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              _latestEpdsAssessment == null
                                                  ? (isUrdu
                                                        ? "اپنا 10 سوالات کا دوستانہ جائزہ لیں"
                                                        : "Tap to take your 10-question check")
                                                  : (isUrdu
                                                        ? "اسکور: ${_latestEpdsAssessment!.totalScore} / 30"
                                                        : "Score: ${_latestEpdsAssessment!.totalScore} / 30"),
                                              style: isUrdu
                                                  ? GoogleFonts.notoNastaliqUrdu(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFF5D665E,
                                                      ),
                                                      height: 1.4,
                                                    )
                                                  : GoogleFonts.plusJakartaSans(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFF5D665E,
                                                      ),
                                                    ),
                                            ),
                                            const SizedBox(height: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 9,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: coralRose.withValues(
                                                    alpha: 0.35,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons
                                                        .notifications_active_rounded,
                                                    color: coralRose,
                                                    size: 13,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    _latestEpdsAssessment ==
                                                            null
                                                        ? (isUrdu
                                                              ? "ابتدائی جائزہ دستیاب ہے"
                                                              : "Initial Check Available")
                                                        : (isUrdu
                                                              ? "جائزہ دستیاب ہے"
                                                              : "Assessment Available"),
                                                    style: isUrdu
                                                        ? GoogleFonts.notoNastaliqUrdu(
                                                            fontSize: 9.5,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: coralRose,
                                                            height: 1.3,
                                                          )
                                                        : GoogleFonts.plusJakartaSans(
                                                            fontSize: 11,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: coralRose,
                                                          ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: coralRose.withValues(
                                              alpha: 0.3,
                                            ),
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: coralRose.withValues(
                                                alpha: 0.12,
                                              ),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          _latestEpdsAssessment == null
                                              ? Icons.arrow_forward_rounded
                                              : Icons.check_rounded,
                                          color: coralRose,
                                          size: 26,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // --- 2-COLUMN MASONRY / GRID LAYOUT ---
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // === LEFT COLUMN ===
                                  Expanded(
                                    child: Column(
                                      children: [
                                        // 1. Next Medication Card (Deep Forest Pine)
                                        _buildNextMedicationCard(isUrdu),
                                        const SizedBox(height: 14),

                                        // 2. Today's Toolkit Card (Rich Rose Pink)
                                        _buildTodaysToolkitCard(isUrdu),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // === RIGHT COLUMN ===
                                  Expanded(
                                    child: Column(
                                      children: [
                                        // 1. My Progress Card (Matcha Sage Green)
                                        _buildMyProgressCard(isUrdu),
                                        const SizedBox(height: 14),

                                        // 2. Baby's Vitals Card (Warm Petal Linen)
                                        _buildBabysVitalsCard(isUrdu),
                                        const SizedBox(height: 14),

                                        // 3. Export Data Card (Dusty Rose Bloom)
                                        _buildExportDataCard(isUrdu),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),

                              // --- MOOD ANALYSIS CARD ---
                              _buildMoodAnalysisCard(isUrdu),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // --- 5-TAB FLOATING BOTTOM NAVIGATION BAR ---
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: headerGreen,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: headerGreen.withValues(alpha: 0.38),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildNavTab(
                            index: 0,
                            icon: Icons.home_rounded,
                            label: context.tr('nav_home'),
                            isUrdu: isUrdu,
                          ),
                          _buildNavTab(
                            index: 1,
                            icon: Icons.psychology_rounded,
                            label: isUrdu ? "ساتھی" : "Companion",
                            isUrdu: isUrdu,
                          ),
                          _buildNavTab(
                            index: 2,
                            icon: Icons.groups_rounded,
                            label: context.tr('nav_community'),
                            isUrdu: isUrdu,
                          ),
                          _buildNavTab(
                            index: 3,
                            icon: Icons.spa_rounded,
                            label: context.tr('nav_toolkit'),
                            isUrdu: isUrdu,
                          ),
                          _buildNavTab(
                            index: 4,
                            icon: Icons.grid_view_rounded,
                            label: isUrdu ? "مزید" : "More",
                            isUrdu: isUrdu,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- CARD 1: NEXT MEDICATION (Deep Forest Pine Green) ---
  Widget _buildNextMedicationCard([bool isUrdu = false]) {
    final hasMed = _upcomingMedicine != null;
    final medName = hasMed
        ? _upcomingMedicine!.name
        : (isUrdu ? "کوئی دوائی شامل نہیں" : "No Medication Added");
    final rawMedTime = hasMed ? _upcomingMedicineTime : "--:--";
    final medTime = isUrdu
        ? rawMedTime.replaceAll("AM", "صبح").replaceAll("PM", "شام")
        : rawMedTime;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: forestGreen,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: forestGreen.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  _isUpcomingForTomorrow
                      ? (isUrdu ? "اگلی خوراک (کل)" : "Next Dose (Tomorrow)")
                      : (isUrdu ? "اگلی دوائی" : "Next Medication"),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFBAC8BC),
                          height: 1.4,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFBAC8BC),
                        ),
                ),
              ),
              const SizedBox(width: 4),
              const Text("💊", style: TextStyle(fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  medTime,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            medName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: isUrdu
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFD3E0D5),
                    height: 1.3,
                  )
                : GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFD3E0D5),
                  ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () async {
              if (!hasMed) {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const BabyGrowthScreen(
                      initialSegment: TrackingSegment.routine,
                    ),
                  ),
                );
                _loadUpcomingMedication();
                return;
              }

              if (_isUpcomingForTomorrow) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    width: 340,
                    backgroundColor: forestGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    content: Text(
                      isUrdu
                          ? "آج کی تمام دوائیاں مکمل ہو چکی ہیں! 🌸"
                          : "All scheduled medications for today are already taken! 🌸",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              color: Colors.white,
                              fontSize: 12,
                            )
                          : GoogleFonts.plusJakartaSans(color: Colors.white),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
                return;
              }

              final med = _upcomingMedicine!;
              final timeToMark = _upcomingMedicineTime;

              try {
                final now = DateTime.now();
                final todayStr =
                    "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
                await MedicineService.instance.markDoseTaken(
                  medicineId: med.medicineId,
                  medicineName: med.name,
                  dateStr: todayStr,
                  timeStr: timeToMark,
                  isTaken: true,
                );
              } catch (_) {}

              await _loadUpcomingMedication();

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    width: 340,
                    backgroundColor: coralRose,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    content: Text(
                      isUrdu
                          ? "${med.name} لے لی گئی ہے! 🌸"
                          : "${med.name} marked as taken! 🌸",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              color: Colors.white,
                              fontSize: 12,
                            )
                          : GoogleFonts.plusJakartaSans(color: Colors.white),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration: BoxDecoration(
                color: !hasMed
                    ? coralRose.withValues(alpha: 0.85)
                    : (_isUpcomingForTomorrow
                          ? const Color(0xFF3E6F47)
                          : coralRose),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: !hasMed
                      ? coralRose
                      : (_isUpcomingForTomorrow
                            ? const Color(0xFF67A972)
                            : coralRose),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    !hasMed
                        ? Icons.add_rounded
                        : (_isUpcomingForTomorrow
                              ? Icons.check_circle_rounded
                              : Icons.check_rounded),
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    !hasMed
                        ? (isUrdu ? "دوائی شامل کریں" : "Add Medication")
                        : (_isUpcomingForTomorrow
                              ? (isUrdu ? "آج مکمل ہو گئی" : "All Done Today")
                              : (isUrdu ? "لے لی ہے ✓" : "Mark as Taken")),
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- CARD 2: TODAY'S TOOLKIT (Richer, Vibrant Warm Rose Pink) ---
  Widget _buildTodaysToolkitCard([bool isUrdu = false]) {
    return GestureDetector(
      onTap: () => _navigateTo(const ActivitiesScreen(), highlightIndex: 5),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: toolkitPink,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE57E88), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: toolkitPink.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isUrdu ? "آج کی\nٹول کٹ" : "Today's\nToolkit",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                          color: forestGreen,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          color: forestGreen,
                        ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.self_improvement_rounded,
                    color: forestGreen,
                    size: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isUrdu
                  ? "آپ کے حالیہ جائزے کے مطابق:"
                  : "Based on your recent check-in:",
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF5E393E),
                      height: 1.3,
                    )
                  : GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF5E393E),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              _topRecommendedActivity != null
                  ? (_topRecommendedActivity!.activity.localizedTitle(isUrdu))
                  : (isUrdu
                      ? "5 منٹ کی پرسکون سانس کی مشق آزمائیں۔"
                      : "Try a 5-minute breathing exercise."),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: forestGreen,
                      height: 1.4,
                    )
                  : GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: forestGreen,
                    ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () async {
                final nextDone = !_isToolkitDone;
                setState(() {
                  _isToolkitDone = nextDone;
                });
                final activeRec = _topRecommendedActivity;
                if (nextDone && activeRec != null) {
                  try {
                    final now = DateTime.now();
                    await LocalActivityRepository().recordCompletion(
                      ActivityCompletion(
                        completionId: 'comp_${now.millisecondsSinceEpoch}',
                        activityId: activeRec.activity.id,
                        startedAt: now,
                        completedAt: now,
                        durationSeconds: activeRec.activity.estimatedMinutes * 60,
                        feedback: 'yes',
                        createdAt: now,
                      ),
                    );
                  } catch (_) {}
                }
                if (!context.mounted) return;
                final doneLabel = activeRec != null
                    ? activeRec.activity.localizedTitle(isUrdu)
                    : (isUrdu ? "پرسکون سانس کی مشق" : "Mindful breathing");
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    width: 340,
                    backgroundColor: forestGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    content: Text(
                      nextDone
                          ? (isUrdu
                                ? "$doneLabel مکمل! 🌸"
                                : "$doneLabel completed! 🌸")
                          : (isUrdu
                                ? "سرگرمی منسوخ کر دی گئی۔"
                                : "Activity marked as uncompleted."),
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              color: Colors.white,
                              fontSize: 12,
                            )
                          : GoogleFonts.plusJakartaSans(color: Colors.white),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  color: _isToolkitDone ? forestGreen : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isToolkitDone
                        ? forestGreen
                        : const Color(0xFFE27B86),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isToolkitDone
                          ? Icons.check_circle_rounded
                          : Icons.check_rounded,
                      color: _isToolkitDone ? Colors.white : forestGreen,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _isToolkitDone
                          ? (isUrdu ? "مکمل ہو گیا" : "Done")
                          : (isUrdu ? "مکمل نشان زد کریں" : "Mark as Done"),
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _isToolkitDone
                                  ? Colors.white
                                  : forestGreen,
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _isToolkitDone
                                  ? Colors.white
                                  : forestGreen,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CARD 3: MY PROGRESS (Matcha Sage Green) ---
  Widget _buildMyProgressCard([bool isUrdu = false]) {
    final String trendText;
    final IconData trendIcon;
    final List<int> scores = _epdsHistory.map((a) => a.totalScore).toList();

    if (_epdsHistory.isEmpty) {
      trendText = isUrdu ? "ریکارڈ موجود نہیں" : "Not Assessed";
      trendIcon = Icons.schedule_rounded;
    } else if (_epdsHistory.length == 1) {
      final a = _epdsHistory.first;
      trendText = isUrdu
          ? "ابتدائی: ${a.totalScore}/30 • ${_formatRisk(a.riskLevel, isUrdu: true)}"
          : "Initial: ${a.totalScore}/30 • ${_formatRisk(a.riskLevel)}";
      trendIcon = Icons.insights_rounded;
    } else {
      final latest = _epdsHistory[0].totalScore;
      final prev = _epdsHistory[1].totalScore;
      if (latest < prev) {
        trendText = isUrdu
            ? "بہتری (-${prev - latest})"
            : "Improving (-${prev - latest})";
        trendIcon = Icons.trending_down_rounded;
      } else if (latest == prev) {
        trendText = isUrdu ? "مستحکم ($latest/30)" : "Steady ($latest/30)";
        trendIcon = Icons.trending_flat_rounded;
      } else {
        trendText = isUrdu
            ? "پہلے سے زیادہ (+${latest - prev})"
            : "Elevated (+${latest - prev})";
        trendIcon = Icons.trending_up_rounded;
      }
    }

    return GestureDetector(
      onTap: () =>
          _navigateTo(const ProgressDashboardScreen(), highlightIndex: 4),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: matchaGreen,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: matchaGreen.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUrdu ? "میری پیش رفت" : "My Progress",
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.4,
                    )
                  : GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
            ),
            const SizedBox(height: 2),
            Text(
              _epdsHistory.isNotEmpty
                  ? (isUrdu
                        ? "ای پی ڈی ایس: ${_epdsHistory.first.totalScore}/30 • ${_formatRisk(_epdsHistory.first.riskLevel, isUrdu: true)}"
                        : "EPDS: ${_epdsHistory.first.totalScore}/30 • ${_formatRisk(_epdsHistory.first.riskLevel)}")
                  : (isUrdu ? "جذباتی اسکور کا تسلسل" : "EPDS Score Trend"),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 9.5,
                      color: const Color(0xFFD6E6D8),
                      height: 1.3,
                    )
                  : GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      color: const Color(0xFFD6E6D8),
                    ),
            ),
            const SizedBox(height: 12),

            // Mini line chart with animated transition
            SizedBox(
              height: 48,
              width: double.infinity,
              child: TweenAnimationBuilder<double>(
                key: ValueKey(
                  'mini_chart_${scores.length}_${scores.isNotEmpty ? scores.first : 0}',
                ),
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeInOutCubic,
                builder: (context, progress, child) {
                  return CustomPaint(
                    painter: _ProgressMiniChartPainter(
                      scores: scores,
                      progress: progress,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Icon(trendIcon, color: const Color(0xFFFDECEE), size: 15),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    trendText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFDECEE),
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFDECEE),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- CARD 4: BABY'S VITALS (Warm Petal Linen) ---
  Widget _buildBabysVitalsCard([bool isUrdu = false]) {
    final rec = _latestGrowthRecord;
    final feed = _latestFeedingSession;

    // 1. Feeding time description
    String feedingText = isUrdu
        ? "خوراک: آج کوئی ریکارڈ نہیں"
        : "Feeding: Not logged today";
    if (feed != null) {
      final diff = DateTime.now().difference(feed.startTime);
      final feedTime = isUrdu
          ? (diff.inMinutes < 60
                ? "${diff.inMinutes} منٹ پہلے"
                : (diff.inHours < 24
                      ? "${diff.inHours} گھنٹے پہلے"
                      : "${diff.inDays} دن پہلے"))
          : (diff.inMinutes < 60
                ? "${diff.inMinutes}m ago"
                : (diff.inHours < 24
                      ? "${diff.inHours}h ago"
                      : "${diff.inDays}d ago"));
      final bottleExtra =
          feed.type == FeedingType.bottle && feed.bottleAmountMl != null
          ? (isUrdu
                ? " (${feed.bottleAmountMl!.toInt()} ملی لیٹر)"
                : " (${feed.bottleAmountMl!.toInt()} ml)")
          : "";
      feedingText = isUrdu
          ? "خوراک: $feedTime$bottleExtra"
          : "Feeding: $feedTime$bottleExtra";
    }

    // 2. Growth / Milestone description
    final weightStr = rec != null
        ? (isUrdu
              ? "${rec.weightKg.toStringAsFixed(1)} کلو"
              : "${rec.weightKg.toStringAsFixed(1)} kg")
        : (isUrdu ? "ابھی درج نہیں" : "Not logged yet");
    final lengthStr = rec != null && rec.lengthCm > 0
        ? (isUrdu
              ? " • ${rec.lengthCm.toStringAsFixed(0)} سینٹی میٹر"
              : " • ${rec.lengthCm.toStringAsFixed(0)} cm")
        : "";
    final percentileStr = rec != null && rec.weightPercentile > 0
        ? (isUrdu
              ? " (${rec.weightPercentile}واں پرسنٹائل)"
              : " (${rec.weightPercentile}th)")
        : "";
    final milestoneText = rec != null
        ? (isUrdu
              ? "مراحل: مہینہ ${rec.month}"
              : "Milestones: Month ${rec.month}")
        : (isUrdu
              ? "مراحل: اندراج کے لیے ٹیپ کریں"
              : "Milestones: Tap to track");

    return GestureDetector(
      onTap: () => _navigateTo(
        const BabyGrowthScreen(initialSegment: TrackingSegment.infant),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: petalLinen,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFEADFD4), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: forestGreen.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isUrdu ? "بے بی کی صحت" : "Baby's Vitals",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: forestGreen,
                          height: 1.4,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: forestGreen,
                        ),
                ),
                const Icon(
                  Icons.child_care_rounded,
                  color: coralRose,
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.monitor_weight_outlined,
                  color: coralRose,
                  size: 13,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isUrdu
                        ? "وزن: $weightStr$lengthStr$percentileStr"
                        : "Weight: $weightStr$lengthStr$percentileStr",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: forestGreen,
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: forestGreen,
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  color: matchaGreen,
                  size: 13,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    feedingText,
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: forestGreen,
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: forestGreen,
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.flag_outlined, color: dustyRose, size: 13),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    milestoneText,
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: forestGreen,
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: forestGreen,
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showExportDataModal() {
    final isUrdu = AppLanguageService.instance.isUrdu;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
            decoration: const BoxDecoration(
              color: pageCanvas,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2D6C6),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: coralRose.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.ios_share_rounded,
                        color: coralRose,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isUrdu
                                ? "طبی ڈیٹا برآمد کریں"
                                : "Export Clinical Data",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: forestGreen,
                                    height: 1.4,
                                  )
                                : GoogleFonts.cormorantGaramond(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: forestGreen,
                                  ),
                          ),
                          Text(
                            isUrdu
                                ? "اپنی پیش رفت رپورٹ اپنے ڈاکٹر یا معالج سے شیئر کریں"
                                : "Share your progress with your doctor or OB/GYN",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 10.5,
                                    color: const Color(0xFF7A827B),
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: const Color(0xFF7A827B),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildExportOptionTile(
                  icon: Icons.picture_as_pdf_rounded,
                  color: coralRose,
                  title: isUrdu
                      ? "پی ڈی ایف ہیلتھ رپورٹ ڈاؤن لوڈ کریں"
                      : "Download PDF Health Summary",
                  subtitle: isUrdu
                      ? "اس میں ای پی ڈی ایس اسکور اور دوائیوں کا ریکارڈ شامل ہے"
                      : "Includes EPDS score trends & medication log",
                  isUrdu: isUrdu,
                  onTap: () async {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        width: 340,
                        backgroundColor: forestGreen,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        content: Row(
                          children: [
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isUrdu
                                    ? "پرنٹ کے لیے تیار رپورٹ تیار کی جا رہی ہے..."
                                    : "Generating printable A4 Health Summary...",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        color: Colors.white,
                                        fontSize: 11,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        color: Colors.white,
                                        fontSize: 13,
                                      ),
                              ),
                            ),
                          ],
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                    try {
                      await ProgressPdfService.instance
                          .exportFullClinicalSummary(context);
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            width: 340,
                            backgroundColor: coralRose,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            content: Text(
                              isUrdu
                                  ? "پی ڈی ایف کھولنے میں مسئلہ: $e"
                                  : "Error opening PDF: $e",
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      color: Colors.white,
                                      fontSize: 11,
                                    )
                                  : GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                    ),
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExportOptionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isUrdu = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEE8DF), width: 1),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: forestGreen,
                  height: 1.4,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: forestGreen,
                ),
        ),
        subtitle: Text(
          subtitle,
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 10,
                  color: const Color(0xFF707A72),
                  height: 1.3,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: const Color(0xFF707A72),
                ),
        ),
        trailing: Icon(
          isUrdu
              ? Icons.arrow_back_ios_rounded
              : Icons.arrow_forward_ios_rounded,
          size: 13,
          color: const Color(0xFFC0C7C1),
        ),
      ),
    );
  }

  // --- CARD 5: EXPORT DATA (Dusty Rose Bloom) ---
  Widget _buildExportDataCard([bool isUrdu = false]) {
    return GestureDetector(
      onTap: _showExportDataModal,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: dustyRose,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: dustyRose.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isUrdu ? "ڈیٹا برآمد کریں" : "Export Data",
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.4,
                    )
                  : GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
            ),
            const SizedBox(height: 4),
            Text(
              isUrdu
                  ? "اپنی پیش رفت رپورٹ ڈاکٹر سے شیئر کریں"
                  : "Share your progress with your doctor",
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 9.5,
                      color: const Color(0xFFFDECEE),
                      height: 1.4,
                    )
                  : GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      color: const Color(0xFFFDECEE),
                    ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.ios_share_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- MOOD ANALYSIS CARD ---
  Widget _buildMoodAnalysisCard([bool isUrdu = false]) {
    // Chronological order: oldest to newest for graphing left to right
    final chartAssessments = _epdsHistory.length > 7
        ? _epdsHistory.sublist(0, 7).reversed.toList()
        : _epdsHistory.reversed.toList();

    final EpdsAssessment? latestAssessment = _epdsHistory.isNotEmpty
        ? _epdsHistory.first
        : null;

    final String moodBadgeText = latestAssessment != null
        ? _getMoodLabel(latestAssessment.riskLevel, isUrdu: isUrdu)
        : (isUrdu ? "ابھی جائزہ نہیں" : "Not Assessed");

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2E6E8), width: 1),
        boxShadow: [
          BoxShadow(
            color: coralRose.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUrdu ? "موڈ کا تجزیہ" : "Mood Analysis",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: forestGreen,
                        height: 1.4,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: forestGreen,
                      ),
              ),
              GestureDetector(
                onTap: () {
                  if (latestAssessment != null) {
                    _showMoodAssessmentStatsModal(latestAssessment);
                  } else {
                    _showNotAssessedModal();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: roseMist,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: coralRose.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.spa_rounded, color: coralRose, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        moodBadgeText,
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: coralRose,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: coralRose,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                latestAssessment != null
                    ? (isUrdu
                          ? "ای پی ڈی ایس: ${latestAssessment.totalScore}/30 • ${_formatRisk(latestAssessment.riskLevel, isUrdu: true)}"
                          : "EPDS: ${latestAssessment.totalScore}/30 • ${_formatRisk(latestAssessment.riskLevel)}")
                    : (isUrdu
                          ? "ہفتہ وار جذباتی رجحان"
                          : "EPDS Screening Trend"),
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B726E),
                        height: 1.3,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B726E),
                      ),
              ),
              Text(
                isUrdu ? "درجہ بندی: 0–30" : "Range: 0–30",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF8F9990),
                        height: 1.3,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF8F9990),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Interactive & Animated Coral Rose Curve Graph
          LayoutBuilder(
            builder: (context, constraints) {
              final chartWidth = constraints.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  if (chartAssessments.isEmpty) {
                    _showNotAssessedModal();
                    return;
                  }
                  if (chartAssessments.length == 1) {
                    setState(() {
                      _selectedMoodAssessmentIndex = 0;
                    });
                    _showMoodAssessmentStatsModal(chartAssessments.first);
                    return;
                  }
                  // Map X to nearest assessment
                  const double leftMargin = 32.0;
                  final double rightMargin = chartWidth - 12.0;
                  final double step =
                      (rightMargin - leftMargin) /
                      (chartAssessments.length - 1);
                  final double x = details.localPosition.dx.clamp(
                    leftMargin,
                    rightMargin,
                  );
                  final int idx = ((x - leftMargin) / step).round().clamp(
                    0,
                    chartAssessments.length - 1,
                  );
                  setState(() {
                    _selectedMoodAssessmentIndex = idx;
                  });
                  _showMoodAssessmentStatsModal(chartAssessments[idx]);
                },
                child: SizedBox(
                  height: 125,
                  width: double.infinity,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(
                      'mood_spline_${chartAssessments.length}_${latestAssessment?.totalScore ?? 0}_${latestAssessment?.assessmentId ?? ""}',
                    ),
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeInOutCubic,
                    builder: (context, progress, child) {
                      return CustomPaint(
                        painter: _MoodAnalysisSplinePainter(
                          assessments: chartAssessments,
                          progress: progress,
                          selectedIndex: _selectedMoodAssessmentIndex,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          // Date / Weekday labels below graph (tapping selects & opens modal)
          if (chartAssessments.isEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children:
                  (isUrdu
                          ? const [
                              "پیر",
                              "منگل",
                              "بدھ",
                              "جمعرات",
                              "جمعہ",
                              "ہفتہ",
                              "اتوار",
                            ]
                          : const [
                              "MON",
                              "TUE",
                              "WED",
                              "THU",
                              "FRI",
                              "SAT",
                              "SUN",
                            ])
                      .map((d) {
                        return Text(
                          d,
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFB5BFB6),
                                  height: 1.2,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                  color: const Color(0xFFB5BFB6),
                                ),
                        );
                      })
                      .toList(),
            )
          else if (chartAssessments.length == 1)
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedMoodAssessmentIndex = 0;
                  });
                  _showMoodAssessmentStatsModal(chartAssessments.first);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAF6EE),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFEADFD4)),
                  ),
                  child: Text(
                    "${_formatWeekday(chartAssessments.first.completedAt, isUrdu: isUrdu)} • ${_formatShortDate(chartAssessments.first.completedAt, isUrdu: isUrdu)}",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: forestGreen,
                            height: 1.2,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: forestGreen,
                          ),
                  ),
                ),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(chartAssessments.length, (i) {
                final isSel = _selectedMoodAssessmentIndex == i;
                final a = chartAssessments[i];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedMoodAssessmentIndex = i;
                    });
                    _showMoodAssessmentStatsModal(a);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 2,
                    ),
                    child: Text(
                      _formatWeekday(a.completedAt, isUrdu: isUrdu),
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 9,
                              fontWeight: isSel
                                  ? FontWeight.w900
                                  : FontWeight.w700,
                              color: isSel
                                  ? forestGreen
                                  : const Color(0xFF8F9990),
                              height: 1.2,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: isSel
                                  ? FontWeight.w900
                                  : FontWeight.w700,
                              letterSpacing: 0.5,
                              color: isSel
                                  ? forestGreen
                                  : const Color(0xFF8F9990),
                            ),
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  // --- BOTTOM NAVIGATION TAB HELPER ---
  Widget _buildNavTab({
    required int index,
    required IconData icon,
    required String label,
    bool isUrdu = false,
  }) {
    final isSelected = _activeNavIndex == index;
    final unselectedColor = Colors.white.withValues(alpha: 0.52);

    return GestureDetector(
      onTap: () => _onBottomNavTap(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? navBeige : unselectedColor,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 9.5,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: isSelected ? navBeige : unselectedColor,
                      height: 1.2,
                    )
                  : GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: isSelected ? navBeige : unselectedColor,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // --- "MORE" FEATURES BOTTOM SHEET ---
  void _showMoreBottomSheet() {
    final isUrdu = AppLanguageService.instance.isUrdu;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.78,
              maxWidth: 430,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFFAF7F2),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x2A233B27),
                  blurRadius: 24,
                  offset: Offset(0, -6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Grab handle
                const SizedBox(height: 12),
                Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD6CB),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 16),
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isUrdu ? "مزید مینیو و سہولیات" : "More Features",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: forestGreen,
                                    height: 1.4,
                                  )
                                : GoogleFonts.cormorantGaramond(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: forestGreen,
                                  ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isUrdu
                                ? "تمام ٹولز اور معلوماتی وسائل ایک جگہ"
                                : "All tools and resources in one place",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF6B7A6C),
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF6B7A6C),
                                  ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: forestGreen,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Divider(color: Color(0xFFE8E0D7), height: 1),
                // Scrollable feature list
                Flexible(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shrinkWrap: true,
                    children: [
                      _buildMoreSheetTile(
                        ctx: ctx,
                        icon: Icons.child_care_rounded,
                        color: coralRose,
                        title: isUrdu
                            ? "بے بی کی نشوونما اور سنگ میل"
                            : "Baby Growth & Milestones",
                        subtitle: isUrdu
                            ? "ڈبلیو ایچ او وزن اور قد کے چارٹس پرسنٹائل کے ساتھ"
                            : "WHO weight & height curves with percentile alerts",
                        target: const BabyGrowthScreen(
                          initialSegment: TrackingSegment.infant,
                        ),
                        isUrdu: isUrdu,
                      ),
                      _buildMoreSheetTile(
                        ctx: ctx,
                        icon: Icons.medication_rounded,
                        color: forestGreen,
                        title: isUrdu
                            ? "دوائیاں اور روزانہ کا معمول"
                            : "Medications & Daily Routine",
                        subtitle: isUrdu
                            ? "دوائیوں کا شیڈول، پانی پینا اور نیند کا ریکارڈ"
                            : "Medicine schedule, hydration & sleep tracking",
                        target: const BabyGrowthScreen(
                          initialSegment: TrackingSegment.routine,
                        ),
                        isUrdu: isUrdu,
                      ),
                      _buildMoreSheetTile(
                        ctx: ctx,
                        icon: Icons.assignment_outlined,
                        color: matchaGreen,
                        title: isUrdu
                            ? "ای پی ڈی ایس ذہنی صحت کا جائزہ"
                            : "EPDS Wellbeing Assessment",
                        subtitle: isUrdu
                            ? "10 آسان سوالات پر مشتمل زچگی کے بعد کا جذباتی جائزہ"
                            : "10-question postnatal clinical check-in",
                        target: const EpdsQuizScreen(),
                        isUrdu: isUrdu,
                      ),
                      _buildMoreSheetTile(
                        ctx: ctx,
                        icon: Icons.auto_stories_outlined,
                        color: forestGreen,
                        title: isUrdu ? "روزانہ کی ڈائری" : "Daily Journal",
                        subtitle: isUrdu
                            ? "اپنے دل کی باتیں اور احساسات لکھنے کے لیے پرسکون گوشہ"
                            : "Private, comforting space for maternal thoughts",
                        target: const JournalScreen(),
                        isUrdu: isUrdu,
                      ),
                      _buildMoreSheetTile(
                        ctx: ctx,
                        icon: Icons.insights_rounded,
                        color: coralRose,
                        title: isUrdu
                            ? "پیش رفت اور طبی رجحانات"
                            : "Progress & Clinical Trends",
                        subtitle: isUrdu
                            ? "موڈ اور بحالی کے تجزیاتی گراف اور تاریخی رپورٹس"
                            : "Longitudinal mood, EPDS & recovery analysis",
                        target: const ProgressDashboardScreen(),
                        isUrdu: isUrdu,
                      ),
                      _buildMoreSheetTile(
                        ctx: ctx,
                        icon: Icons.person_outline_rounded,
                        color: forestGreen,
                        title: isUrdu
                            ? "پروفائل اور ترتیبات"
                            : "Profile & Settings",
                        subtitle: isUrdu
                            ? "زبان کا انتخاب (اردو/انگریزی)، اکاؤنٹ اور نوٹیفیکیشنز"
                            : "Language (English/Urdu), account & notifications",
                        target: const ProfileScreen(),
                        isUrdu: isUrdu,
                      ),
                      _buildMoreSheetTile(
                        ctx: ctx,
                        icon: Icons.emergency_outlined,
                        color: const Color(0xFFB32631),
                        title: isUrdu
                            ? "ہنگامی مدد اور ہیلپ لائنز"
                            : "Emergency SOS & Helplines",
                        subtitle: isUrdu
                            ? "24 گھنٹے دستیاب ایمرجنسی رابطے اور فوری مدد"
                            : "Dedicated SOS, 24/7 care & all emergency contacts",
                        target: const SosEmergencyScreen(),
                        isUrdu: isUrdu,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      if (mounted) {
        setState(() {
          _activeNavIndex = 0;
        });
      }
    });
  }

  Widget _buildMoreSheetTile({
    required BuildContext ctx,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required Widget target,
    bool isUrdu = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEFE8DF), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F241F),
                  height: 1.4,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F241F),
                ),
        ),
        subtitle: Text(
          subtitle,
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 10,
                  color: const Color(0xFF6B7A6C),
                  height: 1.3,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: const Color(0xFF6B7A6C),
                ),
        ),
        trailing: Icon(
          isUrdu
              ? Icons.arrow_back_ios_rounded
              : Icons.arrow_forward_ios_rounded,
          color: const Color(0xFF9EABA0),
          size: 14,
        ),
        onTap: () async {
          Navigator.pop(ctx);
          await Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => target));
          if (mounted) {
            _loadLatestEpds();
            _loadUpcomingMedication();
            _loadBabyVitals();
            setState(() {
              _activeNavIndex = 0;
            });
          }
        },
      ),
    );
  }
}

/// Custom painter for the mini progress line chart in the matcha green card
class _ProgressMiniChartPainter extends CustomPainter {
  final List<int> scores;
  final double progress;

  _ProgressMiniChartPainter({this.scores = const [], this.progress = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final dotGlowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    // If no scores exist, draw a soft dashed neutral guideline
    if (scores.isEmpty) {
      final dashPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      const dashWidth = 5.0;
      const dashSpace = 4.0;
      double startX = 4.0;
      final y = size.height * 0.5;
      final maxDrawX = (size.width - 4) * progress;
      while (startX < maxDrawX) {
        canvas.drawLine(
          Offset(startX, y),
          Offset((startX + dashWidth).clamp(0.0, maxDrawX), y),
          dashPaint,
        );
        startX += dashWidth + dashSpace;
      }
      return;
    }

    // Chronological order: oldest to newest
    final chronological = scores.reversed.toList();
    final points = <Offset>[];

    // Map scores to chart points
    // Score range: 0 (bottom, 0.85 * h) to 30 (top, 0.15 * h)
    double scoreToY(int s) {
      final clamped = s.clamp(0, 30);
      final ratio = clamped / 30.0;
      return size.height * (0.85 - ratio * 0.70);
    }

    if (chronological.length == 1) {
      final y = scoreToY(chronological.first);
      // Single assessment: draw a soft animated line across to the current score
      points.add(Offset(4, y));
      points.add(Offset(size.width * 0.5, y));
      points.add(Offset(size.width - 4, y));
    } else {
      final dxStep = (size.width - 8) / (chronological.length - 1);
      for (int i = 0; i < chronological.length; i++) {
        points.add(Offset(4 + i * dxStep, scoreToY(chronological[i])));
      }
    }

    if (points.isEmpty) return;

    // Build the polyline path
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    // Measure and extract path according to progress
    final pathMetrics = path.computeMetrics().toList();
    if (pathMetrics.isEmpty) return;

    final fullMetric = pathMetrics.first;
    final currentLength = fullMetric.length * progress.clamp(0.0, 1.0);
    final extractedPath = fullMetric.extractPath(0.0, currentLength);

    // Fill under extracted line
    if (currentLength > 0) {
      final tangent = fullMetric.getTangentForOffset(currentLength);
      final currentEnd = tangent?.position ?? points.last;

      final fillPath = Path.from(extractedPath)
        ..lineTo(currentEnd.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();

      final paintFill = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.30),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;

      canvas.drawPath(fillPath, paintFill);
    }

    // Draw the animated stroke
    canvas.drawPath(extractedPath, paintLine);

    // Draw dots for points that have been revealed by progress
    final totalWidth = points.last.dx - points.first.dx;
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final pointProgress = totalWidth == 0
          ? 0.0
          : (p.dx - points.first.dx) / totalWidth;
      if (progress >= pointProgress && progress > 0.05) {
        canvas.drawCircle(p, 5.0, dotGlowPaint);
        canvas.drawCircle(p, 2.8, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressMiniChartPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.scores != scores;
  }
}

/// Custom painter for the smooth Mood Analysis weekly spline graph in Coral Rose matching the Progress Tab transition
class _MoodAnalysisSplinePainter extends CustomPainter {
  final List<EpdsAssessment> assessments;
  final double progress;
  final int? selectedIndex;

  _MoodAnalysisSplinePainter({
    required this.assessments,
    this.progress = 1.0,
    this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double topY = 14.0;
    final double bottomY = size.height - 18.0;
    final double chartHeight = bottomY - topY;

    // Score range: 0 (bottom) to 30 (top)
    double scoreToY(int s) {
      final clamped = s.clamp(0, 30);
      final ratio = clamped / 30.0;
      return bottomY - (ratio * chartHeight);
    }

    // Grid reference lines & labels
    final gridLinePaint = Paint()
      ..color = const Color(0xFFF0E8EA)
      ..strokeWidth = 1.0;

    final highThresholdPaint = Paint()
      ..color = const Color(0xFFDC6A73).withValues(alpha: 0.35)
      ..strokeWidth = 1.2;

    final modThresholdPaint = Paint()
      ..color = const Color(0xFF638466).withValues(alpha: 0.35)
      ..strokeWidth = 1.2;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    void drawYLabel(String text, double y, Color color) {
      textPainter.text = TextSpan(
        text: text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 9.0,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(2, y - textPainter.height / 2));
    }

    // Reference lines
    // 30 (Top)
    canvas.drawLine(Offset(24, topY), Offset(size.width, topY), gridLinePaint);
    drawYLabel("30", topY, const Color(0xFF9EABA1));

    // 13 (High threshold)
    final y13 = scoreToY(13);
    canvas.drawLine(
      Offset(24, y13),
      Offset(size.width, y13),
      highThresholdPaint,
    );
    drawYLabel("13", y13, const Color(0xFFDC6A73));

    // 10 (Moderate threshold)
    final y10 = scoreToY(10);
    canvas.drawLine(
      Offset(24, y10),
      Offset(size.width, y10),
      modThresholdPaint,
    );
    drawYLabel("10", y10, const Color(0xFF638466));

    // 0 (Bottom)
    canvas.drawLine(
      Offset(24, bottomY),
      Offset(size.width, bottomY),
      gridLinePaint,
    );
    drawYLabel("0", bottomY, const Color(0xFF9EABA1));

    if (assessments.isEmpty) {
      // Soft dashed guideline when no assessments exist
      final dashPaint = Paint()
        ..color = const Color(0xFFDC6A73).withValues(alpha: 0.3)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      const dashWidth = 5.0;
      const dashSpace = 4.0;
      double startX = 26.0;
      final y = size.height * 0.5;
      final maxDrawX = (size.width - 4) * progress;
      while (startX < maxDrawX) {
        canvas.drawLine(
          Offset(startX, y),
          Offset((startX + dashWidth).clamp(0.0, maxDrawX), y),
          dashPaint,
        );
        startX += dashWidth + dashSpace;
      }
      return;
    }

    const double leftMargin = 32.0;
    final double rightMargin = size.width - 12.0;
    final points = <Offset>[];

    if (assessments.length == 1) {
      final y = scoreToY(assessments.first.totalScore);
      // Single point: animated line spanning across like Progress tab
      points.add(Offset(leftMargin, y));
      points.add(Offset((leftMargin + rightMargin) / 2, y));
      points.add(Offset(rightMargin, y));
    } else {
      final double dxStep =
          (rightMargin - leftMargin) / (assessments.length - 1);
      for (int i = 0; i < assessments.length; i++) {
        points.add(
          Offset(leftMargin + i * dxStep, scoreToY(assessments[i].totalScore)),
        );
      }
    }

    // Build the curve / polyline path
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    if (points.length == 2) {
      path.lineTo(points[1].dx, points[1].dy);
    } else if (points.length > 2 && assessments.length > 2) {
      // Smooth Catmull-Rom spline
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = i > 0 ? points[i - 1] : points[i];
        final p1 = points[i];
        final p2 = points[i + 1];
        final p3 = i < points.length - 2 ? points[i + 2] : p2;

        final cp1 = Offset(
          p1.dx + (p2.dx - p0.dx) / 6.0,
          p1.dy + (p2.dy - p0.dy) / 6.0,
        );
        final cp2 = Offset(
          p2.dx - (p3.dx - p1.dx) / 6.0,
          p2.dy - (p3.dy - p1.dy) / 6.0,
        );
        path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
      }
    } else {
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
    }

    // Measure and extract path according to progress
    final pathMetrics = path.computeMetrics().toList();
    if (pathMetrics.isEmpty) return;

    final fullMetric = pathMetrics.first;
    final currentLength = fullMetric.length * progress.clamp(0.0, 1.0);
    final extractedPath = fullMetric.extractPath(0.0, currentLength);

    // Subtle rose gradient fill below the extracted curve
    if (currentLength > 0) {
      final tangent = fullMetric.getTangentForOffset(currentLength);
      final currentEnd = tangent?.position ?? points.last;

      final fillPath = Path.from(extractedPath)
        ..lineTo(currentEnd.dx, bottomY)
        ..lineTo(points.first.dx, bottomY)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFDC6A73).withValues(alpha: 0.20),
            const Color(0xFFDC6A73).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;

      canvas.drawPath(fillPath, fillPaint);
    }

    // Main curve stroke in Coral Rose
    final curvePaint = Paint()
      ..color = const Color(0xFFDC6A73)
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(extractedPath, curvePaint);

    // Draw dots and score pills for revealed points
    final dotPaint = Paint()
      ..color = const Color(0xFFDC6A73)
      ..style = PaintingStyle.fill;

    final dotBorderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final dotGlowPaint = Paint()
      ..color = const Color(0xFFDC6A73).withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final totalWidth = points.last.dx - points.first.dx;

    for (int i = 0; i < points.length; i++) {
      if (assessments.length == 1 && i != 1) continue;

      final p = points[i];
      final pointProgress = totalWidth == 0
          ? 0.0
          : (p.dx - points.first.dx) / totalWidth;

      if (progress >= pointProgress && progress > 0.05) {
        canvas.drawCircle(p, 8.0, dotGlowPaint);
        canvas.drawCircle(p, 4.5, dotPaint);
        canvas.drawCircle(p, 4.5, dotBorderPaint);

        final assessment = assessments.length == 1
            ? assessments.first
            : assessments[i];
        final score = assessment.totalScore;

        textPainter.text = TextSpan(
          text: "$score",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.0,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF2C3E2D),
          ),
        );
        textPainter.layout();

        final pillRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(p.dx, p.dy - 16),
            width: textPainter.width + 12,
            height: textPainter.height + 6,
          ),
          const Radius.circular(8),
        );

        final pillPaint = Paint()
          ..color = const Color(0xFFFAF6EE)
          ..style = PaintingStyle.fill;

        final pillBorder = Paint()
          ..color = const Color(0xFFEADFD4)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;

        canvas.drawRRect(pillRect, pillPaint);
        canvas.drawRRect(pillRect, pillBorder);

        textPainter.paint(
          canvas,
          Offset(
            p.dx - textPainter.width / 2,
            p.dy - 16 - textPainter.height / 2,
          ),
        );
      }
    }

    // If an assessment is selected, draw target halo indicator and tooltip bubble in app colors (NO GREY!)
    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < assessments.length &&
        progress > 0.15) {
      final pointIdx = assessments.length == 1 ? 1 : selectedIndex!;
      final pt = points[pointIdx];
      final assessment = assessments[selectedIndex!];

      // Target halo in Forest Green & Coral Rose
      canvas.drawCircle(
        pt,
        16.0,
        Paint()..color = const Color(0xFF2C3E2D).withValues(alpha: 0.18),
      );
      canvas.drawCircle(
        pt,
        10.0,
        Paint()
          ..color = const Color(0xFF2C3E2D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
      canvas.drawCircle(
        pt,
        6.5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.drawCircle(pt, 3.5, Paint()..color = const Color(0xFFDC6A73));

      // Tooltip bubble in Forest Green with white and matcha-green text
      const months = [
        "Jan",
        "Feb",
        "Mar",
        "Apr",
        "May",
        "Jun",
        "Jul",
        "Aug",
        "Sep",
        "Oct",
        "Nov",
        "Dec",
      ];
      const days = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"];
      final dayName = days[assessment.completedAt.weekday - 1];
      final dateStr =
          "${months[assessment.completedAt.month - 1]} ${assessment.completedAt.day}";

      final textSpan = TextSpan(
        children: [
          TextSpan(
            text: "Score: ${assessment.totalScore}\n",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.0,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.25,
            ),
          ),
          TextSpan(
            text: "$dayName • $dateStr",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFD6E6D8),
              height: 1.25,
            ),
          ),
        ],
      );

      textPainter.text = textSpan;
      textPainter.textAlign = TextAlign.center;
      textPainter.layout();

      final bubbleWidth = textPainter.width + 18;
      final bubbleHeight = textPainter.height + 10;
      final bubbleX = pt.dx.clamp(
        bubbleWidth / 2 + 4,
        size.width - bubbleWidth / 2 - 4,
      );
      final bubbleY = (pt.dy - bubbleHeight / 2 - 20).clamp(
        bubbleHeight / 2 + 2,
        size.height - bubbleHeight / 2,
      );

      final bubbleRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(bubbleX, bubbleY),
          width: bubbleWidth,
          height: bubbleHeight,
        ),
        const Radius.circular(10),
      );

      // Bubble drop shadow
      canvas.drawRRect(
        bubbleRect.shift(const Offset(0, 2)),
        Paint()..color = const Color(0xFF2C3E2D).withValues(alpha: 0.25),
      );
      // Bubble background in Forest Green (app color!)
      canvas.drawRRect(bubbleRect, Paint()..color = const Color(0xFF2C3E2D));

      textPainter.paint(
        canvas,
        Offset(
          bubbleX - textPainter.width / 2,
          bubbleY - textPainter.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MoodAnalysisSplinePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.assessments != assessments;
  }
}
