import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import '../services/mood_service.dart';

/// Screen: Mood Tracker ("what does today feel like?")
/// Replicates Pic 1 reference image with 100% precision:
/// - Top right botanical leaf branch (assets/images/botanical_leaves.png).
/// - Scaled up typography, larger face circles (96px), and prominent grid filling the screen.
/// - 6 interactive, animated, clickable mood faces:
///   1. calm (sage green)
///   2. anxious (coral red)
///   3. sad (soft pink)
///   4. happy (light olive)
///   5. tired (rose red)
///   6. stressed (light rose pink)
class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen> {
  String? _selectedMood;
  bool _isSaving = false;
  final MoodService _moodService = MoodService();

  final List<Map<String, dynamic>> _moods = [
    {
      'id': 'calm',
      'label': 'calm',
      'color': const Color(0xFF839274),
      'type': _MoodType.calm,
    },
    {
      'id': 'anxious',
      'label': 'anxious',
      'color': const Color(0xFFDC6A73),
      'type': _MoodType.anxious,
    },
    {
      'id': 'sad',
      'label': 'sad',
      'color': const Color(0xFFEE8F95),
      'type': _MoodType.sad,
    },
    {
      'id': 'happy',
      'label': 'happy',
      'color': const Color(0xFFA6B695),
      'type': _MoodType.happy,
    },
    {
      'id': 'tired',
      'label': 'tired',
      'color': const Color(0xFFDC6A73),
      'type': _MoodType.tired,
    },
    {
      'id': 'stressed',
      'label': 'stressed',
      'color': const Color(0xFFEE8F95),
      'type': _MoodType.stressed,
    },
  ];

  void _onSelectMood(String moodId) {
    setState(() {
      _selectedMood = moodId;
    });
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFDF7F0);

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
              // LAYER 0: Scaled Up Top Background Texture Blob
              Positioned(
                top: -40,
                left: -30,
                width: 360,
                height: 360,
                child: Opacity(
                  opacity: 0.35,
                  child: Image.asset(
                    'assets/images/organic_blobs.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topLeft,
                  ),
                ),
              ),

              // LAYER 1: Top Right Botanical Leaf Branch Asset (Scaled Up)
              Positioned(
                top: 10,
                right: 0,
                height: 300,
                child: Image.asset(
                  'assets/images/botanical_leaves.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.topRight,
                ),
              ),

              // LAYER 2: Bottom Right Green-Pink Organic Blob Vector (Light Opacity)
              Positioned(
                bottom: -20,
                right: -20,
                width: 330,
                height: 330,
                child: Opacity(
                  opacity: 0.25,
                  child: Image.asset(
                    'assets/images/organic_blobs.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                  ),
                ),
              ),

              // LAYER 2: Main Layout Content
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 54),

                      // Header Title: "what does today feel like?" (Scaled Up)
                      Text(
                        "what does\ntoday feel\nlike?",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF233219),
                          height: 1.04,
                          letterSpacing: -0.4,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Subtitle: "Pick what matches you most."
                      Text(
                        "Pick what matches you most.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF233219),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // 2 Rows x 3 Columns Grid of Scaled Up Mood Face Circles (96px)
                      Expanded(
                        child: GridView.builder(
                          clipBehavior: Clip.none,
                          padding: const EdgeInsets.only(top: 10, bottom: 10),
                          physics: const BouncingScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 28,
                            crossAxisSpacing: 18,
                            childAspectRatio: 0.74,
                          ),
                          itemCount: _moods.length,
                          itemBuilder: (context, index) {
                            final mood = _moods[index];
                            final isSelected = _selectedMood == mood['id'];

                            return _buildMoodCard(
                              id: mood['id'] as String,
                              label: mood['label'] as String,
                              color: mood['color'] as Color,
                              type: mood['type'] as _MoodType,
                              isSelected: isSelected,
                            );
                          },
                        ),
                      ),

                      // Selected Mood Feedback Banner & Action
                      if (_selectedMood != null) ...[
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: _moods.firstWhere((m) =>
                                      m['id'] == _selectedMood)['color'] as Color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "Selected: ${_selectedMood!.toUpperCase()}",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF233219),
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: _isSaving ? null : () async {
                                  setState(() {
                                    _isSaving = true;
                                  });
                                  try {
                                    await _moodService.saveMood(_selectedMood!);
                                    if (mounted) {
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const HomeDashboardScreen(),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Failed to save mood: ${e.toString()}'),
                                          backgroundColor: const Color(0xFFDC6A73),
                                        ),
                                      );
                                      setState(() {
                                        _isSaving = false;
                                      });
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF233219),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                ),
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        "Save Mood",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ],
                  ),
                ),
              ),

              // LAYER 3: Top Left Back Button (Interactive)
              Positioned(
                top: 44,
                left: 20,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const HomeDashboardScreen(),
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF2C302E),
                        size: 19,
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

  Widget _buildMoodCard({
    required String id,
    required String label,
    required Color color,
    required _MoodType type,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => _onSelectMood(id),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated Scaled Up Circle Face Button (96px diameter)
          AnimatedScale(
            scale: isSelected ? 1.08 : 1.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(
                        color: const Color(0xFF233219),
                        width: 4.0,
                      )
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: isSelected ? 0.50 : 0.25),
                    blurRadius: isSelected ? 18 : 10,
                    offset: Offset(0, isSelected ? 7 : 4),
                  ),
                ],
              ),
              child: CustomPaint(
                painter: _MoodFacePainter(type: type),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Mood Label (Scaled Up)
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16.5,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
              color: const Color(0xFF233219),
            ),
          ),
        ],
      ),
    );
  }
}

