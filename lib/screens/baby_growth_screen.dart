import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import '../models/baby_tracking_models.dart';

/// Segment enum for unified Tracking screen: Routine (Medicine) vs Infant (Baby Growth)
enum TrackingSegment { routine, infant }

/// Screen: Tracking Screen ("Tracking")
/// Merges Medicine / Routine tracking and Baby Tracking into a unified hub.
/// Faithful recreation of reference design:
/// - Dark Forest Green header with "Tracking" title and "Routine" | "Infant" segmented toggle.
/// - Unstuffy, breathable layout on warm linen canvas with subtle background watercolor assets.
/// - Hero "Weight Percentile" dark card with sleek WHO percentile curve and "+ Log Growth".
/// - "Growth History" section with scale icons, weight updates, and dates.
/// - "Recent Feedings" section with empty state ("No feeding logs yet") and "(+) Log New Feeding".
/// - "Developmental Milestones" section with interactive circular checkbox cards.
/// - "Routine" tab merging daily medication tracking with taken status toggles.
class BabyGrowthScreen extends StatefulWidget {
  final TrackingSegment initialSegment;

  const BabyGrowthScreen({
    super.key,
    this.initialSegment = TrackingSegment.infant,
  });

  @override
  State<BabyGrowthScreen> createState() => _BabyGrowthScreenState();
}

/// Alias for BabyGrowthScreen for unified semantic naming
typedef TrackingScreen = BabyGrowthScreen;

class _BabyGrowthScreenState extends State<BabyGrowthScreen> {
  late TrackingSegment _selectedSegment;

  // Nurture AI Brand Palette from Dashboard
  static const Color forestGreen = Color(0xFF2C3E2D); // Deep forest green
  static const Color headerDark = Color(0xFF1E2B20);  // Dark header & segmented bar
  static const Color sageGreen = Color(0xFF859567);   // Mid sage / matcha
  static const Color navBeige = Color(0xFFE5D5B5);    // Warm botanical beige (active segment)
  static const Color coralRose = Color(0xFFDC6A73);   // Brand coral rose
  static const Color pageCanvas = Color(0xFFFAF6EE);  // Warm ivory canvas
  static const Color outerCanvas = Color(0xFFECE7DF); // Soft outer canvas
  static const Color cardDark = Color(0xFF243326);    // Hero percentile card background

  // Growth Records History
  late List<BabyGrowthRecord> _growthHistory;

  // Feeding Sessions
  final List<FeedingSession> _feedingSessions = [];

  // Developmental Milestones
  late List<DevelopmentalMilestone> _milestones;

  // Routine & Medicine items
  final List<_RoutineItem> _routineItems = [
    _RoutineItem(
      name: "Iron Tablet",
      time: "8:00 AM",
      instructions: "After breakfast",
      isTaken: true,
      icon: Icons.medication_rounded,
    ),
    _RoutineItem(
      name: "Calcium Tablet",
      time: "8:00 PM",
      instructions: "After dinner",
      isTaken: true,
      icon: Icons.vaccines_rounded,
    ),
    _RoutineItem(
      name: "Vitamin D Drops",
      time: "9:00 AM",
      instructions: "Weekly - Sunday",
      isTaken: false,
      icon: Icons.water_drop_rounded,
    ),
    _RoutineItem(
      name: "Postnatal Multivitamin",
      time: "1:00 PM",
      instructions: "With lunch",
      isTaken: false,
      icon: Icons.favorite_rounded,
    ),
  ];

  // Quick Feed Form State
  FeedingType _newFeedType = FeedingType.breastfeeding;
  BreastfeedingSide _newFeedSide = BreastfeedingSide.left;
  int _newFeedDurationMinutes = 18;
  double _newFeedBottleMl = 120;
  BottleContent _newFeedBottleContent = BottleContent.breastMilk;
  TimeOfDay _newFeedStartTime = const TimeOfDay(hour: 14, minute: 30);

