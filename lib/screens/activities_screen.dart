import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

/// Screen 8: Activities ("take a moment for you")
/// Recreates Reference Image 8 UI with 100% precision:
/// - Exact typography, colors, scaling, and element placement.
/// - 4 Interactive Activity Cards:
///   1. breathe (5 min) - Leaf graphic
///   2. mindful walk (10 min) - Sneaker graphic
///   3. gratitude note (3 min) - Heart graphic
///   4. soothing music (15 min) - Music note graphic
/// - Interactive back button returning to Home Dashboard screen.
/// - Interactive modal sheets for guided activities.
class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivityItem {
  final String id;
  final String title;
  final String duration;
  final _ActivityType type;

  const _ActivityItem({
    required this.id,
    required this.title,
    required this.duration,
    required this.type,
  });
}

enum _ActivityType { breathe, mindfulWalk, gratitudeNote, soothingMusic }

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final List<_ActivityItem> _activities = const [
    _ActivityItem(
      id: 'breathe',
      title: 'breathe',
      duration: '5 min',
      type: _ActivityType.breathe,
    ),
    _ActivityItem(
      id: 'mindful_walk',
      title: 'mindful walk',
      duration: '10 min',
      type: _ActivityType.mindfulWalk,
    ),
    _ActivityItem(
      id: 'gratitude_note',
      title: 'gratitude note',
      duration: '3 min',
      type: _ActivityType.gratitudeNote,
    ),
    _ActivityItem(
      id: 'soothing_music',
      title: 'soothing music',
      duration: '15 min',
      type: _ActivityType.soothingMusic,
    ),
  ];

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

  void _onOpenActivity(_ActivityItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) => _ActivityDetailSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Warm ivory background matching Reference Image 8
    const backgroundColor = Color(0xFFFAF6F0);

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
              // LAYER 1: Scaled Up Top Background Texture Blob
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

              // LAYER 2: Top Right Botanical Leaves Vector (Scaled Up)
              Positioned(
                top: 10,
                right: 0,
                height: 260,
                child: Image.asset(
                  'assets/images/botanical_leaves.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.topRight,
                ),
              ),

              // LAYER 3: Bottom Right Green-Pink Organic Blob Vector (Light Opacity)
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

              // LAYER 2: Main Content Layout
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 14),

                      // Back Button Header Row -> Home Dashboard
                      Row(
                        children: [
                          _InteractiveIconButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            onTap: _navigateBackToHome,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Header Headline: "take a\nmoment\nfor you"
                      Text(
                        "take a\nmoment\nfor you",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF233B27),
                          height: 1.05,
                          letterSpacing: -0.4,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // 4 Activity Cards Container
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: _activities.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final item = _activities[index];
                            return _InteractiveActivityCard(
                              item: item,
                              onTap: () => _onOpenActivity(item),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 32),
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

/// Interactive Back / Icon button with smooth press animation
class _InteractiveIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _InteractiveIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  State<_InteractiveIconButton> createState() =>
      _InteractiveIconButtonState();
}

class _InteractiveIconButtonState extends State<_InteractiveIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          width: 44,
          height: 44,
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
          child: Center(
            child: Icon(
              widget.icon,
              color: const Color(0xFF233B27),
              size: 19,
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive Activity Card component with press scale feedback & custom graphics
class _InteractiveActivityCard extends StatefulWidget {
  final _ActivityItem item;
  final VoidCallback onTap;

  const _InteractiveActivityCard({
    required this.item,
    required this.onTap,
  });

  @override
  State<_InteractiveActivityCard> createState() =>
      _InteractiveActivityCardState();
}

class _InteractiveActivityCardState extends State<_InteractiveActivityCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          height: 114,
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left Graphic Container
              SizedBox(
                width: 64,
                height: 64,
                child: Center(
                  child: CustomPaint(
                    size: const Size(48, 48),
                    painter: _ActivityGraphicPainter(type: item.type),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Title & Duration Text
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2B302C),
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.duration,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF555C57),
                      ),
                    ),
                  ],
                ),
              ),

              // Circular Right Arrow / Play Button
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF233B27),
                    width: 2.2,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Color(0xFF233B27),
                    size: 20,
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

