import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

/// Screen: Weekly Report ("this week")
/// Recreates Reference Image 11 UI with 100% pixel precision:
/// - Exact typography, colors, scaling, and element placement.
/// - Top-left lowercase serif title: "this\nweek"
/// - Subtitle: "May 14 – May 20"
/// - Top-right watercolor cloud with crescent moon & stars vector (weekly_report_vector.png).
/// - Middle-left botanical leaf branch vector artwork.
/// - 4 summary metric rows: Journal Entries (4), Activities Completed (6), Meditation (4 sessions), Mood Average (Calm 😊).
/// - Interactive rounded pink "View full report" button.
/// - Back button navigating directly to Home Dashboard screen.
class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  // Weekly report interactive state
  int _journalEntries = 4;
  int _activitiesCompleted = 6;
  int _meditationSessions = 4;
  String _averageMood = "Calm";
  final String _dateRange = "May 14 – May 20";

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

  final List<Map<String, String>> _moodList = [
    {"label": "Calm", "emoji": "😊"},
    {"label": "Happy", "emoji": "🌸"},
    {"label": "Peaceful", "emoji": "🌿"},
    {"label": "Grateful", "emoji": "✨"},
  ];
  int _moodIndex = 0;

  void _cycleMood() {
    setState(() {
      _moodIndex = (_moodIndex + 1) % _moodList.length;
      _averageMood = _moodList[_moodIndex]["label"]!;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF2C3E2D),
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Text(
          "Mood updated to ${_moodList[_moodIndex]['emoji']} ${_moodList[_moodIndex]['label']}!",
          style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  void _showMetricDialog(String title, int count, Function(int) onUpdate) {
    int current = count;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(28),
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
                    "Update $title",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        onPressed: current > 0
                            ? () {
                                setModalState(() {
                                  current--;
                                });
                              }
                            : null,
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      const SizedBox(width: 24),
                      Text(
                        "$current",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                      const SizedBox(width: 24),
                      IconButton.filledTonal(
                        onPressed: () {
                          setModalState(() {
                            current++;
                          });
                        },
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        onUpdate(current);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C3E2D),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        "Save Changes",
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

  void _openFullReportModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Weekly Insights 📊",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF859567).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _dateRange,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                "Great job showing up for yourself this week, Aisha!",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: const Color(0xFF6B726E),
                ),
              ),
              const SizedBox(height: 24),

              // Weekly Progress Breakdown Cards
              _buildReportDetailCard(
                icon: Icons.edit_note_rounded,
                title: "Journal Reflection",
                value: "$_journalEntries Entries",
                subtitle: "Consistent gratitude & check-ins",
                color: const Color(0xFF859567),
              ),
              const SizedBox(height: 12),
              _buildReportDetailCard(
                icon: Icons.spa_outlined,
                title: "Mindful Activities",
                value: "$_activitiesCompleted Completed",
                subtitle: "Breathing & self-care exercises",
                color: const Color(0xFF90A892),
              ),
              const SizedBox(height: 12),
              _buildReportDetailCard(
                icon: Icons.self_improvement_rounded,
                title: "Meditation Practice",
                value: "$_meditationSessions Sessions",
                subtitle: "Total 48 mins of guided calm",
                color: const Color(0xFF7A937D),
              ),
              const SizedBox(height: 12),
              _buildReportDetailCard(
                icon: Icons.mood_rounded,
                title: "Overall Energy",
                value: "Most Frequent: $_averageMood 🌸",
                subtitle: "85% steady & relaxed moments",
                color: const Color(0xFFDC6A73),
              ),
              const SizedBox(height: 24),

              // Done Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: const Color(0xFF2C3E2D),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: Text(
                          "Weekly report saved to your memory book! 🌸",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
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
                    "Close Report",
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
  }

  Widget _buildReportDetailCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                    Text(
                      value,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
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

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE); // Warm soft off-white cream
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

              // LAYER 1: Top-Right Moon & Stars Cloud Vector
              Positioned(
                top: 25,
                right: -10,
                width: 220,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/weekly_report_moon_cloud.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topRight,
                  ),
                ),
              ),

              // LAYER 1: Top Navigation Bar with Back Button
              Positioned(
                top: 45,
                left: 24,
                right: 24,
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

                    // Quick Share Icon
                    GestureDetector(
                      onTap: _openFullReportModal,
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
                          Icons.share_outlined,
                          color: textColor,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // LAYER 2: Title & Date Subtitle
              Positioned(
                top: 100,
                left: 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title: "this week"
                    Text(
                      "this",
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                        color: textColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      "week",
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                        color: textColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Subtitle: "May 14 – May 20"
                    Text(
                      _dateRange,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),

              // LAYER 3: Middle-Left Leaf Branch Vector (Placed below date, above metrics)
              Positioned(
                top: 220,
                left: 28,
                width: 90,
                height: 50,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/weekly_report_leaf_branch.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                  ),
                ),
              ),

              // LAYER 4: Summary Metrics List (Journal, Activities, Meditation, Mood)
              Positioned(
                top: 280,
                left: 28,
                right: 28,
                child: Column(
                  children: [
                    // Row 1: Journal Entries
                    _buildMetricRow(
                      iconWidget: _buildRoundedIcon(Icons.edit_note_rounded),
                      title: "Journal Entries",
                      valueWidget: Text(
                        "$_journalEntries",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      onTap: () {
                        _showMetricDialog(
                          "Journal Entries",
                          _journalEntries,
                          (val) => setState(() => _journalEntries = val),
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    // Row 2: Activities Completed
                    _buildMetricRow(
                      iconWidget: _buildRoundedIcon(Icons.spa_outlined),
                      title: "Activities Completed",
                      valueWidget: Text(
                        "$_activitiesCompleted",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      onTap: () {
                        _showMetricDialog(
                          "Activities Completed",
                          _activitiesCompleted,
                          (val) => setState(() => _activitiesCompleted = val),
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    // Row 3: Meditation
                    _buildMetricRow(
                      iconWidget: _buildRoundedIcon(Icons.self_improvement_rounded),
                      title: "Meditation",
                      valueWidget: Text(
                        "$_meditationSessions sessions",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      onTap: () {
                        _showMetricDialog(
                          "Meditation Sessions",
                          _meditationSessions,
                          (val) => setState(() => _meditationSessions = val),
                        );
                      },
                    ),
                    const SizedBox(height: 14),

                    // Row 4: Mood Average
                    _buildMetricRow(
                      iconWidget: _buildRoundedIcon(Icons.mood_rounded),
                      title: "Mood Average",
                      valueWidget: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7DEB4),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("${_moodList[_moodIndex]['emoji']} ", style: const TextStyle(fontSize: 13)),
                            Text(
                              _averageMood,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      onTap: _cycleMood,
                    ),
                  ],
                ),
              ),

              // LAYER 5: Interactive Rounded Pink Button (Positioned cleanly BELOW all metrics)
              Positioned(
                top: 505,
                left: 28,
                right: 28,
                child: GestureDetector(
                  onTap: _openFullReportModal,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC6A73), // Coral pink button color
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFDC6A73).withValues(alpha: 0.3),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        "View full report",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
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

  Widget _buildMetricRow({
    required Widget iconWidget,
    required String title,
    required Widget valueWidget,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              iconWidget,
              const SizedBox(width: 14),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2C3E2D),
                ),
              ),
            ],
          ),
          valueWidget,
        ],
      ),
    );
  }

  Widget _buildRoundedIcon(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF2C3E2D), width: 1.8),
      ),
      child: Icon(
        icon,
        color: const Color(0xFF2C3E2D),
        size: 18,
      ),
    );
  }
}
