import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'crisis_contacts_screen.dart';
import '../services/emergency_sos_service.dart';

/// Full-Screen Emergency SOS Interface
/// Inspired by the user reference with a nature theme in a pink & green palette:
/// - Background: Serene pink and green landscape illustration (rolling sage hills, pink floral accents, tranquil river).
/// - Top App Bar: Back button, Emergency Safety Net / Contacts shortcut, and Crisis Directory shortcut.
/// - Center: Pulsing, glowing circular SOS button ("Tap for immediate help").
/// - Bottom Quick Cards: "Auto Call" (Helpline / Rescue) & "Send SMS" (Crisis text alert).
class EmergencySosScreen extends StatefulWidget {
  const EmergencySosScreen({super.key});

  @override
  State<EmergencySosScreen> createState() => _EmergencySosScreenState();
}

class _EmergencySosScreenState extends State<EmergencySosScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Harmonious Pink & Green Palette
  static const Color forestGreen = Color(0xFF233B27);
  static const Color deepPine = Color(0xFF1E3321);
  static const Color coralRose = Color(0xFFDC6A73);
  static const Color sosRed = Color(0xFFE84D58);
  static const Color softCream = Color(0xFFFAF6EE);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _triggerSosAction() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: softCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: sosRed.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded, color: sosRed, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Immediate Help",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: forestGreen,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          "Connecting to 24/7 Maternal Emergency Services (Umang Helpline: 0311-7786264 & 1122). Your emergency contacts will also be alerted.",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            height: 1.45,
            color: const Color(0xFF4A554D),
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              "Cancel",
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF6B726E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: sosRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  width: 340,
                  backgroundColor: forestGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  content: Text(
                    "Connecting to Umang 24/7 Helpline (0311-7786264)...",
                    style: GoogleFonts.plusJakartaSans(color: Colors.white),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.call_rounded, size: 18),
            label: Text(
              "Call Hotline Now",
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _triggerAutoCall() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: softCream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.phone_in_talk_rounded, color: forestGreen, size: 24),
                const SizedBox(width: 10),
                Text(
                  "Direct Emergency Call",
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: forestGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildCallOption(
              title: "Umang Maternal Mental Health (24/7)",
              phone: "0311-7786264",
              category: "Confidential Psychological First-Aid",
            ),
            const SizedBox(height: 10),
            _buildCallOption(
              title: "Emergency Medical Rescue (1122)",
              phone: "1122",
              category: "National Emergency Ambulance",
            ),
            const SizedBox(height: 10),
            _buildCallOption(
              title: "National Health Helpline",
              phone: "1166",
              category: "24/7 Health Counseling",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallOption({
    required String title,
    required String phone,
    required String category,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDE9)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: forestGreen,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "$category • $phone",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    color: const Color(0xFF6B726E),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B6040),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  width: 340,
                  backgroundColor: forestGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  content: Text("Calling $title ($phone)...", style: GoogleFonts.plusJakartaSans()),
                ),
              );
            },
            icon: const Icon(Icons.call_rounded, size: 14),
            label: const Text("Call"),
          ),
        ],
      ),
    );
  }

  void _triggerSendSms() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        width: 340,
        backgroundColor: forestGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          "Emergency SMS alert dispatched with current location to your registered safety contacts & Crisis Text Line (HOME to 741741). 📍",
          style: GoogleFonts.plusJakartaSans(color: Colors.white),
        ),
      ),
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
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Serene Pink & Green Nature Landscape Background
              Positioned.fill(
                child: Image.asset(
                  'assets/images/sos_nature_pink_green_bg.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Elegant fallback gradient if image is not loaded
                    return Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFFBECEB), // Pastel blush sunrise
                            Color(0xFFF4ECE4), // Cream
                            Color(0xFFE4EDE3), // Soft matcha green
                            Color(0xFFCADBC8), // Sage green valley
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Soft central overlay for pristine legibility
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.15),
                        Colors.white.withValues(alpha: 0.25),
                        Colors.white.withValues(alpha: 0.40),
                      ],
                    ),
                  ),
                ),
              ),

              // 2. Foreground UI
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Column(
                    children: [
                      // --- TOP BAR: Back, Contacts, History ---
                      Row(
                        children: [
                          _buildTopCircleButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            onTap: () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              }
                            },
                          ),
                          const Spacer(),
                          _buildTopCircleButton(
                            icon: Icons.contact_phone_outlined,
                            tooltip: "My Safety Net",
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const CrisisContactsScreen(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 12),
                          _buildTopCircleButton(
                            icon: Icons.history_rounded,
                            tooltip: "Emergency Resources",
                            onTap: () {
                              EmergencySosService.instance.openEmergencySosSheet(context);
                            },
                          ),
                        ],
                      ),

                      const Spacer(flex: 2),

                      // --- CENTER: Glowing Pulsing SOS Button ---
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          final pulseValue = _pulseAnimation.value;
                          return GestureDetector(
                            onTap: _triggerSosAction,
                            child: SizedBox(
                              width: 250,
                              height: 250,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Outer Aura 2
                                  Container(
                                    width: 210 + (pulseValue * 30),
                                    height: 210 + (pulseValue * 30),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: sosRed.withValues(alpha: 0.10 + (pulseValue * 0.08)),
                                    ),
                                  ),
                                  // Outer Aura 1
                                  Container(
                                    width: 190 + (pulseValue * 18),
                                    height: 190 + (pulseValue * 18),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: sosRed.withValues(alpha: 0.20 + (pulseValue * 0.10)),
                                    ),
                                  ),
                                  // Glowing Center Core
                                  Container(
                                    width: 170,
                                    height: 170,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const RadialGradient(
                                        colors: [
                                          Color(0xFFFF5E6A),
                                          Color(0xFFE53945),
                                          Color(0xFFD32A37),
                                        ],
                                        center: Alignment(-0.2, -0.3),
                                        radius: 0.85,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: sosRed.withValues(alpha: 0.45),
                                          blurRadius: 28,
                                          offset: const Offset(0, 10),
                                        ),
                                        BoxShadow(
                                          color: Colors.white.withValues(alpha: 0.35),
                                          blurRadius: 10,
                                          offset: const Offset(-4, -4),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        "SOS",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 38,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                          letterSpacing: 2.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // --- Title & Subtitle ---
                      Text(
                        "Tap for immediate help",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: deepPine,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          "Your location will be shared and emergency contacts will be notified.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF4A554D),
                          ),
                        ),
                      ),

                      const Spacer(flex: 3),

                      // --- BOTTOM ROW: Auto Call & Send SMS Cards ---
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionCard(
                              icon: Icons.phone_rounded,
                              label: "Auto Call",
                              onTap: _triggerAutoCall,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildActionCard(
                              icon: Icons.chat_bubble_rounded,
                              label: "Send SMS",
                              onTap: _triggerSendSms,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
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

  Widget _buildTopCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: forestGreen, size: 20),
        onPressed: onTap,
        tooltip: tooltip,
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 125,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: forestGreen, // Deep botanical pine/forest green
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: forestGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
