import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'splash_screen.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../services/data_erasure_service.dart';
import '../localization/app_strings.dart';
import '../models/notification_preferences.dart';
import '../services/notification_service.dart';
import '../services/progress_pdf_service.dart';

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

  const _ProfileOptionItem({
    required this.id,
    required this.title,
    required this.icon,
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
<<<<<<< HEAD
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
=======
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
=======
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
            onPressed: () async {
              await AuthService.instance.signOut();
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.of(context).pushAndRemoveUntil(
<<<<<<< HEAD
                  MaterialPageRoute(builder: (context) => const SplashScreen()),
=======
                  MaterialPageRoute(
                    builder: (context) => const SplashScreen(),
                  ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                  (route) => false,
                );
              }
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
<<<<<<< HEAD
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
=======
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
              ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
            ),
          ),
        ],
      ),
    );
  }

  bool _isExportingPdf = false;

  Future<void> _exportClinicalSummary() async {
    if (_isExportingPdf) return;
    setState(() => _isExportingPdf = true);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          width: 340,
          behavior: SnackBarBehavior.floating,
<<<<<<< HEAD
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
=======
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
          backgroundColor: const Color(0xFF2C3E2D),
          content: Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Generating printable A4 Clinical Summary...',
<<<<<<< HEAD
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 13,
                  ),
=======
                  style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 13),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }

    try {
      await ProgressPdfService.instance.exportFullClinicalSummary(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            width: 340,
            content: Text("Error generating PDF: $e"),
            backgroundColor: const Color(0xFFDC6A73),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  void _onSelectOption(_ProfileOptionItem item) {
    if (item.id == 'export_clinical_summary') {
      _exportClinicalSummary();
      return;
    }

    if (item.id == 'privacy_security') {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        builder: (context) => const _PrivacySecurityDetailSheet(),
      );
      return;
    }

    if (item.id == 'notifications_reminders') {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        constraints: const BoxConstraints(maxWidth: 430),
        builder: (context) => const _NotificationPreferencesSheet(),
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
        id: 'export_clinical_summary',
        title: 'Export Clinical Summary',
        icon: Icons.picture_as_pdf_outlined,
      ),
      const _ProfileOptionItem(
        id: 'notifications_reminders',
        title: 'Notifications & Reminders',
        icon: Icons.notifications_outlined,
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
<<<<<<< HEAD
          constraints: const BoxConstraints(maxWidth: 430, maxHeight: 932),
=======
          constraints: const BoxConstraints(
            maxWidth: 430,
            maxHeight: 932,
          ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28.0,
                    vertical: 16.0,
                  ),
=======
                  padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 16.0),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
                              color: const Color(
                                0xFFE07A7F,
                              ).withValues(alpha: 0.35),
=======
                              color: const Color(0xFFE07A7F).withValues(alpha: 0.35),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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

<<<<<<< HEAD
  const _ProfileOptionTile({required this.item, required this.onTap});
=======
  const _ProfileOptionTile({
    required this.item,
    required this.onTap,
  });
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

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
<<<<<<< HEAD
            border: Border.all(color: const Color(0x1F233B27), width: 1.0),
=======
            border: Border.all(
              color: const Color(0x1F233B27),
              width: 1.0,
            ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
              Icon(widget.item.icon, color: const Color(0xFF233B27), size: 24),
=======
              Icon(
                widget.item.icon,
                color: const Color(0xFF233B27),
                size: 24,
              ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
        border: Border.all(color: const Color(0xFFE4DCD0), width: 1.5),
=======
        border: Border.all(
          color: const Color(0xFFE4DCD0),
          width: 1.5,
        ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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

<<<<<<< HEAD
=======

>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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

            if (item.id == 'personal_info') ...[
              FutureBuilder<UserModel?>(
                future: AuthService.instance.getUserProfile(
                  AuthService.instance.currentUser?.uid ?? '',
                ),
                builder: (context, snapshot) {
                  final profile = snapshot.data;
                  if (profile != null) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
<<<<<<< HEAD
                          color: const Color(
                            0xFF829474,
                          ).withValues(alpha: 0.25),
=======
                          color: const Color(0xFF829474).withValues(alpha: 0.25),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow('Name', profile.name),
                          if (profile.email != null)
                            _buildInfoRow('Email', profile.email!),
                          if (profile.phoneNumber != null)
                            _buildInfoRow('Phone', profile.phoneNumber!),
                          _buildInfoRow(
                            'Sign-in Method',
                            profile.authMethod.toUpperCase(),
                          ),
                          _buildInfoRow(
                            'Member Since',
                            '${profile.createdAt.day}/${profile.createdAt.month}/${profile.createdAt.year}',
                          ),
                        ],
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Manage your ${item.title.toLowerCase()} settings and preferences safely with end-to-end maternal privacy protection.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        color: const Color(0xFF4A554D),
                        height: 1.4,
                      ),
                    ),
                  );
                },
              ),
            ] else ...[
              Text(
                'Manage your ${item.title.toLowerCase()} settings and preferences safely with end-to-end maternal privacy protection.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  color: const Color(0xFF4A554D),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
            ],

<<<<<<< HEAD
=======

>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6B726E),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF233B27),
            ),
          ),
        ],
      ),
    );
  }
