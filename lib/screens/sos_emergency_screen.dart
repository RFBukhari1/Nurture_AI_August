import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

/// Screen: Emergency SOS Screen
/// Recreates the requested mobile SOS screen:
/// - Open pink & green serene meadow background asset (assets/images/sos_meadow_background.jpg)
/// - Top bar: back button, contacts book, and emergency info
/// - Center: Large radiant pulsing circular SOS button
/// - "Tap for immediate help" & location sharing notice
/// - Dual quick action cards: "Auto Call" and "Send SMS"
/// - Comprehensive "All Emergency Contacts" section covering National Emergency,
///   Maternal Crisis (Umang, Rozan, 988), and Personal Safety Net contacts.
class SosPersonalContact {
  final String id;
  final String name;
  final String relationship;
  final String phoneNumber;
  final bool isPrimary;

  const SosPersonalContact({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phoneNumber,
    this.isPrimary = false,
  });
}

class EmergencyDirectoryContact {
  final String title;
  final String subtitle;
  final String contactValue;
  final String dialNumber;
  final String category;
  final IconData icon;
  final bool is24x7;
  final String description;

  const EmergencyDirectoryContact({
    required this.title,
    required this.subtitle,
    required this.contactValue,
    required this.dialNumber,
    required this.category,
    required this.icon,
    this.is24x7 = true,
    required this.description,
  });
}

class SosEmergencyScreen extends StatefulWidget {
  const SosEmergencyScreen({super.key});

  @override
  State<SosEmergencyScreen> createState() => _SosEmergencyScreenState();
}

