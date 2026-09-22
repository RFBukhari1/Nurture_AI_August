import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'activities_screen.dart';
import 'companion_screen.dart';
import 'epds_quiz_screen.dart';
import 'epds_result_screen.dart';
import 'medicine_tracker_screen.dart';
import 'mood_tracker_screen.dart';
import 'progress_dashboard_screen.dart';
import 'resources_screen.dart';
import 'talk_sessions_screen.dart';
import 'theme_store_screen.dart';
import 'badges_screen.dart';
import 'profile_screen.dart';
import 'lets_talk_screen.dart';
import 'initial_questionnaire_screen.dart';
import 'voice_emotion_screen.dart';
import 'baby_growth_screen.dart';
import 'weekly_report_screen.dart';
import 'community_screen.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'crisis_contacts_screen.dart';
import 'journal_screen.dart';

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

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _activeNavIndex = 0;
  bool _isMedicationTaken = false;
  bool _isToolkitDone = false;
  int _currentWeekOffset = 0;

  // Harmonious Pink & Green Palette
  static const Color headerGreen = Color(0xFF4A7250); // Softer, lush botanical green
  static const Color forestGreen = Color(0xFF2C3E2D); // Deep forest green
  static const Color matchaGreen = Color(0xFF638466); // Mid sage / matcha
  static const Color toolkitPink = Color(0xFFEE8E98); // Richer, warm rose pink
  static const Color dustyRose = Color(0xFFCE757C);   // Elegant dusty rose
  static const Color coralRose = Color(0xFFDC6A73);   // Brand coral rose
  static const Color roseMist = Color(0xFFFDF1F2);    // Delicate status card mist
  static const Color petalLinen = Color(0xFFF7EFE8);  // Warm nature neutral
  static const Color navBeige = Color(0xFFF7EEDB);    // Soft luminous botanical beige highlight
  static const Color pageCanvas = Color(0xFFFAF6EE);  // Warm ivory canvas
  static const Color outerCanvas = Color(0xFFECE7DF); // Soft outer canvas

  Future<void> _navigateTo(Widget screen, {int? highlightIndex}) async {
    if (highlightIndex != null) {
      setState(() {
        _activeNavIndex = highlightIndex;
      });
      await Future.delayed(const Duration(milliseconds: 180));
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => screen),
    );
    // When returning back to Home Dashboard, highlight the Home tab (index 0)
    if (mounted) {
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
        targetScreen = const JournalScreen();
        break;
      case 2:
        targetScreen = const CommunityScreen();
        break;
      case 3:
        targetScreen = const CompanionScreen();
        break;
      case 4:
        targetScreen = const ProgressDashboardScreen();
        break;
      case 5:
        targetScreen = const ActivitiesScreen();
        break;
    }

    if (targetScreen != null) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => targetScreen!),
      );
      // 4. Whenever the user clicks back, highlight the Home tab in the menu
      if (mounted) {
        setState(() {
          _activeNavIndex = 0;
        });
      }
    }
  }

  void _openScreensMenu() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          decoration: const BoxDecoration(
            color: pageCanvas,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 14),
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: coralRose.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.grid_view_rounded,
                          color: coralRose,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "All Screens",
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: forestGreen,
                                ),
                              ),
                              const SizedBox(width: 5),
                              const Text("🌸", style: TextStyle(fontSize: 18)),
                            ],
                          ),
                          Text(
                            "Quickly jump to any section of Nurture",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFF7A827B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFEEE8DF)),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      _buildDrawerSectionHeader("DAILY WELLNESS & CARE"),
                      _buildDrawerTile(
                        icon: Icons.park_outlined,
                        color: matchaGreen,
                        title: "Journal (Memory Tree)",
                        subtitle: "Add memory leaves & reflection notes",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const JournalScreen(), highlightIndex: 1);
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.psychology_outlined,
                        color: forestGreen,
                        title: "AI Support Companion",
                        subtitle: "Empathetic chat with your buddy",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const CompanionScreen(), highlightIndex: 3);
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.chat_bubble_outline_rounded,
                        color: coralRose,
                        title: "Let's Talk",
                        subtitle: "Quick support prompts & emotional check-in",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const LetsTalkScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.mic_none_rounded,
                        color: coralRose,
                        title: "Voice Emotion Analysis",
                        subtitle: "Speak your feelings and analyze emotion",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const VoiceEmotionScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.mood_outlined,
                        color: matchaGreen,
                        title: "Daily Mood Tracker",
                        subtitle: "Log your emotional states and patterns",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const MoodTrackerScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.spa_outlined,
                        color: coralRose,
                        title: "Activities & Toolkit",
                        subtitle: "Breathing, stretches & mindful moments",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const ActivitiesScreen(), highlightIndex: 5);
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.medication_outlined,
                        color: forestGreen,
                        title: "Medicine Tracker",
                        subtitle: "Track daily prescriptions & vitamins",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const MedicineTrackerScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.headset_mic_outlined,
                        color: coralRose,
                        title: "Talk Sessions",
                        subtitle: "Guided audio & therapy sessions",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const TalkSessionsScreen());
                        },
                      ),

                      const SizedBox(height: 16),
                      _buildDrawerSectionHeader("HEALTH & ASSESSMENTS"),
                      _buildDrawerTile(
                        icon: Icons.assignment_outlined,
                        color: matchaGreen,
                        title: "EPDS Assessment Quiz",
                        subtitle: "10-question postnatal wellbeing check",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const EpdsQuizScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.pie_chart_outline_rounded,
                        color: coralRose,
                        title: "EPDS Results & Guidance",
                        subtitle: "Detailed clinical score overview & plan",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const EpdsResultScreen(
                            totalScore: 10,
                            anxietyScore: 4,
                            q10Score: 0,
                          ));
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.insights_rounded,
                        color: matchaGreen,
                        title: "Progress Dashboard",
                        subtitle: "Mood, journal & activity trend charts",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const ProgressDashboardScreen(), highlightIndex: 4);
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.child_care_rounded,
                        color: coralRose,
                        title: "Baby Growth Tracker",
                        subtitle: "Height ruler, weight & developmental milestones",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const BabyGrowthScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.calendar_month_outlined,
                        color: dustyRose,
                        title: "Weekly Wellness Report",
                        subtitle: "Summarized clinical progress for your doctor",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const WeeklyReportScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.emergency_outlined,
                        color: coralRose,
                        title: "Crisis & Emergency Contacts",
                        subtitle: "24/7 maternal hotlines & immediate care",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const CrisisContactsScreen());
                        },
                      ),

                      const SizedBox(height: 16),
                      _buildDrawerSectionHeader("COMMUNITY & REWARDS"),
                      _buildDrawerTile(
                        icon: Icons.groups_outlined,
                        color: matchaGreen,
                        title: "Village Community",
                        subtitle: "Safe peer circles & mama discussions",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const CommunityScreen(), highlightIndex: 2);
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.military_tech_outlined,
                        color: coralRose,
                        title: "Badges & Milestones",
                        subtitle: "Achievements & consistency badges",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const BadgesScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.palette_outlined,
                        color: coralRose,
                        title: "Theme Store",
                        subtitle: "Customize app colors & botanic themes",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const ThemeStoreScreen());
                        },
                      ),

                      const SizedBox(height: 16),
                      _buildDrawerSectionHeader("ACCOUNT & ONBOARDING"),
                      _buildDrawerTile(
                        icon: Icons.person_outline_rounded,
                        color: forestGreen,
                        title: "Profile & Account Settings",
                        subtitle: "Personal information & preferences",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const ProfileScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.quiz_outlined,
                        color: matchaGreen,
                        title: "Initial Questionnaire",
                        subtitle: "Comprehensive maternal intake assessment",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const InitialQuestionnaireScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.person_add_alt_1_outlined,
                        color: forestGreen,
                        title: "Create Account (Sign Up)",
                        subtitle: "New maternal profile registration",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const SignUpScreen());
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.lock_outline_rounded,
                        color: coralRose,
                        title: "Welcome Back (Log In)",
                        subtitle: "Phone & OTP authentication",
                        onTap: () {
                          Navigator.pop(context);
                          _navigateTo(const LoginScreen());
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDrawerSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
          color: coralRose,
        ),
      ),
    );
  }

  Widget _buildDrawerTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0E5E7), width: 1),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: forestGreen,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            color: const Color(0xFF707A72),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: Color(0xFFC7B5B8),
        ),
      ),
    );
  }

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
                            // Top Bar: Hamburger menu (left), Profile (right)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Hamburger Menu Button
                                GestureDetector(
                                  onTap: _openScreensMenu,
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3B6040),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF5E8B65),
                                        width: 1.2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.menu_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                ),

                                // Profile Icon Button with Coral Rose Highlight
                                GestureDetector(
                                  onTap: () => _navigateTo(const ProfileScreen()),
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: coralRose,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: coralRose.withValues(alpha: 0.4),
                                          blurRadius: 10,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),

                            // Greeting with Soft Petal Pink Highlight
                            Row(
                              children: [
                                Text(
                                  "you're doing great, mama.",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFFDECEE),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Text("🌸", style: TextStyle(fontSize: 14)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "How are you today?",
                              style: GoogleFonts.cormorantGaramond(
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
                            onTap: () => _navigateTo(const EpdsQuizScreen()),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                              decoration: BoxDecoration(
                                color: roseMist,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: const Color(0xFFF5D6D9),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: coralRose.withValues(alpha: 0.06),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Current Status",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF8A6E72),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Not Assessed",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w800,
                                            color: forestGreen,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "Score: 10",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF5D665E),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: coralRose.withValues(alpha: 0.35),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.notifications_active_rounded,
                                                color: coralRose,
                                                size: 13,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                "Reassessment Recommended",
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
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
                                        color: coralRose.withValues(alpha: 0.3),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: coralRose.withValues(alpha: 0.12),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.check_rounded,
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
                                    _buildNextMedicationCard(),
                                    const SizedBox(height: 14),

                                    // 2. Today's Toolkit Card (Rich Rose Pink)
                                    _buildTodaysToolkitCard(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),

                              // === RIGHT COLUMN ===
                              Expanded(
                                child: Column(
                                  children: [
                                    // 1. My Progress Card (Matcha Sage Green)
                                    _buildMyProgressCard(),
                                    const SizedBox(height: 14),

                                    // 2. Baby's Vitals Card (Warm Petal Linen)
                                    _buildBabysVitalsCard(),
                                    const SizedBox(height: 14),

                                    // 3. Export Data Card (Dusty Rose Bloom)
                                    _buildExportDataCard(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // --- MOOD ANALYSIS CARD ---
                          _buildMoodAnalysisCard(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // --- 6-TAB FLOATING BOTTOM NAVIGATION BAR ---
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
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
                        label: "Home",
                      ),
                      _buildNavTab(
                        index: 1,
                        icon: Icons.spa_rounded,
                        label: "Wellness",
                      ),
                      _buildNavTab(
                        index: 2,
                        icon: Icons.groups_rounded,
                        label: "Village",
                      ),
                      _buildNavTab(
                        index: 3,
                        icon: Icons.smart_toy_rounded,
                        label: "Chat",
                      ),
                      _buildNavTab(
                        index: 4,
                        icon: Icons.show_chart_rounded,
                        label: "Tracking",
                      ),
                      _buildNavTab(
                        index: 5,
                        icon: Icons.calendar_today_rounded,
                        label: "Toolkit",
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
  }

  // --- CARD 1: NEXT MEDICATION (Deep Forest Pine Green) ---
  Widget _buildNextMedicationCard() {
    return GestureDetector(
      onTap: () => _navigateTo(const MedicineTrackerScreen()),
      child: Container(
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
                Text(
                  "Next Medication",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFBAC8BC),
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
                    "2:00 AM",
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
              "Ibuprofen",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: const Color(0xFFD3E0D5),
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () {
                setState(() {
                  _isMedicationTaken = !_isMedicationTaken;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: coralRose,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    content: Text(
                      _isMedicationTaken
                          ? "Ibuprofen marked as taken! 🌸"
                          : "Medication marked as pending.",
                      style: GoogleFonts.plusJakartaSans(color: Colors.white),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: _isMedicationTaken
                      ? coralRose
                      : Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isMedicationTaken
                        ? coralRose
                        : Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isMedicationTaken ? Icons.check_circle_rounded : Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _isMedicationTaken ? "Taken" : "Mark as Taken",
                      style: GoogleFonts.plusJakartaSans(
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
      ),
    );
  }

  // --- CARD 2: TODAY'S TOOLKIT (Richer, Vibrant Warm Rose Pink) ---
  Widget _buildTodaysToolkitCard() {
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
                  "Today's\nToolkit",
                  style: GoogleFonts.plusJakartaSans(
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
              "Based on your recent check-in:",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF5E393E),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Try a 5-minute breathing exercise.",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: forestGreen,
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () {
                setState(() {
                  _isToolkitDone = !_isToolkitDone;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: forestGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    content: Text(
                      _isToolkitDone
                          ? "Mindful breathing completed! 🌸"
                          : "Activity marked as uncompleted.",
                      style: GoogleFonts.plusJakartaSans(color: Colors.white),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: _isToolkitDone ? forestGreen : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isToolkitDone ? forestGreen : const Color(0xFFE27B86),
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
                      _isToolkitDone ? Icons.check_circle_rounded : Icons.check_rounded,
                      color: _isToolkitDone ? Colors.white : forestGreen,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _isToolkitDone ? "Done" : "Mark as Done",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _isToolkitDone ? Colors.white : forestGreen,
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
  Widget _buildMyProgressCard() {
    return GestureDetector(
      onTap: () => _navigateTo(const ProgressDashboardScreen(), highlightIndex: 4),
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
              "My Progress",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              "EPDS Score Trend",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                color: const Color(0xFFD6E6D8),
              ),
            ),
            const SizedBox(height: 12),

            // Mini line chart
            SizedBox(
              height: 48,
              width: double.infinity,
              child: CustomPaint(
                painter: _ProgressMiniChartPainter(),
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(
                  Icons.trending_down_rounded,
                  color: Color(0xFFFDECEE),
                  size: 15,
                ),
                const SizedBox(width: 4),
                Text(
                  "Improving",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFDECEE),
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
  Widget _buildBabysVitalsCard() {
    return GestureDetector(
      onTap: () => _navigateTo(const BabyGrowthScreen()),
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
                  "Baby's Vitals",
                  style: GoogleFonts.plusJakartaSans(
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
                  Icons.schedule_rounded,
                  color: coralRose,
                  size: 13,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    "Feeding: 2 hrs ago",
                    style: GoogleFonts.plusJakartaSans(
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
                  Icons.flag_outlined,
                  color: matchaGreen,
                  size: 13,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    "Milestone: 2 months",
                    style: GoogleFonts.plusJakartaSans(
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Container(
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
                          "Export Clinical Data",
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: forestGreen,
                          ),
                        ),
                        Text(
                          "Share your progress with your doctor or OB/GYN",
                          style: GoogleFonts.plusJakartaSans(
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
                title: "Download PDF Health Summary",
                subtitle: "Includes EPDS score trends & medication log",
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: forestGreen,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      content: Text(
                        "Clinical PDF report generated and downloaded! 📄",
                        style: GoogleFonts.plusJakartaSans(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildExportOptionTile(
                icon: Icons.email_outlined,
                color: matchaGreen,
                title: "Send to Provider Email",
                subtitle: "Encrypted direct dispatch to your clinic",
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: forestGreen,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      content: Text(
                        "Health report dispatched to your provider! 🩺",
                        style: GoogleFonts.plusJakartaSans(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildExportOptionTile(
                icon: Icons.link_rounded,
                color: dustyRose,
                title: "Copy Secure Clinical Link",
                subtitle: "Time-limited 48-hour access token for doctor",
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: forestGreen,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      content: Text(
                        "Secure link copied to clipboard! 🔗",
                        style: GoogleFonts.plusJakartaSans(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ],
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
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: forestGreen,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: const Color(0xFF707A72),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 13,
          color: Color(0xFFC0C7C1),
        ),
      ),
    );
  }

  // --- CARD 5: EXPORT DATA (Dusty Rose Bloom) ---
  Widget _buildExportDataCard() {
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
              "Export Data",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Share your progress with your doctor",
              style: GoogleFonts.plusJakartaSans(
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
  Widget _buildMoodAnalysisCard() {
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
                "Mood Analysis",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: forestGreen,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
                      "Balanced 🌸",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: coralRose,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _currentWeekOffset == 0 ? "This week" : "Last week",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B726E),
                ),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentWeekOffset = -1;
                      });
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: toolkitPink.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        size: 18,
                        color: coralRose,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentWeekOffset = 0;
                      });
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: toolkitPink.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: coralRose,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Smooth Coral Rose Curve Graph with soft gradient
          SizedBox(
            height: 110,
            width: double.infinity,
            child: CustomPaint(
              painter: _MoodAnalysisSplinePainter(),
            ),
          ),
          const SizedBox(height: 12),

          // Weekday labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ["WED", "THU", "FRI", "SAT", "SUN", "MON", "TUE"].map((day) {
              return Text(
                day,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: const Color(0xFF8F9990),
                ),
              );
            }).toList(),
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
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                color: isSelected ? navBeige : unselectedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for the mini progress line chart in the matcha green card
class _ProgressMiniChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final paintLine = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // 3 key trend points: Start high, stays flat, drops down (improving EPDS score)
    final p1 = Offset(2, size.height * 0.15);
    final p2 = Offset(size.width * 0.55, size.height * 0.15);
    final p3 = Offset(size.width - 2, size.height * 0.85);

    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy);

    final fillPath = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..lineTo(p3.dx, size.height)
      ..lineTo(p1.dx, size.height)
      ..close();

    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(path, paintLine);

    // Draw dots
    canvas.drawCircle(p1, 3.2, dotPaint);
    canvas.drawCircle(p2, 3.2, dotPaint);
    canvas.drawCircle(p3, 3.2, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for the smooth Mood Analysis weekly spline graph in Coral Rose
class _MoodAnalysisSplinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Grid reference lines
    final gridPaint = Paint()
      ..color = const Color(0xFFF3ECEE)
      ..strokeWidth = 1.0;

    canvas.drawLine(
      Offset(0, size.height * 0.3),
      Offset(size.width, size.height * 0.3),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.65),
      Offset(size.width, size.height * 0.65),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.95),
      Offset(size.width, size.height * 0.95),
      gridPaint,
    );

    // Smooth curved path
    final curvePaint = Paint()
      ..color = const Color(0xFFDC6A73)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // WED, THU, FRI, SAT, SUN, MON, TUE
    path.moveTo(size.width * 0.05, size.height * 0.85);
    path.lineTo(size.width * 0.22, size.height * 0.85);

    // Peak up on Friday
    path.cubicTo(
      size.width * 0.28,
      size.height * 0.85,
      size.width * 0.32,
      size.height * 0.08,
      size.width * 0.38,
      size.height * 0.08,
    );

    // Dip down on Saturday/Sunday
    path.cubicTo(
      size.width * 0.44,
      size.height * 0.08,
      size.width * 0.48,
      size.height * 0.90,
      size.width * 0.58,
      size.height * 0.90,
    );

    // Rise gently towards Monday and Tuesday
    path.cubicTo(
      size.width * 0.68,
      size.height * 0.90,
      size.width * 0.78,
      size.height * 0.65,
      size.width * 0.95,
      size.height * 0.55,
    );

    // Subtle rose gradient fill below the curve
    final fillPath = Path.from(path)
      ..lineTo(size.width * 0.95, size.height)
      ..lineTo(size.width * 0.05, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFDC6A73).withValues(alpha: 0.18),
          const Color(0xFFDC6A73).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, curvePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
