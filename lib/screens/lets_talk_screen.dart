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

  void _startAssessment() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _ConversationalAssessmentModal(),
    );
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
                    filterQuality: FilterQuality.high,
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
                    filterQuality: FilterQuality.high,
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
                    filterQuality: FilterQuality.high,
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
                            onPressed: _startAssessment,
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

/// Interactive Step-by-Step Conversational Wellness Assessment Flow Modal
class _ConversationalAssessmentModal extends StatefulWidget {
  const _ConversationalAssessmentModal();

  @override
  State<_ConversationalAssessmentModal> createState() =>
      __ConversationalAssessmentModalState();
}

class __ConversationalAssessmentModalState
    extends State<_ConversationalAssessmentModal> {
  int _currentStep = 0;
  String? _selectedMood;
  String? _selectedSleep;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'How are you feeling overall today?',
      'options': [
        '🌸 Calm & Rested',
        '🌿 Slightly Anxious',
        '🌧️ Overwhelmed',
        '🌙 Tired & Exhausted'
      ],
    },
    {
      'question': 'How has your sleep quality been lately?',
      'options': [
        '✨ Restful (7+ hours)',
        '😴 Interrupted sleep',
        '⚡ Hard to fall asleep',
        '🛌 Frequent night wakes'
      ],
    },
    {
      'question': 'What would bring you the most comfort right now?',
      'options': [
        '🧘 Guided Relaxation',
        '💬 Speak with an Expert',
        '📓 Reflective Journaling',
        '💊 Medication Reminder'
      ],
    },
  ];

  void _onOptionSelected(String option) {
    if (_currentStep == 0) {
      _selectedMood = option;
    } else if (_currentStep == 1) {
      _selectedSleep = option;
    }

    if (_currentStep < _questions.length - 1) {
      setState(() {
        _currentStep++;
      });
    } else {
      // Completed assessment
      setState(() {
        _currentStep = 3; // Completion state
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 430),
      decoration: const BoxDecoration(
        color: Color(0xFFFAF6EE),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF233B27).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (_currentStep < 3) ...[
              // Step Progress Bar
              Row(
                children: List.generate(
                  _questions.length,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: index <= _currentStep
                            ? const Color(0xFF233B27)
                            : const Color(0xFF233B27).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Question Title
              Text(
                _questions[_currentStep]['question'] as String,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF233B27),
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 20),

              // Selectable Options
              ...(_questions[_currentStep]['options'] as List<String>).map(
                (option) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: InkWell(
                    onTap: () => _onOptionSelected(option),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF233B27).withValues(alpha: 0.15),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF2C302E),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Color(0xFF233B27),
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ] else ...[
              // Completion & Recommendation View
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0xFF849467).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: Color(0xFF233B27),
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Thank you for sharing 🌸',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF233B27),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'We hear you. Based on your check-in, we recommend connecting with one of our compassionate maternal care experts.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        color: const Color(0xFF4A554D),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close sheet
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const TalkSessionsScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF233B27),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Connect with an Expert',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
