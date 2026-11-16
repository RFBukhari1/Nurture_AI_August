import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

/// Screen: Your Badges ("your badges")
/// Recreates Reference Image UI with 100% precision:
/// - Exact typography, colors, scaling, and element placement.
/// - Top left faint organic blob vector (assets/images/organic_blobs.png).
/// - Top right hanging ornament star badges illustration (exact shapes & star ornament).
/// - Lowercase serif headline: "your\nbadges"
/// - Subtitle: "Little milestones,\nbig progress."
/// - 4 Interactive Badge Items:
///   1. First Talk
///   2. 7 Days of Self-Care
///   3. Mindful Heart
///   4. Journal Keeper
/// - Interactive detail bottom sheet for viewing unlocked milestones & sharing achievements.
/// - Back button navigating directly to Home Dashboard screen.
class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgeItem {
  final String id;
  final String title;
  final IconData icon;
  final String description;
  final String dateEarned;
  final bool isUnlocked;

  const _BadgeItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.description,
    required this.dateEarned,
    required this.isUnlocked,
  });
}

class _BadgesScreenState extends State<BadgesScreen> {
  final List<_BadgeItem> _badges = const [
    _BadgeItem(
      id: 'first_talk',
      title: 'First Talk',
      icon: Icons.workspace_premium_outlined,
      description:
          'Completed your first 1-on-1 expert talk session. A brave first step towards emotional wellbeing!',
      dateEarned: 'Unlocked July 24',
      isUnlocked: true,
    ),
    _BadgeItem(
      id: 'seven_days_selfcare',
      title: '7 Days of Self-Care',
      icon: Icons.star_outline_rounded,
      description:
          'Completed daily self-care mindfulness or relaxation activities for 7 consecutive days.',
      dateEarned: 'Unlocked July 28',
      isUnlocked: true,
    ),
    _BadgeItem(
      id: 'mindful_heart',
      title: 'Mindful Heart',
      icon: Icons.favorite_border_rounded,
      description:
          'Checked in with your emotional wellbeing and recorded your mood consistently for a full week.',
      dateEarned: 'Unlocked Yesterday',
      isUnlocked: true,
    ),
    _BadgeItem(
      id: 'journal_keeper',
      title: 'Journal Keeper',
      icon: Icons.stars_rounded,
      description:
          'Recorded daily thoughts and reflection notes to nurture your mental clarity.',
      dateEarned: 'Unlocked Today ✨',
      isUnlocked: true,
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

  void _onOpenBadge(_BadgeItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) => _BadgeDetailSheet(item: item),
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
              // LAYER 0: Scaled Up Top Background Organic Blob Vector
              Positioned(
                top: -40,
                left: -30,
                width: 360,
                height: 360,
                child: Opacity(
                  opacity: 0.25,
                  child: Image.asset(
                    'assets/images/organic_blobs.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topLeft,
                  ),
                ),
              ),

              // LAYER 1: Bottom Right Light Green-Pink Organic Blob Vector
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

              // LAYER 2: Hanging Star Badges Vector Illustration at Top Right (Replicating exact reference shapes)
              const Positioned(
                top: 0,
                right: 24,
                width: 190,
                height: 250,
                child: IgnorePointer(
                  child: _HangingBadgesOrnamentWidget(),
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

                      const SizedBox(height: 24),

                      // Headline Typography: "your\nbadges"
                      Text(
                        'your\nbadges',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF233B27),
                          height: 1.05,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Subtitle Typography: "Little milestones,\nbig progress."
                      Text(
                        'Little milestones,\nbig progress.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C302E),
                          height: 1.25,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // List of 4 Interactive Badge Items
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: _badges.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final badge = _badges[index];
                            return _BadgeItemTile(
                              item: badge,
                              onTap: () => _onOpenBadge(badge),
                            );
                          },
                        ),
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
}

/// Interactive Badge Item Row Card matching reference design
class _BadgeItemTile extends StatefulWidget {
  final _BadgeItem item;
  final VoidCallback onTap;

  const _BadgeItemTile({
    required this.item,
    required this.onTap,
  });

  @override
  State<_BadgeItemTile> createState() => _BadgeItemTileState();
}

class _BadgeItemTileState extends State<_BadgeItemTile> {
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
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 18.0),
          decoration: BoxDecoration(
            color: _isPressed
                ? Colors.white
                : const Color(0x66FFFFFF), // Translucent warm off-white
            borderRadius: BorderRadius.circular(22.0),
            border: Border.all(
              color: const Color(0x1F233B27),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isPressed ? 0.05 : 0.02),
                blurRadius: _isPressed ? 10 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Badge Icon Container
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF233B27).withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  widget.item.icon,
                  color: const Color(0xFF233B27),
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),

              // Badge Title
              Expanded(
                child: Text(
                  widget.item.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2C302E),
                    letterSpacing: -0.1,
                  ),
                ),
              ),

              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF3C483E),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom Vector Illustration of Hanging Badges Ornaments (Top Right)