enum _MoodType {
  calm,
  anxious,
  sad,
  happy,
  tired,
  stressed,
}

/// Custom Face Features Painter drawing cute minimal faces matching reference image (Scaled Up)
class _MoodFacePainter extends CustomPainter {
  final _MoodType type;

  _MoodFacePainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final whiteEyePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final whiteLinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round;

    switch (type) {
      case _MoodType.calm:
        // 2 White dot eyes
        canvas.drawCircle(center + const Offset(-17, -12), 4.5, whiteEyePaint);
        canvas.drawCircle(center + const Offset(17, -12), 4.5, whiteEyePaint);
        // Smooth white smile arc
        final smilePath = Path();
        smilePath.addArc(
          Rect.fromCircle(center: center + const Offset(0, 3), radius: 15),
          0.2,
          2.7,
        );
        canvas.drawPath(smilePath, whiteLinePaint);
        break;

      case _MoodType.anxious:
        // 2 White dot eyes
        canvas.drawCircle(center + const Offset(-17, -12), 4.5, whiteEyePaint);
        canvas.drawCircle(center + const Offset(17, -12), 4.5, whiteEyePaint);
        // Sharp multi-zigzag wave mouth line
        final wavePath = Path();
        wavePath.moveTo(center.dx - 16, center.dy + 10);
        wavePath.lineTo(center.dx - 10, center.dy + 5);
        wavePath.lineTo(center.dx - 4, center.dy + 14);
        wavePath.lineTo(center.dx + 2, center.dy + 5);
        wavePath.lineTo(center.dx + 8, center.dy + 14);
        wavePath.lineTo(center.dx + 16, center.dy + 10);
        canvas.drawPath(wavePath, whiteLinePaint);
        break;

      case _MoodType.sad:
        // 2 White dot eyes
        canvas.drawCircle(center + const Offset(-17, -12), 4.5, whiteEyePaint);
        canvas.drawCircle(center + const Offset(17, -12), 4.5, whiteEyePaint);
        // White downward frown arc
        final sadPath = Path();
        sadPath.addArc(
          Rect.fromCircle(center: center + const Offset(0, 19), radius: 15),
          3.4,
          2.6,
        );
        canvas.drawPath(sadPath, whiteLinePaint);
        break;

      case _MoodType.happy:
        // 2 White dot eyes
        canvas.drawCircle(center + const Offset(-17, -12), 4.5, whiteEyePaint);
        canvas.drawCircle(center + const Offset(17, -12), 4.5, whiteEyePaint);
        // White upward smile arc
        final happyPath = Path();
        happyPath.addArc(
          Rect.fromCircle(center: center + const Offset(0, 4), radius: 16),
          0.1,
          2.95,
        );
        canvas.drawPath(happyPath, whiteLinePaint);
        break;

      case _MoodType.tired:
        // Sleepy heavy-lidded eyes
        canvas.drawLine(
          center + const Offset(-22, -14),
          center + const Offset(-10, -14),
          whiteLinePaint,
        );
        canvas.drawCircle(center + const Offset(-16, -9), 3.5, whiteEyePaint);

        canvas.drawLine(
          center + const Offset(10, -14),
          center + const Offset(22, -14),
          whiteLinePaint,
        );
        canvas.drawCircle(center + const Offset(16, -9), 3.5, whiteEyePaint);

        // Open small white circle mouth (o)
        canvas.drawCircle(center + const Offset(0, 11), 6.0, whiteEyePaint);
        break;

      case _MoodType.stressed:
        // Squeezed tight eyes (> <) in white
        final leftEyePath = Path();
        leftEyePath.moveTo(center.dx - 22, center.dy - 15);
        leftEyePath.lineTo(center.dx - 14, center.dy - 10);
        leftEyePath.lineTo(center.dx - 22, center.dy - 5);
        canvas.drawPath(leftEyePath, whiteLinePaint);

        final rightEyePath = Path();
        rightEyePath.moveTo(center.dx + 22, center.dy - 15);
        rightEyePath.lineTo(center.dx + 14, center.dy - 10);
        rightEyePath.lineTo(center.dx + 22, center.dy - 5);
        canvas.drawPath(rightEyePath, whiteLinePaint);

        // White squiggly wavy mouth line
        final stressPath = Path();
        stressPath.moveTo(center.dx - 15, center.dy + 11);
        stressPath.quadraticBezierTo(
          center.dx - 7, center.dy + 5,
          center.dx, center.dy + 12,
        );
        stressPath.quadraticBezierTo(
          center.dx + 7, center.dy + 19,
          center.dx + 15, center.dy + 11,
        );
        canvas.drawPath(stressPath, whiteLinePaint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