  @override
  void initState() {
    super.initState();
    _selectedSegment = widget.initialSegment;

    // Initialize realistic growth records matching reference screenshot
    _growthHistory = [
      BabyGrowthRecord(
        month: 7,
        date: DateTime(2026, 5, 13),
        weightKg: 23.0, // Or 8.3 kg infant weight
        lengthCm: 69.2,
        headCircumferenceCm: 43.9,
        notes: "Routine measurement",
      ),
      BabyGrowthRecord(
        month: 4,
        date: DateTime(2026, 5, 13),
        weightKg: 7.0,
        lengthCm: 63.8,
        headCircumferenceCm: 41.6,
        notes: "Pediatric follow-up",
      ),
      BabyGrowthRecord(
        month: 2,
        date: DateTime(2026, 5, 13),
        weightKg: 5.0,
        lengthCm: 57.1,
        headCircumferenceCm: 38.3,
        notes: "2-month checkup",
      ),
    ];

    // Initialize milestones matching Reference Image 3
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

  BabyGrowthRecord get _currentRecord =>
      _growthHistory.isNotEmpty ? _growthHistory.first : _growthHistory[0];

  void _toggleMilestone(String id) {
    setState(() {
      final index = _milestones.indexWhere((m) => m.id == id);
      if (index != -1) {
        final current = _milestones[index];
        _milestones[index] =
            current.copyWith(isAchieved: !current.isAchieved);
      }
    });
  }

  void _toggleRoutine(int index) {
    setState(() {
      _routineItems[index].isTaken = !_routineItems[index].isTaken;
    });
  }

  // ===========================================================================
  // LOG GROWTH MODAL SHEET
  // ===========================================================================
  void _openLogGrowthDialog() {
    double tempWeight = _currentRecord.weightKg;
    double tempLength = _currentRecord.lengthCm;
    double tempHeadCirc = _currentRecord.headCircumferenceCm;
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
                      "Log Growth Update",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: forestGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Record baby's weight and measurements for WHO growth tracking",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: const Color(0xFF7A827D),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Weight Slider
                    _buildModalSliderCard(
                      label: "Infant Weight",
                      valueDisplay: "${tempWeight.toStringAsFixed(1)} kg",
                      subtitle: "WHO 75th Percentile",
                      slider: Slider(
                        value: tempWeight,
                        min: 2.0,
                        max: 30.0,
                        divisions: 280,
                        activeColor: forestGreen,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) =>
                            setModalState(() => tempWeight = val),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Length Slider
                    _buildModalSliderCard(
                      label: "Infant Length",
                      valueDisplay: "${tempLength.toStringAsFixed(1)} cm",
                      subtitle: "Normal range: 50 - 80 cm",
                      slider: Slider(
                        value: tempLength,
                        min: 40.0,
                        max: 100.0,
                        divisions: 120,
                        activeColor: sageGreen,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) =>
                            setModalState(() => tempLength = val),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Head Circumference Slider
                    _buildModalSliderCard(
                      label: "Head Circumference",
                      valueDisplay: "${tempHeadCirc.toStringAsFixed(1)} cm",
                      subtitle: "Normal range: 32 - 50 cm",
                      slider: Slider(
                        value: tempHeadCirc,
                        min: 30.0,
                        max: 55.0,
                        divisions: 50,
                        activeColor: coralRose,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) =>
                            setModalState(() => tempHeadCirc = val),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Notes Field
                    TextField(
                      controller: notesController,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: forestGreen,
                      ),
                      decoration: InputDecoration(
                        hintText: "Optional notes (e.g. checkup by Dr. Sarah)",
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: const Color(0xFF9AA29D),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final newRecord = BabyGrowthRecord(
                            month: _currentRecord.month,
                            date: DateTime.now(),
                            weightKg: tempWeight,
                            lengthCm: tempLength,
                            headCircumferenceCm: tempHeadCirc,
                            notes: notesController.text.trim().isNotEmpty
                                ? notesController.text.trim()
                                : "Weight Update",
                          );
                          setState(() {
                            _growthHistory.insert(0, newRecord);
                          });
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: forestGreen,
                              content: Text(
                                "Growth measurement logged successfully!",
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: forestGreen,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          "Save Measurement",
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
            );
          },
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
                    color: forestGreen,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                valueDisplay,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: forestGreen,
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
              color: sageGreen,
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
  void _openLogFeedingDialog() {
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
                      "Log New Feeding",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: forestGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Track breastfeeding side & duration or bottle volume",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: const Color(0xFF7A827D),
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
                              onTap: () => setModalState(() =>
                                  _newFeedType = FeedingType.breastfeeding),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _newFeedType == FeedingType.breastfeeding
                                      ? forestGreen
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "Breastfeeding",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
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
                              onTap: () => setModalState(
                                  () => _newFeedType = FeedingType.bottle),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _newFeedType == FeedingType.bottle
                                      ? forestGreen
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "Bottle",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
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

                    if (_newFeedType == FeedingType.breastfeeding) ...[
                      // Breastfeeding Side buttons
                      Row(
                        children: [
                          _buildSideButton(setModalState, BreastfeedingSide.left, "Left"),
                          const SizedBox(width: 8),
                          _buildSideButton(setModalState, BreastfeedingSide.both, "Both Sides"),
                          const SizedBox(width: 8),
                          _buildSideButton(setModalState, BreastfeedingSide.right, "Right"),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Duration Slider
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Session Duration",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: forestGreen,
                            ),
                          ),
                          Text(
                            "$_newFeedDurationMinutes minutes",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: coralRose,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _newFeedDurationMinutes.toDouble(),
                        min: 2,
                        max: 60,
                        divisions: 58,
                        activeColor: coralRose,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) => setModalState(
                            () => _newFeedDurationMinutes = val.round()),
                      ),
                    ] else ...[
                      // Bottle Amount Slider
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Milk Amount",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: forestGreen,
                            ),
                          ),
                          Text(
                            "${_newFeedBottleMl.toInt()} ml",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: sageGreen,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _newFeedBottleMl,
                        min: 30,
                        max: 260,
                        divisions: 23,
                        activeColor: sageGreen,
                        inactiveColor: const Color(0xFFE5DDD0),
                        onChanged: (val) =>
                            setModalState(() => _newFeedBottleMl = val),
                      ),
                      const SizedBox(height: 8),
                      // Content toggle
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setModalState(() =>
                                  _newFeedBottleContent = BottleContent.breastMilk),
                              child: Container(
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _newFeedBottleContent == BottleContent.breastMilk
                                      ? sageGreen
                                      : const Color(0xFFEBE6DC),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "Pumped Milk",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: _newFeedBottleContent == BottleContent.breastMilk
                                        ? Colors.white
                                        : const Color(0xFF6B726E),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setModalState(() =>
                                  _newFeedBottleContent = BottleContent.formula),
                              child: Container(
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _newFeedBottleContent == BottleContent.formula
                                      ? sageGreen
                                      : const Color(0xFFEBE6DC),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "Formula",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: _newFeedBottleContent == BottleContent.formula
                                        ? Colors.white
                                        : const Color(0xFF6B726E),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 14),

                    // Start Time Picker
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Start Time",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: forestGreen,
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: _newFeedStartTime,
                            );
                            if (picked != null) {
                              setModalState(() => _newFeedStartTime = picked);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time_rounded,
                                    size: 14, color: forestGreen),
                                const SizedBox(width: 6),
                                Text(
                                  _newFeedStartTime.format(context),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: forestGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Save Feeding Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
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
                            breastfeedingSide: _newFeedType == FeedingType.breastfeeding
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
                                : "${_newFeedBottleMl.toInt()} ml (${_newFeedBottleContent == BottleContent.breastMilk ? 'Pumped' : 'Formula'})",
                          );

                          setState(() {
                            _feedingSessions.insert(0, newSession);
                          });

                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: forestGreen,
                              content: Text(
                                "Feeding session saved!",
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: forestGreen,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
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
            color: isSelected ? coralRose : const Color(0xFFEBE6DC),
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

  // ===========================================================================
  // MAIN BUILD METHOD
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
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
              // TOP HEADER (Dark Forest Green with "Tracking" & "Routine" | "Infant")
              _buildTopHeader(),

              // CONTENT VIEW (Routine vs Infant)
              Expanded(
                child: _selectedSegment == TrackingSegment.infant
                    ? _buildInfantTrackingView()
                    : _buildRoutineTrackingView(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 1. TOP HEADER (Deep Forest Green with Segmented Capsule)
  // ===========================================================================
  Widget _buildTopHeader() {
    return Container(
      color: forestGreen,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: Back button + Screen Title "Tracking"
              Row(
                children: [
                  GestureDetector(
                    onTap: _navigateBackToHome,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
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
                    "Tracking",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Segmented Capsule Toggle: "Routine" | "Infant"
              Container(
                height: 46,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: headerDark,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    // Routine segment
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(
                            () => _selectedSegment = TrackingSegment.routine),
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
                            "Routine",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight:
                                  _selectedSegment == TrackingSegment.routine
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                              color: _selectedSegment == TrackingSegment.routine
                                  ? forestGreen
                                  : const Color(0xFF9FB0A2),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Infant segment
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(
                            () => _selectedSegment = TrackingSegment.infant),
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
                            "Infant",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight:
                                  _selectedSegment == TrackingSegment.infant
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                              color: _selectedSegment == TrackingSegment.infant
                                  ? forestGreen
                                  : const Color(0xFF9FB0A2),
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
  // 2. INFANT TRACKING VIEW (Recreation of Reference Screenshots)
  // ===========================================================================
  Widget _buildInfantTrackingView() {
    return Stack(
      children: [
        // Subtle background watercolor artwork from original screen
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.08,
              child: Image.asset(
                'assets/images/organic_blobs.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -20,
          right: -20,
          width: 250,
          height: 250,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.12,
              child: Image.asset(
                'assets/images/baby_growth_exact_vector.png',
                fit: BoxFit.contain,
                alignment: Alignment.bottomRight,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
        ),

        // Scrollable content matching Reference Screenshots 1, 2, and 3
        ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // 1. HERO WEIGHT PERCENTILE CARD (Reference Screenshot 1)
            _buildHeroPercentileCard(),

            const SizedBox(height: 20),

            // 2. GROWTH HISTORY SECTION (Reference Screenshot 1 & 2)
            _buildGrowthHistorySection(),

            const SizedBox(height: 22),

            // 3. RECENT FEEDINGS SECTION (Reference Screenshot 2 & 3)
            _buildRecentFeedingsSection(),

            const SizedBox(height: 22),

            // 4. DEVELOPMENTAL MILESTONES SECTION (Reference Screenshot 3)
            _buildDevelopmentalMilestonesSection(),
          ],
        ),
      ],
    );
  }

  // ===========================================================================
  // SECTION 1: HERO PERCENTILE CARD (Reference Image 1)
  // ===========================================================================
  Widget _buildHeroPercentileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Title & Subtitle
          Text(
            "Weight Percentile",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Current: ${_currentRecord.weightKg.toStringAsFixed(1)} kg (75th Percentile)",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF9FB0A2),
            ),
          ),

          const SizedBox(height: 16),

          // WHO Percentile Curve & Shaded Corridor Chart
          SizedBox(
            height: 135,
            width: double.infinity,
            child: CustomPaint(
              painter: _ReferenceGrowthChartPainter(
                history: _growthHistory,
                currentWeight: _currentRecord.weightKg,
              ),
            ),
          ),

          const SizedBox(height: 14),

          // "+ Log Growth" Button
          GestureDetector(
            onTap: _openLogGrowthDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF354638),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 14, color: Color(0xFFF7EEDB)),
                  const SizedBox(width: 4),
                  Text(
                    "Log Growth",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFF7EEDB),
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

  // ===========================================================================
  // SECTION 2: GROWTH HISTORY (Reference Image 1 & 2)
  // ===========================================================================
  Widget _buildGrowthHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Growth History",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: forestGreen,
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _growthHistory.length,
          itemBuilder: (context, index) {
            final record = _growthHistory[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Scale / Weight Update Icon Container
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4EEE2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.scale_rounded,
                        color: forestGreen,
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
                          "Weight Update",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: forestGreen,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${record.weightKg.toStringAsFixed(1)} kg",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF7A827D),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Date Trailing
                  Text(
                    _formatRecordDate(record.date),
                    style: GoogleFonts.plusJakartaSans(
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

  String _formatRecordDate(DateTime dt) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return "${months[dt.month - 1]} ${dt.day}";
  }

  // ===========================================================================
  // SECTION 3: RECENT FEEDINGS (Reference Image 2 & 3)
  // ===========================================================================
  Widget _buildRecentFeedingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Recent Feedings",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: forestGreen,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _feedingSessions.isEmpty
              ? Column(
                  children: [
                    Text(
                      "No feeding logs yet",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF9AA29D),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _openLogFeedingDialog,
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.add_circle_outline_rounded,
                            size: 18,
                            color: forestGreen,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Log New Feeding",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: forestGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Feed sessions list
                    ..._feedingSessions.take(3).map((session) {
                      final isBreast = session.type == FeedingType.breastfeeding;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4EEE2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isBreast
                                    ? Icons.favorite_rounded
                                    : Icons.local_drink_rounded,
                                size: 16,
                                color: forestGreen,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    session.sideDisplay,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: forestGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    session.notes.isNotEmpty
                                        ? session.notes
                                        : (isBreast ? "Breastfeeding" : "Bottle"),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: const Color(0xFF7A827D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              session.timeFormatted,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF8C938E),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Center(
                      child: GestureDetector(
                        onTap: _openLogFeedingDialog,
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.add_circle_outline_rounded,
                              size: 17,
                              color: forestGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Log New Feeding",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: forestGreen,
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
    );
  }

  // ===========================================================================
  // SECTION 4: DEVELOPMENTAL MILESTONES (Reference Image 3)
  // ===========================================================================
  Widget _buildDevelopmentalMilestonesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Developmental Milestones",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: forestGreen,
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: GestureDetector(
                onTap: () => _toggleMilestone(milestone.id),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    // Circular Checkbox (Reference Image 3)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: milestone.isAchieved
                            ? sageGreen
                            : Colors.transparent,
                        border: Border.all(
                          color: milestone.isAchieved
                              ? sageGreen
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
                              color: forestGreen,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            milestone.description,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFF7A827D),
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
  // 3. ROUTINE & MEDICINE TRACKING VIEW
  // ===========================================================================
  Widget _buildRoutineTrackingView() {
    return Stack(
      children: [
        // Background artistic watercolor asset
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.08,
              child: Image.asset(
                'assets/images/organic_blobs.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),
        ),

        ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // Next Scheduled Dose Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: forestGreen,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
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
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: navBeige.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "NEXT SCHEDULED DOSE",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: navBeige,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.notifications_active_rounded,
                        color: navBeige,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Calcium Tablet • 8:00 PM",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "1 tablet after dinner • Essential for bone health & recovery",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: const Color(0xFFB0BFB3),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Daily Medication Schedule Header
            Text(
              "Daily Medications & Supplements",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: forestGreen,
              ),
            ),
            const SizedBox(height: 12),

            // List of medicines
            ..._routineItems.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: GestureDetector(
                  onTap: () => _toggleRoutine(idx),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      // Circular check box
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: item.isTaken ? sageGreen : Colors.transparent,
                          border: Border.all(
                            color: item.isTaken
                                ? sageGreen
                                : const Color(0xFFD1C9BE),
                            width: 2,
                          ),
                        ),
                        child: item.isTaken
                            ? const Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(width: 14),

                      // Pill Icon Container
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4EEE2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Icon(
                            item.icon,
                            color: forestGreen,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: forestGreen,
                                decoration: item.isTaken
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "${item.time} • ${item.instructions}",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: const Color(0xFF7A827D),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Status pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: item.isTaken
                              ? sageGreen.withValues(alpha: 0.15)
                              : const Color(0xFFEBE6DC),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.isTaken ? "Taken" : "Pending",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: item.isTaken
                                ? sageGreen
                                : const Color(0xFF7A827D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 16),

            // Note banner for future reference
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF4EFE6),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE5DDD0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: forestGreen, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Medicine and baby tracking are now unified. Share your medicine reference anytime to refine this section!",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: forestGreen,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// =============================================================================
// ROUTINE ITEM HELPER MODEL
// =============================================================================
class _RoutineItem {
  final String name;
  final String time;
  final String instructions;
  bool isTaken;
  final IconData icon;

  _RoutineItem({
    required this.name,
    required this.time,
    required this.instructions,
    this.isTaken = false,
    required this.icon,
  });
}

// =============================================================================
// PAINTER: SLEEK WHO GROWTH PERCENTILE CHART (Reference Image 1)
// =============================================================================
class _ReferenceGrowthChartPainter extends CustomPainter {
  final List<BabyGrowthRecord> history;
  final double currentWeight;

  const _ReferenceGrowthChartPainter({
    required this.history,
    required this.currentWeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // 1. Shaded WHO Percentile Corridor (P15 to P85 normal range)
    final corridorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..style = PaintingStyle.fill;

    final corridorPath = Path();
    corridorPath.moveTo(0, size.height * 0.74);
    corridorPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.62,
      size.width,
      size.height * 0.48,
    );
    corridorPath.lineTo(size.width, size.height * 0.24);
    corridorPath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.36,
      0,
      size.height * 0.46,
    );
    corridorPath.close();
    canvas.drawPath(corridorPath, corridorPaint);

    // 2. Subtle baseline guide
    final guidePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, size.height * 0.88),
      Offset(size.width, size.height * 0.88),
      guidePaint,
    );

    // 3. Baby's Actual Trajectory Line (Warm golden line from reference)
    final linePaint = Paint()
      ..color = const Color(0xFFE2C799)
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final startPt = Offset(0, size.height * 0.70);
    final midPt = Offset(size.width * 0.46, size.height * 0.60);
    final currentPt = Offset(size.width * 0.96, size.height * 0.28);

    final linePath = Path();
    linePath.moveTo(startPt.dx, startPt.dy);
    linePath.quadraticBezierTo(
      midPt.dx,
      midPt.dy,
      currentPt.dx,
      currentPt.dy,
    );
    canvas.drawPath(linePath, linePaint);

    // 4. Glowing End Dot for the Current Measurement
    final glowPaint = Paint()
      ..color = const Color(0xFFE2C799).withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(currentPt, 8.0, glowPaint);

    final dotPaint = Paint()
      ..color = const Color(0xFFFFFDF8)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(currentPt, 4.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _ReferenceGrowthChartPainter oldDelegate) {
    return oldDelegate.currentWeight != currentWeight;
  }
}
