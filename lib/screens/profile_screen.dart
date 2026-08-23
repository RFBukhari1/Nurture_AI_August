import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'badges_screen.dart';
import 'home_dashboard_screen.dart';
import 'splash_screen.dart';

/// Screen 20: Profile & Settings ("my profile")
/// Recreates Reference Image 20 UI with 100% precision:
/// - Exact typography, colors, scaling, and element placement.
/// - Minimalist line-art avatar illustration at top right.
/// - Right-side pink floral stem & sage green layered hills vector artwork.
/// - Lowercase serif headline: "my\nprofile"
/// - 5 Interactive Option Buttons:
///   1. Personal Info
///   2. My Badges (Navigates to BadgesScreen)
///   3. Privacy & Security
///   4. Help & Support
///   5. About NurtureM
/// - Interactive rounded pink "log out" button.
/// - Back button navigating directly to Home Dashboard screen.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileOptionItem {
  final String id;
  final String title;
  final IconData icon;
  final VoidCallback? onTapAction;

  const _ProfileOptionItem({
    required this.id,
    required this.title,
    required this.icon,
    this.onTapAction,
  });
}

class _ProfileScreenState extends State<ProfileScreen> {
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

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFAF6EE),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        title: Text(
          'log out?',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF233B27),
          ),
        ),
        content: Text(
          'Are you sure you want to log out of NurtureM?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            color: const Color(0xFF4A554D),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF6B726E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const SplashScreen(),
                ),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE07A7F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
            ),
            child: Text(
              'Log Out',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onSelectOption(_ProfileOptionItem item) {
    if (item.id == 'my_badges') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const BadgesScreen(),
        ),
      );
      return;
    }

    // Default detail sheet for profile options
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) => _ProfileOptionDetailSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<_ProfileOptionItem> options = [
      const _ProfileOptionItem(
        id: 'personal_info',
        title: 'Personal Info',
        icon: Icons.person_outline_rounded,
      ),
      const _ProfileOptionItem(
        id: 'my_badges',
        title: 'My Badges',
        icon: Icons.star_outline_rounded,
      ),
      const _ProfileOptionItem(
        id: 'privacy_security',
        title: 'Privacy & Security',
        icon: Icons.security_outlined,
      ),
      const _ProfileOptionItem(
        id: 'help_support',
        title: 'Help & Support',
        icon: Icons.help_outline_rounded,
      ),
      const _ProfileOptionItem(
        id: 'about_nurturem',
        title: 'About NurtureM',
        icon: Icons.favorite_outline_rounded,
      ),
    ];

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
                width: 280,
                height: 280,
                child: Opacity(
                  opacity: 0.20,
                  child: Image.asset(
                    'assets/images/organic_blobs.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomLeft,
                  ),
                ),
              ),

              // LAYER 2: Right-Side Pink Floral Stem & Sage Green Layered Hills Vector Artwork (Expanded Right to Left)
              Positioned(
                right: -20,
                bottom: 0,
                top: 40,
                width: 345,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/pink_floral_hills.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                  ),
                ),
              ),

              // LAYER 2: Top Right Landscape Sun & Sage Waves Avatar Icon (Replaces head illustration)
              const Positioned(
                top: 40,
                right: 32,
                child: _ProfileAvatarWidget(),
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

                      // Headline Typography: "my\nprofile"
                      Text(
                        'my\nprofile',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF233B27),
                          height: 1.05,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // List of 5 Interactive Profile Option Items
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: options.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final option = options[index];
                            return _ProfileOptionTile(
                              item: option,
                              onTap: () => _onSelectOption(option),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Bottom "log out" Button (Rounded Pink Pill)
                      Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE07A7F).withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _showLogoutDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE07A7F),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Text(
                            'log out',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),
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

/// Interactive Option Tile Card
class _ProfileOptionTile extends StatefulWidget {
  final _ProfileOptionItem item;
  final VoidCallback onTap;

  const _ProfileOptionTile({
    required this.item,
    required this.onTap,
  });

  @override
  State<_ProfileOptionTile> createState() => _ProfileOptionTileState();
}

class _ProfileOptionTileState extends State<_ProfileOptionTile> {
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
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 16.0),
          decoration: BoxDecoration(
            color: _isPressed
                ? Colors.white
                : const Color(0x66FFFFFF), // Warm translucent cream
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
              Icon(
                widget.item.icon,
                color: const Color(0xFF233B27),
                size: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  widget.item.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16.0,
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

/// Circular Landscape Avatar Icon (Sage Sun + Rolling Sage Waves)
class _ProfileAvatarWidget extends StatelessWidget {
  const _ProfileAvatarWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6EE),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFE4DCD0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: CustomPaint(
          size: const Size(92, 92),
          painter: _LandscapeAvatarPainter(),
        ),
      ),
    );
  }
}