/// Custom graphics painter drawing exact watercolor/line icons for each activity
class _ActivityGraphicPainter extends CustomPainter {
  final _ActivityType type;

  _ActivityGraphicPainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    switch (type) {
      case _ActivityType.breathe:
        // Clear Iconic Single Botanical Leaf Icon
        final leafPath = Path();
        leafPath.moveTo(center.dx - 12, center.dy + 18);
        leafPath.quadraticBezierTo(
          center.dx - 6, center.dy + 10,
          center.dx - 4, center.dy + 4,
        );
        leafPath.cubicTo(
          center.dx - 22, center.dy - 2,
          center.dx - 24, center.dy - 18,
          center.dx + 4, center.dy - 22,
        );
        leafPath.cubicTo(
          center.dx + 18, center.dy - 12,
          center.dx + 14, center.dy + 2,
          center.dx - 4, center.dy + 4,
        );
        leafPath.close();

        final leafFill = Paint()
          ..color = const Color(0xFF829474)
          ..style = PaintingStyle.fill;

        final leafStroke = Paint()
          ..color = const Color(0xFF3B533A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

        canvas.drawPath(leafPath, leafFill);
        canvas.drawPath(leafPath, leafStroke);

        // Center vein down the leaf
        final veinPath = Path();
        veinPath.moveTo(center.dx - 12, center.dy + 18);
        veinPath.quadraticBezierTo(
          center.dx - 4, center.dy + 4,
          center.dx + 2, center.dy - 18,
        );
        canvas.drawPath(veinPath, leafStroke);

        // Side veins
        final sideVeinPaint = Paint()
          ..color = const Color(0xFF3B533A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round;

        canvas.drawLine(
          Offset(center.dx - 3, center.dy - 2),
          Offset(center.dx - 11, center.dy - 8),
          sideVeinPaint,
        );
        canvas.drawLine(
          Offset(center.dx + 1, center.dy - 8),
          Offset(center.dx + 9, center.dy - 14),
          sideVeinPaint,
        );
        break;

      case _ActivityType.mindfulWalk:
        // Clear Iconic Walking Shoe / Sneaker Icon
        final shoePath = Path();
        shoePath.moveTo(center.dx - 20, center.dy + 10);
        shoePath.lineTo(center.dx + 18, center.dy + 10);
        shoePath.cubicTo(
          center.dx + 24, center.dy + 10,
          center.dx + 24, center.dy + 2,
          center.dx + 16, center.dy,
        );
        shoePath.lineTo(center.dx + 2, center.dy - 6);
        shoePath.cubicTo(
          center.dx - 4, center.dy - 14,
          center.dx - 14, center.dy - 16,
          center.dx - 18, center.dy - 8,
        );
        shoePath.cubicTo(
          center.dx - 22, center.dy - 2,
          center.dx - 22, center.dy + 6,
          center.dx - 20, center.dy + 10,
        );
        shoePath.close();

        final shoeFill = Paint()
          ..color = const Color(0xFF829474)
          ..style = PaintingStyle.fill;

        final shoeOutline = Paint()
          ..color = const Color(0xFF3B533A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

        canvas.drawPath(shoePath, shoeFill);
        canvas.drawPath(shoePath, shoeOutline);

        // Sole line accent
        final soleLine = Path();
        soleLine.moveTo(center.dx - 20, center.dy + 5);
        soleLine.lineTo(center.dx + 22, center.dy + 5);
        canvas.drawPath(
          soleLine,
          Paint()
            ..color = const Color(0xFF3B533A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );

        // White Shoelaces
        final lacePaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round;

        canvas.drawLine(
          Offset(center.dx - 2, center.dy - 8),
          Offset(center.dx + 6, center.dy - 4),
          lacePaint,
        );
        canvas.drawLine(
          Offset(center.dx + 2, center.dy - 3),
          Offset(center.dx + 10, center.dy + 1),
          lacePaint,
        );
        break;

      case _ActivityType.gratitudeNote:
        // Soft Pink Watercolor Heart
        final heartPaint = Paint()
          ..color = const Color(0xFFEE8F95)
          ..style = PaintingStyle.fill;

        final heartPath = Path();
        heartPath.moveTo(center.dx, center.dy + 16);
        heartPath.cubicTo(
          center.dx - 22, center.dy + 2,
          center.dx - 24, center.dy - 16,
          center.dx - 12, center.dy - 16,
        );
        heartPath.cubicTo(
          center.dx - 4, center.dy - 16,
          center.dx, center.dy - 8,
          center.dx, center.dy - 8,
        );
        heartPath.cubicTo(
          center.dx, center.dy - 8,
          center.dx + 4, center.dy - 16,
          center.dx + 12, center.dy - 16,
        );
        heartPath.cubicTo(
          center.dx + 24, center.dy - 16,
          center.dx + 22, center.dy + 2,
          center.dx, center.dy + 16,
        );
        canvas.drawPath(heartPath, heartPaint);
        break;

      case _ActivityType.soothingMusic:
        // Musical Double Eighth Note Outline
        final musicPaint = Paint()
          ..color = const Color(0xFF4C624B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

        final fillNotePaint = Paint()
          ..color = const Color(0xFF4C624B)
          ..style = PaintingStyle.fill;

        // Note head 1
        canvas.drawCircle(Offset(size.width * 0.32, size.height * 0.72), 6.5, fillNotePaint);
        // Note head 2
        canvas.drawCircle(Offset(size.width * 0.72, size.height * 0.62), 6.5, fillNotePaint);

        // Stems
        canvas.drawLine(
          Offset(size.width * 0.38, size.height * 0.72),
          Offset(size.width * 0.38, size.height * 0.28),
          musicPaint,
        );
        canvas.drawLine(
          Offset(size.width * 0.78, size.height * 0.62),
          Offset(size.width * 0.78, size.height * 0.18),
          musicPaint,
        );

        // Connecting Beam
        canvas.drawLine(
          Offset(size.width * 0.38, size.height * 0.28),
          Offset(size.width * 0.78, size.height * 0.18),
          musicPaint..strokeWidth = 4.0,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Interactive Sheet shown when tapping an activity
class _ActivityDetailSheet extends StatefulWidget {
  final _ActivityItem item;

  const _ActivityDetailSheet({required this.item});

  @override
  State<_ActivityDetailSheet> createState() => _ActivityDetailSheetState();
}

class _ActivityDetailSheetState extends State<_ActivityDetailSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28.0),
      decoration: const BoxDecoration(
        color: Color(0xFFFAF6F0),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.item.title,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF233B27),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF233B27)),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Interactive Visualizer / Animation
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final scale = 1.0 + (_pulseController.value * 0.15);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFF839274).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: CustomPaint(
                      size: const Size(60, 60),
                      painter:
                          _ActivityGraphicPainter(type: widget.item.type),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          Text(
            _getInstructionText(widget.item.type),
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              height: 1.4,
              color: const Color(0xFF4C544E),
            ),
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF233B27),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              onPressed: () {
                setState(() {
                  _isPlaying = !_isPlaying;
                });
              },
              child: Text(
                _isPlaying ? "Pause Activity" : "Start Session (${widget.item.duration})",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getInstructionText(_ActivityType type) {
    switch (type) {
      case _ActivityType.breathe:
        return "Find a comfortable seat. Inhale deeply for 4 seconds, hold, and exhale gently for 6 seconds.";
      case _ActivityType.mindfulWalk:
        return "Step outside or walk slowly indoors. Notice each step, the feeling of your feet, and your surroundings.";
      case _ActivityType.gratitudeNote:
        return "Pause for a moment and reflect on three small things that brought warmth to your heart today.";
      case _ActivityType.soothingMusic:
        return "Put on your headphones, close your eyes, and let calm instrumental melodies relax your mind.";
    }
  }
}