<<<<<<< HEAD
=======

>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
}

/// Comprehensive Privacy, Security & Right to Erasure Modal Sheet (Clinical Protocol)
class _PrivacySecurityDetailSheet extends StatefulWidget {
  const _PrivacySecurityDetailSheet();

  @override
<<<<<<< HEAD
  State<_PrivacySecurityDetailSheet> createState() =>
      _PrivacySecurityDetailSheetState();
}

class _PrivacySecurityDetailSheetState
    extends State<_PrivacySecurityDetailSheet> {
=======
  State<_PrivacySecurityDetailSheet> createState() => _PrivacySecurityDetailSheetState();
}

class _PrivacySecurityDetailSheetState extends State<_PrivacySecurityDetailSheet> {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  Map<String, int>? _summary;
  bool _isLoading = true;
  bool _isErasing = false;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final s = await DataErasureService.instance.getStorageSummary();
    if (mounted) {
      setState(() {
        _summary = s;
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmAndErase() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFFFAF6EE),
<<<<<<< HEAD
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
=======
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_forever_rounded,
                color: Color(0xFFDC6A73),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                dialogCtx.tr('confirm_erasure_title'),
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF233B27),
                ),
              ),
            ),
          ],
        ),
        content: Text(
          dialogCtx.tr('confirm_erasure_desc'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: const Color(0xFF4A554D),
            height: 1.4,
          ),
        ),
<<<<<<< HEAD
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
=======
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(
              dialogCtx.tr('cancel'),
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF6B726E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC6A73),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
            ),
            child: Text(
              dialogCtx.tr('delete_all_data'),
<<<<<<< HEAD
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
=======
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
              ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _isErasing = true);
      try {
        await DataErasureService.instance.eraseAllLocalData();
        await _loadSummary();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
<<<<<<< HEAD
              width: 340,
              content: Text(
=======
        width: 340,
        content: Text(
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                context.tr('erased_success'),
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              ),
              backgroundColor: const Color(0xFF3B6040),
              behavior: SnackBarBehavior.floating,
<<<<<<< HEAD
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
=======
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
<<<<<<< HEAD
              width: 340,
              content: Text('Failed to erase data: $e'),
=======
        width: 340,
        content: Text('Failed to erase data: $e'),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isErasing = false);
        }
      }
    }
  }

  Widget _buildMetricTile(String label, int count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E0D5), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2C302E),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6EE),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5DDD2)),
            ),
            child: Text(
              '$count',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF233B27),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final epdsCount = _summary?['epds'] ?? 0;
    final medsCount = _summary?['medications'] ?? 0;
    final growthCount = _summary?['growth'] ?? 0;
    final feedingCount = _summary?['feeding'] ?? 0;
    final totalCount = _summary?['total'] ?? 0;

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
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
              const SizedBox(height: 18),

              // Title Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF233B27).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.security_rounded,
                      color: Color(0xFF233B27),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('privacy_security'),
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF233B27),
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'On-Device Storage • Privacy Protected',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF5E8B65),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Zero-Cloud Guarantee Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF4ED),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFD3E4D4)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      color: Color(0xFF3B6040),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your maternal assessments, baby vitals, and medication routines are stored 100% offline in private SQLite tables. No medical data leaves your device without your direct action.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          height: 1.45,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Stored Records Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Stored Records on Device',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF233B27),
                    ),
                  ),
                  if (_isLoading)
                    const SizedBox(
                      width: 16,
                      height: 16,
<<<<<<< HEAD
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF3B6040),
                      ),