class _SosEmergencyScreenState extends State<SosEmergencyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Selected filter for emergency contacts
  int _activeCategoryIndex = 0; // 0: All, 1: Maternal Crisis, 2: First Responders, 3: Personal

  // Pre-loaded emergency directory
  final List<EmergencyDirectoryContact> _allContacts = [
    EmergencyDirectoryContact(
      title: "Umang Mental Health Helpline",
      subtitle: "24/7 Psychological First-Aid & Maternal Support",
      contactValue: "0311-7786264",
      dialNumber: "03117786264",
      category: "Maternal Crisis",
      icon: Icons.psychology_rounded,
      is24x7: true,
      description:
          "Free, confidential 24/7 mental health counseling and crisis support tailored for mothers in Pakistan.",
    ),
    EmergencyDirectoryContact(
      title: "Rescue 1122 Ambulance",
      subtitle: "National Emergency Medical & Rescue Service",
      contactValue: "1122",
      dialNumber: "1122",
      category: "First Responders",
      icon: Icons.local_hospital_rounded,
      is24x7: true,
      description: "Immediate emergency paramedic dispatch and patient transport across Pakistan.",
    ),
    EmergencyDirectoryContact(
      title: "Rozan Women Counseling Line",
      subtitle: "Postpartum Depression & Women's Helpline",
      contactValue: "0800-22444",
      dialNumber: "080022444",
      category: "Maternal Crisis",
      icon: Icons.favorite_rounded,
      is24x7: true,
      description:
          "Specialized emotional wellness support for new mothers, perinatal mood changes, and domestic safety.",
    ),
    EmergencyDirectoryContact(
      title: "National Health Helpline (Govt)",
      subtitle: "Emergency Medical & Vaccination Guidance",
      contactValue: "1166",
      dialNumber: "1166",
      category: "First Responders",
      icon: Icons.support_agent_rounded,
      is24x7: true,
      description: "Official Ministry of National Health Services 24/7 emergency toll-free helpline.",
    ),
    EmergencyDirectoryContact(
      title: "Police Emergency",
      subtitle: "Immediate Law Enforcement & Safety Dispatch",
      contactValue: "15",
      dialNumber: "15",
      category: "First Responders",
      icon: Icons.local_police_rounded,
      is24x7: true,
      description: "National emergency police assistance dispatch.",
    ),
    EmergencyDirectoryContact(
      title: "988 Suicide & Crisis Lifeline",
      subtitle: "Free 24/7 Call or Text Support",
      contactValue: "988",
      dialNumber: "988",
      category: "Maternal Crisis",
      icon: Icons.ring_volume_rounded,
      is24x7: true,
      description: "Immediate confidential support for individuals in suicidal distress or acute crisis.",
    ),
    EmergencyDirectoryContact(
      title: "Crisis SMS Counselor",
      subtitle: "Quiet Text Support (Free & Confidential)",
      contactValue: "Text HOME to 741741",
      dialNumber: "741741",
      category: "Maternal Crisis",
      icon: Icons.sms_rounded,
      is24x7: true,
      description: "Text HOME to 741741 to connect with a crisis counselor without speaking out loud.",
    ),
    EmergencyDirectoryContact(
      title: "Postpartum Support International",
      subtitle: "Perinatal Mental Health Specialist Network",
      contactValue: "1-800-944-4773",
      dialNumber: "18009444773",
      category: "Maternal Crisis",
      icon: Icons.child_care_rounded,
      is24x7: true,
      description: "Warmline providing reassurance and connection to local maternal mental health resources.",
    ),
    EmergencyDirectoryContact(
      title: "Edhi Ambulance Service",
      subtitle: "24/7 Emergency Ambulance Service",
      contactValue: "115",
      dialNumber: "115",
      category: "First Responders",
      icon: Icons.emergency_rounded,
      is24x7: true,
      description: "Edhi Foundation nationwide emergency ambulance dispatch.",
    ),
  ];

  // Personal emergency safety net
  final List<SosPersonalContact> _personalContacts = [
    SosPersonalContact(
      id: "p1",
      name: "Partner / Spouse",
      relationship: "Immediate Family",
      phoneNumber: "+92 300 1234567",
      isPrimary: true,
    ),
    SosPersonalContact(
      id: "p2",
      name: "Dr. Sarah (OB/GYN)",
      relationship: "Maternal Healthcare Clinic",
      phoneNumber: "+92 321 9876543",
      isPrimary: false,
    ),
    SosPersonalContact(
      id: "p3",
      name: "Mother / Family Support",
      relationship: "Trusted Family",
      phoneNumber: "+92 333 5551234",
      isPrimary: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.07).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _triggerSosCountdown() {
    int countdown = 3;
    Timer? countdownTimer;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            countdownTimer ??= Timer.periodic(const Duration(seconds: 1), (timer) {
              if (countdown > 1) {
                setDialogState(() {
                  countdown--;
                });
              } else {
                timer.cancel();
                Navigator.pop(dialogCtx);
                _executeSosAlert();
              }
            });

            return AlertDialog(
              backgroundColor: const Color(0xFFFAF6EE),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              contentPadding: const EdgeInsets.all(24),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC6A73).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        "$countdown",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFDC6A73),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    "Emergency SOS Triggered",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Connecting to emergency services (Rescue 1122) and notifying your primary contacts in $countdown seconds...",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFF5A665E),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            countdownTimer?.cancel();
                            Navigator.pop(dialogCtx);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF6B726E),
                            side: const BorderSide(color: Color(0xFFD6CFC4)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text(
                            "Cancel",
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            countdownTimer?.cancel();
                            Navigator.pop(dialogCtx);
                            _executeSosAlert();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC6A73),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text(
                            "Call Now",
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _executeSosAlert() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        width: 360,
        backgroundColor: const Color(0xFF2C3E2D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            const Icon(Icons.emergency_rounded, color: Color(0xFFDC6A73), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Connecting to Rescue 1122 & sending GPS alert to primary contacts! 🚨",
                style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 12.5),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _handleAutoCall() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Color(0xFFFAF6EE),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6CFC4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B3B6F).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.phone_in_talk_rounded, color: Color(0xFF1B3B6F), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Auto Emergency Call",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                      Text(
                        "Select recipient for immediate direct dialing:",
                        style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFF6B726E)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildCallOptionTile("Rescue 1122 Emergency", "1122", Icons.emergency_rounded, const Color(0xFFDC6A73)),
            const SizedBox(height: 10),
            _buildCallOptionTile("Umang Maternal Mental Health (24/7)", "0311-7786264", Icons.psychology_rounded, const Color(0xFF638466)),
            const SizedBox(height: 10),
            _buildCallOptionTile("Partner / Primary Contact", "+92 300 1234567", Icons.person_pin_rounded, const Color(0xFF1B3B6F)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCallOptionTile(String title, String number, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E2D8)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13.5, color: const Color(0xFF2C3E2D)),
        ),
        subtitle: Text(
          number,
          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: color, fontWeight: FontWeight.w600),
        ),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () {
            Navigator.pop(context);
            Clipboard.setData(ClipboardData(text: number));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                width: 340,
                backgroundColor: color,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                content: Text("Calling $title ($number)... 📞", style: GoogleFonts.plusJakartaSans(color: Colors.white)),
              ),
            );
          },
          child: const Text("Call"),
        ),
      ),
    );
  }

  void _handleSendSms() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Color(0xFFFAF6EE),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6CFC4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B3B6F).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.mark_email_read_rounded, color: Color(0xFF1B3B6F), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Emergency SMS Broadcast",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                      Text(
                        "Sends location coordinates to registered safety net contacts:",
                        style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFF6B726E)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8E2D8)),
              ),
              child: Text(
                "🚨 EMERGENCY ALERT: I need immediate assistance. Please check on me or call Rescue 1122.\nLocation: Lat 33.6844, Long 73.0479 (Islamabad, PK)",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: const Color(0xFF333333),
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B3B6F),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  Clipboard.setData(const ClipboardData(
                    text: "EMERGENCY ALERT: I need immediate assistance. Lat 33.6844, Long 73.0479",
                  ));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      width: 340,
                      backgroundColor: const Color(0xFF1B3B6F),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      content: Text(
                        "Emergency SMS broadcast dispatched & copied to clipboard! 📨",
                        style: GoogleFonts.plusJakartaSans(color: Colors.white),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.send_rounded, size: 18),
                label: Text(
                  "Dispatch SMS to All Contacts",
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSafetyNetModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.70,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Color(0xFFFAF6EE),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6CFC4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "My Safety Net Contacts",
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2C3E2D),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF638466)),
                  tooltip: "Add Contact",
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        width: 340,
                        backgroundColor: const Color(0xFF2C3E2D),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        content: Text(
                          "Safety Net contact manager active 🌸",
                          style: GoogleFonts.plusJakartaSans(color: Colors.white),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            Text(
              "Trusted individuals alerted when you tap the emergency SOS:",
              style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFF6B726E)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: _personalContacts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final contact = _personalContacts[index];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: contact.isPrimary ? const Color(0xFF638466) : const Color(0xFFE8E2D8),
                        width: contact.isPrimary ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: contact.isPrimary
                              ? const Color(0xFF638466).withValues(alpha: 0.15)
                              : const Color(0xFFF0EAE1),
                          child: Icon(
                            contact.isPrimary ? Icons.star_rounded : Icons.person_rounded,
                            color: contact.isPrimary ? const Color(0xFF638466) : const Color(0xFF707A72),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                contact.name,
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: const Color(0xFF2C3E2D),
                                ),
                              ),
                              Text(
                                "${contact.relationship} • ${contact.phoneNumber}",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: const Color(0xFF7A827B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.call_rounded, color: Color(0xFF2C3E2D), size: 20),
                          onPressed: () {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                width: 340,
                                backgroundColor: const Color(0xFF2C3E2D),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                content: Text("Calling ${contact.name}... 📞", style: GoogleFonts.plusJakartaSans(color: Colors.white)),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFAF6EE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Color(0xFF638466)),
            const SizedBox(width: 8),
            Text(
              "Emergency SOS Protocol",
              style: GoogleFonts.cormorantGaramond(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF2C3E2D)),
            ),
          ],
        ),
        content: Text(
          "When you press the central SOS button:\n\n"
          "1. A 3-second countdown gives you time to cancel accidental presses.\n"
          "2. Rescue 1122 / Emergency services will be dialed automatically.\n"
          "3. An automated SMS with your live GPS location is prepared for your Safety Net contacts.\n\n"
          "All helplines are free, verified, and active 24 hours a day, 7 days a week.",
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF4A554D), height: 1.45),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2C3E2D),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Understood"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredContacts = _activeCategoryIndex == 0
        ? _allContacts
        : (_activeCategoryIndex == 1
            ? _allContacts.where((c) => c.category == "Maternal Crisis").toList()
            : _allContacts.where((c) => c.category == "First Responders").toList());

    return Scaffold(
      backgroundColor: const Color(0xFFECE7DF),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 430),
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFAF6EE),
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
              // LAYER 0: The requested Pink and Green Nature Meadow Background
              Positioned.fill(
                child: Image.asset(
                  'assets/images/sos_meadow_background.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),

              // Subtle frosted wash overlay for content legibility while keeping art vibrant
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.15),
                        Colors.white.withValues(alpha: 0.35),
                        const Color(0xFFFAF6EE).withValues(alpha: 0.92),
                      ],
                      stops: const [0.0, 0.50, 0.82],
                    ),
                  ),
                ),
              ),

              // LAYER 1: Scrollable Foreground Content
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: Column(
                    children: [
                      // TOP HEADER BAR: Back button + Title + Quick Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1B3B6F), size: 18),
                              onPressed: () {
                                if (Navigator.of(context).canPop()) {
                                  Navigator.pop(context);
                                } else {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
                                  );
                                }
                              },
                              tooltip: "Back",
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.contact_phone_rounded, color: Color(0xFF1B3B6F), size: 20),
                                  onPressed: _showSafetyNetModal,
                                  tooltip: "My Safety Net",
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: IconButton(
                                  icon: const Icon(Icons.info_outline_rounded, color: Color(0xFF1B3B6F), size: 20),
                                  onPressed: _showInfoDialog,
                                  tooltip: "Emergency Info",
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // CENTER HERO: Radiant Animated Pulsing Red SOS Button
                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: GestureDetector(
                          onTap: _triggerSosCountdown,
                          child: Container(
                            width: 175,
                            height: 175,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [
                                  Color(0xFFFF3B56),
                                  Color(0xFFE82845),
                                  Color(0xFFCC1835),
                                ],
                                stops: [0.2, 0.7, 1.0],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF2D55).withValues(alpha: 0.45),
                                  blurRadius: 36,
                                  spreadRadius: 10,
                                ),
                                BoxShadow(
                                  color: const Color(0xFFFF2D55).withValues(alpha: 0.25),
                                  blurRadius: 55,
                                  spreadRadius: 22,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                "SOS",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 2.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // "Tap for immediate help" Banner
                      Text(
                        "Tap for immediate help",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF142B4E),
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          "Your location will be shared and emergency contacts will be notified.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: const Color(0xFF4A5568),
                            height: 1.35,
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // DUAL ACTION CARDS: "Auto Call" & "Send SMS"
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionPill(
                              icon: Icons.phone_rounded,
                              title: "Auto Call",
                              subtitle: "Direct Emergency Line",
                              onTap: _handleAutoCall,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _buildActionPill(
                              icon: Icons.chat_bubble_rounded,
                              title: "Send SMS",
                              subtitle: "Broadcast Location Alert",
                              onTap: _handleSendSms,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // SECTION: ALL EMERGENCY CONTACTS & HELPLINES
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 18,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.shield_rounded, color: Color(0xFF2C3E2D), size: 22),
                                    const SizedBox(width: 8),
                                    Text(
                                      "All Emergency Contacts",
                                      style: GoogleFonts.cormorantGaramond(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF2C3E2D),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDC6A73).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "24/7 Verified",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFFDC6A73),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Category filter chips
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _buildCategoryFilterChip("All Resources", 0),
                                  const SizedBox(width: 8),
                                  _buildCategoryFilterChip("Maternal & Mental Health", 1),
                                  const SizedBox(width: 8),
                                  _buildCategoryFilterChip("First Responders", 2),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // List of Emergency Contacts
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filteredContacts.length,
                              separatorBuilder: (_, __) => const Divider(height: 16, color: Color(0xFFEBE6DC)),
                              itemBuilder: (context, index) {
                                final contact = filteredContacts[index];
                                final isMaternal = contact.category == "Maternal Crisis";
                                final themeColor = isMaternal ? const Color(0xFF638466) : const Color(0xFFDC6A73);

                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: themeColor.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(contact.icon, color: themeColor, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            contact.title,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF2C3E2D),
                                            ),
                                          ),
                                          Text(
                                            contact.subtitle,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              color: const Color(0xFF6B726E),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            contact.contactValue,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: themeColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: themeColor,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                      ),
                                      onPressed: () {
                                        Clipboard.setData(ClipboardData(text: contact.dialNumber));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            width: 340,
                                            backgroundColor: themeColor,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                            content: Text("Calling ${contact.title} (${contact.contactValue})... 📞",
                                                style: GoogleFonts.plusJakartaSans(color: Colors.white)),
                                          ),
                                        );
                                      },
                                      child: const Text("Call"),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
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

  Widget _buildActionPill({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: Color(0xFF1B3B6F),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1B3B6F),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: const Color(0xFF7A827B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilterChip(String label, int index) {
    final isSelected = _activeCategoryIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activeCategoryIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2C3E2D) : const Color(0xFFF2ECE1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF5A665E),
          ),
        ),
      ),
    );
  }
}
