import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/splash_buttons.dart';
import 'home_dashboard_screen.dart';
import 'login_screen.dart';

/// Screen 1: Splash Screen
/// Formatted to fill mobile screens 100% edge-to-edge, and centered in a crisp 
/// mobile device frame on wide desktop web browsers.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Fade in screen over 300 ms requirement
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _navigateToScreen2() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeDashboardScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _navigateToLogin() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE7DF),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: 430,
              maxHeight: 932,
            ),
            width: double.infinity,
            height: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFF8F6F0), // Exact warm cream shade
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 25,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final height = constraints.maxHeight;

                return Stack(
                  children: [
                    // LAYER 1: Exact Warm Cream Background
                    Container(color: const Color(0xFFF8F6F0)),

                    // LAYER 2: Organic Blobs Vector Asset (Scaled UP - lower 60% of mobile screen)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: height * 0.60,
                      child: Image.asset(
                        'assets/images/organic_blobs.png',
                        fit: BoxFit.fill,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),

                    // LAYER 3: Botanical Leaf Branch Vector Asset (Scaled UP - lower 70% of screen)
                    Positioned(
                      right: 0,
                      bottom: height * 0.02,
                      height: height * 0.70,
                      child: Image.asset(
                        'assets/images/botanical_leaves.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomRight,
                      ),
                    ),

                    // LAYER 3.5: Top-Right Log In Quick Action
                    Positioned(
                      top: 45,
                      right: 24,
                      child: GestureDetector(
                        onTap: _navigateToLogin,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.login_rounded, color: Color(0xFFDC6A73), size: 16),
                              const SizedBox(width: 6),
                              Text(
                                "welcome back",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF233219),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // LAYER 4: Text Content (Headline & Paragraph)
                    Positioned(
                      top: height * 0.11,
                      left: 28,
                      right: 28,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Four-line headline with darker forest green color
                          Text(
                            "you matter.\nyour well-being\nnurtures\neverything.",
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 44,
                              height: 1.15,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF233219), // Deep Dark Forest Green
                              letterSpacing: -0.3,
                            ),
                          ),

                          const SizedBox(height: 26),

                          // Small paragraph with darker forest green color
                          Text(
                            "A gentle space for\nmoms to feel better,\nevery day.",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18.5,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF233219), // Deep Dark Forest Green
                              letterSpacing: 0.1,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // LAYER 5: Buttons aligned at bottom left
                    Positioned(
                      left: 28,
                      bottom: 46,
                      child: SplashButtonsRow(
                        onTap: _navigateToScreen2,
                        onQuizTap: _navigateToLogin,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