=======
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF3B6040)),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                    )
                  else
                    Text(
                      '$totalCount total records',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF707A72),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Record Tiles
<<<<<<< HEAD
              _buildMetricTile(
                'EPDS Screening Assessments',
                epdsCount,
                Icons.psychology_rounded,
                const Color(0xFF4A7250),
              ),
              const SizedBox(height: 8),
              _buildMetricTile(
                'Medication & Adherence Logs',
                medsCount,
                Icons.medication_rounded,
                const Color(0xFF3B6040),
              ),
              const SizedBox(height: 8),
              _buildMetricTile(
                'Infant Growth Measurements',
                growthCount,
                Icons.child_care_rounded,
                const Color(0xFFDC6A73),
              ),
              const SizedBox(height: 8),
              _buildMetricTile(
                'Infant Feeding Sessions',
                feedingCount,
                Icons.local_cafe_rounded,
                const Color(0xFF8C9C7B),
              ),
=======
              _buildMetricTile('EPDS Screening Assessments', epdsCount, Icons.psychology_rounded, const Color(0xFF4A7250)),
              const SizedBox(height: 8),
              _buildMetricTile('Medication & Adherence Logs', medsCount, Icons.medication_rounded, const Color(0xFF3B6040)),
              const SizedBox(height: 8),
              _buildMetricTile('Infant Growth Measurements', growthCount, Icons.child_care_rounded, const Color(0xFFDC6A73)),
              const SizedBox(height: 8),
              _buildMetricTile('Infant Feeding Sessions', feedingCount, Icons.local_cafe_rounded, const Color(0xFF8C9C7B)),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
              const SizedBox(height: 24),

              // Export Clinical Summary (A4 PDF for Doctor) Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F7F3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFD3E0D5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.picture_as_pdf_rounded,
                          color: Color(0xFF2C3E2D),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Export Clinical Summary',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF2C3E2D),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Generate a printable A4 PDF report for your doctor with EPDS trajectories, risk scores, and intake profile before erasure.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFF4A554D),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          Navigator.pop(context);
<<<<<<< HEAD
                          await ProgressPdfService.instance
                              .exportFullClinicalSummary(context);
=======
                          await ProgressPdfService.instance.exportFullClinicalSummary(context);
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                        },
                        icon: const Icon(Icons.print_rounded, size: 20),
                        label: Text(
                          'Export Clinical Summary',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C3E2D),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Right to Erasure / Delete All Stored Data Action Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF1F2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF3D4D7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFDC6A73),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          context.tr('right_to_erasure'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF8B2B33),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Permanently remove all local data and reset the app storage. This cannot be undone.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFF8B2B33).withValues(alpha: 0.8),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _isErasing ? null : _confirmAndErase,
                        icon: _isErasing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
