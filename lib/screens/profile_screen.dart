import 'dart:typed_data';

import '../services/app_language_service.dart';

import '../services/profile_photo_service.dart';

import '../widgets/language_toggle_pill.dart';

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
  static const String _profileBgAsset = 'assets/images/profile_custom_bg.jpg';

  UserModel? _userProfile;

  @override
  void initState() {
    super.initState();
    ProfilePhotoService.instance.loadPhoto();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;
    try {
      final profile = await AuthService.instance.getUserProfile(user.uid);
      if (mounted && profile != null) {
        setState(() {
          _userProfile = profile;
        });
      }
    } catch (_) {
      // Keep Firebase Auth fallback values if Firestore profile fetch fails.
    }
  }

  String _resolveUserName(String? authDisplayName, bool isUrdu) {
    final firestoreName = _userProfile?.name.trim();
    if (firestoreName != null && firestoreName.isNotEmpty) {
      return firestoreName;
    }
    final trimmedAuthName = authDisplayName?.trim();
    if (trimmedAuthName != null && trimmedAuthName.isNotEmpty) {
      return trimmedAuthName;
    }
    return isUrdu ? "نرچر مام" : "Nurture Mom";
  }

  String _resolveUserContact(String? authEmail, String? authPhone) {
    final email = (authEmail ?? _userProfile?.email)?.trim();
    if (email != null && email.isNotEmpty) {
      return email;
    }
    final phone = (_userProfile?.phoneNumber ?? authPhone)?.trim();
    if (phone != null && phone.isNotEmpty) {
      return phone;
    }
    return '';
  }

  Future<void> _showPhotoOptions() async {
    final isUrdu = AppLanguageService.instance.isUrdu;
    final hasPhoto = ProfilePhotoService.instance.photoNotifier.value != null;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        decoration: const BoxDecoration(
          color: Color(0xFFFAF6EE),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD6CEBF),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isUrdu ? "پروفائل تصویر" : "Profile Picture",
              style: isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF233B27),
                    )
                  : GoogleFonts.cormorantGaramond(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF233B27),
                    ),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              tileColor: const Color(0xFF4A7250).withValues(alpha: 0.10),
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF4A7250),
                child: Icon(
                  Icons.photo_library_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              title: Text(
                hasPhoto
                    ? (isUrdu ? "نئی تصویر منتخب کریں" : "Change Profile Photo")
                    : (isUrdu
                          ? "پروفائل تصویر شامل کریں"
                          : "Add Profile Photo"),
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF233B27),
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF233B27),
                      ),
              ),
              onTap: () async {
                Navigator.pop(sheetCtx);
                final saved = await ProfilePhotoService.instance
                    .pickAndSavePhoto();
                if (saved && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      width: 320,
                      content: Text(
                        isUrdu
                            ? "پروفائل تصویر محفوظ ہو گئی"
                            : "Profile photo updated!",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: const Color(0xFF3B6040),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                }
              },
            ),
            if (hasPhoto) ...[
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                tileColor: const Color(0xFFDC6A73).withValues(alpha: 0.10),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFDC6A73),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                title: Text(
                  isUrdu ? "تصویر ہٹائیں" : "Remove Photo",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8B2B33),
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8B2B33),
                        ),
                ),
                onTap: () async {
                  Navigator.pop(sheetCtx);
                  await ProfilePhotoService.instance.removePhoto();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _navigateBackToHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeDashboardScreen(),

          transitionsBuilder: (context, animation, secondaryAnimation, child) {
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

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),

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
                  MaterialPageRoute(builder: (context) => const SplashScreen()),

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

              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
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

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),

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

                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 13,
                  ),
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
    return ListenableBuilder(
      listenable: AppLanguageService.instance,

      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;

        final user = AuthService.instance.currentUser;

        final userName = _resolveUserName(user?.displayName, isUrdu);

        final userEmail = _resolveUserContact(user?.email, user?.phoneNumber);

        final List<_ProfileOptionItem> options = [
          _ProfileOptionItem(
            id: 'personal_info',

            title: isUrdu ? "ذاتی معلومات اور تفصیلات" : 'Personal Info',

            icon: Icons.person_outline_rounded,
          ),

          _ProfileOptionItem(
            id: 'export_clinical_summary',

            title: isUrdu
                ? "طبی رپورٹ برائے معالج (PDF)"
                : 'Export Clinical Summary',

            icon: Icons.picture_as_pdf_outlined,
          ),

          _ProfileOptionItem(
            id: 'notifications_reminders',

            title: isUrdu
                ? "یاد دہانیاں اور اعلانات"
                : 'Notifications & Reminders',

            icon: Icons.notifications_outlined,
          ),

          _ProfileOptionItem(
            id: 'privacy_security',

            title: isUrdu ? "رازداری اور ڈیٹا کا تحفظ" : 'Privacy & Security',

            icon: Icons.security_outlined,
          ),
        ];

        return Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,

          child: Scaffold(
            backgroundColor: const Color(0xFFF7F1E3),

            body: Stack(
              children: [
                // LAYER 0: Full-Bleed Custom Pink Sky & Wildflower Meadow Background (Vivid & Clear)

                Positioned.fill(
                  child: Image.asset(
                    _profileBgAsset,

                    fit: BoxFit.cover,

                    alignment: Alignment.center,
                  ),
                ),

                // LAYER 1: Ultra-subtle Vignette Overlay (Kept minimal like SOS screen so meadow shines through)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,

                        end: Alignment.bottomCenter,

                        colors: [
                          Colors.black.withValues(alpha: 0.10),

                          Colors.transparent,

                          Colors.black.withValues(alpha: 0.12),
                        ],

                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),

                // LAYER 2: Foreground Content
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 12.0,
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // TOP NAVIGATION BAR

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            // Back Button

                            GestureDetector(
                              onTap: _navigateBackToHome,

                              behavior: HitTestBehavior.opaque,

                              child: Container(
                                width: 42,

                                height: 42,

                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.55),

                                  shape: BoxShape.circle,

                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.08,
                                      ),

                                      blurRadius: 10,

                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),

                                child: Icon(
                                  isUrdu
                                      ? Icons.arrow_forward_ios_rounded
                                      : Icons.arrow_back_ios_new_rounded,

                                  color: const Color(0xFF2C3E2D),

                                  size: 18,
                                ),
                              ),
                            ),

                            // Screen Title Pill
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),

                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.38),

                                borderRadius: BorderRadius.circular(20),

                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.75),

                                  width: 1,
                                ),

                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),

                                    blurRadius: 8,

                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),

                              child: Row(
                                mainAxisSize: MainAxisSize.min,

                                children: [
                                  const Icon(
                                    Icons.person_rounded,

                                    color: Color(0xFF2C3E2D),

                                    size: 17,
                                  ),

                                  const SizedBox(width: 6),

                                  Text(
                                    isUrdu ? "میری پروفائل" : "My Profile",

                                    style: isUrdu
                                        ? GoogleFonts.notoNastaliqUrdu(
                                            fontSize: 12.5,

                                            fontWeight: FontWeight.w700,

                                            color: const Color(0xFF2C3E2D),

                                            height: 1.3,
                                          )
                                        : GoogleFonts.plusJakartaSans(
                                            fontSize: 14,

                                            fontWeight: FontWeight.w800,

                                            color: const Color(0xFF2C3E2D),
                                          ),
                                  ),
                                ],
                              ),
                            ),

                            // Language Toggle Pill
                            const LanguageTogglePill(isDarkHeader: false),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // PROFILE HERO HEADER (Floating gracefully over the sky)
                        Container(
                          padding: const EdgeInsets.all(14),

                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.28),

                            borderRadius: BorderRadius.circular(22),

                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.58),
                              width: 1.0,
                            ),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),

                                blurRadius: 10,

                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),

                          child: Row(
                            children: [
                              // Profile Avatar

                              GestureDetector(
                                onTap: _showPhotoOptions,
                                behavior: HitTestBehavior.opaque,
                                child: ValueListenableBuilder<Uint8List?>(
                                  valueListenable: ProfilePhotoService
                                      .instance
                                      .photoNotifier,
                                  builder: (context, photoBytes, _) {
                                    return Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 68,
                                          height: 68,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white.withValues(
                                                alpha: 0.90,
                                              ),
                                              width: 2.0,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.10,
                                                ),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: ClipOval(
                                            child: photoBytes != null
                                                ? Image.memory(
                                                    photoBytes,
                                                    fit: BoxFit.cover,
                                                    width: 68,
                                                    height: 68,
                                                  )
                                                : CustomPaint(
                                                    painter:
                                                        _LandscapeAvatarPainter(),
                                                  ),
                                          ),
                                        ),
                                        Positioned(
                                          right: -2,
                                          bottom: -2,
                                          child: Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF2C3E2D),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 1.6,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.camera_alt_rounded,
                                              color: Colors.white,
                                              size: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),

                              const SizedBox(width: 14),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      userName,

                                      style: GoogleFonts.cormorantGaramond(
                                        fontSize: 22,

                                        fontWeight: FontWeight.bold,

                                        color: const Color(0xFF233B27),

                                        height: 1.1,
                                      ),
                                    ),

                                    if (userEmail.isNotEmpty) ...[
                                      const SizedBox(height: 4),

                                      Text(
                                        userEmail,

                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,

                                          fontWeight: FontWeight.w500,

                                          color: const Color(0xFF556057),
                                        ),
                                      ),
                                    ],

                                    const SizedBox(height: 6),

                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),

                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF4A7250,
                                        ).withValues(alpha: 0.15),

                                        borderRadius: BorderRadius.circular(12),

                                        border: Border.all(
                                          color: const Color(
                                            0xFF4A7250,
                                          ).withValues(alpha: 0.35),

                                          width: 0.8,
                                        ),
                                      ),

                                      child: Text(
                                        isUrdu
                                            ? "🌸 زچگی کے بعد • 3 ماہ"
                                            : "🌸 Postpartum • 3 Months",

                                        style: isUrdu
                                            ? GoogleFonts.notoNastaliqUrdu(
                                                fontSize: 10,

                                                fontWeight: FontWeight.bold,

                                                color: const Color(0xFF2A4830),

                                                height: 1.2,
                                              )
                                            : GoogleFonts.plusJakartaSans(
                                                fontSize: 11,

                                                fontWeight: FontWeight.w700,

                                                color: const Color(0xFF2A4830),
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),

                        // OPTIONS LIST (SLEEK, COMPACT, TRANSLUCENT CARDS)
                        Expanded(
                          child: ListView.separated(
                            physics: const BouncingScrollPhysics(),

                            itemCount: options.length,

                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 8),

                            itemBuilder: (context, index) {
                              final option = options[index];

                              return _ProfileOptionTile(
                                item: option,

                                onTap: () => _onSelectOption(option),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 10),

                        // LOG OUT BUTTON (SLEEK TRANSLUCENT CORAL PILL)
                        GestureDetector(
                          onTap: _showLogoutDialog,

                          behavior: HitTestBehavior.opaque,

                          child: Container(
                            width: double.infinity,

                            height: 48,

                            decoration: BoxDecoration(
                              color: const Color(
                                0xFFE07A7F,
                              ).withValues(alpha: 0.65),

                              borderRadius: BorderRadius.circular(24),

                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.65),

                                width: 1.2,
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFE07A7F,
                                  ).withValues(alpha: 0.28),

                                  blurRadius: 8,

                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),

                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,

                              children: [
                                const Icon(
                                  Icons.logout_rounded,

                                  color: Colors.white,

                                  size: 18,
                                ),

                                const SizedBox(width: 8),

                                Text(
                                  isUrdu ? "لاگ آؤٹ" : "Log Out",

                                  style: isUrdu
                                      ? GoogleFonts.notoNastaliqUrdu(
                                          fontSize: 12.5,

                                          fontWeight: FontWeight.bold,

                                          color: Colors.white,

                                          height: 1.2,
                                        )
                                      : GoogleFonts.plusJakartaSans(
                                          fontSize: 14,

                                          fontWeight: FontWeight.bold,

                                          color: Colors.white,

                                          letterSpacing: 0.3,
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 4),
                      ],
                    ),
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

/// Interactive Option Tile Card (Compact, Transparent, Sleek)

class _ProfileOptionTile extends StatefulWidget {
  final _ProfileOptionItem item;

  final VoidCallback onTap;

  const _ProfileOptionTile({required this.item, required this.onTap});

  @override
  State<_ProfileOptionTile> createState() => _ProfileOptionTileState();
}

class _ProfileOptionTileState extends State<_ProfileOptionTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isUrdu = AppLanguageService.instance.isUrdu;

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

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),

          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 11.0),

          decoration: BoxDecoration(
            color: _isPressed
                ? Colors.white.withValues(alpha: 0.50)
                : Colors.white.withValues(alpha: 0.30),

            borderRadius: BorderRadius.circular(16.0),

            border: Border.all(
              color: Colors.white.withValues(alpha: 0.58),
              width: 1.0,
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),

                blurRadius: _isPressed ? 8 : 4,

                offset: const Offset(0, 2),
              ),
            ],
          ),

          child: Row(
            children: [
              Container(
                width: 34,

                height: 34,

                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.48),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF2C3E2D).withValues(alpha: 0.22),
                    width: 1.0,
                  ),
                ),

                child: Icon(
                  widget.item.icon,

                  color: const Color(0xFF233B27),

                  size: 18,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  widget.item.title,

                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 12,

                          fontWeight: FontWeight.w700,

                          color: const Color(0xFF1E2D20),
                          height: 1.3,
                          shadows: [
                            Shadow(
                              color: Colors.white.withValues(alpha: 0.8),
                              blurRadius: 4,
                            ),
                          ],
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,

                          fontWeight: FontWeight.w700,

                          color: const Color(0xFF1E2D20),
                          shadows: [
                            Shadow(
                              color: Colors.white.withValues(alpha: 0.8),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                ),
              ),

              Icon(
                isUrdu
                    ? Icons.arrow_back_ios_rounded
                    : Icons.arrow_forward_ios_rounded,

                color: const Color(0xFF1E2D20).withValues(alpha: 0.55),

                size: 13,
              ),
            ],
          ),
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
                          color: const Color(
                            0xFF829474,
                          ).withValues(alpha: 0.25),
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
}

