import 'dart:async';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_dashboard_screen.dart';
import '../models/baby_tracking_models.dart';
import '../models/epds_assessment.dart';
import '../models/growth_clinical_alert.dart';
import '../models/medicine_model.dart';
import '../repositories/epds_repository.dart';
import '../services/app_language_service.dart';
import '../services/baby_growth_service.dart';
import '../services/emergency_sos_service.dart';
import '../services/medicine_service.dart';
import '../widgets/language_toggle_pill.dart';

/// Segment enum for unified Tracking screen: Routine (Medicine/Wellness) vs Infant (Baby Growth)
enum TrackingSegment { routine, infant }

/// Focus enum for interactive Routine donut circle graph
enum RoutineMetricFocus { medication, hydration, sleep, overall }

/// Screen: Tracking Screen ("Tracking")
/// Unified hub for Routine (Medications, Sleep, Hydration, Health Diary) and Infant Tracking (Vitals, Feedings, Milestones).
/// Recreates Reference Designs with:
/// - Pink and Beige cohesive Nurture AI palette.
/// - Prominent, clearly visible watercolor image assets (organic blobs, pink blush, botanical vectors).
/// - Dynamic, interactive WHO growth percentile graph that adapts to data and touch interaction.
/// - Interactive Routine screen: Meds donut progress ring, Hydration tracker, Sleep stepper, Calendar grid, and Medication checkboxes.
class BabyGrowthScreen extends StatefulWidget {
  final TrackingSegment initialSegment;

  const BabyGrowthScreen({
    super.key,
    this.initialSegment = TrackingSegment.routine,
  });

  @override
  State<BabyGrowthScreen> createState() => _BabyGrowthScreenState();
}

/// Alias for BabyGrowthScreen for unified semantic naming
typedef TrackingScreen = BabyGrowthScreen;

class _BabyGrowthScreenState extends State<BabyGrowthScreen> {
  late TrackingSegment _selectedSegment;

  // ===========================================================================
  // NURTURE AI DASHBOARD PALETTE (Botanical Green, Coral Rose & Luminous Beige)
  // ===========================================================================
  static const Color headerGreen = Color(
    0xFF4A7250,
  ); // Softer, lush botanical green
  static const Color forestGreen = Color(0xFF2C3E2D); // Deep forest green
  static const Color coralRose = Color(0xFFDC6A73); // Brand coral rose
  static const Color primaryPink = Color(
    0xFFDC6A73,
  ); // Signature Nurture Rose Pink
  static const Color navBeige = Color(
    0xFFF7EEDB,
  ); // Soft luminous botanical beige
  static const Color warmBeige = Color(
    0xFFE5D5B5,
  ); // Warm botanical beige (Active pill & highlight)
  static const Color goldBeige = Color(
    0xFFD6C3A1,
  ); // Partial calendar & card beige
  static const Color pageCanvas = Color(
    0xFFFAF6EE,
  ); // Warm ivory linen page canvas
  static const Color outerCanvas = Color(0xFFECE7DF); // Outer desktop canvas
  static const Color textDark = Color(0xFF2C3E2D); // Deep forest green text
  static const Color textMuted = Color(0xFF6E7E72); // Muted sage text

  // ===========================================================================
  // ROUTINE TRACKING STATE (Matching Reference Images 1, 2, 3, 4)
  // ===========================================================================
  int _hydrationGlasses = 4;
  final int _hydrationGoal = 11;
  double _sleepHours = 7.5;
  DateTime _calendarMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  int _selectedCalendarDay = DateTime.now().day;
  RoutineMetricFocus _routineFocus = RoutineMetricFocus.medication;
  Map<int, String> _calendarStatus = {};
  String _selectedDayMood = "Calm";
  int _selectedDayDosesTaken = 0;
  int _selectedDayDosesTotal = 0;