<<<<<<< HEAD
                            : const Icon(
                                Icons.delete_forever_rounded,
                                size: 20,
                              ),
                        label: Text(
                          _isErasing
                              ? 'Erasing...'
                              : context.tr('delete_all_data'),
=======
                            : const Icon(Icons.delete_forever_rounded, size: 20),
                        label: Text(
                          _isErasing ? 'Erasing...' : context.tr('delete_all_data'),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC6A73),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Close Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF4A554D),
                  ),
                  child: Text(
                    context.tr('close'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom Sheet for Notifications & Offline Reminders Preferences
class _NotificationPreferencesSheet extends StatefulWidget {
  const _NotificationPreferencesSheet();

  @override
  State<_NotificationPreferencesSheet> createState() =>
      _NotificationPreferencesSheetState();
}

class _NotificationPreferencesSheetState
    extends State<_NotificationPreferencesSheet> {
  NotificationPreferences? _prefs;
  bool _isLoading = true;
  bool _isSendingTest = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await NotificationService.instance.getPreferences();
    if (mounted) {
      setState(() {
        _prefs = prefs;
        _isLoading = false;
      });
    }
  }

  Future<void> _update(NotificationPreferences newPrefs) async {
    setState(() => _prefs = newPrefs);
    await NotificationService.instance.updatePreferences(newPrefs);
  }

  Future<void> _pickEpdsTime() async {
    if (_prefs == null) return;
    final initialTime = TimeOfDay(
      hour: _prefs!.epdsReminderHour,
      minute: _prefs!.epdsReminderMinute,
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF829474),
              onPrimary: Colors.white,
              onSurface: Color(0xFF233B27),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      final updated = _prefs!.copyWith(
        epdsReminderHour: picked.hour,
        epdsReminderMinute: picked.minute,
        updatedAt: DateTime.now(),
      );
      await _update(updated);
    }
  }

  Future<void> _sendTestNotification() async {
    if (_isSendingTest) return;
    setState(() => _isSendingTest = true);
    try {
      await NotificationService.instance.sendTestNotification();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
<<<<<<< HEAD
            width: 340,
            backgroundColor: const Color(0xFF233B27),
=======
        width: 340,
        backgroundColor: const Color(0xFF233B27),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: Row(
              children: [
<<<<<<< HEAD
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Color(0xFFC7D4B6),
                  size: 20,
                ),
=======
                const Icon(Icons.check_circle_outline_rounded,
                    color: Color(0xFFC7D4B6), size: 20),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Test reminder delivered! Check your notification bar.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
<<<<<<< HEAD
            width: 340,
            backgroundColor: const Color(0xFFDC6A73),
=======
        width: 340,
        backgroundColor: const Color(0xFFDC6A73),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
            content: Text('Failed to trigger test reminder: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSendingTest = false);
      }
    }
  }

  String _formatTime(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final standardHour = hour % 12 == 0 ? 12 : hour % 12;
    final minuteStr = minute.toString().padLeft(2, '0');
    return '$standardHour:$minuteStr $period';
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
        child: _isLoading || _prefs == null
            ? const SizedBox(
                height: 300,
                child: Center(
<<<<<<< HEAD
                  child: CircularProgressIndicator(color: Color(0xFF829474)),
=======
                  child: CircularProgressIndicator(
                    color: Color(0xFF829474),
                  ),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                ),
              )
            : SingleChildScrollView(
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
                    const SizedBox(height: 18),

                    // Header Row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
<<<<<<< HEAD
                            color: const Color(
                              0xFF829474,
                            ).withValues(alpha: 0.15),
=======
                            color: const Color(0xFF829474).withValues(alpha: 0.15),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.notifications_active_outlined,
                            color: Color(0xFF233B27),
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Notifications & Reminders',
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF233B27),
                                ),
                              ),
                              Text(
                                'Offline scheduled alarms for health & wellness',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: const Color(0xFF6B726E),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Master Toggle Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF829474).withValues(alpha: 0.2),
                        ),
                      ),
                      child: SwitchListTile(
                        value: _prefs!.notificationsEnabled,
                        onChanged: (val) {
<<<<<<< HEAD
                          _update(
                            _prefs!.copyWith(
                              notificationsEnabled: val,
                              updatedAt: DateTime.now(),
                            ),
                          );
=======
                          _update(_prefs!.copyWith(
                            notificationsEnabled: val,
                            updatedAt: DateTime.now(),
                          ));
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                        },
                        title: Text(
                          'Allow All Notifications',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF233B27),
                          ),
                        ),
                        subtitle: Text(
                          'Master switch for offline reminders & check-ins',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: const Color(0xFF6B726E),
                          ),
                        ),
