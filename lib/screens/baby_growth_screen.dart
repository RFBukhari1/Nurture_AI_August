import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/baby_tracking_models.dart';
import '../widgets/who_growth_chart_widget.dart';
import 'home_dashboard_screen.dart';

/// Screen: Baby Tracking Hub ("Baby's Growth & Vitals")
/// Comprehensive infant tracking redesigned to include:
/// 1. Infant Weight (kg), Length (cm), and Head Circumference (cm).
/// 2. Interactive WHO Child Growth Standards Percentile Charts (P3, P15, P50, P85, P97).
/// 3. Feeding Sessions (Breastfeeding/Bottle, Start Time, Duration, Side selector: Left/Right/Both).
/// 4. Categorized Developmental Milestones with progress tracking.
class BabyGrowthScreen extends StatefulWidget {
  const BabyGrowthScreen({super.key});

  @override
  State<BabyGrowthScreen> createState() => _BabyGrowthScreenState();
}

class _BabyGrowthScreenState extends State<BabyGrowthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Growth Data State
  late List<BabyGrowthRecord> _growthHistory;
  GrowthMetric _selectedChartMetric = GrowthMetric.weight;

  // Feeding Sessions State
  late List<FeedingSession> _feedingSessions;
  FeedingType _newFeedType = FeedingType.breastfeeding;
  BreastfeedingSide _newFeedSide = BreastfeedingSide.right;
  int _newFeedDurationMinutes = 15;
  int _newFeedLeftMinutes = 8;
  int _newFeedRightMinutes = 7;
  double _newFeedBottleMl = 120.0;
  BottleContent _newFeedBottleContent = BottleContent.breastMilk;
  TimeOfDay _newFeedStartTime = TimeOfDay.now();
  final TextEditingController _feedNotesController = TextEditingController();

  // Milestones State
  late List<DevelopmentalMilestone> _milestones;
  String _selectedMilestoneBracket = "7 - 9 Months";
  MilestoneCategory? _selectedMilestoneCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _growthHistory = WhoGrowthStandards.getInitialGrowthHistory();
    _feedingSessions = WhoGrowthStandards.getInitialFeedingSessions();
    _milestones = WhoGrowthStandards.getInitialMilestones();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _feedNotesController.dispose();
    super.dispose();
  }

  void _navigateBackToHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeDashboardScreen(),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 200),
        ),
      );
    }
  }

  BabyGrowthRecord get _currentRecord =>
      _growthHistory.isNotEmpty ? _growthHistory.last : _growthHistory.first;

  // ===========================================================================
  // GROWTH LOGGING DIALOG
  // ===========================================================================
  void _openLogGrowthDialog() {
    double tempWeight = _currentRecord.weightKg;
    double tempLength = _currentRecord.lengthCm;
    double tempHeadCirc = _currentRecord.headCircumferenceCm;
    int tempMonth = _currentRecord.month;
    final notesController = TextEditingController();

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
                color: Color(0xFFFAF6EE),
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
                      "Log Infant Measurements",
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                    Text(
                      "Record weight, length & head circumference with WHO standards",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: const Color(0xFF6B726E),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // 1. Infant Weight Slider
                    _buildMeasurementInput(
                      label: "Infant Weight",
                      valueDisplay: "${tempWeight.toStringAsFixed(1)} kg",
                      subtitle:
                          "WHO ${WhoGrowthStandards.calculatePercentile(tempMonth, tempWeight, GrowthMetric.weight)}th Percentile",
                      slider: Slider(
                        value: tempWeight.clamp(2.0, 15.0),
                        min: 2.0,
                        max: 15.0,
                        divisions: 130,
                        activeColor: const Color(0xFF2C3E2D),
                        inactiveColor: const Color(0xFFE2DBD0),
                        onChanged: (val) =>
                            setModalState(() => tempWeight = val),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 2. Infant Length Slider
                    _buildMeasurementInput(
                      label: "Infant Length",
                      valueDisplay: "${tempLength.toStringAsFixed(1)} cm",
                      subtitle:
                          "WHO ${WhoGrowthStandards.calculatePercentile(tempMonth, tempLength, GrowthMetric.length)}th Percentile",
                      slider: Slider(
                        value: tempLength.clamp(40.0, 90.0),
                        min: 40.0,
                        max: 90.0,
                        divisions: 100,
                        activeColor: const Color(0xFF859567),
                        inactiveColor: const Color(0xFFE2DBD0),
                        onChanged: (val) =>
                            setModalState(() => tempLength = val),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 3. Head Circumference Slider
                    _buildMeasurementInput(
                      label: "Head Circumference",
                      valueDisplay: "${tempHeadCirc.toStringAsFixed(1)} cm",
                      subtitle:
                          "WHO ${WhoGrowthStandards.calculatePercentile(tempMonth, tempHeadCirc, GrowthMetric.headCircumference)}th Percentile",
                      slider: Slider(
                        value: tempHeadCirc.clamp(30.0, 52.0),
                        min: 30.0,
                        max: 52.0,
                        divisions: 88,
                        activeColor: const Color(0xFFE07A7F),
                        inactiveColor: const Color(0xFFE2DBD0),
                        onChanged: (val) =>
                            setModalState(() => tempHeadCirc = val),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Notes
                    TextField(
                      controller: notesController,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: const Color(0xFF2C3E2D),
                      ),
                      decoration: InputDecoration(
                        hintText: "Optional visit notes (e.g. 7-month pediatrician checkup)",
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: const Color(0xFF9E9E9E),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final newRecord = BabyGrowthRecord(
                            month: tempMonth,
                            date: DateTime.now(),
                            weightKg: double.parse(tempWeight.toStringAsFixed(1)),
                            lengthCm: double.parse(tempLength.toStringAsFixed(1)),
                            headCircumferenceCm:
                                double.parse(tempHeadCirc.toStringAsFixed(1)),
                            notes: notesController.text.trim(),
                          );
                          setState(() {
                            _growthHistory.removeWhere((r) => r.month == tempMonth);
                            _growthHistory.add(newRecord);
                            _growthHistory.sort((a, b) => a.month.compareTo(b.month));
                          });
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: const Color(0xFF2C3E2D),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              content: Text(
                                "Logged: ${newRecord.weightKg} kg, ${newRecord.lengthCm} cm, ${newRecord.headCircumferenceCm} cm (WHO calibrated) 🌸",
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C3E2D),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          "Save Measurements",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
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

  Widget _buildMeasurementInput({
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
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2C3E2D),
                ),
              ),
              Text(
                valueDisplay,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2C3E2D),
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
              color: const Color(0xFF859567),
            ),
          ),
          slider,
        ],
      ),
    );
  }

  // ===========================================================================
  // FEEDING LOGGING METHOD
  // ===========================================================================
  void _saveFeedingSession() {
    final now = DateTime.now();
    final sessionStartTime = DateTime(
      now.year,
      now.month,
      now.day,
      _newFeedStartTime.hour,
      _newFeedStartTime.minute,
    );

    final newSession = FeedingSession(
      id: "feed-${DateTime.now().millisecondsSinceEpoch}",
      type: _newFeedType,
      startTime: sessionStartTime,
      durationMinutes: _newFeedDurationMinutes,
      breastfeedingSide:
          _newFeedType == FeedingType.breastfeeding ? _newFeedSide : null,
      leftDurationMinutes: _newFeedSide == BreastfeedingSide.both
          ? _newFeedLeftMinutes
          : (_newFeedSide == BreastfeedingSide.left
              ? _newFeedDurationMinutes
              : null),
      rightDurationMinutes: _newFeedSide == BreastfeedingSide.both
          ? _newFeedRightMinutes
          : (_newFeedSide == BreastfeedingSide.right
              ? _newFeedDurationMinutes
              : null),
      bottleAmountMl:
          _newFeedType == FeedingType.bottle ? _newFeedBottleMl : null,
      bottleContent:
          _newFeedType == FeedingType.bottle ? _newFeedBottleContent : null,
      notes: _feedNotesController.text.trim(),
    );

    setState(() {
      _feedingSessions.insert(0, newSession);
      _feedNotesController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF2C3E2D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text(
          "Feeding session saved: ${newSession.sideDisplay} 🍼",
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // MILESTONE TOGGLE METHOD
  // ===========================================================================
  void _toggleMilestone(String milestoneId) {
    setState(() {
      final index = _milestones.indexWhere((m) => m.id == milestoneId);
      if (index != -1) {
        final current = _milestones[index];
        final newAchieved = !current.isAchieved;
        _milestones[index] = current.copyWith(
          isAchieved: newAchieved,
          achievedDate: newAchieved ? DateTime.now() : null,
        );

        if (newAchieved) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF859567),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              content: Text(
                "Milestone Celebrated! \"${current.title}\" 🌟",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const pageCanvas = Color(0xFFFAF6EE);
    const outerCanvas = Color(0xFFECE7DF);
    const forestGreen = Color(0xFF2C3E2D);

    return Scaffold(
      backgroundColor: outerCanvas,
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
              // TOP HEADER BAR
              _buildTopBar(forestGreen),

              // SEGMENT TABS (Growth & WHO | Feeding | Milestones)
              _buildSegmentTabs(forestGreen),

              // TAB CONTENT VIEWS
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildGrowthAndWhoView(),
                    _buildFeedingSessionsView(),
                    _buildMilestonesView(),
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
  // 1. TOP HEADER BAR
  // ===========================================================================
  Widget _buildTopBar(Color forestGreen) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back Button
            GestureDetector(
              onTap: _navigateBackToHome,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Color(0xFF2C3E2D),
                  size: 16,
                ),
              ),
            ),

            // Screen Title
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "baby tracking",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: forestGreen,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ),
            ),

            // Quick Log Button
            GestureDetector(
              onTap: _openLogGrowthDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C3E2D),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2C3E2D).withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      "Log",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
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
      ),
    );
  }

  // ===========================================================================
  // 2. SEGMENT TABS BAR
  // ===========================================================================
  Widget _buildSegmentTabs(Color forestGreen) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFECE7DF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: forestGreen,
        unselectedLabelColor: const Color(0xFF6B726E),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        tabs: const [
          Tab(text: "Growth & WHO"),
          Tab(text: "Feeding"),
          Tab(text: "Milestones"),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. TAB 1: GROWTH & WHO PERCENTILES VIEW
  // ===========================================================================
  Widget _buildGrowthAndWhoView() {
    final record = _currentRecord;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      children: [
        // 3 Key Vitals Cards: Weight, Length, Head Circumference
        Row(
          children: [
            // 1. Infant Weight
            Expanded(
              child: _buildVitalMetricCard(
                title: "Infant Weight",
                value: "${record.weightKg.toStringAsFixed(1)} kg",
                percentile: record.weightPercentile,
                icon: Icons.scale_rounded,
                accentColor: const Color(0xFF2C3E2D),
              ),
            ),
            const SizedBox(width: 10),
            // 2. Infant Length
            Expanded(
              child: _buildVitalMetricCard(
                title: "Infant Length",
                value: "${record.lengthCm.toStringAsFixed(1)} cm",
                percentile: record.lengthPercentile,
                icon: Icons.straighten_rounded,
                accentColor: const Color(0xFF859567),
              ),
            ),
            const SizedBox(width: 10),
            // 3. Head Circumference
            Expanded(
              child: _buildVitalMetricCard(
                title: "Head Circ.",
                value: "${record.headCircumferenceCm.toStringAsFixed(1)} cm",
                percentile: record.headCircumferencePercentile,
                icon: Icons.face_rounded,
                accentColor: const Color(0xFFE07A7F),
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // Interactive WHO Growth Percentile Chart Widget
        WhoGrowthChartWidget(
          growthHistory: _growthHistory,
          selectedMetric: _selectedChartMetric,
          onMetricChanged: (metric) {
            setState(() {
              _selectedChartMetric = metric;
            });
          },
        ),

        const SizedBox(height: 18),

        // WHO Clinical Context Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF2ECE1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5DDD0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFF859567),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.favorite_rounded,
                    color: Colors.white, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "WHO Growth Trajectory: Thriving",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "Your baby is growing comfortably within the standard WHO percentile corridor (P15 to P85). Steady upward tracking is the best sign of flourishing health!",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        height: 1.4,
                        color: const Color(0xFF5F6662),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Historical Growth Logs Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Growth Log History",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF2C3E2D),
              ),
            ),
            GestureDetector(
              onTap: _openLogGrowthDialog,
              child: Text(
                "+ Log Measurement",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF859567),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Table of monthly records
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _growthHistory.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, color: Color(0xFFF1ECE4)),
            itemBuilder: (context, index) {
              final rec = _growthHistory[_growthHistory.length - 1 - index];
              final isCurrent = index == 0;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? const Color(0xFF2C3E2D)
                            : const Color(0xFFF3EFE8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          "M${rec.month}",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: isCurrent ? Colors.white : const Color(0xFF2C3E2D),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "Month ${rec.month} Visit",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2C3E2D),
                                ),
                              ),
                              if (isCurrent) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE07A7F)
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    "Latest",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFFE07A7F),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            rec.notes.isNotEmpty ? rec.notes : "Routine checkup",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: const Color(0xFF7A827D),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "${rec.weightKg.toStringAsFixed(1)} kg • ${rec.lengthCm.toStringAsFixed(0)} cm",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2C3E2D),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Head: ${rec.headCircumferenceCm.toStringAsFixed(1)} cm",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF859567),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVitalMetricCard({
    required String title,
    required String value,
    required int percentile,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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
              Icon(icon, color: accentColor, size: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  "$percentile%",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF2C3E2D),
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF7A827D),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4. TAB 2: FEEDING SESSIONS VIEW
  // ===========================================================================
  Widget _buildFeedingSessionsView() {
    final lastSession =
        _feedingSessions.isNotEmpty ? _feedingSessions.first : null;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      children: [
        // Daily Summary Stats Banner
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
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
                  Expanded(
                    child: Text(
                      "Today's Feed Summary",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF859567).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${_feedingSessions.length} Feeds Today",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF859567),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Last Feed Time",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: const Color(0xFF7A827D),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lastSession?.timeFormatted ?? "None yet",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2C3E2D),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Last Side / Mode",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: const Color(0xFF7A827D),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lastSession != null
                              ? (lastSession.type == FeedingType.breastfeeding
                                  ? "${lastSession.breastfeedingSide?.name.toUpperCase()} Breast"
                                  : "Bottle")
                              : "None",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFE07A7F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Interactive Quick Feed Logger
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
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
                "Log Feeding Session",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2C3E2D),
                ),
              ),
              const SizedBox(height: 14),

              // 1. Feeding Type Toggle (Breastfeeding vs Bottle)
              Container(
                height: 40,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EFE8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() =>
                            _newFeedType = FeedingType.breastfeeding),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _newFeedType == FeedingType.breastfeeding
                                ? const Color(0xFF2C3E2D)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "Breastfeeding",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _newFeedType == FeedingType.breastfeeding
                                  ? Colors.white
                                  : const Color(0xFF6B726E),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _newFeedType = FeedingType.bottle),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _newFeedType == FeedingType.bottle
                                ? const Color(0xFF2C3E2D)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "Bottle",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _newFeedType == FeedingType.bottle
                                  ? Colors.white
                                  : const Color(0xFF6B726E),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 2. Specific options depending on feed type
              if (_newFeedType == FeedingType.breastfeeding) ...[
                // Breastfeeding Side Selector (Left | Both | Right)
                Text(
                  "Breastfeeding Side",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2C3E2D),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildSideButton(BreastfeedingSide.left, "Left"),
                    const SizedBox(width: 8),
                    _buildSideButton(BreastfeedingSide.both, "Both Sides"),
                    const SizedBox(width: 8),
                    _buildSideButton(BreastfeedingSide.right, "Right"),
                  ],
                ),
                const SizedBox(height: 16),

                // Duration Slider
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "Session Duration",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "$_newFeedDurationMinutes minutes",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFE07A7F),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _newFeedDurationMinutes.toDouble(),
                  min: 2,
                  max: 60,
                  divisions: 58,
                  activeColor: const Color(0xFFE07A7F),
                  inactiveColor: const Color(0xFFE9E4DC),
                  onChanged: (val) {
                    setState(() {
                      _newFeedDurationMinutes = val.round();
                      if (_newFeedSide == BreastfeedingSide.both) {
                        _newFeedLeftMinutes = _newFeedDurationMinutes ~/ 2;
                        _newFeedRightMinutes =
                            _newFeedDurationMinutes - _newFeedLeftMinutes;
                      }
                    });
                  },
                ),
              ] else ...[
                // Bottle Amount & Type
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        "Milk Amount",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${_newFeedBottleMl.toInt()} ml",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF859567),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _newFeedBottleMl,
                  min: 30,
                  max: 260,
                  divisions: 23,
                  activeColor: const Color(0xFF859567),
                  inactiveColor: const Color(0xFFE9E4DC),
                  onChanged: (val) => setState(() => _newFeedBottleMl = val),
                ),
                const SizedBox(height: 8),

                // Content Toggle (Breast Milk vs Formula)
                Row(
                  children: [
                    _buildBottleContentChip(
                        BottleContent.breastMilk, "Pumped Breast Milk"),
                    const SizedBox(width: 8),
                    _buildBottleContentChip(BottleContent.formula, "Formula"),
                  ],
                ),
              ],

              const SizedBox(height: 14),

              // Start Time Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Start Time",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _newFeedStartTime,
                      );
                      if (picked != null) {
                        setState(() => _newFeedStartTime = picked);
                      }
                    },
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3EFE8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_rounded,
                              size: 14, color: Color(0xFF2C3E2D)),
                          const SizedBox(width: 6),
                          Text(
                            _newFeedStartTime.format(context),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2C3E2D),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Save Feeding Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _saveFeedingSession,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C3E2D),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    "Save Feeding Session",
                    style: GoogleFonts.plusJakartaSans(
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

        const SizedBox(height: 20),

        // Recent Feeding Sessions Header
        Text(
          "Recent Feeding Sessions",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF2C3E2D),
          ),
        ),

        const SizedBox(height: 10),

        // Feeding list
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _feedingSessions.length,
          itemBuilder: (context, index) {
            final session = _feedingSessions[index];
            final isBreast = session.type == FeedingType.breastfeeding;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isBreast
                          ? const Color(0xFFE07A7F).withValues(alpha: 0.15)
                          : const Color(0xFF859567).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isBreast
                          ? Icons.water_drop_rounded
                          : Icons.baby_changing_station_rounded,
                      color: isBreast
                          ? const Color(0xFFE07A7F)
                          : const Color(0xFF859567),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.sideDisplay,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2C3E2D),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          session.notes.isNotEmpty
                              ? session.notes
                              : (isBreast ? "Breastfeeding" : "Bottle feed"),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: const Color(0xFF7A827D),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    session.timeFormatted,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2C3E2D),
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

  Widget _buildSideButton(BreastfeedingSide side, String label) {
    final isSelected = _newFeedSide == side;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _newFeedSide = side),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFE07A7F) : const Color(0xFFF3EFE8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : const Color(0xFF6B726E),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottleContentChip(BottleContent content, String label) {
    final isSelected = _newFeedBottleContent == content;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _newFeedBottleContent = content),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF859567) : const Color(0xFFF3EFE8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : const Color(0xFF6B726E),
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 5. TAB 3: DEVELOPMENTAL MILESTONES VIEW
  // ===========================================================================
  Widget _buildMilestonesView() {
    final brackets = [
      "0 - 3 Months",
      "4 - 6 Months",
      "7 - 9 Months",
      "10 - 12 Months",
    ];

    final filteredMilestones = _milestones.where((m) {
      final matchesBracket = m.ageBracket == _selectedMilestoneBracket;
      final matchesCategory = _selectedMilestoneCategory == null ||
          m.category == _selectedMilestoneCategory;
      return matchesBracket && matchesCategory;
    }).toList();

    final totalInBracket =
        _milestones.where((m) => m.ageBracket == _selectedMilestoneBracket).length;
    final achievedInBracket = _milestones
        .where((m) => m.ageBracket == _selectedMilestoneBracket && m.isAchieved)
        .length;
    final progressFraction =
        totalInBracket > 0 ? (achievedInBracket / totalInBracket) : 0.0;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      children: [
        // Age Bracket Selector Bar
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: brackets.map((bracket) {
              final isSelected = _selectedMilestoneBracket == bracket;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedMilestoneBracket = bracket),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF2C3E2D) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      bracket,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w600,
                        color:
                            isSelected ? Colors.white : const Color(0xFF6B726E),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        // Progress Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$_selectedMilestoneBracket Progress",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF2C3E2D),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "$achievedInBracket of $totalInBracket milestones reached",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: const Color(0xFF859567),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF859567).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: Color(0xFF859567),
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progressFraction,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFECE7DF),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF859567),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildCategoryChip(null, "All"),
              _buildCategoryChip(MilestoneCategory.motor, "Motor"),
              _buildCategoryChip(
                  MilestoneCategory.languageSocial, "Language & Social"),
              _buildCategoryChip(MilestoneCategory.cognitive, "Cognitive"),
              _buildCategoryChip(MilestoneCategory.sensory, "Sensory"),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Milestones List
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredMilestones.length,
          itemBuilder: (context, index) {
            final milestone = filteredMilestones[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Interactive Checkbox
                  GestureDetector(
                    onTap: () => _toggleMilestone(milestone.id),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 28,
                      height: 28,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: milestone.isAchieved
                            ? const Color(0xFF859567)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: milestone.isAchieved
                              ? const Color(0xFF859567)
                              : const Color(0xFFC7BFB3),
                          width: 2,
                        ),
                      ),
                      child: milestone.isAchieved
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 16,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Title, Category & Description
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                milestone.title,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF2C3E2D),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECE7DF),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                milestone.categoryName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF6B726E),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          milestone.description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            height: 1.4,
                            color: const Color(0xFF5F6662),
                          ),
                        ),
                        if (milestone.isAchieved &&
                            milestone.achievedDate != null) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.celebration_rounded,
                                  size: 13, color: Color(0xFFE07A7F)),
                              const SizedBox(width: 4),
                              Text(
                                "Achieved on ${_formatDate(milestone.achievedDate!)}",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFE07A7F),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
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

  Widget _buildCategoryChip(MilestoneCategory? category, String label) {
    final isSelected = _selectedMilestoneCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: GestureDetector(
        onTap: () => setState(() => _selectedMilestoneCategory = category),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF859567)
                : const Color(0xFFECE7DF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : const Color(0xFF6B726E),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return "${months[date.month - 1]} ${date.day}";
  }
}