/// Comprehensive Privacy, Security & Right to Erasure Modal Sheet (Clinical Protocol)

class _PrivacySecurityDetailSheet extends StatefulWidget {
  const _PrivacySecurityDetailSheet();

  @override
  State<_PrivacySecurityDetailSheet> createState() =>
      _PrivacySecurityDetailSheetState();
}

class _PrivacySecurityDetailSheetState
    extends State<_PrivacySecurityDetailSheet> {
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

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),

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

        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),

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

              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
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
              width: 340,

              content: Text(
                context.tr('erased_success'),

                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              ),

              backgroundColor: const Color(0xFF3B6040),

              behavior: SnackBarBehavior.floating,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              width: 340,

              content: Text('Failed to erase data: $e'),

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

                color: const Color(0xFF1E2D20),
                shadows: [
                  Shadow(
                    color: Colors.white.withValues(alpha: 0.8),
                    blurRadius: 4,
                  ),
                ],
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

                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF3B6040),
                      ),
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

                          await ProgressPdfService.instance
                              .exportFullClinicalSummary(context);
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
                            : const Icon(
                                Icons.delete_forever_rounded,
                                size: 20,
                              ),

                        label: Text(
                          _isErasing
                              ? 'Erasing...'
                              : context.tr('delete_all_data'),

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
    if (!await NotificationService.instance.areNotificationsEnabled()) {
      await NotificationService.instance.requestPermissions();
    }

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
            width: 340,

            backgroundColor: const Color(0xFF233B27),

            behavior: SnackBarBehavior.floating,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),

            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,

                  color: Color(0xFFC7D4B6),
                  size: 20,
                ),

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
            width: 340,

            backgroundColor: const Color(0xFFDC6A73),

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
                  child: CircularProgressIndicator(color: Color(0xFF829474)),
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
                            color: const Color(
                              0xFF829474,
                            ).withValues(alpha: 0.15),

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
                          _update(
                            _prefs!.copyWith(
                              notificationsEnabled: val,

                              updatedAt: DateTime.now(),
                            ),
                          );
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

                        activeThumbColor: const Color(0xFF829474),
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
                                color: const Color(
                                  0xFF829474,
                                ).withValues(alpha: 0.2),
                              ),
                            ),

                            child: SwitchListTile(
                              value: _prefs!.medicineRemindersEnabled,

                              onChanged: _prefs!.notificationsEnabled
                                  ? (val) {
                                      _update(
                                        _prefs!.copyWith(
                                          medicineRemindersEnabled: val,

                                          updatedAt: DateTime.now(),
                                        ),
                                      );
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

                              activeThumbColor: const Color(0xFF829474),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // 2. Snooze Interval Picker
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(18),

                              border: Border.all(
                                color: const Color(
                                  0xFF829474,
                                ).withValues(alpha: 0.2),
                              ),
                            ),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.snooze_rounded,

                                      size: 20,
                                      color: Color(0xFF829474),
                                    ),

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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,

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
                                color: const Color(
                                  0xFF829474,
                                ).withValues(alpha: 0.2),
                              ),
                            ),

                            child: Column(
                              children: [
                                SwitchListTile(
                                  value: _prefs!.epdsReminderEnabled,

                                  onChanged: _prefs!.notificationsEnabled
                                      ? (val) {
                                          _update(
                                            _prefs!.copyWith(
                                              epdsReminderEnabled: val,

                                              updatedAt: DateTime.now(),
                                            ),
                                          );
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

                                  activeThumbColor: const Color(0xFFDC6A73),
                                ),

                                if (_prefs!.epdsReminderEnabled) ...[
                                  const Divider(
                                    height: 1,
                                    indent: 16,
                                    endIndent: 16,
                                  ),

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
                                        horizontal: 12,
                                        vertical: 6,
                                      ),

                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF829474,
                                        ).withValues(alpha: 0.15),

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
                                  color: Color(0xFF829474),
                                  width: 1.5,
                                ),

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
                          const Icon(
                            Icons.cloud_off_rounded,

                            size: 18,
                            color: Color(0xFF829474),
                          ),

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
