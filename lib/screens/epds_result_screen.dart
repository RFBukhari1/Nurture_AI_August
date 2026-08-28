import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'epds_quiz_screen.dart';
import 'companion_screen.dart';
import 'activities_screen.dart';
import 'talk_sessions_screen.dart';
import 'community_screen.dart';

/// Screen showing the results of the EPDS quiz.
/// Conforms to the 430x932 constraint layout of the project, using a warm
/// botanical theme, custom animated gauge, and actionable next steps.
class EpdsResultScreen extends StatefulWidget {
  final int totalScore;
  final int anxietyScore;
  final int q10Score;

  const EpdsResultScreen({
    super.key,
    required this.totalScore,
    required this.anxietyScore,
    required this.q10Score,
  });

  @override
  State<EpdsResultScreen> createState() => _EpdsResultScreenState();
}

class _EpdsResultScreenState extends State<EpdsResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scoreAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scoreAnimation = Tween<double>(
      begin: 0,
      end: widget.totalScore.toDouble(),
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    ));

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _restartQuiz() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const EpdsQuizScreen(),
      ),
    );
  }

  void _goToDashboard() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const HomeDashboardScreen(),
      ),
      (route) => false,
    );
  }

  void _showHelplineDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: const Color(0xFFFAF6EE),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 340),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.support_agent_rounded, color: Color(0xFFDC6A73), size: 28),
                  const SizedBox(width: 12),
                  Text(
                    "Maternal Support",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C302E),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                "You are never alone. Please reach out to these free, confidential, 24/7 resources if you need immediate support:",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: const Color(0xFF555C57),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              _buildHelplineItem(
                name: "National Maternal Mental Health Hotline",
                number: "1-833-TLC-MAMA (1-833-852-6262)",
              ),
              const Divider(height: 20, color: Color(0xFFE2DDD5)),
              _buildHelplineItem(
                name: "988 Suicide & Crisis Lifeline",
                number: "Call or Text 988",
              ),
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5A7258),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  child: Text(
                    "Close",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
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

  Widget _buildHelplineItem({required String name, required String number}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2C302E),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          number,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFDC6A73),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE);

    // Determine category ranges & colors
    final int score = widget.totalScore;
    final bool hasQ10Flag = widget.q10Score > 0;

    String categoryTitle;
    String description;
    Color alertBgColor;
    Color alertTextColor;
    Color themeColor;

    if (score <= 9) {
      categoryTitle = "Minimal Symptoms";
      description =
          "Your responses suggest low symptoms of distress or depression. You are doing a wonderful job, mama! Continue taking regular moments for your self-care.";
      alertBgColor = const Color(0xFFE8F3E5);
      alertTextColor = const Color(0xFF386330);
      themeColor = const Color(0xFF5A7258);
    } else if (score <= 12) {
      categoryTitle = "Mild to Moderate Symptoms";
      description =
          "Your score indicates mild to moderate symptoms. Feeling overwhelmed is very common post-birth. Sharing your feelings with a trusted partner, friend, or provider is a brave and healthy step.";
      alertBgColor = const Color(0xFFFEF7E5);
      alertTextColor = const Color(0xFF825D00);
      themeColor = const Color(0xFFDCB765);
    } else {
      categoryTitle = "High Symptom Level";
      description =
          "Your responses suggest significant feelings of distress. You are not alone, mama. We strongly encourage talking with a healthcare professional or doctor who can offer support.";
      alertBgColor = const Color(0xFFFDF1F2);
      alertTextColor = const Color(0xFFB32631);
      themeColor = const Color(0xFFDC6A73);
    }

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
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // BACKGROUND DECORATIONS
              // Left side blob
              Positioned(
                top: -30,
                left: -30,
                width: 320,
                height: 320,
                child: Opacity(
                  opacity: 0.35,
                  child: IgnorePointer(
                    child: Image.asset(
                      'assets/images/organic_blobs.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.topLeft,
                    ),
                  ),
                ),
              ),
              // Top Right botanical leaves
              Positioned(
                top: 20,
                right: -10,
                height: 230,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/botanical_leaves.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topRight,
                  ),
                ),
              ),
              // Bottom Right blob
              Positioned(
                bottom: -40,
                right: -40,
                width: 300,
                height: 300,
                child: Opacity(
                  opacity: 0.25,
                  child: IgnorePointer(
                    child: Image.asset(
                      'assets/images/organic_blobs.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              // HEADER BACK BUTTON
              Positioned(
                top: 45,
                left: 24,
                child: GestureDetector(
                  onTap: _goToDashboard,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF2C302E),
                        size: 17,
                      ),
                    ),
                  ),
                ),
              ),

              // MAIN CONTAINER FOR CONTENT
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 52), // offset from back button

                    // Title
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "assessment",
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2C302E),
                              height: 1.05,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            "results",
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2C302E),
                              height: 1.05,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Scrollable area for Results Content
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
                        child: Column(
                          children: [
                            // GAUGE CARD
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  // Custom Animated Score Gauge
                                  AnimatedBuilder(
                                    animation: _scoreAnimation,
                                    builder: (context, child) {
                                      return SizedBox(
                                        width: 190,
                                        height: 140,
                                        child: CustomPaint(
                                          painter: _EpdsScoreGaugePainter(
                                            score: _scoreAnimation.value,
                                            themeColor: themeColor,
                                          ),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              Text(
                                                _scoreAnimation.value.toStringAsFixed(0),
                                                style: GoogleFonts.cormorantGaramond(
                                                  fontSize: 48,
                                                  fontWeight: FontWeight.bold,
                                                  color: const Color(0xFF2C302E),
                                                  height: 0.9,
                                                ),
                                              ),
                                              Text(
                                                "out of 30",
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: const Color(0xFF8F9490),
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),

                                  // Category Tag
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: alertBgColor,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: alertTextColor.withValues(alpha: 0.15),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      categoryTitle,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: alertTextColor,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  // Tailored description
                                  Text(
                                    description,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      height: 1.45,
                                      color: const Color(0xFF555C57),
                                    ),
                                  ),

                                  const Divider(height: 32, color: Color(0xFFECE7DF)),

                                  // Anxiety Subscale (EPDS-3A)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Anxiety Sub-score (EPDS-3A)",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF2C302E),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "Measures panic, worry, & self-blame",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              color: const Color(0xFF8F9490),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFAF6EE),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          "${widget.anxietyScore} / 9",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF5A7258),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 12),

                                  // Mini horizontal indicator bar for anxiety
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: widget.anxietyScore / 9.0,
                                      minHeight: 8,
                                      backgroundColor: const Color(0xFFECE7DF),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        widget.anxietyScore >= 6
                                            ? const Color(0xFFDC6A73)
                                            : widget.anxietyScore >= 4
                                                ? const Color(0xFFDCB765)
                                                : const Color(0xFF859567),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // URGENT SAFETY ALERT (Flagged Q10 > 0)
                            if (hasQ10Flag) ...[
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF0F1),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: const Color(0xFFFDBEC3),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFDC6A73).withValues(alpha: 0.08),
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
                                        const Icon(
                                          Icons.info_outline_rounded,
                                          color: Color(0xFFB32631),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          "Immediate Support Available",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFFB32631),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "We noticed you indicated experiencing thoughts of harming yourself. Please know that your life and safety are incredibly important. You do not have to walk through this alone.",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        height: 1.4,
                                        color: const Color(0xFF5A1A20),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: _showHelplineDialog,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(vertical: 10),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFB32631),
                                                borderRadius: BorderRadius.circular(18),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  "Get Immediate Help",
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => const TalkSessionsScreen(),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(vertical: 10),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(18),
                                                border: Border.all(
                                                  color: const Color(0xFFB32631),
                                                  width: 1.2,
                                                ),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  "Talk to Expert",
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: const Color(0xFFB32631),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                            ],

                            // NEXT STEPS SECTION
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Recommended Next Steps",
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2C302E),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Recommendations Cards List
                            _buildNextStepCard(
                              title: "Book a Talk Session",
                              description: "Connect one-on-one with a sympathetic therapist.",
                              icon: Icons.chat_bubble_outline_rounded,
                              color: const Color(0xFFDC6A73),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const TalkSessionsScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildNextStepCard(
                              title: "Chat with AI Companion",
                              description: "Share your feelings and vent in a safe, quiet space.",
                              icon: Icons.psychology_outlined,
                              color: const Color(0xFF5A7258),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const CompanionScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildNextStepCard(
                              title: "Mindfulness & Calming Activities",
                              description: "Take a few minutes for calming breathing exercises.",
                              icon: Icons.spa_outlined,
                              color: const Color(0xFF859567),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const ActivitiesScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildNextStepCard(
                              title: "Visit Community Lounge",
                              description: "Listen to and chat with other postpartum moms.",
                              icon: Icons.people_outline_rounded,
                              color: const Color(0xFF90A892),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const CommunityScreen(),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 32),

                            // BOTTOM BUTTONS ROW
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: _restartQuiz,
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFF5A7258), width: 1.5),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: Text(
                                      "Retake Assessment",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF5A7258),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _goToDashboard,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF5A7258),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: Text(
                                      "Done",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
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

  Widget _buildNextStepCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C302E),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: const Color(0xFF6B726E),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFF8F9490),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for rendering the circular/arc EPDS gauge dial with a tick track.
