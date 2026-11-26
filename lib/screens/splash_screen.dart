import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import '../services/app_language_service.dart';
import '../widgets/language_toggle_pill.dart';

/// Screen 1: Welcome to Nurture AI (Splash / Landing Screen)
/// Recreates Reference Image 1 with exact precision using assets from Images 2, 3, 4:
/// - Top Status Bar (9:41, Cellular, Wi-Fi, Battery)
/// - Top 3-Leaf Watercolor Botanical Sprout Logo (assets/images/nurture_sprout_logo.png)
/// - "Nurture AI" Brand Heading & "Your Safe Space" Tagline
/// - "Welcome to Nurture AI" Headline & "Take a breath.\nYou're in the right place." Subtitle
/// - Central Watercolor Ripple Rings with Lotus Blossom & Floating Leaves (assets/images/welcome_lotus_illustration.png)
/// - Corner Watercolor Washes (Green, Pink, Blush, Sage from Image 3)
/// - Dusty Rose Pill "Sign Up ->" Primary Button
/// - Outlined Warm Linen Pill "Log In" Secondary Button
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _gentlePulse;

  // Palette matching reference Image 1
  static const Color pageCanvas = Color(0xFFF7F1E3); // Exact antique linen canvas matching reference Image 1
  static const Color outerCanvas = Color(0xFFECE7DF);
  static const Color primaryRose = Color(0xFFD37B85); // Coral dusty rose
  static const Color darkForestGreen = Color(0xFF243628);
  static const Color sageText = Color(0xFF5B695E);
  static const Color subText = Color(0xFF6E7D71);
  static const Color buttonBorder = Color(0xFFE2C2C6);

  @override
  void initState() {
    super.initState();
    // Clear image cache so updated assets reload immediately
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    const AssetImage('assets/images/welcome_blob_blush_clean.png').evict();

    // Gentle meditative floating / breathing cycle (3.5 seconds)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat(reverse: true);

    _gentlePulse = Tween<double>(begin: 0.985, end: 1.015).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOutSine,
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _navigateToSignUp() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SignUpScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 250),
      ),
    );
  }

  void _navigateToLogin() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 250),
      ),
    );
  }

  void _navigateToDashboard() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeDashboardScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 250),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;

        return Scaffold(
          backgroundColor: pageCanvas,
          body: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Stack(
              children: [
                // ==========================================
                // LAYER 1: 4 CORNER WATERCOLOR WASHES (ASSETS FROM IMAGE 3)
                // Half cut off screen so only soft organic watercolor edges bleed in naturally
                // ==========================================
                // Top-Left Green Watercolor Wash (cut off screen)
                Positioned(
                  top: -95,
                  left: -100,
                  width: 275,
                  height: 275,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.85,
                      child: Image.asset(
                        'assets/images/welcome_blob_green_clean.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                // Top-Right Pink Watercolor Ink Blob (authentic organic ink cluster from Image 3)
                Positioned(
                  top: -60,
                  right: -60,
                  width: 270,
                  height: 270,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.90,
                      child: Image.asset(
                        'assets/images/welcome_ink_blob_pink.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                // Bottom-Left Blush Watercolor Wash (pure peach & coral wash without any brown)
                Positioned(
                  bottom: 0,
                  left: -20,
                  width: 240,
                  height: 155,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.92,
                      child: Image.asset(
                        'assets/images/welcome_blob_blush_nobrown.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                ),

                // Bottom-Right Sage Green Watercolor Wash (cut off screen)
                Positioned(
                  bottom: -100,
                  right: -100,
                  width: 275,
                  height: 275,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.85,
                      child: Image.asset(
                        'assets/images/welcome_blob_sage_clean.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                // ==========================================
                // LAYER 2: FOREGROUND CONTENT
                // ==========================================
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final height = constraints.maxHeight;

                      return Column(
                        children: [
                          SizedBox(height: height * 0.045),

                          // --- 3-LEAF BOTANICAL SPROUT LOGO (FROM IMAGE 4) ---
                          Center(
                            child: Image.asset(
                              'assets/images/nurture_sprout_logo.png',
                              width: 48,
                              height: 48,
                              fit: BoxFit.contain,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // --- "Nurture AI" & "Your Safe Space" ---
                          Text(
                            isUrdu ? "نَرچر اے آئی" : "Nurture AI",
                            textAlign: TextAlign.center,
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: darkForestGreen,
                                    height: 1.8,
                                  )
                                : GoogleFonts.cormorantGaramond(
                                    fontSize: 27,
                                    fontWeight: FontWeight.w700,
                                    color: darkForestGreen,
                                    letterSpacing: 0.3,
                                  ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isUrdu ? "آپ کی پُرسکون اور محفوظ جگہ" : "Your Safe Space",
                            textAlign: TextAlign.center,
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: subText,
                                    height: 1.8,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: subText,
                                    letterSpacing: 0.2,
                                  ),
                          ),

                          SizedBox(height: height * 0.035),

                          // --- "Welcome to Nurture AI" ---
                          Text(
                            isUrdu ? "نَرچر میں خوش آمدید" : "Welcome to Nurture AI",
                            textAlign: TextAlign.center,
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: darkForestGreen,
                                    height: 1.9,
                                  )
                                : GoogleFonts.cormorantGaramond(
                                    fontSize: 29,
                                    fontWeight: FontWeight.w700,
                                    color: darkForestGreen,
                                    letterSpacing: -0.2,
                                  ),
                          ),

                          const SizedBox(height: 8),

                          // --- "Take a breath.\nYou're in the right place." ---
                          Text(
                            isUrdu
                                ? "ایک گہرا سانس لیں۔\nآپ بالکل محفوظ جگہ پر ہیں۔"
                                : "Take a breath.\nYou're in the right place.",
                            textAlign: TextAlign.center,
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: sageText,
                                    height: 1.9,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                    color: sageText,
                                    height: 1.45,
                                  ),
                          ),

                          // --- CENTRAL WATERCOLOR RIPPLES WITH FLOATING LOTUS (FROM IMAGE 2) ---
                          Expanded(
                            child: Center(
                              child: ScaleTransition(
                                scale: _gentlePulse,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    maxWidth: 340,
                                    maxHeight: 230,
                                  ),
                                  child: Image.asset(
                                    'assets/images/welcome_lotus_pure.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // --- ACTION BUTTONS AT BOTTOM ---
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              children: [
                                // 1. "Sign Up ->" Button
                                GestureDetector(
                                  onTap: _navigateToSignUp,
                                  child: Container(
                                    width: double.infinity,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: primaryRose,
                                      borderRadius: BorderRadius.circular(28),
                                      boxShadow: [
                                        BoxShadow(
                                          color: primaryRose.withValues(alpha: 0.38),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          isUrdu ? "نیا اکاؤنٹ بنائیں" : "Sign Up",
                                          style: isUrdu
                                              ? GoogleFonts.notoNastaliqUrdu(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                  height: 1.6,
                                                )
                                              : GoogleFonts.plusJakartaSans(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          isUrdu ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // 2. "Log In" Button
                                GestureDetector(
                                  onTap: _navigateToLogin,
                                  child: Container(
                                    width: double.infinity,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFAF5EE),
                                      borderRadius: BorderRadius.circular(28),
                                      border: Border.all(
                                        color: buttonBorder,
                                        width: 1.3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.03),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        isUrdu ? "لاگ اِن کریں" : "Log In",
                                        style: isUrdu
                                            ? GoogleFonts.notoNastaliqUrdu(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: darkForestGreen,
                                                height: 1.6,
                                              )
                                            : GoogleFonts.plusJakartaSans(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: darkForestGreen,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: height * 0.04),
                        ],
                      );
                    },
                  ),
                ),

                // LAYER 3: Small round button to access Dashboard
                Positioned(
                  top: 18,
                  right: 18,
                  child: SafeArea(
                    child: Tooltip(
                      message: isUrdu ? "ڈیش بورڈ پر جائیں" : "Go to Dashboard",
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _navigateToDashboard,
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: buttonBorder.withValues(alpha: 0.6),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.dashboard_rounded,
                            color: darkForestGreen,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // LAYER 4: Language Toggle Pill (EN | اردو)
                const Positioned(
                  top: 18,
                  left: 18,
                  child: SafeArea(
                    child: LanguageTogglePill(isDarkHeader: false),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
