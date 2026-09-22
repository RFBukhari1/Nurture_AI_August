import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import '../models/baby_growth_record.dart';
import '../services/baby_growth_service.dart';

/// Screen: Baby Growth Tracker ("baby's growth")
/// Recreates Reference Image 2 UI with 100% pixel precision:
/// - Exact typography, colors, scaling, and element placement.
/// - Top-left lowercase serif title: "baby's\ngrowth"
/// - Subtitle: "track every\nbeautiful step."
/// - Left-side height ruler scale (80 cm, 70 cm, 60 cm, 50 cm, 40 cm).
/// - Right & bottom watercolor vector background artwork.
/// - Bottom-right stats card: "This month", "72 cm", "7.2 kg".
/// - Back button navigating directly to Home Dashboard screen.
/// - Interactive scale selection, update bottom sheet modal, and milestone tracking.
class BabyGrowthScreen extends StatefulWidget {
  const BabyGrowthScreen({super.key});

  @override
  State<BabyGrowthScreen> createState() => _BabyGrowthScreenState();
}

class _BabyGrowthScreenState extends State<BabyGrowthScreen> {
  // Baby growth state
  double _currentHeightCm = 72.0;
  double _currentWeightKg = 7.2;
  bool _isDraggingRuler = false;
  final String _selectedMonth = "Month 7";
  final int _selectedMonthNumber = 7;
  bool _isLoading = true;
  final BabyGrowthService _growthService = BabyGrowthService();

  final List<double> _scaleLevels = [80.0, 70.0, 60.0, 50.0, 40.0];

  @override
  void initState() {
    super.initState();
    _loadLatestData();
  }

