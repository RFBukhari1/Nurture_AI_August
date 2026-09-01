import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'activities_screen.dart';
import 'companion_screen.dart';
import 'epds_quiz_screen.dart';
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

/// Screen 2 (Home Dashboard) destination screen full screen.
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
            color: const Color(0xFFFAF6EE),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            "nurture",
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2C302E),
                            ),
                          ),
                          Text(
                            ".",
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFD87D82),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // Welcome Back / Log In Icon Button
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.login_rounded, color: Color(0xFFDC6A73), size: 20),
                              tooltip: "Welcome Back / Log In",
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const LoginScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF2C302E), size: 20),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "you're doing great, mama.",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: const Color(0xFF6B726E),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Dashboard Feature Cards
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.person_add_alt_1_rounded,
                          title: "Create Account (Sign Up)",
                          subtitle: "Start your journey towards a better you",
                          color: const Color(0xFF5A7258),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => SignUpScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.lock_open_rounded,
                          title: "Welcome Back (Log In)",
                          subtitle: "Access your personalized maternal account",
                          color: const Color(0xFFDC6A73),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.quiz_outlined,
                          title: "EPDS Assessment",
                          subtitle: "10-question wellbeing quiz",
                          color: const Color(0xFF859567),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const EpdsQuizScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.psychology_outlined,
                          title: "AI Companion",
                          subtitle: "Chat with your support buddy",
                          color: const Color(0xFF90A892),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const CompanionScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.mood_outlined,
                          title: "Mood Tracker",
                          subtitle: "What does today feel like?",
                          color: const Color(0xFF7A937D),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const MoodTrackerScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.medication_outlined,
                          title: "Medicine Tracker",
                          subtitle: "Daily medication & reminders",
                          color: const Color(0xFF7E9070),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const MedicineTrackerScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.spa_outlined,
                          title: "Activities",
                          subtitle: "Take a moment for you",
                          color: const Color(0xFF839274),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ActivitiesScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.show_chart_rounded,
                          title: "Progress Dashboard",
                          subtitle: "You are showing up. That matters.",
                          color: const Color(0xFFDC6A73),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ProgressDashboardScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.auto_stories_outlined,
                          title: "Helpful Resources",
                          subtitle: "Curated articles, audios, & support",
                          color: const Color(0xFF233B27),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ResourcesScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.forum_outlined,
                          title: "Talk Sessions",
                          subtitle: "Connect with our experts",
                          color: const Color(0xFF233B27),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const TalkSessionsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.palette_outlined,
                          title: "Theme Store",
                          subtitle: "Choose your space, your energy",
                          color: const Color(0xFFF9C9C5),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ThemeStoreScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.military_tech_outlined,
                          title: "Your Badges",
                          subtitle: "Little milestones, big progress",
                          color: const Color(0xFF849467),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const BadgesScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.person_outline_rounded,
                          title: "My Profile",
                          subtitle: "Personal info, badges & settings",
                          color: const Color(0xFFE07A7F),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ProfileScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.chat_bubble_outline_rounded,
                          title: "Let's Talk",
                          subtitle: "Conversational assessment & check-in",
                          color: const Color(0xFF849467),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const LetsTalkScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.assignment_outlined,
                          title: "Initial Questionnaire",
                          subtitle: "Set your wellbeing baseline profile",
                          color: const Color(0xFF5A7258),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const InitialQuestionnaireScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.graphic_eq_rounded,
                          title: "Voice Emotion",
                          subtitle: "Voice recognition & mood check-in",
                          color: const Color(0xFFE07A7F),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const VoiceEmotionScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.child_care_rounded,
                          title: "Baby's Growth",
                          subtitle: "Track every beautiful step",
                          color: const Color(0xFF2C3E2D),
                          onTap: () {
                             Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const BabyGrowthScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.auto_stories_rounded,
                          title: "My Journal",
                          subtitle: "Watch your memories grow",
                          color: const Color(0xFF849467),
                          onTap: () {
                             Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const JournalScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.calendar_today_rounded,
                          title: "Weekly Report",
                          subtitle: "Your weekly mood & activity summary",
                          color: const Color(0xFFDC6A73),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const WeeklyReportScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.people_outline_rounded,
                          title: "Community",
                          subtitle: "You're not alone here",
                          color: const Color(0xFF859567),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const CommunityScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildFeatureCard(
                          context: context,
                          icon: Icons.contact_phone_outlined,
                          title: "Crisis Support",
                          subtitle: "Immediate local & national help",
                          color: const Color(0xFFDC6A73),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const CrisisContactsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Bottom Navigation Bar
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildNavItem(context, Icons.home_filled, "home", true, null),
                        _buildNavItem(
                          context,
                          Icons.show_chart_rounded,
                          "progress",
                          false,
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ProgressDashboardScreen(),
                              ),
                            );
                          },
                        ),
                        _buildNavItem(
                          context,
                          Icons.auto_stories_outlined,
                          "resources",
                          false,
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ResourcesScreen(),
                              ),
                            );
                          },
                        ),
                        _buildNavItem(
                          context,
                          Icons.person_outline_rounded,
                          "you",
                          false,
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const ProfileScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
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
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2C302E),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: const Color(0xFF6B726E),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, bool isActive, VoidCallback? onTap) {
    final color = isActive ? const Color(0xFFD87D82) : const Color(0xFF9E9E9E);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
