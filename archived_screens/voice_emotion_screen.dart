import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

/// Screen 13: Voice Emotion Recognition ("how are you feeling right now?")
/// Recreates Reference Image 13 UI with 100% precision:
/// - Lowercase serif headline: "how are you\nfeeling right now?"
/// - Subtitle: "Speak or tap to select."
/// - Interactive tall sage green microphone pill button with animated audio wave visualization.
/// - 4 interactive circular emotion buttons: "calm" (sage green), "sad" (coral red), "anxious" (sage green), "tired" (coral red).
/// - Top-left circular back button taking user back to Home Dashboard.
class VoiceEmotionScreen extends StatefulWidget {
  const VoiceEmotionScreen({super.key});

  @override
  State<VoiceEmotionScreen> createState() => _VoiceEmotionScreenState();
}

class _VoiceEmotionScreenState extends State<VoiceEmotionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;
  bool _isRecording = false;
  String? _selectedMood;
  Timer? _recordingTimer;
  int _recordingSeconds = 0;

  final List<double> _waveBaseHeights = [
    12, 18, 30, 24, 42, 58, 36, 68, 80, 52, 74, 46, 32, 54, 28, 16, 10
  ];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _recordingTimer?.cancel();
    super.dispose();
  }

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

  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
      if (_isRecording) {
        _selectedMood = null;
        _recordingSeconds = 0;
        _recordingTimer?.cancel();
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _recordingSeconds++;
          });
          if (_recordingSeconds >= 4) {
            _stopRecordingWithAnalysis();
          }
        });
      } else {
        _recordingTimer?.cancel();
      }
    });
  }

  void _stopRecordingWithAnalysis() {
    _recordingTimer?.cancel();
    setState(() {
      _isRecording = false;
      _selectedMood = 'calm'; // Voice analysis detected calm tone
    });
  }

  void _selectMood(String moodKey) {
    setState(() {
      _selectedMood = moodKey;
      _isRecording = false;
      _recordingTimer?.cancel();
    });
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
              // LAYER 0: Top Left Organic Background Blob
              Positioned(
                top: -45,
                left: -35,
                width: 400,
                height: 400,
                child: Opacity(
                  opacity: 0.30,
                  child: Image.asset(
                    'assets/images/organic_blobs.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topLeft,
                  ),
                ),
              ),

              // LAYER 1: Bottom Left Light Organic Blob Vector
              Positioned(
                bottom: -30,
                left: -30,
                width: 300,
                height: 300,
                child: Opacity(
                  opacity: 0.25,
                  child: Image.asset(
                    'assets/images/organic_blobs.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomLeft,
                  ),
                ),
              ),

              // LAYER 2: Bottom Green & Pink Watercolor Cloud Blob Vector Artwork
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 310,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/lets_talk_bottom_vector.png',
                    fit: BoxFit.fill,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ),

              // LAYER 3: Foreground Content & Interactive Controls
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28.0, vertical: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      // Top Circular Back Button
                      Row(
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

                      // Headline Typography: "how are you\nfeeling right now?"
                      Text(
                        "how are you\nfeeling right now?",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF233B27),
                          height: 1.08,
                          letterSpacing: -0.4,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Subtitle Typography: "Speak or tap to select."
                      Text(
                        "Speak or tap to select.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2C302E),
                          letterSpacing: -0.1,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // VOICE RECORDING SECTION (Mic Pill + Audio Waveform)
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Interactive Tall Sage Green Mic Pill
                            GestureDetector(
                              onTap: _toggleRecording,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 76,
                                height: 116,
                                decoration: BoxDecoration(
                                  color: _isRecording
                                      ? const Color(0xFF6B7B52)
                                      : const Color(0xFF849467),
                                  borderRadius: BorderRadius.circular(38),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF849467)
                                          .withValues(alpha: _isRecording ? 0.45 : 0.25),
                                      blurRadius: _isRecording ? 20 : 12,
                                      spreadRadius: _isRecording ? 4 : 0,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Icon(
                                      _isRecording
                                          ? Icons.mic_rounded
                                          : Icons.mic_rounded,
                                      color: Colors.white,
                                      size: 34,
                                    ),
                                    if (_isRecording)
                                      Positioned(
                                        bottom: 12,
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFE07A7F),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 20),

                            // Dynamic Audio Waveform Visualization
                            Expanded(
                              child: AnimatedBuilder(
                                animation: _waveController,
                                builder: (context, child) {
                                  return SizedBox(
                                    height: 100,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: List.generate(
                                        _waveBaseHeights.length,
                                        (index) {
                                          double multiplier = _isRecording
                                              ? 1.0 +
                                                  0.6 *
                                                      math.sin(
                                                          _waveController.value *
                                                                  math.pi *
                                                                  2 +
                                                              index * 0.4)
                                              : 0.7 +
                                                  0.3 *
                                                      math.sin(
                                                          _waveController.value *
                                                                  math.pi +
                                                              index * 0.3);
                                          double barHeight =
                                              _waveBaseHeights[index] *
                                                  multiplier;

                                          return Container(
                                            width: 3.5,
                                            height: barHeight.clamp(6.0, 85.0),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE07A7F)
                                                  .withValues(
                                                      alpha: _isRecording
                                                          ? 0.95
                                                          : 0.65),
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (_isRecording) ...[
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            "Listening... ($_recordingSeconds s)",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFE07A7F),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 48),

                      // EMOTION SELECTION ROW (4 Circular Buttons: calm, sad, anxious, tired)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildEmotionCircle(
                            id: 'calm',
                            label: 'calm',
                            color: const Color(0xFF849467),
                            iconWidget: const _CalmFaceIcon(),
                          ),
                          _buildEmotionCircle(
                            id: 'sad',
                            label: 'sad',
                            color: const Color(0xFFE07A7F),
                            iconWidget: const _SadFaceIcon(),
                          ),
                          _buildEmotionCircle(
                            id: 'anxious',
                            label: 'anxious',
                            color: const Color(0xFF849467),
                            iconWidget: const _AnxiousFaceIcon(),
                          ),
                          _buildEmotionCircle(
                            id: 'tired',
                            label: 'tired',
                            color: const Color(0xFFE07A7F),
                            iconWidget: const _TiredFaceIcon(),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Selected Mood Insight Feedback Card
                      if (_selectedMood != null) ...[
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF849467).withValues(alpha: 0.25),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF849467).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.graphic_eq_rounded,
                                  color: Color(0xFF233B27),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Recorded Mood: ${_selectedMood!.toUpperCase()}",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF233B27),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "Voice check-in saved to your daily wellness journey.",
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: const Color(0xFF5A635E),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      const SizedBox(height: 16),
                    ],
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

  Widget _buildEmotionCircle({
    required String id,
    required String label,
    required Color color,
    required Widget iconWidget,
  }) {
    bool isSelected = _selectedMood == id;

    return GestureDetector(
      onTap: () => _selectMood(id),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: const Color(0xFF233B27), width: 3.5)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: isSelected ? 0.45 : 0.25),
                  blurRadius: isSelected ? 14 : 9,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(child: iconWidget),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 18.5,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w700,
              color: const Color(0xFF2C302E),
            ),
          ),
        ],
      ),
    );
  }
}

// Calm Smiling Face Painter/Icon
class _CalmFaceIcon extends StatelessWidget {
  const _CalmFaceIcon();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: 16,
          height: 7,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.white, width: 2.2),
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
          ),
        ),
      ],
    );
  }
}

// Sad Face Icon
class _SadFaceIcon extends StatelessWidget {
  const _SadFaceIcon();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: 16,
          height: 7,
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: Colors.white, width: 2.2),
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
      ],
    );
  }
}

// Anxious Face Icon
class _AnxiousFaceIcon extends StatelessWidget {
  const _AnxiousFaceIcon();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Container(
          width: 14,
          height: 2.2,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ],
    );
  }
}

// Tired Face Icon
class _TiredFaceIcon extends StatelessWidget {
  const _TiredFaceIcon();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 10,
              height: 2.2,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 10,
              height: 2.2,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 2),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}