  Future<void> _loadLatestData() async {
    try {
      final record = await _growthService.getLatestRecord();
      if (record != null && mounted) {
        setState(() {
          _currentHeightCm = record.heightCm;
          _currentWeightKg = record.weightKg;
          _isLoading = false;
        });
      } else {
        if (mounted) setState(() { _isLoading = false; });
      }
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; });
    }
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

  void _openUpdateDialog() {
    double tempHeight = _currentHeightCm;
    double tempWeight = _currentWeightKg;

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
                bottom: MediaQuery.of(context).viewInsets.bottom + 28,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFFAF6EE),
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6CFC4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Update Baby's Growth",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                  ),
                  Text(
                    "Log height & weight for $_selectedMonth",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFF6B726E),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Height Adjuster
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Height",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                      Text(
                        "${tempHeight.toStringAsFixed(0)} cm",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: tempHeight.clamp(35.0, 95.0),
                    min: 35.0,
                    max: 95.0,
                    divisions: 60,
                    activeColor: const Color(0xFF2C3E2D),
                    inactiveColor: const Color(0xFFE2DBD0),
                    onChanged: (val) {
                      setModalState(() {
                        tempHeight = val;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Weight Adjuster
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Weight",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                      Text(
                        "${tempWeight.toStringAsFixed(1)} kg",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: tempWeight.clamp(2.5, 18.0),
                    min: 2.5,
                    max: 18.0,
                    divisions: 155,
                    activeColor: const Color(0xFF2C3E2D),
                    inactiveColor: const Color(0xFFE2DBD0),
                    onChanged: (val) {
                      setModalState(() {
                        tempWeight = val;
                      });
                    },
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        setState(() {
                          _currentHeightCm = tempHeight;
                          _currentWeightKg = tempWeight;
                        });
                        try {
                          await _growthService.saveGrowthRecord(tempHeight, tempWeight, _selectedMonthNumber);
                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: const Color(0xFF2C3E2D),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                content: Text(
                                  "Baby growth logged: ${tempHeight.toStringAsFixed(0)} cm & ${tempWeight.toStringAsFixed(1)} kg 🌸",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to save: ${e.toString()}')),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C3E2D),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        "Save Record",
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
            );
          },
        );
      },
    );
  }

  void _showMilestonesDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color: Color(0xFFFAF6EE),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Growth Milestones 🌿",
              style: GoogleFonts.cormorantGaramond(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C3E2D),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Key steps for baby's current developmental stage:",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: const Color(0xFF6B726E),
              ),
            ),
            const SizedBox(height: 20),
            _buildMilestoneItem("72 cm Milestone", "Sits comfortably without support & reaches for favorite objects."),
            _buildMilestoneItem("Weight Gain", "Healthy double birth weight reached! Energy and motor skills thriving."),
            _buildMilestoneItem("Next Focus (75 cm)", "Standing support & exploratory movements."),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMilestoneItem(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF859567), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2C3E2D),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: const Color(0xFF6B726E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _activeChartTab = "Height";

  void _showGrowthChartsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return StreamBuilder<List<BabyGrowthRecord>>(
          stream: _growthService.getGrowthHistoryStream(),
          builder: (context, snapshot) {
            final records = snapshot.data ?? [];
            return StatefulBuilder(
              builder: (context, setModalState) {
                final textColor = const Color(0xFF2C3E2D);
                final accentColor = const Color(0xFF849467);
                final pinkColor = const Color(0xFFE07A7F);

                // Dynamically build trend list padded to 7 points
                final List<double> defaultHeight = [52.0, 56.5, 60.0, 64.2, 67.5, 70.0, _currentHeightCm];
                final List<double> defaultWeight = [3.4, 4.2, 5.0, 5.8, 6.4, 6.8, _currentWeightKg];
                
                final List<double> heightTrend = List.filled(7, 0.0);
                final List<double> weightTrend = List.filled(7, 0.0);
                for (int i=0; i<7; i++) {
                  final rec = records.firstWhere(
                    (r) => r.monthNumber == (i+1), 
                    orElse: () => BabyGrowthRecord(heightCm: defaultHeight[i], weightKg: defaultWeight[i], monthNumber: i+1, date: DateTime.now())
                  );
                  heightTrend[i] = rec.heightCm;
                  weightTrend[i] = rec.weightKg;
                }

            final isHeight = _activeChartTab == "Height";
            final currentData = isHeight ? heightTrend : weightTrend;
            final minY = isHeight ? 40.0 : 2.0;
            final maxY = isHeight ? 85.0 : 10.0;
            final unit = isHeight ? "cm" : "kg";

            return Container(
              height: 720,
              padding: const EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: 24,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFFAF6EE),
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Center drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6CFC4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Sheet Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "growth history 📈",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.close_rounded, color: Color(0xFF7A827D)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Styled Segment Toggle Bar
                  Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFECE7DF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setModalState(() {
                                _activeChartTab = "Height";
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isHeight ? textColor : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "Height Chart",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isHeight ? Colors.white : const Color(0xFF6B726E),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setModalState(() {
                                _activeChartTab = "Weight";
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: !isHeight ? textColor : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "Weight Chart",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: !isHeight ? Colors.white : const Color(0xFF6B726E),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Custom Paint Trend Line Chart Area
                  Container(
                    height: 160,
                    width: double.infinity,
                    padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
                    child: CustomPaint(
                      painter: _GrowthChartPainter(
                        data: currentData,
                        minY: minY,
                        maxY: maxY,
                        lineColor: accentColor,
                        pointColor: pinkColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // X-Axis Months Labels
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (i) {
                      return SizedBox(
                        width: 40,
                        child: Center(
                          child: Text(
                            "M${i + 1}",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF7A827D),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // Section Header: Monthly Logs
                  Text(
                    "Monthly Records",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Historical Table list
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: 7,
                      separatorBuilder: (context, index) => const Divider(
                        color: Color(0xFFEEE8DF),
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final monthNum = index + 1;
                        final heightVal = heightTrend[index];
                        final weightVal = weightTrend[index];
                        final isCurrent = monthNum == 7;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "Month $monthNum",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                                      color: isCurrent ? textColor : const Color(0xFF6B726E),
                                    ),
                                  ),
                                  if (isCurrent) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: pinkColor.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        "Current",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: pinkColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                "${heightVal.toStringAsFixed(0)} cm   •   ${weightVal.toStringAsFixed(1)} kg",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                                  color: isCurrent ? textColor : const Color(0xFF6B726E),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Section Header: Milestones
                  const Divider(color: Color(0xFFD6CFC4), height: 24),
                  Text(
                    "Milestones",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildMilestoneItem(
                    "${_currentHeightCm.toInt()} cm Milestone", 
                    "Healthy development! Motor skills, sitting support, and interactive growth milestones are thriving."
                  ),
                ],
              ),
            );
          },
        );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE); // Exact warm off-white cream
    const textColor = Color(0xFF2C3E2D); // Deep forest olive green

    return Scaffold(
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
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // LAYER 0: Top-Left Green & Pink Organic Watercolor Blob (Behind Top Text)
              Positioned(
                top: -45,
                left: -35,
                width: 420,
                height: 420,
                child: Opacity(
                  opacity: 0.32,
                  child: IgnorePointer(
                    child: Image.asset(
                      'assets/images/organic_blobs.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.topLeft,
                    ),
                  ),
                ),
              ),

              // LAYER 1: Right & Bottom Exact Image 1 Vector Background Artwork
              Positioned(
                top: 70,
                right: 0,
                bottom: -35,
                width: 380,
                child: IgnorePointer(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/images/baby_growth_exact_vector.png',
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomRight,
                        ),
                      ),
                      Positioned.fill(
                        child: Image.asset(
                          'assets/images/baby_growth_exact_vector.png',
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomRight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // LAYER 1: Top Header Bar with Navigation Back Button
              Positioned(
                top: 50,
                left: 28,
                right: 28,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back Button to Home Dashboard
                    GestureDetector(
                      onTap: _navigateBackToHome,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: textColor,
                          size: 18,
                        ),
                      ),
                    ),

                    // Quick Info / Milestones Icon Button
                    GestureDetector(
                      onTap: _showGrowthChartsSheet,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.insights_rounded,
                          color: textColor,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // LAYER 2: Title & Subtitle (Identical typography & layout to 2nd Image)
              Positioned(
                top: 110,
                left: 28,
                right: 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title: "baby's growth"
                    Text(
                      "baby's",
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                        color: textColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      "growth",
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                        color: textColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Subtitle: "track every beautiful step."
                    Text(
                      "track every",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                        color: textColor,
                      ),
                    ),
                    Text(
                      "beautiful step.",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),

              // LAYER 3: Fully Interactive Left-Side Height Scale Ruler & Drag Slider
              Positioned(
                top: 290,
                left: 28,
                bottom: 110,
                width: 170,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final rulerHeight = constraints.maxHeight;

                    void updateHeightFromLocalY(double localY) {
                      double fraction = (localY / rulerHeight).clamp(0.0, 1.0);
                      double calculatedCm = 80.0 - (fraction * 40.0);
                      setState(() {
                        _currentHeightCm = calculatedCm.roundToDouble();
                      });
                    }

                    double clampedCm = _currentHeightCm.clamp(40.0, 80.0);
                    double currentFraction = (80.0 - clampedCm) / 40.0;
                    double pinTopY = (currentFraction * (rulerHeight - 24)).clamp(0.0, rulerHeight - 24);

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onVerticalDragStart: (details) {
                        setState(() {
                          _isDraggingRuler = true;
                        });
                        updateHeightFromLocalY(details.localPosition.dy);
                      },
                      onVerticalDragUpdate: (details) {
                        updateHeightFromLocalY(details.localPosition.dy);
                      },
                      onVerticalDragEnd: (_) {
                        setState(() {
                          _isDraggingRuler = false;
                        });
                      },
                      onTapDown: (details) {
                        updateHeightFromLocalY(details.localPosition.dy);
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Vertical Ruler Line
                          Positioned(
                            left: 64,
                            top: 10,
                            bottom: 10,
                            child: Container(
                              width: 2,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD6CFC4),
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                          ),

                          // Scale Ticks & Text Labels
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: _scaleLevels.map((cmVal) {
                              final isSelected = (_currentHeightCm - cmVal).abs() < 3.5;
                              return Row(
                                children: [
                                  // Scale Text
                                  SizedBox(
                                    width: 54,
                                    child: Text(
                                      "${cmVal.toInt()} cm",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                                        color: isSelected ? textColor : textColor.withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ),

                                  // Tick Line
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    width: isSelected ? 22 : 16,
                                    height: isSelected ? 3.0 : 1.5,
                                    decoration: BoxDecoration(
                                      color: isSelected ? textColor : const Color(0xFFC5BCAE),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),

                          // Interactive Pin Handle & Sliding Indicator
                          Positioned(
                            left: 51,
                            top: pinTopY,
                            child: Row(
                              children: [
                                // Glowing Circular Drag Handle Pin
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 100),
                                  width: _isDraggingRuler ? 28 : 24,
                                  height: _isDraggingRuler ? 28 : 24,
                                  decoration: BoxDecoration(
                                    color: textColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                    boxShadow: [
                                      BoxShadow(
                                        color: textColor.withValues(alpha: _isDraggingRuler ? 0.45 : 0.25),
                                        blurRadius: _isDraggingRuler ? 12 : 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                // Live Drag Tooltip Badge
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 150),
                                  opacity: _isDraggingRuler ? 1.0 : 0.85,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: textColor,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.12),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      "${_currentHeightCm.toInt()} cm",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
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
                  },
                ),
              ),

              // LAYER 4: Bottom-Right Interactive "This month" Card (Identical UI to 2nd Image)
              Positioned(
                bottom: 100,
                right: 28,
                child: GestureDetector(
                  onTap: _openUpdateDialog,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 165,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 22,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Card Header Text
                        Text(
                          "This month",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Height Text Value
                        Text(
                          "${_currentHeightCm.toStringAsFixed(0)} cm",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Weight Text Value
                        Text(
                          "${_currentWeightKg.toStringAsFixed(1)} kg",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrowthChartPainter extends CustomPainter {
  final List<double> data;
  final double minY;
  final double maxY;
  final Color lineColor;
  final Color pointColor;

  _GrowthChartPainter({
    required this.data,
    required this.minY,
    required this.maxY,
    required this.lineColor,
    required this.pointColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paintLine = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final paintPoint = Paint()
      ..color = pointColor
      ..style = PaintingStyle.fill;

    final paintGrid = Paint()
      ..color = const Color(0xFFEEE8DF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final double widthBetweenPoints = size.width / (data.length - 1);
    final double heightRange = maxY - minY;

    // Draw horizontal grid lines
    const int gridLines = 4;
    for (int i = 0; i <= gridLines; i++) {
      final double y = size.height - (i * size.height / gridLines);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paintGrid);
    }

    final List<Offset> points = [];
    for (int i = 0; i < data.length; i++) {
      final double x = i * widthBetweenPoints;
      final double fraction = (data[i] - minY) / (heightRange == 0 ? 1 : heightRange);
      final double y = size.height - (fraction * size.height);
      points.add(Offset(x, y));
    }

    // Draw lines connecting points
    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paintLine);
    }

    // Draw points
    for (var point in points) {
      canvas.drawCircle(point, 5.0, paintPoint);
      canvas.drawCircle(point, 2.0, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _GrowthChartPainter oldDelegate) => true;
}
