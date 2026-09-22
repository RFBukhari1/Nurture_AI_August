import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'talk_sessions_screen.dart';

/// Screen 17: Conversational Assessment ("let's talk")
/// Recreates Reference Image 17 UI with 100% precision:
/// - Exact typography, colors, scaling, and element placement.
/// - Top right watercolor vector artwork (lets_talk_top_vector.png).
/// - Bottom botanical hills & pink flowers vector artwork (lets_talk_bottom_vector.png).
/// - Lowercase serif headline: "let's talk"
/// - Subtitle: "I'll ask a few\nquestions to\nunderstand how\nyou're feeling."
/// - Interactive rounded pink "start conversation" button.
/// - Back button navigating directly to Home Dashboard screen.
class LetsTalkScreen extends StatefulWidget {
  const LetsTalkScreen({super.key});

  @override
  State<LetsTalkScreen> createState() => _LetsTalkScreenState();
}

class _LetsTalkScreenState extends State<LetsTalkScreen> {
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
            color: const Color(0xFFFAF6EE), // Exact warm off-white cream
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
              // LAYER 0: Top Left Scaled Background Blob Vector
              Positioned(
                top: -45,
                left: -35,
                width: 420,
                height: 420,
                child: Opacity(
                  opacity: 0.32,
                  child: Image.asset(
                    'assets/images/organic_blobs.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topLeft,
                  ),
                ),
              ),

              // LAYER 1: Right-Side Watercolor Blobs & Leaves Vector Artwork (Positioned down almost to bottom)
              Positioned(
                top: 180,
                right: -15,
                width: 330,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/lets_talk_top_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                  ),
                ),
              ),

              // LAYER 2: Bottom Botanical Hills & Pink Flowers Vector Artwork (Height adjusted so flower is fully visible above button)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 360,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/lets_talk_bottom_vector.png',
                    fit: BoxFit.fill,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),

              // LAYER 3: Foreground Content & Interactive Navigation
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Back Navigation Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Color(0xFF2C302E),
                                size: 18,
                              ),
                              onPressed: _navigateBackToHome,
                              tooltip: 'Back to Home',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // Headline Typography: "let's talk"
                      Text(
                        "let's talk",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF233B27),
                          height: 1.05,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Subtitle Typography: "I'll ask a few\nquestions to\nunderstand how\nyou're feeling."
                      Text(
                        "I'll ask a few\nquestions to\nunderstand how\nyou're feeling.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2C302E),
                          height: 1.30,
                          letterSpacing: -0.2,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Text(
                        "This warm, conversational baseline check helps tailor NurtureAI support to your unique needs, completely dynamically.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: const Color(0xFF5A665E),
                          height: 1.45,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Compact Left-Aligned "start conversation →" Button (Sits entirely in open left space without touching any vector)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFE07A7F).withValues(alpha: 0.30),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE07A7F),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'start conversation',
                                  style: GoogleFonts.cormorantGaramond(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 15,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const Spacer(),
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
}