<<<<<<< HEAD
                        activeThumbColor: const Color(0xFF829474),
=======
                        activeColor: const Color(0xFF829474),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Preferences List (Visible when master toggle is enabled)
                    AnimatedOpacity(
                      opacity: _prefs!.notificationsEnabled ? 1.0 : 0.45,
                      duration: const Duration(milliseconds: 200),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Medicine Reminders Toggle
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
<<<<<<< HEAD
                                color: const Color(
                                  0xFF829474,
                                ).withValues(alpha: 0.2),
=======
                                color: const Color(0xFF829474).withValues(alpha: 0.2),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                              ),
                            ),
                            child: SwitchListTile(
                              value: _prefs!.medicineRemindersEnabled,
                              onChanged: _prefs!.notificationsEnabled
                                  ? (val) {
<<<<<<< HEAD
                                      _update(
                                        _prefs!.copyWith(
                                          medicineRemindersEnabled: val,
                                          updatedAt: DateTime.now(),
                                        ),
                                      );
=======
                                      _update(_prefs!.copyWith(
                                        medicineRemindersEnabled: val,
                                        updatedAt: DateTime.now(),
                                      ));
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                                    }
                                  : null,
                              secondary: const Icon(
                                Icons.medication_outlined,
                                color: Color(0xFF829474),
                              ),
                              title: Text(
                                'Medicine Reminders',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF233B27),
                                ),
                              ),
                              subtitle: Text(
                                'Scheduled alarms with Taken & Snooze actions',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: const Color(0xFF6B726E),
                                ),
                              ),
<<<<<<< HEAD
                              activeThumbColor: const Color(0xFF829474),