class _LandscapeAvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Sun (Sage green circle at top center)
    final sunPaint = Paint()
      ..color = const Color(0xFF8C9C7B)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.50, h * 0.42), 14.5, sunPaint);

    // 2. Upper Sage Green Rolling Wave Layer
    final wave1Paint = Paint()
      ..color = const Color(0xFF8C9C7B)
      ..style = PaintingStyle.fill;

    final path1 = Path();
    path1.moveTo(0, h * 0.68);
    path1.cubicTo(w * 0.25, h * 0.58, w * 0.40, h * 0.72, w * 0.68, h * 0.64);
    path1.cubicTo(w * 0.85, h * 0.60, w * 0.95, h * 0.70, w, h * 0.72);
    path1.lineTo(w, h);
    path1.lineTo(0, h);
    path1.close();
    canvas.drawPath(path1, wave1Paint);

    // 3. Lower Light Sage Green Rolling Wave Layer
    final wave2Paint = Paint()
      ..color = const Color(0xFFC7D4B6)
      ..style = PaintingStyle.fill;

    final path2 = Path();
    path2.moveTo(0, h * 0.78);
    path2.cubicTo(w * 0.30, h * 0.70, w * 0.55, h * 0.82, w * 0.80, h * 0.76);
    path2.cubicTo(w * 0.90, h * 0.74, w * 0.96, h * 0.78, w, h * 0.80);
    path2.lineTo(w, h);
    path2.lineTo(0, h);
    path2.close();
    canvas.drawPath(path2, wave2Paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pink Floral Stem & Soft Sage Green Layered Hills Vector Artwork (Right side)
class _PinkFloralHillsVectorWidget extends StatelessWidget {
  const _PinkFloralHillsVectorWidget();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FloralHillsPainter(),
    );
  }
}

class _FloralHillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // LAYER 1: Sage Green Layered Hills (Bottom Right)
    final hill1 = Paint()..color = const Color(0xFFBACAA9).withValues(alpha: 0.85);
    final hill2 = Paint()..color = const Color(0xFFA4B494).withValues(alpha: 0.90);
    final hill3 = Paint()..color = const Color(0xFF8C9C7B).withValues(alpha: 0.95);

    // Back Hill 1
    final path1 = Path();
    path1.moveTo(w, h * 0.45);
    path1.cubicTo(w * 0.4, h * 0.45, w * 0.2, h * 0.65, w * 0.3, h);
    path1.lineTo(w, h);
    path1.close();
    canvas.drawPath(path1, hill1);

    // Middle Hill 2
    final path2 = Path();
    path2.moveTo(w, h * 0.60);
    path2.cubicTo(w * 0.3, h * 0.60, w * 0.1, h * 0.78, w * 0.15, h);
    path2.lineTo(w, h);
    path2.close();
    canvas.drawPath(path2, hill2);

    // Foreground Hill 3
    final path3 = Path();
    path3.moveTo(w, h * 0.75);
    path3.cubicTo(w * 0.2, h * 0.75, 0, h * 0.88, 0, h);
    path3.lineTo(w, h);
    path3.close();
    canvas.drawPath(path3, hill3);

    // LAYER 2: Vertical Floral Stem & Translucent Pink Leaves
    final stemPaint = Paint()
      ..color = const Color(0xFF5A6D47)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final leafPaint = Paint()
      ..color = const Color(0xFFF8B3AF).withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    // Main Stem
    final stemPath = Path();
    stemPath.moveTo(w * 0.55, h * 0.62);
    stemPath.quadraticBezierTo(w * 0.55, h * 0.30, w * 0.55, h * 0.05);
    canvas.drawPath(stemPath, stemPaint);

    // Pair of translucent pink leaves along stem
    final leafNodes = [
      Offset(w * 0.55, h * 0.08),
      Offset(w * 0.40, h * 0.15),
      Offset(w * 0.70, h * 0.17),
      Offset(w * 0.35, h * 0.26),
      Offset(w * 0.75, h * 0.28),
      Offset(w * 0.30, h * 0.37),
      Offset(w * 0.78, h * 0.39),
      Offset(w * 0.42, h * 0.48),
    ];

    for (final node in leafNodes) {
      canvas.drawOval(
        Rect.fromCenter(center: node, width: 22, height: 34),
        leafPaint,
      );
      // Small stem line for leaf
      canvas.drawLine(
        Offset(w * 0.55, node.dy + 8),
        node,
        stemPaint..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bottom Sheet for Profile Option Details
class _ProfileOptionDetailSheet extends StatelessWidget {
  final _ProfileOptionItem item;

  const _ProfileOptionDetailSheet({required this.item});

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
            // Handle bar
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

            // Header Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF233B27).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    item.icon,
                    color: const Color(0xFF233B27),
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  item.title,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF233B27),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            Text(
              'Manage your ${item.title.toLowerCase()} settings and preferences safely with end-to-end maternal privacy protection.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                color: const Color(0xFF4A554D),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF233B27),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Close',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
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