class _HangingBadgesOrnamentWidget extends StatelessWidget {
  const _HangingBadgesOrnamentWidget();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Left String & Green Circular Ornament
        Positioned(
          left: 10,
          top: 0,
          child: Column(
            children: [
              Container(width: 1.5, height: 135, color: const Color(0xFF849467).withValues(alpha: 0.65)),
              // Metallic Connector Cap
              Container(
                width: 8,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFF6B7E52),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  color: Color(0xFF849467),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.star_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Center String & Red/Pink STAR Shaped Ornament
        Positioned(
          left: 68,
          top: 0,
          child: Column(
            children: [
              Container(width: 1.5, height: 75, color: const Color(0xFFDC6A73).withValues(alpha: 0.65)),
              // Metallic Connector Cap
              Container(
                width: 8,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFB54D55),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(
                width: 54,
                height: 54,
                child: CustomPaint(
                  painter: _StarOrnamentPainter(color: const Color(0xFFDC6A73)),
                ),
              ),
            ],
          ),
        ),

        // Right String & Soft Pink Circular Ornament
        Positioned(
          left: 126,
          top: 0,
          child: Column(
            children: [
              Container(width: 1.5, height: 150, color: const Color(0xFFF8C4C0).withValues(alpha: 0.75)),
              // Metallic Connector Cap
              Container(
                width: 8,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD49A96),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8C4C0),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.star_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Custom Painter to draw exact 5-Point Star Shaped Ornament with inner star cutout
class _StarOrnamentPainter extends CustomPainter {
  final Color color;

  _StarOrnamentPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.45;

    final path = Path();
    for (int i = 0; i < 5; i++) {
      double outerAngle = (i * 72 - 90) * math.pi / 180;
      double innerAngle = ((i * 72 + 36) - 90) * math.pi / 180;

      double x1 = cx + outerRadius * math.cos(outerAngle);
      double y1 = cy + outerRadius * math.sin(outerAngle);
      double x2 = cx + innerRadius * math.cos(innerAngle);
      double y2 = cy + innerRadius * math.sin(innerAngle);

      if (i == 0) {
        path.moveTo(x1, y1);
      } else {
        path.lineTo(x1, y1);
      }
      path.lineTo(x2, y2);
    }
    path.close();

    // Draw shadow
    canvas.drawShadow(path, Colors.black, 4.0, true);
    // Draw star body
    canvas.drawPath(path, paint);

    // Inner white star cutout
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final cutoutRadius = outerRadius * 0.42;
    final cutoutInnerRadius = cutoutRadius * 0.45;
    final cutoutPath = Path();
    for (int i = 0; i < 5; i++) {
      double outerAngle = (i * 72 - 90) * math.pi / 180;
      double innerAngle = ((i * 72 + 36) - 90) * math.pi / 180;

      double x1 = cx + cutoutRadius * math.cos(outerAngle);
      double y1 = cy + cutoutRadius * math.sin(outerAngle);
      double x2 = cx + cutoutInnerRadius * math.cos(innerAngle);
      double y2 = cy + cutoutInnerRadius * math.sin(innerAngle);

      if (i == 0) {
        cutoutPath.moveTo(x1, y1);
      } else {
        cutoutPath.lineTo(x1, y1);
      }
      cutoutPath.lineTo(x2, y2);
    }
    cutoutPath.close();

    canvas.drawPath(cutoutPath, whitePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bottom Sheet for Badge Details & Milestone Celebration
class _BadgeDetailSheet extends StatelessWidget {
  final _BadgeItem item;

  const _BadgeDetailSheet({required this.item});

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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF233B27).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            // Badge Icon Circle
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF849467).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.icon,
                color: const Color(0xFF233B27),
                size: 44,
              ),
            ),
            const SizedBox(height: 16),

            // Badge Title
            Text(
              item.title,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF233B27),
              ),
            ),
            const SizedBox(height: 6),

            // Date Earned Chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF233B27).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                item.dateEarned,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF233B27),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Description
            Text(
              item.description,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                color: const Color(0xFF4A554D),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 28),

            // Share / Close Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Milestone "${item.title}" shared! 🎉',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: const Color(0xFF233B27),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.all(20),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                },
                icon: const Icon(Icons.share_outlined, size: 20),
                label: Text(
                  'Share Milestone',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF233B27),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
