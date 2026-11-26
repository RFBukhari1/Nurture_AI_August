import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/sos_emergency_screen.dart';

/// Predefined national, maternal, and psychological emergency crisis resources.
/// Complies with Clinical Protocol & §5.4.5 (Crisis Intervention & Emergency SOS Protocol).
class CrisisHelplineInfo {
  final String title;
  final String description;
  final String dialNumber;
  final String displayContact;
  final String category; // "National Emergency", "Maternal Distress", "Suicide Prevention", "Relationship Safety"
  final bool isSMS;
  final String? smsBody;

  const CrisisHelplineInfo({
    required this.title,
    required this.description,
    required this.dialNumber,
    required this.displayContact,
    required this.category,
    this.isSMS = false,
    this.smsBody,
  });
}

class EmergencySosService {
  EmergencySosService._();
  static final EmergencySosService instance = EmergencySosService._();

  /// Comprehensive directory of national and maternal hotlines (Pakistan & Global support)
  final List<CrisisHelplineInfo> helplines = const [
    CrisisHelplineInfo(
      title: "National Health Helpline",
      description: "24/7 Government of Pakistan emergency health & medical counseling.",
      dialNumber: "1166",
      displayContact: "1166",
      category: "National Emergency",
    ),
    CrisisHelplineInfo(
      title: "Umang Mental Health Helpline",
      description: "Free, confidential 24/7 psychological first-aid and maternal mental health support in Pakistan.",
      dialNumber: "03117786264",
      displayContact: "0311-7786264",
      category: "Maternal Distress",
    ),
    CrisisHelplineInfo(
      title: "Rozan Counseling Helpline",
      description: "Dedicated emotional wellness, postpartum support, and women's counseling helpline.",
      dialNumber: "080022444",
      displayContact: "0800-22444",
      category: "Maternal Distress",
    ),
    CrisisHelplineInfo(
      title: "988 Suicide & Crisis Lifeline",
      description: "Free 24/7 confidential emotional distress & crisis intervention. Call or text.",
      dialNumber: "988",
      displayContact: "988",
      category: "Suicide Prevention",
    ),
    CrisisHelplineInfo(
      title: "Crisis SMS Counselor",
      description: "Text crisis counselor anytime for free, quiet, confidential text support.",
      dialNumber: "741741",
      displayContact: "Text HOME to 741741",
      category: "Suicide Prevention",
      isSMS: true,
      smsBody: "HOME",
    ),
    CrisisHelplineInfo(
      title: "Postpartum Support International",
      description: "Dedicated perinatal mental health specialists offering reassurance and local care.",
      dialNumber: "18009444773",
      displayContact: "1-800-944-4773",
      category: "Maternal Distress",
    ),
  ];

  /// Opens the Emergency Helplines screen with verified responders over the serene meadow background.
  void openEmergencySosSheet(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SosEmergencyScreen()),
    );
    return;
  }

  void _legacyOpenEmergencySosSheet(BuildContext context) {
    const forestGreen = Color(0xFF2C3E2D);
    const matchaGreen = Color(0xFF638466);
    const coralRose = Color(0xFFDC6A73);
    const roseMist = Color(0xFFFDF1F2);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            left: 22,
            right: 22,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 28,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFFAF6EE),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 42,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6CFC4),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Red Emergency SOS Header Pill
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: coralRose.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: coralRose.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.emergency_rounded, color: coralRose, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          "EMERGENCY SOS",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: coralRose,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF6E7570)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Text(
                "Need help right now?",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: forestGreen,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "You are never alone. Professional counselors and medical specialists are available 24/7 without judgment.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: const Color(0xFF5A665E),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),

              // Primary 1-Tap Immediate Call Launcher Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      coralRose,
                      const Color(0xFFD4555F),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: coralRose.withValues(alpha: 0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 24),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Immediate Mental Health Line",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Umang Helpline (24/7 Confidential)",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _triggerDialerAction(
                          context,
                          title: "Umang Helpline",
                          number: "0311-7786264",
                          isSMS: false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: coralRose,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: Text(
                        "Call Now",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Text(
                "Verified Helplines & Support Lines:",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: forestGreen,
                ),
              ),
              const SizedBox(height: 8),

              // Helpline Directory List
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: helplines.length,
                  separatorBuilder: (context, i) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final h = helplines[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEEE8DF)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: h.isSMS
                                  ? coralRose.withValues(alpha: 0.12)
                                  : matchaGreen.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              h.isSMS ? Icons.chat_bubble_outline_rounded : Icons.phone_rounded,
                              size: 16,
                              color: h.isSMS ? coralRose : matchaGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  h.title,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: forestGreen,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  h.displayContact,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: matchaGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                              _triggerDialerAction(
                                context,
                                title: h.title,
                                number: h.dialNumber,
                                isSMS: h.isSMS,
                                smsBody: h.smsBody,
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                              decoration: BoxDecoration(
                                color: roseMist,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: coralRose.withValues(alpha: 0.25)),
                              ),
                              child: Text(
                                h.isSMS ? "Text" : "Call",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: coralRose,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Triggers a dialer simulation / intent dialog
  void _triggerDialerAction(
    BuildContext context, {
    required String title,
    required String number,
    required bool isSMS,
    String? smsBody,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFEEE8DF)),
          ),
          title: Row(
            children: [
              Text(
                isSMS ? "💬 Send Crisis Text" : "📞 Initiate Crisis Call",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2C3E2D),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Connecting to $title at $number.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2C3E2D),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isSMS
                    ? "Your SMS client is ready with message '$smsBody' to connect with a crisis counselor."
                    : "The system dialer will open with number '$number'. Please speak openly with the trained supporter.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: const Color(0xFF5A665E),
                  height: 1.4,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Close",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFDC6A73),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
