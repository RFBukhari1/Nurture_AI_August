import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/activity_catalogue.dart';
import '../models/activity.dart';
import '../models/epds_assessment.dart';
import '../models/initial_questionnaire_result.dart';
import '../repositories/activity_repository.dart';
import '../repositories/epds_repository.dart';
import '../repositories/initial_questionnaire_repository.dart';
import '../services/epds_service.dart';
import '../services/explainable_wellness_service.dart';
import '../services/progress_pdf_service.dart';
import '../services/app_language_service.dart';
import '../widgets/explainable_wellness_card.dart';
import '../widgets/language_toggle_pill.dart';
import 'activities_screen.dart';
import 'epds_quiz_screen.dart';
import 'epds_result_screen.dart';
import 'home_dashboard_screen.dart';
import 'initial_questionnaire_screen.dart';

/// Screen 10: Progress Dashboard ("your progress")
/// Features:
/// - Exact typography, colors, scaling, and zero-overlap layout.
/// - Segmented toggle: [ EPDS Clinical Trend | Questionnaire Result ].
/// - Doctor-shareable PDF export report via [ProgressPdfService].
/// - EPDS Clinical Trend:
///   - Real-time EPDS assessment scores & history from SQLite / Firestore.
///   - Date Range Filter: Last 30 Days | 3 Months | All Time.
///   - Animated graph line transition (smooth easeInOut line drawing).
///   - Score progression with clinical threshold lines (Low 0-9, Mod 10-12, High 13-30).
///   - Latest score summary, Item 10 alert, and history timeline.
///   - Coping activity category engagement bar chart from SQLite completions.
/// - Questionnaire Result:
///   - Personalized support domain profile (0.0–1.0 continuous signals).
///   - Explicit goals, coping preferences, support needs, stressors/triggers, and tone.
///   - Dual-assessment link to personalized coping toolkit activities.
/// - Interactive back button returning to Home Dashboard screen.
class ProgressDashboardScreen extends StatefulWidget {
  const ProgressDashboardScreen({super.key});

  @override
  State<ProgressDashboardScreen> createState() => _ProgressDashboardScreenState();
}

class _ProgressDashboardScreenState extends State<ProgressDashboardScreen> {
  int _selectedView = 0; // 0: EPDS Clinical Trend, 1: Questionnaire Result
  List<EpdsAssessment> _epdsHistory = [];
  List<ActivityCompletion> _activityCompletions = [];
  InitialQuestionnaireResult? _latestQuestionnaire;
  ExplainableWellnessReport? _xaiReport;
  bool _isLoading = true;
  bool _isExportingPdf = false;
  int _selectedDateFilter = 2; // 0: 30 Days, 1: 3 Months, 2: All Time

  // Harmonious Pink & Green Palette
  static const Color forestGreen = Color(0xFF2C3E2D);
  static const Color matchaGreen = Color(0xFF638466);
  static const Color coralRose = Color(0xFFDC6A73);
  static const Color roseMist = Color(0xFFFDF1F2);
  static const Color petalLinen = Color(0xFFF7EFE8);
  static const Color backgroundColor = Color(0xFFFAF6F0);

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      // First attempt to load real user EPDS history from Firestore (UID isolated)
      List<EpdsAssessment> epdsHistory = [];
      try {
        epdsHistory = await EpdsService.instance.getAssessmentHistory();
      } catch (firestoreError) {
        debugPrint('[ProgressDashboard] Firestore EPDS fetch: $firestoreError');
      }

      // Fallback to local SQLite if offline or empty
      if (epdsHistory.isEmpty) {
        final epdsRepo = LocalEpdsRepository();
        epdsHistory = await epdsRepo.getAssessmentHistory();
      }

      final qRepo = LocalInitialQuestionnaireRepository();
      final latestQ = await qRepo.getLatestResult();

      // Load coping activity completions from SQLite
      List<ActivityCompletion> activityCompletions = [];
      try {
        final actRepo = LocalActivityRepository();
        activityCompletions = await actRepo.getCompletionHistory(limit: 100);
      } catch (actError) {
        debugPrint('[ProgressDashboard] Activity completion fetch: $actError');
      }

      // Run Hybrid MLP + Bayesian Explainable Wellness Engine
      ExplainableWellnessReport? xaiReport;
      try {
        xaiReport = await ExplainableWellnessService.instance.evaluate(
          epdsHistory: epdsHistory,
          questionnaire: latestQ,
        );
      } catch (xaiError) {
        debugPrint('[ProgressDashboard] XAI evaluation error: $xaiError');
      }

