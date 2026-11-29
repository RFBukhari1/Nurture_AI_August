import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'epds_quiz_screen.dart';
import 'activities_screen.dart';
import 'crisis_contacts_screen.dart';
import '../models/epds_assessment.dart';
import '../services/epds_scoring_service.dart';
import '../services/app_language_service.dart';
import '../widgets/language_toggle_pill.dart';

/// Screen showing the results of the EPDS quiz.
/// Conforms to the 430x932 constraint layout of the project, using a warm
/// botanical theme, custom animated gauge, and actionable next steps.
class EpdsResultScreen extends StatefulWidget {
  final EpdsAssessment? assessment;
  final int totalScore;
  final int anxietyScore;
  final int q10Score;

  const EpdsResultScreen({
    super.key,
    this.assessment,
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
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const HomeDashboardScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;

        // Determine score & clinical risk classification from assessment or props
        final int score = widget.assessment?.totalScore ?? widget.totalScore;
        final int q10 = widget.assessment?.item10Score ?? widget.q10Score;
        final EpdsRiskLevel riskLevel = widget.assessment?.riskLevel ??
            EpdsScoringService.classifyRisk(totalScore: score, item10Score: q10);
        final bool hasQ10Flag = q10 > 0 || riskLevel == EpdsRiskLevel.critical;

        String categoryTitle;
        String description;
        Color alertBgColor;
        Color alertTextColor;
        Color themeColor;

        switch (riskLevel) {
          case EpdsRiskLevel.critical:
            categoryTitle = isUrdu ? "فوری توجہ درکار" : "Critical Risk";
            description = isUrdu
                ? "آپ کے جوابات سے ظاہر ہوتا ہے کہ آپ کو خود کو نقصان پہنچانے کے خیالات آ رہے ہیں۔ یاد رکھیں کہ آپ کی زندگی اور سلامتی بے حد قیمتی ہے، اور آپ اکیلی نہیں ہیں۔ فوری اور ہمدردانہ مدد ہر وقت دستیاب ہے۔"
                : "Your responses indicate thoughts of self-harm. Please know that your life and safety are deeply valued, and you do not have to carry this alone. Immediate, compassionate support is available.";
            alertBgColor = const Color(0xFFFFF0F1);
            alertTextColor = const Color(0xFFB32631);
            themeColor = const Color(0xFFB32631);
            break;
          case EpdsRiskLevel.high:
            categoryTitle = isUrdu ? "کافی دباؤ" : "High Risk";
            description = isUrdu
                ? "آپ کا اسکور بتاتا ہے کہ آپ اس وقت کافی ذہنی دباؤ اور اداسی محسوس کر رہی ہیں۔ پیاری امی، آپ اکیلی نہیں ہیں۔ ہم پرزور مشورہ دیتے ہیں کہ اپنے ڈاکٹر یا تھراپسٹ سے بات کریں جو آپ کو بہترین رہنمائی اور مدد فراہم کر سکیں۔"
                : "Your score indicates significant feelings of distress or depression. You are not alone, mama. We strongly encourage speaking with a healthcare professional, OB/GYN, or therapist who can provide caring support.";
            alertBgColor = const Color(0xFFFDF1F2);
            alertTextColor = const Color(0xFFB32631);
            themeColor = const Color(0xFFDC6A73);
            break;
          case EpdsRiskLevel.moderate:
            categoryTitle = isUrdu ? "درمیانہ اثر" : "Moderate Risk";
            description = isUrdu
                ? "آپ کا اسکور ظاہر کرتا ہے کہ آپ پر درمیانی سطح کا دباؤ ہے۔ زچگی کے بعد ایسا محسوس ہونا ایک عام بات ہے۔ اپنے شوہر، کسی قریبی دوست یا ڈاکٹر کے ساتھ دل کا بوجھ بانٹنا ایک بہت اچھا اور بہادرانہ قدم ہے۔"
                : "Your score indicates mild to moderate symptoms of distress. Feeling overwhelmed is very common postpartum. Sharing your feelings with a trusted partner, friend, or provider is a healthy and brave step.";
            alertBgColor = const Color(0xFFFEF7E5);
            alertTextColor = const Color(0xFF825D00);
            themeColor = const Color(0xFFDCB765);
            break;
          case EpdsRiskLevel.low:
            categoryTitle = isUrdu ? "پرسکون / معمول" : "Low Risk";
            description = isUrdu
                ? "ماشاءاللہ، آپ کے جوابات بتاتے ہیں کہ آپ پر اداسی یا دباؤ کے اثرات بہت کم ہیں۔ آپ بہت اچھا سنبھال رہی ہیں، پیاری امی! اپنے آرام اور دیکھ بھال کے لیے روزانہ وقت ضرور نکالتی رہیں۔"
                : "Your responses suggest low symptoms of distress or depression. You are doing a wonderful job, mama! Continue taking regular moments for your self-care and rest.";
            alertBgColor = const Color(0xFFE8F3E5);
            alertTextColor = const Color(0xFF386330);
            themeColor = const Color(0xFF5A7258);
            break;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF7F1E3),
          body: Stack(
            children: [
              // LAYER 0: Full-Bleed Cherry Blossom & Meadow Backdrop (Vivid & Clear)
              Positioned.fill(
                child: Image.asset(
                  'assets/images/epds_result_bg.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),

              // LAYER 1: Ultra-subtle vignette so the painting stays fully visible
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.08),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.12),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),

              // LAYER 2: Foreground Content
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Bar with back button and Language toggle
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: _goToDashboard,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.55),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  width: 1.0,
                                ),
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
                                  color: Color(0xFF1E2D20),
                                  size: 17,
                                ),
                              ),
                            ),
                          ),
                          const LanguageTogglePill(isDarkHeader: false),
                        ],
                      ),
                    ),

                    // Title
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 4),
                      child: isUrdu
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "جائزے کے نتائج",
                                  style: GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF1E2D20),
                                    height: 1.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.white.withValues(alpha: 0.85),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "assessment",
                                  style: GoogleFonts.cormorantGaramond(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2D20),
                                    height: 1.05,
                                    letterSpacing: -0.3,
                                    shadows: [
                                      Shadow(
                                        color: Colors.white.withValues(alpha: 0.85),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  "results",
                                  style: GoogleFonts.cormorantGaramond(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2D20),
                                    height: 1.05,
                                    letterSpacing: -0.3,
                                    shadows: [
                                      Shadow(
                                        color: Colors.white.withValues(alpha: 0.85),
                                        blurRadius: 8,
                                      ),
                                    ],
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
                            // GAUGE CARD (Translucent Frosted Glass)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.34),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.62),
                                  width: 1.1,
                                ),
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
                                                  color: const Color(0xFF1E2D20),
                                                  height: 0.9,
                                                  shadows: [
                                                    Shadow(
                                                      color: Colors.white.withValues(alpha: 0.8),
                                                      blurRadius: 6,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                isUrdu ? "30 میں سے" : "out of 30",
                                                style: isUrdu
                                                    ? GoogleFonts.notoNastaliqUrdu(
                                                        fontSize: 10.5,
                                                        fontWeight: FontWeight.bold,
                                                        color: const Color(0xFF3A4A3D),
                                                        height: 1.3,
                                                      )
                                                    : GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.bold,
                                                        color: const Color(0xFF3A4A3D),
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
                                      color: alertBgColor.withValues(alpha: 0.72),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: alertTextColor.withValues(alpha: 0.25),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      categoryTitle,
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: alertTextColor,
                                              height: 1.4,
                                            )
                                          : GoogleFonts.plusJakartaSans(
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
                                    style: isUrdu
                                        ? GoogleFonts.notoNastaliqUrdu(
                                            fontSize: 12.5,
                                            height: 1.6,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF1F2E21),
                                            shadows: [
                                              Shadow(
                                                color: Colors.white.withValues(alpha: 0.8),
                                                blurRadius: 5,
                                              ),
                                            ],
                                          )
                                        : GoogleFonts.plusJakartaSans(
                                            fontSize: 13.5,
                                            height: 1.45,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF1F2E21),
                                            shadows: [
                                              Shadow(
                                                color: Colors.white.withValues(alpha: 0.8),
                                                blurRadius: 5,
                                              ),
                                            ],
                                          ),
                                  ),
                                ],
                              ),
                            ),

                            // URGENT SAFETY ALERT (Flagged Q10 > 0)
                            if (hasQ10Flag) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF0F1).withValues(alpha: 0.75),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: const Color(0xFFFDBEC3).withValues(alpha: 0.85),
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
                                          isUrdu ? "فوری مدد دستیاب ہے" : "Immediate Support Available",
                                          style: isUrdu
                                              ? GoogleFonts.notoNastaliqUrdu(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: const Color(0xFFB32631),
                                                  height: 1.4,
                                                )
                                              : GoogleFonts.plusJakartaSans(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: const Color(0xFFB32631),
                                                ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      isUrdu
                                          ? "ہم نے نوٹ کیا ہے کہ آپ نے خود کو نقصان پہنچانے کی کیفیت کا ذکر کیا ہے۔ آپ کی زندگی اور سلامتی بہت قیمتی ہے، اور اس مشکل وقت میں آپ کو تنہا رہنے کی ضرورت نہیں ہے۔"
                                          : "We noticed you indicated experiencing thoughts of harming yourself. Please know that your life and safety are incredibly important. You do not have to walk through this alone.",
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 11.5,
                                              height: 1.5,
                                              color: const Color(0xFF5A1A20),
                                            )
                                          : GoogleFonts.plusJakartaSans(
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
                                            onTap: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => const CrisisContactsScreen(),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(vertical: 10),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFB32631).withValues(alpha: 0.88),
                                                borderRadius: BorderRadius.circular(18),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  isUrdu ? "فوری مدد حاصل کریں" : "Get Immediate Help",
                                                  style: isUrdu
                                                      ? GoogleFonts.notoNastaliqUrdu(
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.white,
                                                          height: 1.3,
                                                        )
                                                      : GoogleFonts.plusJakartaSans(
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
                                                  builder: (context) => const CrisisContactsScreen(),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(vertical: 10),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withValues(alpha: 0.65),
                                                borderRadius: BorderRadius.circular(18),
                                                border: Border.all(
                                                  color: const Color(0xFFB32631),
                                                  width: 1.2,
                                                ),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  isUrdu ? "ماہر سے بات کریں" : "Talk to Expert",
                                                  style: isUrdu
                                                      ? GoogleFonts.notoNastaliqUrdu(
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                          color: const Color(0xFFB32631),
                                                          height: 1.3,
                                                        )
                                                      : GoogleFonts.plusJakartaSans(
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
                            ],

                            const SizedBox(height: 18),

                            // RECOMMENDED ACTIVITIES BUTTON (Translucent Frosted Sage)
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const ActivitiesScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4A6B49).withValues(alpha: 0.70),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.50),
                                    width: 1.0,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4A6B49).withValues(alpha: 0.18),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.22),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Icon(
                                        Icons.spa_rounded,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isUrdu ? "تجویز کردہ سرگرمیاں" : "Recommended Activities",
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                    height: 1.4,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            isUrdu
                                                ? "آپ کے لیے پرسکون مشقیں اور مائنڈفلنس"
                                                : "Calming exercises & mindfulness for you",
                                            style: isUrdu
                                                ? GoogleFonts.notoNastaliqUrdu(
                                                    fontSize: 10.5,
                                                    color: Colors.white.withValues(alpha: 0.90),
                                                    height: 1.3,
                                                  )
                                                : GoogleFonts.plusJakartaSans(
                                                    fontSize: 12,
                                                    color: Colors.white.withValues(alpha: 0.90),
                                                  ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      isUrdu ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Subtle 1-line disclaimer
                            Center(
                              child: Text(
                                isUrdu
                                    ? "نوٹ: ای پی ڈی ایس صرف جذباتی کیفیت جانچنے کا ذریعہ ہے، حتمی طبی تشخیص نہیں۔"
                                    : "Note: EPDS is an emotional screening tool, not a clinical diagnosis.",
                                textAlign: TextAlign.center,
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF1E2D20),
                                        height: 1.3,
                                        shadows: [
                                          Shadow(
                                            color: Colors.white.withValues(alpha: 0.85),
                                            blurRadius: 5,
                                          ),
                                        ],
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF1E2D20),
                                        shadows: [
                                          Shadow(
                                            color: Colors.white.withValues(alpha: 0.85),
                                            blurRadius: 5,
                                          ),
                                        ],
                                      ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // BOTTOM BUTTONS ROW (Translucent Frosted Style)
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: _restartQuiz,
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white.withValues(alpha: 0.36),
                                      side: BorderSide(
                                        color: const Color(0xFF2C3E2D).withValues(alpha: 0.65),
                                        width: 1.3,
                                      ),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: Text(
                                      isUrdu ? "دوبارہ جائزہ لیں" : "Retake Assessment",
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF1E2D20),
                                              height: 1.3,
                                            )
                                          : GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF1E2D20),
                                            ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _goToDashboard,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF4A6B49).withValues(alpha: 0.78),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      elevation: 0,
                                      side: BorderSide(
                                        color: Colors.white.withValues(alpha: 0.55),
                                        width: 1.0,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: Text(
                                      isUrdu ? "مکمل" : "Done",
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              height: 1.3,
                                            )
                                          : GoogleFonts.plusJakartaSans(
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
        );
      },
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

    // 1. Draw Background Track (Soft Translucent Frost)
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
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