  static const List<String> _monthNames = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
  ];

  static const List<String> _urduMonthNames = [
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

  String _formatMoodUrdu(String mood, bool isUrdu) {
    if (!isUrdu) return mood;
    switch (mood.toLowerCase()) {
      case "calm":
        return "پرسکون";
      case "balanced":
        return "متوازن";
      case "stressed":
        return "پریشان";
      case "overwhelmed":
        return "بے چین و بوجھل";
      default:
        return mood;
    }
  }

  String _formatFeedingSide(FeedingSession session, bool isUrdu) {
    if (!isUrdu) return session.sideDisplay;
    if (session.type == FeedingType.bottle) {
      final contentStr = session.bottleContent == BottleContent.formula
          ? "فارمولا دودھ"
          : "ماں کا دودھ";
      final amount = session.bottleAmountMl?.toStringAsFixed(0) ?? '120';
      return "$amount ملی لیٹر ($contentStr)";
    }
    switch (session.breastfeedingSide) {
      case BreastfeedingSide.left:
        return "بایاں رخ (${session.durationMinutes} منٹ)";
      case BreastfeedingSide.right:
        return "دایاں رخ (${session.durationMinutes} منٹ)";
      case BreastfeedingSide.both:
        final left =
            session.leftDurationMinutes ?? (session.durationMinutes ~/ 2);
        final right =
            session.rightDurationMinutes ?? (session.durationMinutes - left);
        return "دونوں رخ (بایاں: $left منٹ، دایاں: $right منٹ)";
      default:
        return "دودھ پلایا (${session.durationMinutes} منٹ)";
    }
  }

  String _formatFeedingTime(FeedingSession session, bool isUrdu) {
    final hour = session.startTime.hour % 12 == 0
        ? 12
        : session.startTime.hour % 12;
    final minute = session.startTime.minute.toString().padLeft(2, '0');
    if (!isUrdu) {
      final amPm = session.startTime.hour >= 12 ? 'PM' : 'AM';
      return "$hour:$minute $amPm";
    }
    final amPmUrdu = session.startTime.hour >= 12 ? 'شام' : 'صبح';
    return "$amPmUrdu $hour:$minute";
  }

  void _cycleRoutineFocus() {
    setState(() {
      switch (_routineFocus) {
        case RoutineMetricFocus.medication:
          _routineFocus = RoutineMetricFocus.hydration;
          break;
        case RoutineMetricFocus.hydration:
          _routineFocus = RoutineMetricFocus.sleep;
          break;
        case RoutineMetricFocus.sleep:
          _routineFocus = RoutineMetricFocus.overall;
          break;
        case RoutineMetricFocus.overall:
          _routineFocus = RoutineMetricFocus.medication;
          break;
      }
    });
  }

  void _setRoutineFocus(RoutineMetricFocus focus) {
    if (_routineFocus != focus) {
      setState(() {
        _routineFocus = focus;
      });
    }
  }

  // Medication items loaded from MedicineService
  List<_MedicationItem> _medications = [];

  Future<void> _loadMedicationsFromService() async {
    try {
      final meds = await MedicineService.instance.getMedicines();
      final now = DateTime.now();
      final todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      List<MedicineHistoryEntry> history = [];
      try {
        history = await MedicineService.instance.getHistoryForDate(todayStr);
      } catch (_) {}

      final List<_MedicationItem> items = [];
      for (final m in meds) {
        final times = m.scheduledTimes.isNotEmpty
            ? m.scheduledTimes
            : ["08:00 AM"];
        for (final t in times) {
          final isTaken = history.any(
            (h) =>
                h.medicineId == m.medicineId &&
                h.scheduledTime == t &&
                h.isTaken,
          );
          items.add(
            _MedicationItem(
              id: "${m.medicineId}__$t",
              name: m.name,
              dosage: m.dosage.isNotEmpty
                  ? "${m.dosage} ${m.unit}".trim()
                  : "Standard dose",
              time: t,
              isTaken: isTaken,
              isSkipped: false,
            ),
          );
        }
      }
      if (mounted) {
        setState(() {
          _medications = items;
        });
        await _computeCalendarStatus();
        await _loadDayDetails(_selectedCalendarDay);
      }
    } catch (e) {
      debugPrint('[BabyGrowthScreen] Error loading medications: $e');
    }
  }

  Future<void> _loadRoutineData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      final uidSuffix = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
      final savedSleep = prefs.getDouble('nurture_sleep_${todayStr}_$uidSuffix');
      if (savedSleep != null) _sleepHours = savedSleep;
      final savedHydration = prefs.getInt('nurture_hydration_${todayStr}_$uidSuffix');
      if (savedHydration != null) _hydrationGlasses = savedHydration;

      try {
        final epds = await LocalEpdsRepository().getLatestAssessment();
        if (epds != null) {
          switch (epds.riskLevel) {
            case EpdsRiskLevel.low:
              _selectedDayMood = "Calm";
              break;
            case EpdsRiskLevel.moderate:
              _selectedDayMood = "Balanced";
              break;
            case EpdsRiskLevel.high:
              _selectedDayMood = "Stressed";
              break;
            case EpdsRiskLevel.critical:
              _selectedDayMood = "Overwhelmed";
              break;
          }
        }
      } catch (_) {}

      await _computeCalendarStatus();
      await _loadDayDetails(_selectedCalendarDay);
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('[BabyGrowthScreen] Error loading routine data: $e');
    }
  }

  Future<void> _computeCalendarStatus() async {
    final now = DateTime.now();
    final daysInMonth = DateTime(
      _calendarMonth.year,
      _calendarMonth.month + 1,
      0,
    ).day;
    final Map<int, String> newStatus = {};

    for (int day = 1; day <= daysInMonth; day++) {
      final dayDate = DateTime(_calendarMonth.year, _calendarMonth.month, day);
      final todayDate = DateTime(now.year, now.month, now.day);
      if (dayDate.isAfter(todayDate)) {
        newStatus[day] = "none";
        continue;
      }
      final dateStr =
          "${_calendarMonth.year}-${_calendarMonth.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}";
      if (day == now.day &&
          _calendarMonth.month == now.month &&
          _calendarMonth.year == now.year) {
        if (_medications.isNotEmpty) {
          if (_takenMedicationsCount >= _medications.length) {
            newStatus[day] = "full";
          } else if (_takenMedicationsCount > 0) {
            newStatus[day] = "partial";
          } else {
            newStatus[day] = "none";
          }
        } else {
          newStatus[day] = "none";
        }
      } else {
        try {
          final history = await MedicineService.instance.getHistoryForDate(
            dateStr,
          );
          final taken = history.where((h) => h.isTaken).length;
          if (_medications.isNotEmpty) {
            if (taken >= _medications.length) {
              newStatus[day] = "full";
            } else if (taken > 0) {
              newStatus[day] = "partial";
            } else {
              newStatus[day] = "none";
            }
          } else {
            newStatus[day] = "none";
          }
        } catch (_) {
          newStatus[day] = "none";
        }
      }
    }
    if (mounted) {
      setState(() {
        _calendarStatus = newStatus;
      });
    }
  }

  Future<void> _loadDayDetails(int day) async {
    final now = DateTime.now();
    final isToday =
        day == now.day &&
        _calendarMonth.month == now.month &&
        _calendarMonth.year == now.year;
    if (isToday) {
      if (mounted) {
        setState(() {
          _selectedDayDosesTaken = _takenMedicationsCount;
          _selectedDayDosesTotal = _medications.length;
        });
      }
      return;
    }
    final dateStr =
        "${_calendarMonth.year}-${_calendarMonth.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}";
    try {
      final history = await MedicineService.instance.getHistoryForDate(dateStr);
      final taken = history.where((h) => h.isTaken).length;
      if (mounted) {
        setState(() {
          _selectedDayDosesTaken = taken;
          _selectedDayDosesTotal = _medications.length;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _selectedDayDosesTaken = 0;
          _selectedDayDosesTotal = _medications.length;
        });
      }
    }
  }

  // ===========================================================================
  // INFANT TRACKING STATE (Matching Reference Screenshots 1, 2, 3)
  // ===========================================================================
  GrowthMetric _selectedMetric = GrowthMetric.weight;
  int? _selectedChartPointIndex;

  List<FeedingSession> _feedingSessions = [];
  late List<DevelopmentalMilestone> _milestones;

  // Quick Feed Form State
  FeedingType _newFeedType = FeedingType.breastfeeding;
  BreastfeedingSide _newFeedSide = BreastfeedingSide.left;
  int _newFeedDurationMinutes = 18;
  double _newFeedBottleMl = 120;
  final BottleContent _newFeedBottleContent = BottleContent.breastMilk;

  StreamSubscription? _growthSub;
  StreamSubscription? _feedSub;
  List<BabyGrowthRecord> _realGrowthHistory = [];

  @override
  void initState() {
    super.initState();
    _selectedCalendarDay = DateTime.now().day;
    _selectedSegment = widget.initialSegment;

    // Initialize with empty list so no dummy data is displayed
    _realGrowthHistory = [];

    _subscribeToGrowthBackend();
    _loadGrowthRecordsFromService();
    _loadMedicationsFromService();
    _loadRoutineData();

    // Reference Image 3 Developmental Milestones
    _milestones = [
      DevelopmentalMilestone(
        id: "m1",
        title: "Social Smile",
        description: "Smiling at people",
        ageBracket: "0 - 3 Months",
        category: MilestoneCategory.languageSocial,
        isAchieved: false,
      ),
      DevelopmentalMilestone(
        id: "m2",
        title: "Head Control",
        description: "Holds head steady",
        ageBracket: "0 - 3 Months",
        category: MilestoneCategory.motor,
        isAchieved: false,
      ),
      DevelopmentalMilestone(
        id: "m3",
        title: "Rolling Over",
        description: "From tummy to back",
        ageBracket: "4 - 6 Months",
        category: MilestoneCategory.motor,
        isAchieved: false,
      ),
      DevelopmentalMilestone(
        id: "m4",
        title: "Object Permanence",
        description: "Tracks moving objects",
        ageBracket: "4 - 6 Months",
        category: MilestoneCategory.cognitive,
        isAchieved: false,
      ),
      DevelopmentalMilestone(
        id: "m5",
        title: "First Babble",
        description: "Makes mama / dada sounds",
        ageBracket: "7 - 9 Months",
        category: MilestoneCategory.languageSocial,
        isAchieved: false,
      ),
    ];
  }

  @override
  void dispose() {
    _growthSub?.cancel();
    _feedSub?.cancel();
    super.dispose();
  }

  Future<void> _loadGrowthRecordsFromService() async {
    try {
      final records = await BabyGrowthService.instance.getGrowthRecords();
      final feeds = await BabyGrowthService.instance.getFeedingSessions();
      if (mounted) {
        setState(() {
          _realGrowthHistory = records
              .where((r) => !BabyGrowthService.isDummyRecord(r))
              .toList();
          _feedingSessions = feeds
              .where((s) => !BabyGrowthService.isDummyFeedingSession(s))
              .toList();
        });
      }
    } catch (e) {
      debugPrint('[BabyGrowthScreen] Error loading growth records: $e');
    }
  }

  void _subscribeToGrowthBackend() {
    _growthSub = BabyGrowthService.instance.streamGrowthRecords().listen(
      (records) {
        if (mounted) {
          setState(() {
            _realGrowthHistory = records
                .where((r) => !BabyGrowthService.isDummyRecord(r))
                .toList();
          });
        }
      },
      onError: (e) {
        debugPrint('[BabyGrowthScreen] Stream error: $e');
      },
    );

    _feedSub = BabyGrowthService.instance.streamFeedingSessions().listen(
      (sessions) {
        if (mounted) {
          setState(() {
            _feedingSessions = sessions
                .where((s) => !BabyGrowthService.isDummyFeedingSession(s))
                .toList();
          });
        }
      },
      onError: (e) {
        debugPrint('[BabyGrowthScreen] Feeding stream error: $e');
      },
    );
  }

  List<BabyGrowthRecord> get _growthHistory => _realGrowthHistory
      .where((r) => !BabyGrowthService.isDummyRecord(r))
      .toList();

  void _navigateBackToHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeDashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 200),
        ),
      );
    }
  }

  BabyGrowthRecord get _currentRecord {
    if (_growthHistory.isNotEmpty) return _growthHistory.first;
    return BabyGrowthRecord(
      month: 0,
      date: DateTime.fromMillisecondsSinceEpoch(0),
      weightKg: 3.3,
      lengthCm: 50.0,
      headCircumferenceCm: 34.5,
      notes: "Baseline",
    );
  }

  int get _takenMedicationsCount => _medications.where((m) => m.isTaken).length;

  double get _medicationProgressFraction => _medications.isNotEmpty
      ? _takenMedicationsCount / _medications.length
      : 0.0;

  void _toggleMedicationTaken(int index) async {
    final item = _medications[index];
    setState(() {
      item.isTaken = !item.isTaken;
      if (item.isTaken) {
        item.isSkipped = false;
      }
    });

    try {
      final now = DateTime.now();
      final todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      final medId = item.id.contains('__')
          ? item.id.split('__').first
          : item.id;
      await MedicineService.instance.markDoseTaken(
        medicineId: medId,
        medicineName: item.name,
        dateStr: todayStr,
        timeStr: item.time,
        isTaken: item.isTaken,
      );
      await _computeCalendarStatus();
      await _loadDayDetails(_selectedCalendarDay);
    } catch (e) {
      debugPrint('[BabyGrowthScreen] Error updating dose taken: $e');
    }
  }

  void _toggleMedicationSkipped(int index) async {
    final item = _medications[index];
    setState(() {
      item.isSkipped = !item.isSkipped;
      if (item.isSkipped) {
        item.isTaken = false;
      }
    });

    try {
      final now = DateTime.now();
      final todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      final medId = item.id.contains('__')
          ? item.id.split('__').first
          : item.id;
      await MedicineService.instance.markDoseTaken(
        medicineId: medId,
        medicineName: item.name,
        dateStr: todayStr,
        timeStr: item.time,
        isTaken: false,
      );
      await _computeCalendarStatus();
      await _loadDayDetails(_selectedCalendarDay);
    } catch (e) {
      debugPrint('[BabyGrowthScreen] Error updating dose skipped: $e');
    }
  }

  void _incrementHydration() async {
    setState(() {
      if (_hydrationGlasses < _hydrationGoal) {
        _hydrationGlasses++;
      } else {
        _hydrationGlasses = 0;
      }
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      final uidSuffix = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
      await prefs.setInt('nurture_hydration_${todayStr}_$uidSuffix', _hydrationGlasses);
    } catch (_) {}
  }

  void _adjustSleep(double delta) async {
    setState(() {
      _sleepHours = (_sleepHours + delta).clamp(0.0, 16.0);
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayStr =
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      final uidSuffix = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
      await prefs.setDouble('nurture_sleep_${todayStr}_$uidSuffix', _sleepHours);
    } catch (_) {}
  }

  void _toggleMilestone(String id) {
    setState(() {
      final index = _milestones.indexWhere((m) => m.id == id);
      if (index != -1) {
        final current = _milestones[index];
        _milestones[index] = current.copyWith(isAchieved: !current.isAchieved);
      }
    });
  }

  // ===========================================================================
  // ADD NEW MEDICATION MODAL SHEET
  // ===========================================================================
  void _openAddMedicationDialog([bool isUrdu = false]) {
    final nameCtrl = TextEditingController();
    final doseCtrl = TextEditingController();
    TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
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
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6CFC4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    isUrdu ? "نئی دوائی شامل کریں" : "Add New Medication",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                            height: 1.4,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                          ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: isUrdu
                          ? "دوائی کا نام (مثلاً آئرن، وٹامن ڈی)"
                          : "Medication Name (e.g. Iron, Vitamin D)",
                      labelStyle: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 12,
                              color: textMuted,
                            )
                          : GoogleFonts.plusJakartaSans(color: textMuted),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: doseCtrl,
                    decoration: InputDecoration(
                      labelText: isUrdu
                          ? "مقدار / خوراک (مثلاً 500 ملی گرام، 1 گولی)"
                          : "Dosage (e.g. 500 mg, 1 tablet)",
                      labelStyle: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 12,
                              color: textMuted,
                            )
                          : GoogleFonts.plusJakartaSans(color: textMuted),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isUrdu ? "مقررہ وقت" : "Scheduled Time",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: textDark,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                color: textDark,
                              ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: selectedTime,
                          );
                          if (picked != null) {
                            setModalState(() => selectedTime = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            selectedTime.format(context),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              color: primaryPink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        final name = nameCtrl.text.trim();
                        if (name.isEmpty) return;
                        final dosage = doseCtrl.text.trim().isNotEmpty
                            ? doseCtrl.text.trim()
                            : "1 tablet";
                        final period = selectedTime.hour >= 12 ? 'PM' : 'AM';
                        final hour12 = selectedTime.hourOfPeriod == 0
                            ? 12
                            : selectedTime.hourOfPeriod;
                        final minutePadded =
                            selectedTime.minute.toString().padLeft(2, '0');
                        final timeStr = '$hour12:$minutePadded $period';
                        Navigator.pop(context);

                        try {
                          await MedicineService.instance.addMedicine(
                            name: name,
                            dosage: dosage,
                            unit: "",
                            scheduledTimes: [timeStr],
                            startDate: DateTime.now(),
                          );
                          await _loadMedicationsFromService();
                        } catch (e) {
                          debugPrint(
                            '[BabyGrowthScreen] Error adding medication: $e',
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryPink,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        isUrdu ? "دوائی شامل کریں" : "Add Medication",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // LOG GROWTH MODAL SHEET
  // ===========================================================================
  void _openLogGrowthDialog([bool isUrdu = false]) {
    double tempWeight = _growthHistory.isNotEmpty
        ? _currentRecord.weightKg
        : 3.5;
    double tempLength = _growthHistory.isNotEmpty
        ? _currentRecord.lengthCm
        : 50.0;
    double tempHeadCirc = _growthHistory.isNotEmpty
        ? _currentRecord.headCircumferenceCm
        : 35.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: pageCanvas,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6CFC4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isUrdu
                          ? "بے بی کی نشوونما درج کریں"
                          : "Log Growth Update",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                              height: 1.4,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                            ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isUrdu
                          ? "پیمائش درج کریں، چارٹ خودکار اپ ڈیٹ ہو جائے گا۔"
                          : "Record measurements. Graph updates dynamically.",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11.5,
                              color: textMuted,
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: textMuted,
                            ),
                    ),
                    const SizedBox(height: 20),

                    // Weight Slider
                    _buildModalSliderCard(
                      label: isUrdu ? "بے بی کا وزن" : "Infant Weight",
                      valueDisplay: "${tempWeight.toStringAsFixed(1)} kg",
                      subtitle: "WHO Percentile: 75th",
                      slider: Slider(
                        value: tempWeight,
                        min: 2.0,
                        max: 30.0,
                        divisions: 280,
                        activeColor: primaryPink,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) =>
                            setModalState(() => tempWeight = val),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Length Slider
                    _buildModalSliderCard(
                      label: isUrdu ? "بے بی کی لمبائی" : "Infant Length",
                      valueDisplay: "${tempLength.toStringAsFixed(1)} cm",
                      subtitle: "Normal range: 50 - 80 cm",
                      slider: Slider(
                        value: tempLength,
                        min: 40.0,
                        max: 100.0,
                        divisions: 120,
                        activeColor: goldBeige,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) =>
                            setModalState(() => tempLength = val),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Head Circumference Slider
                    _buildModalSliderCard(
                      label: isUrdu ? "سر کا گھیراؤ" : "Head Circumference",
                      valueDisplay: "${tempHeadCirc.toStringAsFixed(1)} cm",
                      subtitle: "Normal range: 32 - 50 cm",
                      slider: Slider(
                        value: tempHeadCirc,
                        min: 30.0,
                        max: 55.0,
                        divisions: 50,
                        activeColor: primaryPink,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) =>
                            setModalState(() => tempHeadCirc = val),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          final nextMonth = _growthHistory.isNotEmpty
                              ? _currentRecord.month + 1
                              : 1;

                          // Evaluate clinical alert status per Clinical Protocol
                          final alerts =
                              GrowthAlertEvaluator.evaluateMeasurements(
                                month: nextMonth,
                                weightKg: tempWeight,
                                lengthCm: tempLength,
                                headCircumferenceCm: tempHeadCirc,
                              );

                          try {
                            await BabyGrowthService.instance.addGrowthRecord(
                              month: nextMonth,
                              weightKg: tempWeight,
                              lengthCm: tempLength,
                              headCircumferenceCm: tempHeadCirc,
                              notes: "Routine Measurement",
                            );
                            await _loadGrowthRecordsFromService();
                          } catch (e) {
                            debugPrint('Error saving growth measurement: $e');
                          }

                          if (context.mounted) {
                            setState(() {
                              _selectedChartPointIndex = null;
                            });
                            Navigator.pop(context);

                            if (alerts.isNotEmpty) {
                              _showGrowthClinicalAlertDialog(alerts);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryPink,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          isUrdu ? "پیمائش محفوظ کریں" : "Save Measurement",
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  height: 1.3,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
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
      },
    );
  }

  /// Clinical Decision Alert Dialog per Clinical Protocol & §5.6.2.
  /// Triggered whenever infant weight, length, or head circumference falls
  /// below the 3rd percentile (< P3) or above the 97th percentile (> P97).
  void _showGrowthClinicalAlertDialog(List<GrowthClinicalAlert> alerts) {
    if (!mounted || alerts.isEmpty) return;
    final isUrdu = AppLanguageService.instance.isUrdu;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFE89BA1), width: 1.5),
          ),
          titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 10),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 8,
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          title: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE8E9),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFDC6A73),
                    width: 1.2,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFDC6A73),
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUrdu ? "طبی مشاورتی انتباہ" : "Clinical Decision Alert",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: forestGreen,
                              height: 1.3,
                            )
                          : GoogleFonts.cormorantGaramond(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: forestGreen,
                            ),
                    ),
                    Text(
                      isUrdu
                          ? "ماہر اطفال کی کلینیکل رہنمائی"
                          : "Pediatric Clinical Advisory",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: coralRose,
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: coralRose,
                              letterSpacing: 0.3,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7F7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFF3C7CB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: alerts.map((alert) {
                      final isLow = alert.isUndergrowth;
                      final mName = isUrdu
                          ? (alert.metricName == 'Weight'
                                ? 'وزن'
                                : (alert.metricName == 'Length'
                                      ? 'قد'
                                      : 'سر کا گھیراؤ'))
                          : alert.metricName;
                      final uName = isUrdu
                          ? (alert.unit == 'kg' ? 'کلوگرام' : 'سینٹی میٹر')
                          : alert.unit;
                      final thresholdStr = isUrdu
                          ? '${isLow ? 'تیسرے سے کم' : '97 ویں سے زیادہ'} پرسنٹائل'
                          : '${isLow ? '< 3rd' : '> 97th'} percentile threshold';

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isLow
                                  ? Icons.arrow_downward_rounded
                                  : Icons.arrow_upward_rounded,
                              color: coralRose,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "$mName: ${alert.value.toStringAsFixed(1)} $uName ($thresholdStr)",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF882B33),
                                        height: 1.3,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF882B33),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isUrdu
                      ? "عالمی ادارۂ صحت (WHO) کے مطابق عام حدود سے باہر نشوونما پر ماہر اطفال سے معائنہ ضروری ہے۔"
                      : "According to WHO clinical growth standards, infant measurements falling outside standard thresholds (< P3 or > P97) warrant clinical review by a pediatrician or healthcare worker.",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 11.5,
                          color: textDark,
                          height: 1.45,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: textDark,
                          height: 1.45,
                        ),
                ),
                const SizedBox(height: 10),
                Text(
                  isUrdu
                      ? "• خوراک اور غذائیت کا معائنہ کروائیں۔\n• جسمانی نشوونما اور ہڈیوں کی ساخت دیکھیں۔\n• قریبی کلینک سے وزن کی رفتار چیک کروائیں۔"
                      : "• Discuss nutrition, latch, or formula intake.\n• Evaluate linear skeletal development.\n• Monitor weight velocity with your local clinic.",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 11,
                          color: textMuted,
                          height: 1.4,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: textMuted,
                          height: 1.4,
                        ),
                ),
              ],
            ),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFFD6CFC4)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      isUrdu ? "سمجھ آ گئی" : "Acknowledge",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: textDark,
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: textDark,
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      EmergencySosService.instance.openEmergencySosSheet(
                        context,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: coralRose,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      isUrdu ? "ہیلپ لائن (1166)" : "Helpline (1166)",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildModalSliderCard({
    required String label,
    required String valueDisplay,
    required String subtitle,
    required Widget slider,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: textDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                valueDisplay,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: primaryPink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: goldBeige,
            ),
          ),
          slider,
        ],
      ),
    );
  }

  // ===========================================================================
  // LOG FEEDING MODAL SHEET
  // ===========================================================================
  void _openLogFeedingDialog([bool isUrdu = false]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: pageCanvas,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6CFC4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isUrdu ? "نئی خوراک درج کریں" : "Log New Feeding",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                              height: 1.4,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                            ),
                    ),
                    const SizedBox(height: 18),

                    // Toggle: Breastfeeding vs Bottle
                    Container(
                      height: 40,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEBE6DC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setModalState(
                                () => _newFeedType = FeedingType.breastfeeding,
                              ),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color:
                                      _newFeedType == FeedingType.breastfeeding
                                      ? primaryPink
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  isUrdu ? "ماں کا دودھ" : "Breastfeeding",
                                  style: isUrdu
                                      ? GoogleFonts.notoNastaliqUrdu(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                          color:
                                              _newFeedType ==
                                                  FeedingType.breastfeeding
                                              ? Colors.white
                                              : textMuted,
                                          height: 1.3,
                                        )
                                      : GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.bold,
                                          color:
                                              _newFeedType ==
                                                  FeedingType.breastfeeding
                                              ? Colors.white
                                              : textMuted,
                                        ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setModalState(
                                () => _newFeedType = FeedingType.bottle,
                              ),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _newFeedType == FeedingType.bottle
                                      ? primaryPink
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  isUrdu ? "فیڈر / بوتل" : "Bottle",
                                  style: isUrdu
                                      ? GoogleFonts.notoNastaliqUrdu(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                          color:
                                              _newFeedType == FeedingType.bottle
                                              ? Colors.white
                                              : textMuted,
                                          height: 1.3,
                                        )
                                      : GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.bold,
                                          color:
                                              _newFeedType == FeedingType.bottle
                                              ? Colors.white
                                              : textMuted,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_newFeedType == FeedingType.breastfeeding) ...[
                      Row(
                        children: [
                          _buildSideButton(
                            setModalState,
                            BreastfeedingSide.left,
                            isUrdu ? "بایاں رخ" : "Left",
                          ),
                          const SizedBox(width: 8),
                          _buildSideButton(
                            setModalState,
                            BreastfeedingSide.both,
                            isUrdu ? "دونوں رخ" : "Both Sides",
                          ),
                          const SizedBox(width: 8),
                          _buildSideButton(
                            setModalState,
                            BreastfeedingSide.right,
                            isUrdu ? "دایاں رخ" : "Right",
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isUrdu ? "دورانیہ" : "Session Duration",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: textDark,
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: textDark,
                                  ),
                          ),
                          Text(
                            isUrdu
                                ? "$_newFeedDurationMinutes منٹ"
                                : "$_newFeedDurationMinutes min",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: primaryPink,
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: primaryPink,
                                  ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _newFeedDurationMinutes.toDouble(),
                        min: 2,
                        max: 60,
                        divisions: 58,
                        activeColor: primaryPink,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) => setModalState(
                          () => _newFeedDurationMinutes = val.round(),
                        ),
                      ),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isUrdu ? "دودھ کی مقدار" : "Milk Amount",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: textDark,
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: textDark,
                                  ),
                          ),
                          Text(
                            isUrdu
                                ? "${_newFeedBottleMl.toInt()} ملی لیٹر"
                                : "${_newFeedBottleMl.toInt()} ml",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: primaryPink,
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: primaryPink,
                                  ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _newFeedBottleMl,
                        min: 30,
                        max: 260,
                        divisions: 23,
                        activeColor: primaryPink,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) =>
                            setModalState(() => _newFeedBottleMl = val),
                      ),
                    ],

                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          final now = DateTime.now();
                          final newSession = FeedingSession(
                            id: "feed-${DateTime.now().millisecondsSinceEpoch}",
                            type: _newFeedType,
                            startTime: now,
                            durationMinutes: _newFeedDurationMinutes,
                            breastfeedingSide:
                                _newFeedType == FeedingType.breastfeeding
                                ? _newFeedSide
                                : null,
                            bottleAmountMl: _newFeedType == FeedingType.bottle
                                ? _newFeedBottleMl
                                : null,
                            bottleContent: _newFeedType == FeedingType.bottle
                                ? _newFeedBottleContent
                                : null,
                            notes: _newFeedType == FeedingType.breastfeeding
                                ? "${_newFeedSide.name.toUpperCase()} breast feed"
                                : "${_newFeedBottleMl.toInt()} ml bottle",
                          );

                          await BabyGrowthService.instance.addFeedingSession(
                            newSession,
                          );

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryPink,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          isUrdu ? "خوراک محفوظ کریں" : "Save Feeding Session",
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  height: 1.3,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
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
      },
    );
  }

  Widget _buildSideButton(
    StateSetter setModalState,
    BreastfeedingSide side,
    String label,
  ) {
    final isSelected = _newFeedSide == side;
    return Expanded(
      child: GestureDetector(
        onTap: () => setModalState(() => _newFeedSide = side),
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? primaryPink : const Color(0xFFEBE6DC),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : textMuted,
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // MAIN BUILD METHOD
  // ===========================================================================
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
                    blurRadius: 28,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // TOP HEADER (Lush Botanical Matcha Green with Pink & Beige Segmented Capsule)
                  _buildTopHeader(isUrdu),

                  // CONTENT VIEW (Routine vs Infant)
                  Expanded(
                    child: _selectedSegment == TrackingSegment.routine
                        ? _buildRoutineTrackingView(isUrdu)
                        : _buildInfantTrackingView(isUrdu),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ===========================================================================
  // 1. TOP HEADER (Lush Botanical Green with Pink & Beige Capsule)
  // ===========================================================================
  Widget _buildTopHeader([bool isUrdu = false]) {
    return Container(
      decoration: const BoxDecoration(
        color: headerGreen,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: Back button + Screen Title "Tracking" + Language Toggle Pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: _navigateBackToHome,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        isUrdu ? "ٹریکنگ و معمولات" : "Tracking",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.4,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                      ),
                    ],
                  ),
                  const LanguageTogglePill(isDarkHeader: true),
                ],
              ),
              const SizedBox(height: 16),

              // Segmented Capsule Toggle: "Routine" | "Infant" (Pink, Green & Beige)
              Container(
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF38573D),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    // Routine segment
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(
                          () => _selectedSegment = TrackingSegment.routine,
                        ),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _selectedSegment == TrackingSegment.routine
                                ? navBeige
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isUrdu ? "روزمرہ و ادویات" : "Routine",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        _selectedSegment ==
                                            TrackingSegment.routine
                                        ? forestGreen
                                        : Colors.white.withValues(alpha: 0.85),
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight:
                                        _selectedSegment ==
                                            TrackingSegment.routine
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color:
                                        _selectedSegment ==
                                            TrackingSegment.routine
                                        ? forestGreen
                                        : Colors.white.withValues(alpha: 0.85),
                                  ),
                          ),
                        ),
                      ),
                    ),

                    // Infant segment
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(
                          () => _selectedSegment = TrackingSegment.infant,
                        ),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _selectedSegment == TrackingSegment.infant
                                ? navBeige
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isUrdu ? "بے بی کی صحت" : "Infant",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        _selectedSegment ==
                                            TrackingSegment.infant
                                        ? forestGreen
                                        : Colors.white.withValues(alpha: 0.85),
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight:
                                        _selectedSegment ==
                                            TrackingSegment.infant
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color:
                                        _selectedSegment ==
                                            TrackingSegment.infant
                                        ? forestGreen
                                        : Colors.white.withValues(alpha: 0.85),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. ROUTINE TRACKING VIEW (Recreation of Reference Images 1, 2, 3, 4)
  // ===========================================================================
  Widget _buildRoutineTrackingView([bool isUrdu = false]) {
    return Stack(
      children: [
        // PROMINENT PINK & GREEN WATERCOLOR BLOBS
        _buildVisibleBackgroundArt(),

        // Scrollable content matching Reference Images 1, 2, 3, 4
        ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // 1. TOP OVERVIEW CARD (Donut Progress Ring + Meds / Hydration / Sleep)
            _buildRoutineOverviewCard(isUrdu),

            const SizedBox(height: 22),

            // 2. HEALTH DIARY SECTION (Interactive Monthly Calendar Grid)
            _buildHealthDiarySection(isUrdu),

            const SizedBox(height: 22),

            // 3. SLEEP DURATION STEPPER CARD
            _buildSleepDurationSection(isUrdu),

            const SizedBox(height: 22),

            // 4. MEDICATION TRACKER SECTION (Interactive Checkmark & Cross)
            _buildMedicationTrackerSection(isUrdu),
          ],
        ),
      ],
    );
  }

  // ===========================================================================
  // ROUTINE: 1. OVERVIEW CARD (Interactive Tri-Arc Donut Ring + Stats)
  // ===========================================================================
  Widget _buildRoutineOverviewCard([bool isUrdu = false]) {
    final int medPercent = (_medicationProgressFraction * 100).round();
    final int hydrationPercent = ((_hydrationGlasses / _hydrationGoal) * 100)
        .round();
    final int sleepPercent = ((_sleepHours / 8.0) * 100).round();
    final int overallPercent =
        (((_medicationProgressFraction +
                        (_hydrationGlasses / _hydrationGoal).clamp(0.0, 1.0) +
                        (_sleepHours / 8.0).clamp(0.0, 1.0)) /
                    3.0) *
                100)
            .round();

    final int displayPercent;
    final String displayLabel;
    final Color displayColor;

    switch (_routineFocus) {
      case RoutineMetricFocus.medication:
        displayPercent = medPercent;
        displayLabel = isUrdu ? "ادویات" : "Meds";
        displayColor = coralRose;
        break;
      case RoutineMetricFocus.hydration:
        displayPercent = hydrationPercent;
        displayLabel = isUrdu ? "پانی" : "Water";
        displayColor = goldBeige;
        break;
      case RoutineMetricFocus.sleep:
        displayPercent = sleepPercent;
        displayLabel = isUrdu ? "نیند" : "Sleep";
        displayColor = headerGreen;
        break;
      case RoutineMetricFocus.overall:
        displayPercent = overallPercent;
        displayLabel = isUrdu ? "معمول" : "Routine";
        displayColor = forestGreen;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.55),
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Interactive 3-Ring Concentric Donut Graph
              GestureDetector(
                key: const ValueKey('routine_donut_interactive_ring'),
                onTapUp: (details) {
                  const double boxSize = 112;
                  final center = const Offset(boxSize / 2, boxSize / 2);
                  final delta = details.localPosition - center;
                  final dist = delta.distance;

                  if (dist < 22) {
                    // Center hole tap: cycle through all metrics
                    _cycleRoutineFocus();
                  } else if (dist >= 22 && dist < 32) {
                    // Inner ring: Sleep
                    _setRoutineFocus(RoutineMetricFocus.sleep);
                  } else if (dist >= 32 && dist < 42) {
                    // Middle ring: Hydration
                    _setRoutineFocus(RoutineMetricFocus.hydration);
                  } else if (dist >= 42 && dist <= 56) {
                    // Outer ring: Medication
                    _setRoutineFocus(RoutineMetricFocus.medication);
                  } else {
                    _cycleRoutineFocus();
                  }
                },
                child: SizedBox(
                  width: 112,
                  height: 112,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(112, 112),
                        painter: _InteractiveRoutineDonutPainter(
                          medFraction: _medicationProgressFraction,
                          hydrationFraction:
                              (_hydrationGlasses / _hydrationGoal).clamp(
                                0.0,
                                1.0,
                              ),
                          sleepFraction: (_sleepHours / 8.0).clamp(0.0, 1.0),
                          focus: _routineFocus,
                          coralRose: coralRose,
                          goldBeige: goldBeige,
                          headerGreen: headerGreen,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "$displayPercent%",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                            ),
                          ),
                          Text(
                            displayLabel,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: displayColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 18),

              // Stats Column (Interactive rows: Medication, Hydration with [ + ], Sleep)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Medication Stat Row
                    GestureDetector(
                      key: const ValueKey('routine_stat_medication'),
                      onTap: () =>
                          _setRoutineFocus(RoutineMetricFocus.medication),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _routineFocus == RoutineMetricFocus.medication
                              ? coralRose.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: coralRose,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isUrdu ? "ادویات" : "Medication",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 11,
                                        fontWeight:
                                            _routineFocus ==
                                                RoutineMetricFocus.medication
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: textDark,
                                        height: 1.3,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight:
                                            _routineFocus ==
                                                RoutineMetricFocus.medication
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: textDark,
                                      ),
                              ),
                            ),
                            Text(
                              "$_takenMedicationsCount/${_medications.length}",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Hydration Stat Row with [ + ] Button
                    GestureDetector(
                      key: const ValueKey('routine_stat_hydration'),
                      onTap: () =>
                          _setRoutineFocus(RoutineMetricFocus.hydration),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _routineFocus == RoutineMetricFocus.hydration
                              ? goldBeige.withValues(alpha: 0.22)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: goldBeige,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isUrdu ? "پانی کا ہدف" : "Hydration",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 11,
                                        fontWeight:
                                            _routineFocus ==
                                                RoutineMetricFocus.hydration
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: textDark,
                                        height: 1.3,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight:
                                            _routineFocus ==
                                                RoutineMetricFocus.hydration
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: textDark,
                                      ),
                              ),
                            ),
                            Text(
                              "$_hydrationGlasses/$_hydrationGoal",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: textDark,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              key: const ValueKey('hydration_increment_button'),
                              onTap: _incrementHydration,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: coralRose,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Sleep Stat Row
                    GestureDetector(
                      key: const ValueKey('routine_stat_sleep'),
                      onTap: () => _setRoutineFocus(RoutineMetricFocus.sleep),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _routineFocus == RoutineMetricFocus.sleep
                              ? headerGreen.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: headerGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isUrdu ? "نیند کا دورانیہ" : "Sleep",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 11,
                                        fontWeight:
                                            _routineFocus ==
                                                RoutineMetricFocus.sleep
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: textDark,
                                        height: 1.3,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight:
                                            _routineFocus ==
                                                RoutineMetricFocus.sleep
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: textDark,
                                      ),
                              ),
                            ),
                            Text(
                              isUrdu
                                  ? "${_sleepHours.toStringAsFixed(1)} گھنٹے"
                                  : "${_sleepHours.toStringAsFixed(1)}h",
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: textDark,
                                      height: 1.3,
                                    )
                                  : GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: textDark,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.touch_app_rounded,
                  size: 13,
                  color: textMuted.withValues(alpha: 0.8),
                ),
                const SizedBox(width: 5),
                Text(
                  isUrdu
                      ? "تفصیلات دیکھنے کے لیے دائرے یا اعداد و شمار پر ٹیپ کریں"
                      : "Tap rings or stats to switch focus",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                          color: textMuted,
                          height: 1.3,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: textMuted,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // ROUTINE: 2. HEALTH DIARY SECTION (Interactive Monthly Calendar Grid)
  // ===========================================================================
  Widget _buildHealthDiarySection([bool isUrdu = false]) {
    final daysInMonth = DateTime(
      _calendarMonth.year,
      _calendarMonth.month + 1,
      0,
    ).day;
    final monthTitle = isUrdu
        ? "${_urduMonthNames[_calendarMonth.month - 1]} ${_calendarMonth.year}"
        : "${_monthNames[_calendarMonth.month - 1]} ${_calendarMonth.year}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isUrdu ? "طبی ڈائری و معمول" : "Health Diary",
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  height: 1.4,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.30),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.55),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Month Header + Full / Partial Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_left,
                          size: 20,
                          color: textDark,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          setState(() {
                            _calendarMonth = DateTime(
                              _calendarMonth.year,
                              _calendarMonth.month - 1,
                              1,
                            );
                            final daysInNew = DateTime(
                              _calendarMonth.year,
                              _calendarMonth.month + 1,
                              0,
                            ).day;
                            if (_selectedCalendarDay > daysInNew) {
                              _selectedCalendarDay = daysInNew;
                            }
                          });
                          _computeCalendarStatus();
                          _loadDayDetails(_selectedCalendarDay);
                        },
                      ),
                      const SizedBox(width: 4),
                      Text(
                        monthTitle,
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: textDark,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: textDark,
                              ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: textDark,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          setState(() {
                            _calendarMonth = DateTime(
                              _calendarMonth.year,
                              _calendarMonth.month + 1,
                              1,
                            );
                            final daysInNew = DateTime(
                              _calendarMonth.year,
                              _calendarMonth.month + 1,
                              0,
                            ).day;
                            if (_selectedCalendarDay > daysInNew) {
                              _selectedCalendarDay = daysInNew;
                            }
                          });
                          _computeCalendarStatus();
                          _loadDayDetails(_selectedCalendarDay);
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: primaryPink,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isUrdu ? "مکمل" : "Full",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                              ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: goldBeige,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isUrdu ? "نامکمل" : "Partial",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                              ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Interactive Calendar Grid
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(daysInMonth, (index) {
                  final day = index + 1;
                  final status = _calendarStatus[day] ?? "none";
                  final isSelected = day == _selectedCalendarDay;

                  Color circleBg;
                  Color textColor;

                  if (status == "full") {
                    circleBg = primaryPink;
                    textColor = Colors.white;
                  } else if (status == "partial") {
                    circleBg = goldBeige;
                    textColor = textDark;
                  } else {
                    circleBg = Colors.white.withValues(alpha: 0.40);
                    textColor = textMuted;
                  }

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCalendarDay = day;
                      });
                      _loadDayDetails(day);
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: circleBg,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: coralRose, width: 2.2)
                            : null,
                      ),
                      child: Text(
                        "$day",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w900
                              : FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 18),

              // Summary Strip (Sleep, Mood, Doses)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7EEDB).withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildDiarySummaryColumn(
                      isUrdu ? "نیند" : "Sleep",
                      isUrdu
                          ? "${_sleepHours.toStringAsFixed(1)} گھنٹے"
                          : "${_sleepHours.toStringAsFixed(1)}h",
                      isUrdu,
                    ),
                    Container(
                      width: 1,
                      height: 26,
                      color: const Color(0xFFE5DDD0),
                    ),
                    _buildDiarySummaryColumn(
                      isUrdu ? "کیفیت / موڈ" : "Mood",
                      _formatMoodUrdu(_selectedDayMood, isUrdu),
                      isUrdu,
                    ),
                    Container(
                      width: 1,
                      height: 26,
                      color: const Color(0xFFE5DDD0),
                    ),
                    _buildDiarySummaryColumn(
                      isUrdu ? "خوراکیں" : "Doses",
                      _medications.isEmpty
                          ? "0/0"
                          : "$_selectedDayDosesTaken/$_selectedDayDosesTotal",
                      isUrdu,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDiarySummaryColumn(
    String label,
    String value, [
    bool isUrdu = false,
  ]) {
    return Column(
      children: [
        Text(
          label,
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 10,
                  color: textMuted,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: textMuted,
                  fontWeight: FontWeight.w600,
                ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  height: 1.3,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
        ),
      ],
    );
  }

  // ===========================================================================
  // ROUTINE: 3. SLEEP DURATION STEPPER CARD
  // ===========================================================================
  Widget _buildSleepDurationSection([bool isUrdu = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isUrdu ? "نیند کا دورانیہ" : "Sleep Duration",
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  height: 1.4,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.30),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.55),
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Minus Button
                  GestureDetector(
                    onTap: () => _adjustSleep(-0.5),
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: headerGreen,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.remove,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),

                  // Center Sleep Duration Text
                  Column(
                    children: [
                      Text(
                        isUrdu
                            ? "${_sleepHours.toStringAsFixed(1)} گھنٹے"
                            : "${_sleepHours.toStringAsFixed(1)}h",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: textDark,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: textDark,
                              ),
                      ),
                      Text(
                        isUrdu ? "گھنٹے سوئے" : "Asleep",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                              ),
                      ),
                    ],
                  ),

                  // Plus Button
                  GestureDetector(
                    key: const ValueKey('sleep_increment_button'),
                    onTap: () => _adjustSleep(0.5),
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: headerGreen,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Center(
                        child: Icon(Icons.add, color: Colors.white, size: 26),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                isUrdu
                    ? "دورانیہ کم یا زیادہ کرنے کے لیے بٹن دبائیں"
                    : "Tap buttons to adjust duration",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 10.5,
                        color: textMuted,
                        height: 1.3,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: textMuted,
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // ROUTINE: 4. MEDICATION TRACKER SECTION
  // ===========================================================================
  Widget _buildMedicationTrackerSection([bool isUrdu = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isUrdu ? "ادویات کا ریکارڈ و یاددہانی" : "Medication Tracker",
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  height: 1.4,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
        ),
        const SizedBox(height: 12),

        if (_medications.isEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.32),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 1.0,
              ),
            ),
            child: Center(
              child: Text(
                isUrdu
                    ? "ابھی کوئی دوائی شیڈول نہیں کی گئی۔\nنیچے '+ نئی دوائی شامل کریں' پر ٹیپ کر کے یاددہانی سیٹ کریں۔"
                    : "No medications scheduled yet.\nTap '+ Add New Medication' below to set a reminder.",
                textAlign: TextAlign.center,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textMuted,
                        height: 1.5,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textMuted,
                        height: 1.4,
                      ),
              ),
            ),
          ),

        // Medication Cards
        ..._medications.asMap().entries.map((entry) {
          final idx = entry.key;
          final med = entry.value;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.32),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                // Beige square container with medicine icon
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7EEDB).withValues(alpha: 0.70),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.medication_rounded,
                      color: primaryPink,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Name & dosage / time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.name,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: textDark,
                          decoration: med.isTaken
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isUrdu
                            ? "${med.dosage} • ${med.time.replaceAll('AM', 'صبح').replaceAll('PM', 'شام')}"
                            : "${med.dosage} • ${med.time}",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: textMuted,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: textMuted,
                              ),
                      ),
                    ],
                  ),
                ),

                // Interactive Checkmark button [ ✓ ]
                GestureDetector(
                  onTap: () => _toggleMedicationTaken(idx),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: med.isTaken
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFF7F5F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.check,
                      color: med.isTaken
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFB0A79E),
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Interactive Cross button [ ✕ ]
                GestureDetector(
                  onTap: () => _toggleMedicationSkipped(idx),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: med.isSkipped
                          ? const Color(0xFFFFEBEE)
                          : const Color(0xFFF7F5F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.close,
                      color: med.isSkipped
                          ? primaryPink
                          : const Color(0xFFB0A79E),
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Delete button [ 🗑 ]
                GestureDetector(
                  onTap: () async {
                    final medId = med.id.contains('__')
                        ? med.id.split('__').first
                        : med.id;
                    await MedicineService.instance.deleteMedicine(medId);
                    await _loadMedicationsFromService();
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F5F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFB0A79E),
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),

        // Add New Medication Button Card
        GestureDetector(
          onTap: () => _openAddMedicationDialog(isUrdu),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: coralRose.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: coralRose.withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: coralRose.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Icon(Icons.add, color: coralRose, size: 20),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  isUrdu ? "نئی دوائی شامل کریں" : "Add New Medication",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: coralRose,
                          height: 1.3,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: textDark,
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 3. INFANT TRACKING VIEW (Dynamic WHO Percentile Graph & Reference Sections)
  // ===========================================================================
  Widget _buildInfantTrackingView([bool isUrdu = false]) {
    return Stack(
      children: [
        // PROMINENT PINK & GREEN WATERCOLOR BLOBS
        _buildVisibleBackgroundArt(),

        // Scrollable content matching Reference Screenshots 1, 2, and 3
        ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // 1. DYNAMIC & INTERACTIVE HERO WEIGHT PERCENTILE CARD
            _buildInteractiveHeroPercentileCard(isUrdu),

            const SizedBox(height: 20),

            // 2. GROWTH HISTORY SECTION (Reference Screenshot 1 & 2)
            _buildGrowthHistorySection(isUrdu),

            const SizedBox(height: 22),

            // 3. RECENT FEEDINGS SECTION (Reference Screenshot 2 & 3)
            _buildRecentFeedingsSection(isUrdu),

            const SizedBox(height: 22),

            // 4. DEVELOPMENTAL MILESTONES SECTION (Reference Screenshot 3)
            _buildDevelopmentalMilestonesSection(isUrdu),
          ],
        ),
      ],
    );
  }

  // ===========================================================================
  // INFANT: 1. DYNAMIC & INTERACTIVE HERO PERCENTILE CARD
  // ===========================================================================
  Widget _buildInteractiveHeroPercentileCard([bool isUrdu = false]) {
    final hasData = _growthHistory.isNotEmpty;
    final activeRecord =
        (_selectedChartPointIndex != null &&
            _selectedChartPointIndex! < _growthHistory.length)
        ? _growthHistory[_selectedChartPointIndex!]
        : (hasData ? _growthHistory.last : null);

    String metricName;
    String metricValue;
    String subtitleText;
    int percentile = 50;

    switch (_selectedMetric) {
      case GrowthMetric.weight:
        metricName = isUrdu ? "وزن کا چارٹ" : "Weight Percentile";
        metricValue = activeRecord != null
            ? (isUrdu
                  ? "${activeRecord.weightKg.toStringAsFixed(1)} کلوگرام"
                  : "${activeRecord.weightKg.toStringAsFixed(1)} kg")
            : "-- kg";
        percentile = activeRecord?.weightPercentile ?? 50;
        subtitleText = activeRecord != null
            ? (isUrdu
                  ? "موجودہ: $metricValue (${activeRecord.weightPercentile}واں پرسنٹائل)"
                  : "Current: $metricValue (${activeRecord.weightPercentile}th Percentile)")
            : (isUrdu
                  ? "ابھی کوئی پیمائش درج نہیں کی گئی"
                  : "No measurements logged yet");
        break;
      case GrowthMetric.length:
        metricName = isUrdu ? "قد / لمبائی کا چارٹ" : "Length Percentile";
        metricValue = activeRecord != null
            ? (isUrdu
                  ? "${activeRecord.lengthCm.toStringAsFixed(1)} سینٹی میٹر"
                  : "${activeRecord.lengthCm.toStringAsFixed(1)} cm")
            : "-- cm";
        percentile = activeRecord?.lengthPercentile ?? 50;
        subtitleText = activeRecord != null
            ? (isUrdu
                  ? "موجودہ: $metricValue (${activeRecord.lengthPercentile}واں پرسنٹائل)"
                  : "Current: $metricValue (${activeRecord.lengthPercentile}th Percentile)")
            : (isUrdu
                  ? "ابھی کوئی پیمائش درج نہیں کی گئی"
                  : "No measurements logged yet");
        break;
      case GrowthMetric.headCircumference:
        metricName = isUrdu ? "سر کے گھیراؤ کا چارٹ" : "Head Circ. Percentile";
        metricValue = activeRecord != null
            ? (isUrdu
                  ? "${activeRecord.headCircumferenceCm.toStringAsFixed(1)} سینٹی میٹر"
                  : "${activeRecord.headCircumferenceCm.toStringAsFixed(1)} cm")
            : "-- cm";
        percentile = activeRecord?.headCircumferencePercentile ?? 50;
        subtitleText = activeRecord != null
            ? (isUrdu
                  ? "موجودہ: $metricValue (${activeRecord.headCircumferencePercentile}واں پرسنٹائل)"
                  : "Current: $metricValue (${activeRecord.headCircumferencePercentile}th Percentile)")
            : (isUrdu
                  ? "ابھی کوئی پیمائش درج نہیں کی گئی"
                  : "No measurements logged yet");
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [headerGreen, Color(0xFF38573D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: headerGreen.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Metric Selector Pills (Pink & Beige)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metricName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        color: navBeige,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Metric switcher dropdown/pill
              Container(
                height: 30,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xFF28402B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildMetricChip(
                      GrowthMetric.weight,
                      isUrdu ? "وزن" : "Wt",
                      isUrdu,
                    ),
                    _buildMetricChip(
                      GrowthMetric.length,
                      isUrdu ? "قد" : "Len",
                      isUrdu,
                    ),
                    _buildMetricChip(
                      GrowthMetric.headCircumference,
                      isUrdu ? "سر" : "HC",
                      isUrdu,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Clinical Alert Banner (Clinical Protocol)
          if (activeRecord != null && (percentile < 3 || percentile > 97)) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                final alerts = GrowthAlertEvaluator.evaluateRecord(
                  activeRecord,
                );
                if (alerts.isNotEmpty) {
                  _showGrowthClinicalAlertDialog(alerts);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE8E9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFDC6A73),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFDC6A73),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isUrdu
                            ? "طبی مشورہ: ماہر اطفال سے معائنہ تجویز کیا جاتا ہے (< P3 / > P97)"
                            : "Clinical Advisory: Pediatric assessment advised (< P3 / > P97)",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF882B33),
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF882B33),
                              ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFFDC6A73),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 10),

          // Interactive WHO Percentile Curve Chart
          SizedBox(
            height: 102,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onTapDown: (details) {
                    final tappedIdx = _findNearestChartIndex(
                      details.localPosition,
                      constraints.biggest,
                      _growthHistory,
                    );
                    setState(() {
                      _selectedChartPointIndex = tappedIdx;
                    });
                  },
                  child: CustomPaint(
                    size: Size(constraints.maxWidth, 102),
                    painter: _InteractiveWhoChartPainter(
                      history: _growthHistory,
                      metric: _selectedMetric,
                      selectedIndex: _selectedChartPointIndex,
                      lineColor: navBeige,
                      haloColor: coralRose,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          // "+ Log Growth" Button
          GestureDetector(
            onTap: () => _openLogGrowthDialog(isUrdu),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 14, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    isUrdu ? "نئی پیمائش درج کریں" : "Log Growth",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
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

  Widget _buildMetricChip(
    GrowthMetric metric,
    String label, [
    bool isUrdu = false,
  ]) {
    final isSelected = _selectedMetric == metric;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedMetric = metric;
        _selectedChartPointIndex = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? warmBeige : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? textDark : const Color(0xFFB8A8AC),
          ),
        ),
      ),
    );
  }

  int _findNearestChartIndex(
    Offset pos,
    Size size,
    List<BabyGrowthRecord> list,
  ) {
    if (list.length <= 1) return 0;
    final step = size.width / (list.length - 1);
    final idx = (pos.dx / step).round().clamp(0, list.length - 1);
    return (list.length - 1) - idx;
  }

  // ===========================================================================
  // INFANT: 2. GROWTH HISTORY SECTION
  // ===========================================================================
  Widget _buildGrowthHistorySection([bool isUrdu = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isUrdu ? "نشوونما کی تاریخ" : "Growth History",
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  height: 1.4,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
        ),
        const SizedBox(height: 12),
        if (_growthHistory.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 1.0,
              ),
            ),
            child: Center(
              child: Text(
                isUrdu
                    ? "ابھی کوئی پیمائش درج نہیں کی گئی۔\nبے بی کا وزن اور لمبائی درج کرنے کے لیے اوپر بٹن دبائیں۔"
                    : "No growth measurements logged yet.\nTap '+ Log Growth' above to record your baby's weight and length.",
                textAlign: TextAlign.center,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF9AA29D),
                        height: 1.4,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF9AA29D),
                      ),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _growthHistory.length,
            itemBuilder: (context, index) {
              final record = _growthHistory[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.32),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    // Scale / Weight Icon in Beige square
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7EEDB).withValues(alpha: 0.70),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.scale_rounded,
                          color: primaryPink,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Record Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isUrdu ? "وزن کا اندراج" : "Weight Update",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: textDark,
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: textDark,
                                  ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isUrdu
                                ? "${record.weightKg.toStringAsFixed(1)} کلوگرام"
                                : "${record.weightKg.toStringAsFixed(1)} kg",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: textMuted,
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: textMuted,
                                  ),
                          ),
                        ],
                      ),
                    ),

                    // Date
                    Text(
                      _formatRecordDate(record.date, isUrdu: isUrdu),
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF8C938E),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF8C938E),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  String _formatRecordDate(DateTime dt, {bool isUrdu = false}) {
    if (isUrdu) {
      return "${dt.day} ${_urduMonthNames[dt.month - 1]}";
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

  // ===========================================================================
  // INFANT: 3. RECENT FEEDINGS SECTION
  // ===========================================================================
  Widget _buildRecentFeedingsSection([bool isUrdu = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isUrdu ? "حالیہ خوراک / دودھ پلانا" : "Recent Feedings",
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  height: 1.4,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.55),
              width: 1.0,
            ),
          ),
          child: _feedingSessions.isEmpty
              ? Column(
                  children: [
                    Text(
                      isUrdu
                          ? "ابھی کوئی خوراک ریکارڈ نہیں کی گئی"
                          : "No feeding logs yet",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF9AA29D),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF9AA29D),
                            ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => _openLogFeedingDialog(isUrdu),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.add_circle_outline_rounded,
                            size: 18,
                            color: primaryPink,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isUrdu ? "نئی خوراک درج کریں" : "Log New Feeding",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: textDark,
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: textDark,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    ..._feedingSessions.take(3).map((session) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFF7EEDB,
                                ).withValues(alpha: 0.70),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.favorite_rounded,
                                size: 16,
                                color: primaryPink,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _formatFeedingSide(session, isUrdu),
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: textDark,
                                        height: 1.3,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: textDark,
                                      ),
                              ),
                            ),
                            Text(
                              _formatFeedingTime(session, isUrdu),
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 10.5,
                                      color: textMuted,
                                      height: 1.3,
                                    )
                                  : GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: textMuted,
                                    ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => _openLogFeedingDialog(isUrdu),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_circle_outline_rounded,
                            size: 16,
                            color: primaryPink,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isUrdu ? "نئی خوراک درج کریں" : "Log New Feeding",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: textDark,
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: textDark,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  // ===========================================================================
  // INFANT: 4. DEVELOPMENTAL MILESTONES SECTION
  // ===========================================================================
  String _milestoneTitle(DevelopmentalMilestone m, bool isUrdu) {
    if (!isUrdu) return m.title;
    switch (m.id) {
      case "m1":
        return "مسکراہٹ (سوشل سمائل)";
      case "m2":
        return "گردن سنبھالنا";
      case "m3":
        return "کروٹ بدلنا";
      case "m4":
        return "اشیاء دیکھنا اور پکڑنا";
      default:
        return m.title;
    }
  }

  String _milestoneDesc(DevelopmentalMilestone m, bool isUrdu) {
    if (!isUrdu) return "${m.description} • ${m.ageBracket}";
    switch (m.id) {
      case "m1":
        return "لوگوں کو دیکھ کر خوش ہونا • 0 سے 3 ماہ";
      case "m2":
        return "سر کو سیدھا سنبھال کر رکھنا • 0 سے 3 ماہ";
      case "m3":
        return "پیٹ کے بل سے پیٹھ کے بل پلٹنا • 4 سے 6 ماہ";
      case "m4":
        return "چیزوں کو دیکھنا اور تھامنا • 4 سے 6 ماہ";
      default:
        return "${m.description} • ${m.ageBracket}";
    }
  }

  Widget _buildDevelopmentalMilestonesSection([bool isUrdu = false]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isUrdu ? "ترقی کے اہم سنگ میل" : "Developmental Milestones",
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                  height: 1.4,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _milestones.length,
          itemBuilder: (context, index) {
            final milestone = _milestones[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.32),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.55),
                  width: 1.0,
                ),
              ),
              child: GestureDetector(
                onTap: () => _toggleMilestone(milestone.id),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    // Pink & Beige Circular Checkbox (Reference Image 3)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: milestone.isAchieved
                            ? primaryPink
                            : Colors.transparent,
                        border: Border.all(
                          color: milestone.isAchieved
                              ? primaryPink
                              : const Color(0xFFD1C9BE),
                          width: 2,
                        ),
                      ),
                      child: milestone.isAchieved
                          ? const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),

                    // Milestone Title & Subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            milestone.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            milestone.description,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ===========================================================================
  // PROMINENT PINK & GREEN WATERCOLOR BLOBS
  // ===========================================================================
  Widget _buildVisibleBackgroundArt() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            // Top-Left Pink & Green Watercolor Blobs (Prominent & clearly visible)
            Positioned(
              top: -30,
              left: -35,
              width: 380,
              height: 380,
              child: Opacity(
                opacity: 0.65,
                child: Image.asset(
                  'assets/images/organic_blobs.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.topLeft,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),

            // Bottom-Right Green Botanical Watercolor Vector (Brought down and framed)
            Positioned(
              bottom: -45,
              right: -20,
              width: 320,
              height: 330,
              child: Opacity(
                opacity: 0.62,
                child: Image.asset(
                  'assets/images/baby_growth_exact_vector.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomRight,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// ROUTINE MEDICATION HELPER MODEL
// =============================================================================
class _MedicationItem {
  final String id;
  final String name;
  final String dosage;
  final String time;
  bool isTaken;
  bool isSkipped;

  _MedicationItem({
    required this.id,
    required this.name,
    required this.dosage,
    required this.time,
    this.isTaken = false,
    this.isSkipped = false,
  });
}

// =============================================================================
// INTERACTIVE ROUTINE DONUT PROGRESS PAINTER (3 Separate Concentric Rings)
// =============================================================================
class _InteractiveRoutineDonutPainter extends CustomPainter {
  final double medFraction;
  final double hydrationFraction;
  final double sleepFraction;
  final RoutineMetricFocus focus;
  final Color coralRose;
  final Color goldBeige;
  final Color headerGreen;

  _InteractiveRoutineDonutPainter({
    required this.medFraction,
    required this.hydrationFraction,
    required this.sleepFraction,
    required this.focus,
    required this.coralRose,
    required this.goldBeige,
    required this.headerGreen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);

    // 3 Separate concentric ring radii:
    // Outer: radius 47, Middle: radius 37, Inner: radius 27
    const double rOuter = 47.0;
    const double rMiddle = 37.0;
    const double rInner = 27.0;

    // 1. Outer Ring: Medication (coralRose)
    _drawConcentricRing(
      canvas: canvas,
      center: center,
      radius: rOuter,
      fraction: medFraction,
      color: coralRose,
      isFocused: focus == RoutineMetricFocus.medication,
    );

    // 2. Middle Ring: Hydration (goldBeige)
    _drawConcentricRing(
      canvas: canvas,
      center: center,
      radius: rMiddle,
      fraction: hydrationFraction,
      color: goldBeige,
      isFocused: focus == RoutineMetricFocus.hydration,
    );

    // 3. Inner Ring: Sleep (headerGreen)
    _drawConcentricRing(
      canvas: canvas,
      center: center,
      radius: rInner,
      fraction: sleepFraction,
      color: headerGreen,
      isFocused: focus == RoutineMetricFocus.sleep,
    );
  }

  void _drawConcentricRing({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double fraction,
    required Color color,
    required bool isFocused,
  }) {
    final strokeW = (focus == RoutineMetricFocus.overall)
        ? 6.2
        : (isFocused ? 7.6 : 5.4);

    // Background track circle
    final trackPaint = Paint()
      ..color = isFocused
          ? color.withValues(alpha: 0.28)
          : color.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Active progress arc from top (-pi/2)
    final clamped = fraction.clamp(0.0, 1.0);
    if (clamped > 0.005) {
      final activePaint = Paint()
        ..color = isFocused ? color : color.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round;

      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(
        rect,
        -math.pi / 2,
        clamped * 2 * math.pi,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _InteractiveRoutineDonutPainter oldDelegate) {
    return oldDelegate.medFraction != medFraction ||
        oldDelegate.hydrationFraction != hydrationFraction ||
        oldDelegate.sleepFraction != sleepFraction ||
        oldDelegate.focus != focus;
  }
}

// =============================================================================
// DYNAMIC & INTERACTIVE WHO GROWTH PERCENTILE CHART PAINTER
// =============================================================================
class _InteractiveWhoChartPainter extends CustomPainter {
  final List<BabyGrowthRecord> history;
  final GrowthMetric metric;
  final int? selectedIndex;
  final Color lineColor;
  final Color haloColor;

  const _InteractiveWhoChartPainter({
    required this.history,
    required this.metric,
    required this.selectedIndex,
    required this.lineColor,
    required this.haloColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || history.isEmpty) return;

    // 1. Shaded WHO Percentile Corridor
    final corridorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    final corridorPath = Path();
    corridorPath.moveTo(0, size.height * 0.74);
    corridorPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.60,
      size.width,
      size.height * 0.46,
    );
    corridorPath.lineTo(size.width, size.height * 0.22);
    corridorPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.34,
      0,
      size.height * 0.44,
    );
    corridorPath.close();
    canvas.drawPath(corridorPath, corridorPaint);

    // 2. Baseline guide line
    final guidePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, size.height * 0.88),
      Offset(size.width, size.height * 0.88),
      guidePaint,
    );

    // 3. Dynamic Calculation of Points from history
    final reversedList = history.reversed.toList();
    final points = <Offset>[];

    double minVal = double.infinity;
    double maxVal = -double.infinity;

    for (var r in reversedList) {
      double val = (metric == GrowthMetric.weight)
          ? r.weightKg
          : (metric == GrowthMetric.length
                ? r.lengthCm
                : r.headCircumferenceCm);
      if (val < minVal) minVal = val;
      if (val > maxVal) maxVal = val;
    }

    if (minVal == maxVal) {
      minVal -= 1.0;
      maxVal += 1.0;
    }

    final double padY = size.height * 0.18;
    final double availH = size.height - (padY * 2);

    for (int i = 0; i < reversedList.length; i++) {
      final r = reversedList[i];
      double val = (metric == GrowthMetric.weight)
          ? r.weightKg
          : (metric == GrowthMetric.length
                ? r.lengthCm
                : r.headCircumferenceCm);

      final dx = reversedList.length > 1
          ? (i / (reversedList.length - 1)) * size.width
          : size.width * 0.5;

      final norm = (val - minVal) / (maxVal - minVal);
      final dy = (size.height - padY) - (norm * availH);
      points.add(Offset(dx, dy));
    }

    // 4. Draw Trajectory Curve
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }
    canvas.drawPath(linePath, linePaint);

    // 5. Draw Interactive Point Dots
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final originalIdx = (reversedList.length - 1) - i;
      final isSelected = selectedIndex == originalIdx;
      final isLast = i == points.length - 1;

      if (isSelected || isLast) {
        // Glowing Halo
        final glowPaint = Paint()
          ..color = haloColor.withValues(alpha: isSelected ? 0.6 : 0.35)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(pt, isSelected ? 10.0 : 7.5, glowPaint);
      }

      // Inner Solid Dot
      final dotPaint = Paint()
        ..color = isSelected ? haloColor : const Color(0xFFFFFDF8)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pt, isSelected ? 5.5 : 4.0, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _InteractiveWhoChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.metric != metric ||
        oldDelegate.history.length != history.length;
  }
}