      if (mounted) {
        setState(() {
          _epdsHistory = epdsHistory;
          _activityCompletions = activityCompletions;
          _latestQuestionnaire = latestQ;
          _xaiReport = xaiReport;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Filters EPDS assessments based on selected date filter chip
  List<EpdsAssessment> get _filteredEpdsHistory {
    if (_selectedDateFilter == 2) {
      return _epdsHistory; // All Time
    }
    final now = DateTime.now();
    final cutoff = _selectedDateFilter == 0
        ? now.subtract(const Duration(days: 30))
        : now.subtract(const Duration(days: 90));

    final filtered = _epdsHistory.where((a) => a.completedAt.isAfter(cutoff)).toList();
    // If filter yields nothing, fallback to at least showing available history so user isn't stuck with blank graph
    return filtered.isNotEmpty ? filtered : _epdsHistory;
  }

  Future<void> _exportDoctorReport() async {
    if (_isExportingPdf) return;
    setState(() => _isExportingPdf = true);

    try {
      await ProgressPdfService.instance.exportAndPrintReport(
        context,
        epdsHistory: _epdsHistory,
        questionnaireResult: _latestQuestionnaire,
        activityCompletions: _activityCompletions,
      );
    } catch (e) {
      if (mounted) {
        final isUrdu = AppLanguageService.instance.isUrdu;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            width: 340,
            content: Text(
              isUrdu ? "پی ڈی ایف بنانے میں مسئلہ: $e" : "Error generating PDF: $e",
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(fontSize: 12, color: Colors.white, height: 1.4)
                  : GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: coralRose,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  void _navigateBackToHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
      );
    }
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final month = months[dt.month - 1];
    final day = dt.day;
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$month $day, ${dt.year} • $hour:$minute $ampm';
  }

  String _formatShortDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  String _formatRiskName(EpdsRiskLevel level, [bool isUrdu = false]) {
    if (isUrdu) {
      switch (level) {
        case EpdsRiskLevel.low:
          return "پرسکون / معمول";
        case EpdsRiskLevel.moderate:
          return "درمیانہ اثر";
        case EpdsRiskLevel.high:
          return "کافی دباؤ";
        case EpdsRiskLevel.critical:
          return "فوری توجہ درکار";
      }
    }
    switch (level) {
      case EpdsRiskLevel.low:
        return "Low Risk";
      case EpdsRiskLevel.moderate:
        return "Moderate Risk";
      case EpdsRiskLevel.high:
        return "High Risk";
      case EpdsRiskLevel.critical:
        return "Critical Risk";
    }
  }

  Color _getRiskColor(EpdsRiskLevel level) {
    switch (level) {
      case EpdsRiskLevel.low:
        return const Color(0xFF4A7250);
      case EpdsRiskLevel.moderate:
        return const Color(0xFF638466);
      case EpdsRiskLevel.high:
        return const Color(0xFFD67554);
      case EpdsRiskLevel.critical:
        return const Color(0xFFDC6A73);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;
        return PopScope(
          canPop: true,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _navigateBackToHome();
            }
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFECE7DF),
            body: Center(
              child: Container(
              constraints: const BoxConstraints(
                maxWidth: 430,
                maxHeight: 932,
              ),
              width: double.infinity,
              height: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: backgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 25,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // LAYER 0: Full-Bleed Misty Blossom Valley Watercolor Backdrop
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/results_blossom_valley_bg.jpg',
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),

                  // LAYER 1: Ultra-subtle vignette so the landscape remains vivid & clear
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.05),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.08),
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // LAYER 4: Main Content Column
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),

                          // Top Navigation Bar: Clean Back Button (Left), Urdu Toggle (Right)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _InteractiveIconButton(
                                icon: Icons.arrow_back_ios_new_rounded,
                                onTap: _navigateBackToHome,
                              ),
                              const LanguageTogglePill(isDarkHeader: false),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Header Headline with Quick Actions (Export PDF, New Test)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(
                                    isUrdu ? "آپ کی\nپیش رفت" : "your\nprogress",
                                    maxLines: 2,
                                    softWrap: false,
                                    style: isUrdu
                                        ? GoogleFonts.notoNastaliqUrdu(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w700,
                                            color: forestGreen,
                                            height: 1.45,
                                          )
                                        : GoogleFonts.cormorantGaramond(
                                            fontSize: 34,
                                            fontWeight: FontWeight.w700,
                                            color: forestGreen,
                                            height: 1.05,
                                            letterSpacing: -0.4,
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(top: 6.0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Export PDF button
                                    GestureDetector(
                                      onTap: _isExportingPdf ? null : _exportDoctorReport,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.55),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: matchaGreen.withValues(alpha: 0.35),
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.04),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (_isExportingPdf)
                                              const SizedBox(
                                                width: 13,
                                                height: 13,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: forestGreen,
                                                ),
                                              )
                                            else
                                              const Icon(
                                                Icons.picture_as_pdf_outlined,
                                                size: 15,
                                                color: forestGreen,
                                              ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _isExportingPdf
                                                  ? (isUrdu ? "تیار ہو رہی ہے..." : "Exporting...")
                                                  : (isUrdu ? "پی ڈی ایف" : "Export PDF"),
                                              style: isUrdu
                                                  ? GoogleFonts.notoNastaliqUrdu(
                                                      fontSize: 10.5,
                                                      fontWeight: FontWeight.w700,
                                                      color: forestGreen,
                                                      height: 1.3,
                                                    )
                                                  : GoogleFonts.plusJakartaSans(
                                                      fontSize: 11.5,
                                                      fontWeight: FontWeight.w700,
                                                      color: forestGreen,
                                                    ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (_selectedView == 0) ...[
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () async {
                                          await Navigator.of(context).push(
                                            MaterialPageRoute(builder: (context) => const EpdsQuizScreen()),
                                          );
                                          _loadDashboardData();
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                          decoration: BoxDecoration(
                                            color: roseMist.withValues(alpha: 0.72),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: coralRose.withValues(alpha: 0.3),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: coralRose.withValues(alpha: 0.08),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.add_circle_outline_rounded,
                                                size: 15,
                                                color: coralRose,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                isUrdu ? "نیا ٹیسٹ" : "New Test",
                                                style: isUrdu
                                                    ? GoogleFonts.notoNastaliqUrdu(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w700,
                                                        color: coralRose,
                                                        height: 1.3,
                                                      )
                                                    : GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w700,
                                                        color: coralRose,
                                                      ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Subtitle
                          Text(
                            isUrdu
                                ? "آپ اپنے لیے وقت نکال رہی ہیں، یہی سب سے اہم ہے۔"
                                : "You are showing up.\nThat matters.",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2B302C),
                                    height: 1.6,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2B302C),
                                    height: 1.35,
                                  ),
                          ),

                          const SizedBox(height: 14),

                          // Segmented View Switcher: [ EPDS Clinical Trend | Questionnaire Result ]
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.34),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.60),
                                width: 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildViewTabButton(
                                    index: 0,
                                    label: isUrdu ? "ای پی ڈی ایس رجحان" : "EPDS Clinical Trend",
                                    icon: Icons.insights_rounded,
                                    isUrdu: isUrdu,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: _buildViewTabButton(
                                    index: 1,
                                    label: isUrdu ? "سوالنامے کا نتیجہ" : "Questionnaire Result",
                                    icon: Icons.assignment_outlined,
                                    isUrdu: isUrdu,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Direct "View Initial Questionnaire" Button
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context)
                                    .push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const InitialQuestionnaireScreen(),
                                      ),
                                    )
                                    .then((_) => _loadDashboardData());
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: forestGreen,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.48),
                                side: BorderSide(
                                  color: matchaGreen.withValues(alpha: 0.42),
                                  width: 1.1,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.quiz_outlined,
                                size: 17,
                                color: forestGreen,
                              ),
                              label: Text(
                                isUrdu
                                    ? "ابتدائی سوالنامہ دیکھیں"
                                    : "View Initial Questionnaire",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: forestGreen,
                                        height: 1.4,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: forestGreen,
                                      ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Active View Container
                          Expanded(
                            child: _selectedView == 0
                                ? _buildEpdsTrendView(isUrdu)
                                : _buildInitialQuestionnaireView(isUrdu),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

  /// Builds a segmented tab button
  Widget _buildViewTabButton({
    required int index,
    required String label,
    required IconData icon,
    bool isUrdu = false,
  }) {
    final isSelected = _selectedView == index;
    return GestureDetector(
      onTap: () {
        if (_selectedView != index) {
          setState(() {
            _selectedView = index;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? forestGreen : const Color(0xFF6E7570),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? forestGreen : const Color(0xFF6E7570),
                        height: 1.3,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? forestGreen : const Color(0xFF6E7570),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // VIEW 1: EPDS CLINICAL TREND & GRAPH
  // ==========================================
  Widget _buildEpdsTrendView([bool isUrdu = false]) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: forestGreen,
          strokeWidth: 2.5,
        ),
      );
    }

    if (_epdsHistory.isEmpty) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: matchaGreen.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.psychology_alt_outlined,
                  color: matchaGreen,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isUrdu ? "ابھی تک کوئی جائزہ مکمل نہیں ہوا" : "No EPDS Assessments Yet",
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
              const SizedBox(height: 8),
              Text(
                isUrdu
                    ? "اپنے موڈ اور جذباتی صحت کو ٹریک کرنے کے لیے پہلا 10 سوالات کا جائزہ مکمل کریں۔"
                    : "Complete your first Edinburgh Postnatal Depression Scale screening to establish your baseline and monitor your emotional wellbeing over time.",
                textAlign: TextAlign.center,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 11,
                        color: const Color(0xFF555C57),
                        height: 1.45,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: const Color(0xFF555C57),
                        height: 1.45,
                      ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const EpdsQuizScreen()),
                  );
                  _loadDashboardData();
                },
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(
                  isUrdu ? "ای پی ڈی ایس جائزہ لیں" : "Take EPDS Assessment",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: forestGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final latest = _epdsHistory.first;
    final prev = _epdsHistory.length > 1 ? _epdsHistory[1] : null;

    final String trendText;
    final IconData trendIcon;
    final Color trendColor;

    if (prev == null) {
      trendText = isUrdu ? "ابتدائی جائزے کی بنیاد" : "Initial Screening Baseline";
      trendIcon = Icons.insights_rounded;
      trendColor = forestGreen;
    } else if (latest.totalScore < prev.totalScore) {
      final diff = prev.totalScore - latest.totalScore;
      trendText = isUrdu
          ? "بہتری (-$diff پوائنٹس پچھلے جائزے سے)"
          : "Improving (-$diff pts from last screening)";
      trendIcon = Icons.trending_down_rounded;
      trendColor = const Color(0xFF4A7250);
    } else if (latest.totalScore == prev.totalScore) {
      trendText = isUrdu
          ? "مستحکم (پچھلے جائزے کے برابر)"
          : "Steady (Unchanged from last screening)";
      trendIcon = Icons.trending_flat_rounded;
      trendColor = const Color(0xFF638466);
    } else {
      final diff = latest.totalScore - prev.totalScore;
      trendText = isUrdu
          ? "پہلے سے زیادہ (+$diff پوائنٹس اضافہ)"
          : "Elevated (+$diff pts from last screening)";
      trendIcon = Icons.trending_up_rounded;
      trendColor = coralRose;
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // HYBRID EXPLAINABLE AI (MLP + BAYESIAN + COUNTERFACTUAL XAI) CARD
        if (_xaiReport != null)
          ExplainableWellnessCard(
            report: _xaiReport!,
            isUrdu: isUrdu,
          ),

        // CARD A: Latest Score & Risk Overview
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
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
                    isUrdu ? "حالیہ جائزہ" : "Latest Assessment",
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getRiskColor(latest.riskLevel).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getRiskColor(latest.riskLevel).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      _formatRiskName(latest.riskLevel, isUrdu).toUpperCase(),
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: _getRiskColor(latest.riskLevel),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: _getRiskColor(latest.riskLevel),
                              letterSpacing: 0.5,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    "${latest.totalScore}",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: forestGreen,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isUrdu ? "/ 30" : "/ 30",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF8F9990),
                    ),
                  ),
                  const Spacer(),
                  // Clinical result button
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => EpdsResultScreen(
                            assessment: latest,
                            totalScore: latest.totalScore,
                            anxietyScore: 0,
                            q10Score: latest.item10Score,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: petalLinen,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFEADFD4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isUrdu ? "تفصیلات دیکھیں" : "View Details",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: forestGreen,
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: forestGreen,
                                  ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            isUrdu ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
                            size: 10,
                            color: forestGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _formatDate(latest.completedAt),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: const Color(0xFF8F9990),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: trendColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(trendIcon, size: 15, color: trendColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        trendText,
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: trendColor,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: trendColor,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              if (latest.item10Score > 0) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: coralRose.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: coralRose.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, size: 16, color: coralRose),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          isUrdu
                              ? "سوال 10 مثبت: خود کو نقصان پہنچانے کے خیالات کی نشاندہی۔ براہ کرم اپنے معالج یا ہیلپ لائن سے رابطہ کریں۔"
                              : "Item 10 positive: Self-harm thoughts indicated. Please reach out to your healthcare provider or crisis helpline.",
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: coralRose,
                                  height: 1.35,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: coralRose,
                                  height: 1.35,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        // CARD B: EPDS Score Trend Graph with Animated Transition
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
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
                    isUrdu ? "اسکور کا تسلسل اور رجحان" : "Score Progression",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: forestGreen,
                            height: 1.4,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: forestGreen,
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3ECEE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      isUrdu ? "حد: 0–30" : "Range: 0–30",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF7A827B),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF7A827B),
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                isUrdu
                    ? "طبی حدود: 0–9 پرسکون • 10–12 درمیانہ • 13–30 کافی/فوری توجہ"
                    : "Clinical zones: 0–9 Low • 10–12 Moderate • 13–30 High/Critical",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 9.5,
                        color: const Color(0xFF8F9990),
                        height: 1.3,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        color: const Color(0xFF8F9990),
                      ),
              ),
              const SizedBox(height: 12),