class _EpdsScoreGaugePainter extends CustomPainter {
  final double score;
  final Color themeColor;

  const _EpdsScoreGaugePainter({
    required this.score,
    required this.themeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 20);
    final radius = size.width * 0.44;

    // Angle configs:
    // Gauge starts on the bottom-left at 140 degrees, and sweeps to bottom-right (260 degrees total sweep).
    const startAngle = 140.0 * math.pi / 180.0;
    const sweepAngle = 260.0 * math.pi / 180.0;

    // 1. Draw Background Track (Muted Greyish/Sage)
    final bgPaint = Paint()
      ..color = const Color(0xFFECE7DF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // 2. Draw Active Score Arc
    // Calculate fraction of score
    final double fraction = (score / 30.0).clamp(0.0, 1.0);
    final double activeSweep = sweepAngle * fraction;

    if (activeSweep > 0.0) {
      final activePaint = Paint()
        ..color = themeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweep,
        false,
        activePaint,
      );

      // Draw a subtle highlighted glowing node at the tip of the swept arc
      final tipAngle = startAngle + activeSweep;
      final tipX = center.dx + radius * math.cos(tipAngle);
      final tipY = center.dy + radius * math.sin(tipAngle);

      final nodePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(tipX, tipY), 5, nodePaint);
    }

    // 3. Draw tick scale marks along the arc for detail styling
    final tickPaint = Paint()
      ..color = const Color(0xFF8F9490).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    const totalTicks = 7; // every 5 points (0, 5, 10, 15, 20, 25, 30)
    for (int i = 0; i < totalTicks; i++) {
      final tickAngle = startAngle + (sweepAngle * (i / (totalTicks - 1)));
      // Outer tick point
      final oX = center.dx + (radius + 12) * math.cos(tickAngle);
      final oY = center.dy + (radius + 12) * math.sin(tickAngle);
      // Inner tick point
      final iX = center.dx + (radius + 6) * math.cos(tickAngle);
      final iY = center.dy + (radius + 6) * math.sin(tickAngle);

      canvas.drawLine(Offset(iX, iY), Offset(oX, oY), tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EpdsScoreGaugePainter oldDelegate) {
    return oldDelegate.score != score || oldDelegate.themeColor != themeColor;
  }
}