=======
                              activeColor: const Color(0xFF829474),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 2. Snooze Interval Picker
                          Container(
<<<<<<< HEAD
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
=======
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
<<<<<<< HEAD
                                color: const Color(
                                  0xFF829474,
                                ).withValues(alpha: 0.2),
=======
                                color: const Color(0xFF829474).withValues(alpha: 0.2),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
<<<<<<< HEAD
                                    const Icon(
                                      Icons.snooze_rounded,
                                      size: 20,
                                      color: Color(0xFF829474),
                                    ),
=======
                                    const Icon(Icons.snooze_rounded,
                                        size: 20, color: Color(0xFF829474)),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                                    const SizedBox(width: 8),
                                    Text(
                                      'Remind Me Later Duration',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF233B27),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
<<<<<<< HEAD
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
=======
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                                  children: [10, 15, 30].map((mins) {
                                    final isSelected =
                                        _prefs!.snoozeIntervalMinutes == mins;
                                    return ChoiceChip(
                                      label: Text('$mins mins'),
                                      selected: isSelected,
                                      selectedColor: const Color(0xFF829474),
                                      labelStyle: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF233B27),
                                      ),
<<<<<<< HEAD
                                      backgroundColor: const Color(0xFFFAF6EE),
                                      onSelected: _prefs!.notificationsEnabled
                                          ? (selected) {
                                              if (selected) {
                                                _update(
                                                  _prefs!.copyWith(
                                                    snoozeIntervalMinutes: mins,
                                                    updatedAt: DateTime.now(),
                                                  ),
                                                );
=======
                                      backgroundColor:
                                          const Color(0xFFFAF6EE),
                                      onSelected: _prefs!.notificationsEnabled
                                          ? (selected) {
                                              if (selected) {
                                                _update(_prefs!.copyWith(
                                                  snoozeIntervalMinutes: mins,
                                                  updatedAt: DateTime.now(),
                                                ));
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                                              }
                                            }
                                          : null,
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 3. EPDS Daily Check-in Toggle & Time
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
<<<<<<< HEAD
                                color: const Color(
                                  0xFF829474,
                                ).withValues(alpha: 0.2),
=======
                                color: const Color(0xFF829474).withValues(alpha: 0.2),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                              ),
                            ),
                            child: Column(
                              children: [
                                SwitchListTile(
                                  value: _prefs!.epdsReminderEnabled,
                                  onChanged: _prefs!.notificationsEnabled
                                      ? (val) {
<<<<<<< HEAD
                                          _update(
                                            _prefs!.copyWith(
                                              epdsReminderEnabled: val,
                                              updatedAt: DateTime.now(),
                                            ),
                                          );
=======
                                          _update(_prefs!.copyWith(
                                            epdsReminderEnabled: val,
                                            updatedAt: DateTime.now(),
                                          ));
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                                        }
                                      : null,
                                  secondary: const Icon(
                                    Icons.favorite_outline_rounded,
                                    color: Color(0xFFDC6A73),
                                  ),
                                  title: Text(
                                    'Daily Mood & EPDS Check-In',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF233B27),
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Gentle daily check-in (auto-suppressed once completed)',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: const Color(0xFF6B726E),
                                    ),
                                  ),
<<<<<<< HEAD
                                  activeThumbColor: const Color(0xFFDC6A73),
                                ),
                                if (_prefs!.epdsReminderEnabled) ...[
                                  const Divider(
                                    height: 1,
                                    indent: 16,
                                    endIndent: 16,
                                  ),
=======
                                  activeColor: const Color(0xFFDC6A73),
                                ),
                                if (_prefs!.epdsReminderEnabled) ...[
                                  const Divider(height: 1, indent: 16, endIndent: 16),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                                  ListTile(
                                    onTap: _prefs!.notificationsEnabled
                                        ? _pickEpdsTime
                                        : null,
                                    leading: const Icon(
                                      Icons.access_time_rounded,
                                      size: 20,
                                      color: Color(0xFF829474),
                                    ),
                                    title: Text(
                                      'Preferred Check-In Time',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF233B27),
                                      ),
                                    ),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(
<<<<<<< HEAD
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF829474,
                                        ).withValues(alpha: 0.15),
=======
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF829474)
                                            .withValues(alpha: 0.15),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        _formatTime(
                                          _prefs!.epdsReminderHour,
                                          _prefs!.epdsReminderMinute,
                                        ),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF233B27),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Test Notification Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _isSendingTest
                                  ? null
                                  : _sendTestNotification,
                              icon: _isSendingTest
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFF829474),
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded, size: 18),
                              label: Text(
                                'Send Test Reminder Now',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF829474),
                                side: const BorderSide(
<<<<<<< HEAD
                                  color: Color(0xFF829474),
                                  width: 1.5,
                                ),
=======
                                    color: Color(0xFF829474), width: 1.5),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Privacy & Offline Info Note
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF829474).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
<<<<<<< HEAD
                          const Icon(
                            Icons.cloud_off_rounded,
                            size: 18,
                            color: Color(0xFF829474),
                          ),
=======
                          const Icon(Icons.cloud_off_rounded,
                              size: 18, color: Color(0xFF829474)),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Reminders are scheduled strictly on your device. They trigger on time even without internet or active cellular data.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: const Color(0xFF4A554D),
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Close Button
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF4A554D),
                        ),
                        child: Text(
                          context.tr('close'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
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
}
<<<<<<< HEAD
=======

>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