              // Date Range Filter Chips
              Row(
                children: [
                  _buildDateFilterChip(0, isUrdu ? "30 دن" : "30 Days"),
                  const SizedBox(width: 6),
                  _buildDateFilterChip(1, isUrdu ? "3 مہینے" : "3 Months"),
                  const SizedBox(width: 6),
                  _buildDateFilterChip(2, isUrdu ? "مکمل وقت" : "All Time"),
                ],
              ),

              const SizedBox(height: 14),

              // Animated Graph Line
              SizedBox(
                height: 160,
                width: double.infinity,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey('progress_trend_${_filteredEpdsHistory.length}_${_filteredEpdsHistory.first.totalScore}_$_selectedDateFilter'),
                  tween: Tween<double>(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeInOutCubic,
                  builder: (context, progress, child) {
                    return CustomPaint(
                      painter: _EpdsTrendChartPainter(
                        assessments: _filteredEpdsHistory,
                        progress: progress,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // Dates legend below graph
              if (_filteredEpdsHistory.length > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatShortDate(_filteredEpdsHistory.last.completedAt),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF8F9990),
                      ),
                    ),
                    Text(
                      _formatShortDate(_filteredEpdsHistory.first.completedAt),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: forestGreen,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // CARD C: Coping Activity Engagement Bar Chart
        _buildCopingActivityEngagementCard(isUrdu),

        const SizedBox(height: 16),

        // CARD D: Assessment History Timeline
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isUrdu
                    ? "جائزوں کی تاریخ (${_epdsHistory.length})"
                    : "Screening History (${_epdsHistory.length})",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: forestGreen,
                        height: 1.4,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: forestGreen,
                      ),
              ),
              const SizedBox(height: 12),
              ..._epdsHistory.map((assessment) {
                final isCurrent = assessment.assessmentId == latest.assessmentId;
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => EpdsResultScreen(
                          assessment: assessment,
                          totalScore: assessment.totalScore,
                          anxietyScore: 0,
                          q10Score: assessment.item10Score,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? matchaGreen.withValues(alpha: 0.08)
                          : const Color(0xFFFAF7F2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCurrent
                            ? matchaGreen.withValues(alpha: 0.3)
                            : const Color(0xFFEFE7DC),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _getRiskColor(assessment.riskLevel),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatDate(assessment.completedAt),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: forestGreen,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatRiskName(assessment.riskLevel, isUrdu),
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 9.5,
                                        color: _getRiskColor(assessment.riskLevel),
                                        fontWeight: FontWeight.w700,
                                        height: 1.3,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        color: _getRiskColor(assessment.riskLevel),
                                        fontWeight: FontWeight.w700,
                                      ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "${assessment.totalScore} / 30",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: forestGreen,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          isUrdu ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                          size: 16,
                          color: const Color(0xFF9EABA1),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateFilterChip(int index, String label) {
    final isSelected = _selectedDateFilter == index;
    return GestureDetector(
      onTap: () {
        if (_selectedDateFilter != index) {
          setState(() {
            _selectedDateFilter = index;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? forestGreen : const Color(0xFFF0EAE1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF6B746D),
          ),
        ),
      ),
    );
  }

  /// Builds a visual breakdown bar chart of completed coping activities by category
  Widget _buildCopingActivityEngagementCard([bool isUrdu = false]) {
    // Tally completions by category
    final Map<String, int> counts = {};
    for (final c in _activityCompletions) {
      final act = ActivityCatalogue.getById(c.activityId);
      final catLabel = act != null ? _humanizeCategory(act.category, isUrdu) : (isUrdu ? "فلاح و بہبود" : "Wellness");
      counts[catLabel] = (counts[catLabel] ?? 0) + 1;
    }

    final totalCompleted = _activityCompletions.length;
    final sortedEntries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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
                isUrdu ? "ٹول کٹ سرگرمیوں کا ریکارڈ" : "Coping Toolkit Engagement",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: forestGreen,
                        height: 1.4,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: forestGreen,
                      ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: matchaGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isUrdu ? "$totalCompleted مکمل" : "$totalCompleted Completed",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: matchaGreen,
                          height: 1.3,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: matchaGreen,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isUrdu
                ? "مختلف اقسام میں مکمل کی گئی پرسکون سرگرمیاں:"
                : "Evidence-informed micro-interventions completed across categories:",
            style: isUrdu
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 9.5,
                    color: const Color(0xFF8F9990),
                    height: 1.3,
                  )
                : GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    color: const Color(0xFF8F9990),
                  ),
          ),
          const SizedBox(height: 14),

          if (totalCompleted == 0)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEFE7DC)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.self_improvement_rounded, color: matchaGreen, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isUrdu
                          ? "ابھی تک کوئی مشق مکمل نہیں ہوئی۔ 1 تا 5 منٹ کی آسان سرگرمیوں کے لیے ٹول کٹ دیکھیں۔"
                          : "No coping exercises logged yet. Visit Activities to explore 1-5 minute gentle practices.",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 10.5,
                              color: const Color(0xFF6B746D),
                              height: 1.4,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: const Color(0xFF6B746D),
                            ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            ...sortedEntries.take(5).map((entry) {
              final double ratio = totalCompleted > 0 ? (entry.value / totalCompleted).clamp(0.0, 1.0) : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 9.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: forestGreen,
                          ),
                        ),
                        Text(
                          "${entry.value} (${(ratio * 100).toInt()}%)",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: matchaGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Stack(
                        children: [
                          Container(
                            height: 7,
                            width: double.infinity,
                            color: const Color(0xFFF0EBE1),
                          ),
                          FractionallySizedBox(
                            widthFactor: ratio,
                            child: Container(
                              height: 7,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    matchaGreen.withValues(alpha: 0.8),
                                    matchaGreen,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  String _humanizeCategory(ActivityCategory cat, [bool isUrdu = false]) {
    if (isUrdu) {
      switch (cat) {
        case ActivityCategory.mood:
          return "موڈ کی بہتری";
        case ActivityCategory.anxiety:
          return "بے چینی میں کمی";
        case ActivityCategory.overwhelm:
          return "دباؤ سے نجات اور سکون";
        case ActivityCategory.sleep:
          return "نیند اور آرام";
        case ActivityCategory.thoughts:
          return "ذہنی یکسوئی اور گراؤنڈنگ";
        case ActivityCategory.maternalConfidence:
          return "ماں کا اعتماد";
        case ActivityCategory.bonding:
          return "بچے سے محبت اور لگاؤ";
        case ActivityCategory.socialSupport:
          return "سماجی سہارا";
        case ActivityCategory.relationships:
          return "شریک حیات کا تعاون";
        case ActivityCategory.physicalWellbeing:
          return "جسمانی بحالی";
        case ActivityCategory.creativeExpression:
          return "تخلیقی سرگرمیاں";
        case ActivityCategory.cognitiveLearning:
          return "ذہنی تازگی";
      }
    }
    switch (cat) {
      case ActivityCategory.mood:
        return "Mood Lift";
      case ActivityCategory.anxiety:
        return "Anxiety Relief";
      case ActivityCategory.overwhelm:
        return "Overwhelm & Calming";
      case ActivityCategory.sleep:
        return "Sleep & Rest";
      case ActivityCategory.thoughts:
        return "Cognitive Grounding";
      case ActivityCategory.maternalConfidence:
        return "Maternal Confidence";
      case ActivityCategory.bonding:
        return "Infant Bonding";
      case ActivityCategory.socialSupport:
        return "Social Support";
      case ActivityCategory.relationships:
        return "Partner Dynamics";
      case ActivityCategory.physicalWellbeing:
        return "Physical Recovery";
      case ActivityCategory.creativeExpression:
        return "Creative Expression";
      case ActivityCategory.cognitiveLearning:
        return "Cognitive & Learning";
    }
  }

  // ==========================================
  // VIEW 2: INITIAL QUESTIONNAIRE RESULT
  // ==========================================
  Widget _buildInitialQuestionnaireView([bool isUrdu = false]) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: forestGreen),
      );
    }
    if (_latestQuestionnaire == null) {
      return _buildEmptyQuestionnaireView(isUrdu);
    }
    return _buildPopulatedQuestionnaireView(_latestQuestionnaire!, isUrdu);
  }

  /// Empty state when user has not yet completed the Initial Questionnaire
  Widget _buildEmptyQuestionnaireView([bool isUrdu = false]) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 60),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: const Color(0xFF829474).withValues(alpha: 0.3),
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFF829474).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.assignment_outlined,
                    color: forestGreen,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isUrdu ? "ابھی تک کوئی جائزہ ریکارڈ نہیں ہوا" : "No Check-in Recorded Yet",
                textAlign: TextAlign.center,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: forestGreen,
                        height: 1.3,
                      )
                    : GoogleFonts.cormorantGaramond(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: forestGreen,
                        height: 1.15,
                      ),
              ),
              const SizedBox(height: 10),
              Text(
                isUrdu
                    ? "3 منٹ کا ابتدائی جائزہ مکمل کریں تاکہ نرچر اے آئی آپ کے لیے ذاتی جذباتی معاونت، اہداف اور سرگرمیاں ترتیب دے سکے۔"
                    : "Complete your 3-minute initial check-in so NurtureAI can personalize your emotional support profile, goals, and coping activities.",
                textAlign: TextAlign.center,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 11.5,
                        height: 1.5,
                        color: const Color(0xFF555C57),
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        height: 1.4,
                        color: const Color(0xFF555C57),
                      ),
              ),
              const SizedBox(height: 18),
              _buildCheckInHighlight(
                Icons.check_circle_outline_rounded,
                isUrdu ? "ذاتی معاونتی شعبوں کا پروفائل (0.0 تا 1.0 اشارے)" : "Personalized support domain profile (0.0–1.0 signals)",
              ),
              const SizedBox(height: 8),
              _buildCheckInHighlight(
                Icons.check_circle_outline_rounded,
                isUrdu ? "مصدقہ پرسکون سرگرمیوں کی تجاویز" : "Evidence-informed coping toolkit recommendations",
              ),
              const SizedBox(height: 8),
              _buildCheckInHighlight(
                Icons.check_circle_outline_rounded,
                isUrdu ? "مکمل غیر جانبدارانہ، محفوظ اور پُروقار ماحول" : "Gentle, respectful, and completely non-judgmental",
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: forestGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const InitialQuestionnaireScreen(),
                      ),
                    ).then((_) => _loadDashboardData());
                  },
                  child: Text(
                    isUrdu ? "ابتدائی جائزہ شروع کریں (3 منٹ)" : "Start Initial Check-in (3 min)",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckInHighlight(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: matchaGreen, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: const Color(0xFF434A44),
            ),
          ),
        ),
      ],
    );
  }

  /// Populated state showing the user's completed Initial Questionnaire profile
  Widget _buildPopulatedQuestionnaireView(InitialQuestionnaireResult q, [bool isUrdu = false]) {
    final topDomains = q.domainProfile.topDomainSignals(limit: 3);
    final dateStr =
        "${q.completedAt.day} ${_monthName(q.completedAt.month)} ${q.completedAt.year}";

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 60),
      children: [
        // 1. Overview & Timestamp Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF829474).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      isUrdu ? "جائزہ پروفائل" : "Check-in Profile",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: forestGreen,
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: forestGreen,
                            ),
                    ),
                  ),
                  Text(
                    dateStr,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF7A847B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                isUrdu ? "آپ کی ذاتی معاونت کے اشارے" : "Your Personalization Signals",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: forestGreen,
                        height: 1.4,
                      )
                    : GoogleFonts.cormorantGaramond(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: forestGreen,
                        height: 1.1,
                      ),
              ),
              const SizedBox(height: 4),
              Text(
                isUrdu
                    ? "آپ کے جوابات سے حاصل کردہ اشارے تاکہ روزمرہ کی سرگرمیوں کو آپ کے لیے موزوں بنایا جا سکے۔ یہ حتمی طبی تشخیص نہیں ہیں۔"
                    : "Continuous signals (0.0–1.0) derived from your responses to personalize daily coping activities. Not clinical diagnostic thresholds.",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 11,
                        height: 1.45,
                        color: const Color(0xFF5A635B),
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        height: 1.35,
                        color: const Color(0xFF5A635B),
                      ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: forestGreen,
                        side: const BorderSide(color: Color(0xFF829474), width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(
                        isUrdu ? "جائزہ اپ ڈیٹ کریں" : "Update Check-in",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const InitialQuestionnaireScreen(),
                          ),
                        ).then((_) => _loadDashboardData());
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 2. Safety Snapshot Notice (if flagged)
        if (q.safetyState.hasSafetyConcern) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFDECEE),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: coralRose.withValues(alpha: 0.4),
                width: 1.2,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, color: coralRose, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu ? "معاونتی اطلاع" : "Support Notice",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF7A242A),
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF7A242A),
                              ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isUrdu
                            ? "آپ کے جائزے میں نگہداشت کی ضرورت محسوس ہوئی ہے۔ پیشہ ورانہ مدد اور ہیلپ لائنز ہر وقت دستیاب ہیں۔"
                            : "Your check-in indicated safety or crisis needs. Professional support contacts are available whenever you need them.",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 10.5,
                                color: const Color(0xFF7A242A),
                                height: 1.4,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: const Color(0xFF7A242A),
                                height: 1.35,
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // 3. Top Support Focus Areas
        if (topDomains.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFE28B57), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      isUrdu ? "اہم ترجیحی شعبے" : "Primary Focus Areas",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: forestGreen,
                              height: 1.4,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: forestGreen,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isUrdu
                      ? "آپ کے جائزے کے سب سے نمایاں شعبے:"
                      : "Domains with the highest signal magnitude from your check-in:",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 10.5,
                          color: const Color(0xFF6B746D),
                          height: 1.3,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: const Color(0xFF6B746D),
                        ),
                ),
                const SizedBox(height: 14),
                ...topDomains.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: _buildDomainSignalBar(
                      name: _domainDisplayName(entry.key, isUrdu),
                      signal: entry.value,
                      isTop: true,
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // 4. All 10 Support Domains Profile
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isUrdu ? "تمام معاونتی شعبے" : "All Support Domains",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: forestGreen,
                        height: 1.4,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: forestGreen,
                      ),
              ),
              const SizedBox(height: 4),
              Text(
                isUrdu
                    ? "تمام 10 شعبوں میں معاونت کے اشارے:"
                    : "Continuous 0.0–1.0 signals across all 10 maternal support areas:",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 10.5,
                        color: const Color(0xFF6B746D),
                        height: 1.3,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFF6B746D),
                      ),
              ),
              const SizedBox(height: 14),
              _buildDomainSignalBar(name: _domainDisplayName("mood", isUrdu), signal: q.domainProfile.mood),
              const SizedBox(height: 10),
              _buildDomainSignalBar(name: _domainDisplayName("anxiety", isUrdu), signal: q.domainProfile.anxiety),
              const SizedBox(height: 10),
              _buildDomainSignalBar(name: _domainDisplayName("overwhelm", isUrdu), signal: q.domainProfile.overwhelm),
              const SizedBox(height: 10),
              _buildDomainSignalBar(name: _domainDisplayName("sleep", isUrdu), signal: q.domainProfile.sleep),
              const SizedBox(height: 10),
              _buildDomainSignalBar(name: _domainDisplayName("cognitive", isUrdu), signal: q.domainProfile.cognitive),
              const SizedBox(height: 10),
              _buildDomainSignalBar(name: _domainDisplayName("maternal", isUrdu), signal: q.domainProfile.maternal),
              const SizedBox(height: 10),
              _buildDomainSignalBar(name: _domainDisplayName("bonding", isUrdu), signal: q.domainProfile.bonding),
              const SizedBox(height: 10),
              _buildDomainSignalBar(name: _domainDisplayName("social", isUrdu), signal: q.domainProfile.social),
              const SizedBox(height: 10),
              _buildDomainSignalBar(name: _domainDisplayName("relationship", isUrdu), signal: q.domainProfile.relationship),
              const SizedBox(height: 10),
              _buildDomainSignalBar(name: _domainDisplayName("physical", isUrdu), signal: q.domainProfile.physical),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 5. Personalization Insights (Goals, Coping, Needs, Triggers, Tone)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isUrdu ? "ذاتی بصیرتیں و ترجیحات" : "Personalization Insights",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: forestGreen,
                        height: 1.4,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: forestGreen,
                      ),
              ),
              const SizedBox(height: 12),

              // Goals (Q29)
              if (q.userGoals.isNotEmpty) ...[
                _buildInsightSection(
                  title: isUrdu ? "آپ کے بیان کردہ اہداف:" : "Your Stated Goals (Q29):",
                  items: q.userGoals.map(_humanizeGoal).toList(),
                  chipColor: const Color(0xFF829474).withValues(alpha: 0.14),
                  textColor: forestGreen,
                ),
                const SizedBox(height: 12),
              ],

              // Coping Preferences (Q27)
              if (q.copingPreferences.isNotEmpty) ...[
                _buildInsightSection(
                  title: isUrdu ? "کیا چیز آپ کو سکون دیتی ہے:" : "What Helps You Cope (Q27):",
                  items: q.copingPreferences.map(_humanizeCoping).toList(),
                  chipColor: const Color(0xFFD48B68).withValues(alpha: 0.14),
                  textColor: const Color(0xFF6E391F),
                ),
                const SizedBox(height: 12),
              ],

              // Support Needs (Q20)
              if (q.supportNeeds.isNotEmpty) ...[
                _buildInsightSection(
                  title: isUrdu ? "آپ کی سب سے بڑی ضرورت:" : "What You Need Most (Q20):",
                  items: q.supportNeeds.map(_humanizeNeed).toList(),
                  chipColor: const Color(0xFF7B6888).withValues(alpha: 0.14),
                  textColor: const Color(0xFF3B2C47),
                ),
                const SizedBox(height: 12),
              ],

              // Triggers (Q28)
              if (q.triggers.isNotEmpty) ...[
                _buildInsightSection(
                  title: isUrdu ? "دباؤ یا پریشانی کے اسباب:" : "Current Stressors & Triggers (Q28):",
                  items: q.triggers.map(_humanizeTrigger).toList(),
                  chipColor: const Color(0xFFDC6A73).withValues(alpha: 0.14),
                  textColor: const Color(0xFF6B1D23),
                ),
                const SizedBox(height: 12),
              ],

              // Preferences (Q30-Q32)
              _buildInsightSection(
                title: isUrdu ? "بات چیت کی ترجیحات:" : "Communication Preferences:",
                items: [
                  "${isUrdu ? 'لہجہ:' : 'Tone:'} ${q.personalizationSettings.tonePreference}",
                  "${isUrdu ? 'جائزہ:' : 'Check-in:'} ${q.personalizationSettings.checkInPreference}",
                  "${isUrdu ? 'انداز:' : 'Style:'} ${q.personalizationSettings.interactionPreference}",
                ],
                chipColor: const Color(0xFF555C57).withValues(alpha: 0.10),
                textColor: const Color(0xFF2C332D),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 6. Action to Activities
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF233B27),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: Color(0xFFE5C07B), size: 22),
                  const SizedBox(width: 8),
                  Text(
                    isUrdu ? "ذاتی پرسکون ٹول کٹ" : "Personalized Coping Toolkit",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.4,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                isUrdu
                    ? "نرچر اے آئی آپ کے جائزے کی بنیاد پر آپ کے لیے مفید اور پرسکون سرگرمیاں منتخب کرتا ہے۔"
                    : "NurtureAI combines your check-in profile with your emotional wellbeing screening to curate evidence-informed coping practices.",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 11,
                        height: 1.45,
                        color: const Color(0xFFECE7DF),
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        height: 1.35,
                        color: const Color(0xFFECE7DF),
                      ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF233B27),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(23),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ActivitiesScreen(),
                      ),
                    );
                  },
                  child: Text(
                    isUrdu ? "ذاتی سرگرمیاں دیکھیں" : "Explore Personalized Activities",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDomainSignalBar({
    required String name,
    required double signal,
    bool isTop = false,
  }) {
    final clamped = signal.clamp(0.0, 1.0);
    final percent = (clamped * 100).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                name,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: isTop ? FontWeight.w700 : FontWeight.w600,
                  color: const Color(0xFF2C332D),
                ),
              ),
            ),
            Text(
              "$percent%",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isTop ? coralRose : forestGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: isTop ? 9 : 7,
            backgroundColor: const Color(0xFFEDE6DC),
            valueColor: AlwaysStoppedAnimation<Color>(
              isTop
                  ? (clamped > 0.5 ? coralRose : const Color(0xFFE28B57))
                  : const Color(0xFF829474),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightSection({
    required String title,
    required List<String> items,
    required Color chipColor,
    required Color textColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF6B746D),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: items.map((item) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: chipColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                item,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _domainDisplayName(String key, [bool isUrdu = false]) {
    if (isUrdu) {
      switch (key.toLowerCase()) {
        case 'mood':
          return 'جذباتی کیفیت و اداسی';
        case 'anxiety':
          return 'بے چینی اور گھبراہٹ';
        case 'overwhelm':
          return 'ذہنی دباؤ اور الجھن';
        case 'sleep':
          return 'نیند میں خلل';
        case 'cognitive':
          return 'ذہنی یکسوئی اور سوچیں';
        case 'maternal':
          return 'ماں کا اعتماد';
        case 'bonding':
          return 'بچے سے محبت اور لگاؤ';
        case 'social':
          return 'سماجی رابطہ و تعاون';
        case 'relationship':
          return 'شریک حیات کا تعاون';
        case 'physical':
          return 'جسمانی بحالی';
        default:
          return key;
      }
    }
    switch (key.toLowerCase()) {
      case 'mood':
        return 'Emotional Heaviness (Mood)';
      case 'anxiety':
        return 'Worry & Tension (Anxiety)';
      case 'overwhelm':
        return 'Mental Overwhelm';
      case 'sleep':
        return 'Sleep Disruption';
      case 'cognitive':
        return 'Mental Clarity & Fog';
      case 'maternal':
        return 'Maternal Confidence';
      case 'bonding':
        return 'Infant Bonding';
      case 'social':
        return 'Social Connection';
      case 'relationship':
        return 'Partner & Relationship';
      case 'physical':
        return 'Physical Recovery';
      default:
        return key;
    }
  }

  String _humanizeGoal(String raw) {
    final clean = raw.replaceAll(RegExp(r'^GOAL_'), '').replaceAll('_', ' ').toLowerCase();
    switch (clean) {
      case 'lift mood':
      case 'lift_mood':
        return 'Lift mood';
      case 'calm anxiety':
      case 'calm_anxiety':
        return 'Calm anxiety';
      case 'improve sleep':
      case 'improve_sleep':
        return 'Improve sleep';
      case 'feel less overwhelmed':
      case 'feel_less_overwhelmed':
        return 'Feel less overwhelmed';
      case 'feel less alone':
      case 'feel_less_alone':
        return 'Feel less alone';
      case 'bond with baby':
      case 'bond_with_baby':
        return 'Bond with baby';
      case 'more patient':
      case 'more_patient':
        return 'Feel more patient';
      case 'physical recovery':
      case 'physical_recovery':
        return 'Physical recovery';
      case 'clarity focus':
      case 'clarity_focus':
        return 'Clarity & focus';
      case 'just survive':
      case 'just_survive':
        return 'One day at a time';
      default:
        return raw.replaceAll('_', ' ');
    }
  }

  String _humanizeCoping(String raw) {
    final clean = raw.replaceAll(RegExp(r'^COPING_'), '').replaceAll('_', ' ').toLowerCase();
    switch (clean) {
      case 'talking':
        return 'Talking';
      case 'crying':
        return 'Crying / Releasing';
      case 'walking':
        return 'Walking outdoors';
      case 'distraction':
        return 'Distraction';
      case 'quiet':
        return 'Quiet time';
      case 'praying':
        return 'Prayer / Meditation';
      case 'music':
        return 'Music';
      case 'exercise':
        return 'Gentle movement';
      case 'reading':
        return 'Reading';
      case 'rest':
        return 'Rest';
      default:
        return raw.replaceAll('_', ' ');
    }
  }

  String _humanizeNeed(String raw) {
    final clean = raw.replaceAll(RegExp(r'^NEED_'), '').replaceAll('_', ' ').toLowerCase();
    switch (clean) {
      case 'listening':
        return 'Someone to listen';
      case 'practical baby help':
      case 'baby help':
        return 'Baby care help';
      case 'chores help':
        return 'Household help';
      case 'reassurance':
        return 'Reassurance';
      case 'medical guidance':
        return 'Professional guidance';
      case 'alone time':
        return 'Time for myself';
      default:
        return raw.replaceAll('_', ' ');
    }
  }

  String _humanizeTrigger(String raw) {
    final clean = raw.replaceAll(RegExp(r'^TRIGGER_'), '').replaceAll('_', ' ').toLowerCase();
    switch (clean) {
      case 'poor sleep':
      case 'sleep':
        return 'Lack of sleep';
      case 'baby crying':
        return 'Baby crying / fussing';
      case 'relationship problems':
      case 'relationship':
        return 'Relationship strain';
      case 'loneliness':
        return 'Feeling alone';
      case 'financial':
        return 'Financial stress';
      case 'body recovery':
        return 'Physical discomfort';
      default:
        return raw.replaceAll('_', ' ');
    }
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return (month >= 1 && month <= 12) ? months[month - 1] : '';
  }
}

/// Interactive Back / Icon button with smooth press animation
class _InteractiveIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _InteractiveIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  State<_InteractiveIconButton> createState() =>
      _InteractiveIconButtonState();
}

class _InteractiveIconButtonState extends State<_InteractiveIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              widget.icon,
              color: const Color(0xFF233B27),
              size: 17,
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter for the EPDS detailed score trend graph with animated line transition
class _EpdsTrendChartPainter extends CustomPainter {
  final List<EpdsAssessment> assessments;
  final double progress;

  _EpdsTrendChartPainter({
    required this.assessments,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (assessments.isEmpty) return;

    // Y coordinate mapping: score 30 at top (0.12 * h), score 0 at bottom (0.88 * h)
    final double topY = size.height * 0.12;
    final double bottomY = size.height * 0.88;
    final double chartHeight = bottomY - topY;

    double scoreToY(num score) {
      final clamped = score.clamp(0, 30);
      final ratio = clamped / 30.0;
      return bottomY - (ratio * chartHeight);
    }

    // Grid Reference Lines & Labels
    final gridLinePaint = Paint()
      ..color = const Color(0xFFECE5DF)
      ..strokeWidth = 1.0;

    final highThresholdPaint = Paint()
      ..color = const Color(0xFFDC6A73).withValues(alpha: 0.35)
      ..strokeWidth = 1.2;

    final modThresholdPaint = Paint()
      ..color = const Color(0xFF638466).withValues(alpha: 0.35)
      ..strokeWidth = 1.2;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    void drawYLabel(String text, double y, Color color) {
      textPainter.text = TextSpan(
        text: text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(4, y - textPainter.height / 2));
    }

    // Reference lines
    // 30 (Top)
    canvas.drawLine(Offset(28, topY), Offset(size.width, topY), gridLinePaint);
    drawYLabel("30", topY, const Color(0xFF9EABA1));

    // 13 (High threshold)
    final y13 = scoreToY(13);
    canvas.drawLine(Offset(28, y13), Offset(size.width, y13), highThresholdPaint);
    drawYLabel("13", y13, const Color(0xFFDC6A73));

    // 10 (Moderate threshold)
    final y10 = scoreToY(10);
    canvas.drawLine(Offset(28, y10), Offset(size.width, y10), modThresholdPaint);
    drawYLabel("10", y10, const Color(0xFF638466));

    // 0 (Bottom)
    canvas.drawLine(Offset(28, bottomY), Offset(size.width, bottomY), gridLinePaint);
    drawYLabel("0", bottomY, const Color(0xFF9EABA1));

    // Chronological order: oldest to newest
    final chronological = assessments.reversed.toList();
    final points = <Offset>[];
    const double leftMargin = 38.0;
    final double rightMargin = size.width - 12.0;

    if (chronological.length == 1) {
      final y = scoreToY(chronological.first.totalScore);
      // Single point: line spanning across
      points.add(Offset(leftMargin, y));
      points.add(Offset((leftMargin + rightMargin) / 2, y));
      points.add(Offset(rightMargin, y));
    } else {
      final double dxStep = (rightMargin - leftMargin) / (chronological.length - 1);
      for (int i = 0; i < chronological.length; i++) {
        points.add(Offset(leftMargin + i * dxStep, scoreToY(chronological[i].totalScore)));
      }
    }

    // Build the curve / polyline path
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
        ..lineTo(currentEnd.dx, bottomY)
        ..lineTo(points.first.dx, bottomY)
        ..close();

      final paintFill = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFDC6A73).withValues(alpha: 0.22),
            const Color(0xFFDC6A73).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;

      canvas.drawPath(fillPath, paintFill);
    }

    // Draw the main line stroke
    final paintLine = Paint()
      ..color = const Color(0xFFDC6A73)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(extractedPath, paintLine);

    // Draw dots and score labels for revealed points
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
      // In 1-assessment case, the actual data point is the middle point
      if (chronological.length == 1 && i != 1) continue;

      final p = points[i];
      final pointProgress = totalWidth == 0 ? 0.0 : (p.dx - points.first.dx) / totalWidth;

      if (progress >= pointProgress && progress > 0.05) {
        // Draw glow and dot
        canvas.drawCircle(p, 8.0, dotGlowPaint);
        canvas.drawCircle(p, 4.5, dotPaint);
        canvas.drawCircle(p, 4.5, dotBorderPaint);

        // Draw score pill above dot
        final score = chronological.length == 1
            ? chronological.first.totalScore
            : chronological[i].totalScore;

        final scoreText = "$score";
        textPainter.text = TextSpan(
          text: scoreText,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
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
          Offset(p.dx - textPainter.width / 2, p.dy - 16 - textPainter.height / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EpdsTrendChartPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.assessments != assessments;
  }
}

