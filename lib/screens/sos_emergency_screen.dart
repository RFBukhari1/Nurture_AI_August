import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/app_language_service.dart';
import '../widgets/language_toggle_pill.dart';
import 'home_dashboard_screen.dart';

/// Screen: Emergency Helplines Screen
/// - Background is clearly visible (soft pink sky, lush green clover meadow, zero mountains)
/// - SOS button, Auto Call, and Send SMS options removed
/// - Displays verified emergency helplines & maternal mental health support
/// - Frosted translucent cards to keep the nature background vivid & legible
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
  final bool isSms;
  final String? titleUrdu;
  final String? subtitleUrdu;
  final String? descriptionUrdu;

  const EmergencyDirectoryContact({
    required this.title,
    required this.subtitle,
    required this.contactValue,
    required this.dialNumber,
    required this.category,
    required this.icon,
    this.is24x7 = true,
    required this.description,
    this.isSms = false,
    this.titleUrdu,
    this.subtitleUrdu,
    this.descriptionUrdu,
  });

  String localizedTitle(bool isUrdu) => (isUrdu && titleUrdu != null) ? titleUrdu! : title;
  String localizedSubtitle(bool isUrdu) => (isUrdu && subtitleUrdu != null) ? subtitleUrdu! : subtitle;
  String localizedDescription(bool isUrdu) => (isUrdu && descriptionUrdu != null) ? descriptionUrdu! : description;
}

class SosEmergencyScreen extends StatefulWidget {
  const SosEmergencyScreen({super.key});

  @override
  State<SosEmergencyScreen> createState() => _SosEmergencyScreenState();
}

class _SosEmergencyScreenState extends State<SosEmergencyScreen> {
  // Selected filter for emergency contacts
  // 0: All, 1: Maternal Crisis, 2: First Responders
  int _activeCategoryIndex = 0;

  // Pre-loaded verified emergency directory
  final List<EmergencyDirectoryContact> _allContacts = const [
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
      titleUrdu: "امنگ ذہنی صحت ہیلپ لائن",
      subtitleUrdu: "24 گھنٹے مفت اور پرائیویٹ نفسیاتی رہنمائی",
      descriptionUrdu: "ماؤں کے لیے مفت، رازدارانہ اور 24 گھنٹے ذہنی صحت کی تسلی اور مدد۔",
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
      titleUrdu: "ریسکیو 1122 ایمبولینس سروس",
      subtitleUrdu: "قومی ایمرجنسی طبی و ریسکیو امداد",
      descriptionUrdu: "کسی بھی ہنگامی طبی حالت میں فوری ایمبولینس اور تربیت یافتہ عملہ۔",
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
      titleUrdu: "روزن خواتین کونسلنگ لائن",
      subtitleUrdu: "پیدائش کے بعد ماں کے ڈپریشن کے لیے مدد",
      descriptionUrdu: "نئی ماؤں کے موڈ میں تبدیلی اور ذہنی سکون کے لیے ماہرین سے گفتگو۔",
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
      titleUrdu: "قومی صحت ہیلپ لائن (حکومتی)",
      subtitleUrdu: "ہنگامی طبی معلومات اور ویکسینیشن رہنمائی",
      descriptionUrdu: "وزارتِ صحت کی جانب سے 24 گھنٹے مفت رہنمائی اور معتبر مشورے۔",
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
      titleUrdu: "پولیس ایمرجنسی ہیلپ لائن",
      subtitleUrdu: "فوری تحفظ اور پولیس امداد",
      descriptionUrdu: "کسی بھی فوری سیکیورٹی ایمرجنسی میں پولیس سے رابطہ کریں۔",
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
      titleUrdu: "988 لائف لائن (ذہنی بحران)",
      subtitleUrdu: "24 گھنٹے مفت کال یا میسج کی سہولت",
      descriptionUrdu: "جب دل بہت زیادہ گھبرا رہا ہو، تو فوراً تسلی اور مدد کے لیے رابطہ کریں۔",
    ),
    EmergencyDirectoryContact(
      title: "Crisis SMS Counselor",
      subtitle: "Quiet Text Support (Free & Confidential)",
      contactValue: "Text HOME to 741741",
      dialNumber: "741741",
      category: "Maternal Crisis",
      icon: Icons.chat_bubble_outline_rounded,
      is24x7: true,
      description: "Discreet SMS counseling available 24 hours a day for maternal anxiety or panic.",
      isSms: true,
      titleUrdu: "کرائسس ایس ایم ایس کاؤنسلر",
      subtitleUrdu: "خاموشی سے ٹیکسٹ میسج پر بات چیت",
      descriptionUrdu: "اگر آپ بول نہیں سکتیں تو میسج پر تسلی بخش گفتگو اور مدد حاصل کریں۔",
    ),
    EmergencyDirectoryContact(
      title: "Postpartum Support International",
      subtitle: "Perinatal Mood & Anxiety Hotline",
      contactValue: "1-800-944-4773",
      dialNumber: "18009444773",
      category: "Maternal Crisis",
      icon: Icons.volunteer_activism_rounded,
      is24x7: true,
      description: "Global maternal mental health lifeline offering compassionate expert guidance.",
      titleUrdu: "پوسٹ پارٹم سپورٹ انٹرنیشنل",
      subtitleUrdu: "نئی ماؤں کے لیے خصوصی رہنمائی لائن",
      descriptionUrdu: "پیدائش کے بعد بے چینی اور اداسی سے نمٹنے کے لیے دنیا بھر میں معتبر فورم۔",
    ),
    EmergencyDirectoryContact(
      title: "Edhi Ambulance Service",
      subtitle: "Round-the-clock Emergency Medical Transport",
      contactValue: "115",
      dialNumber: "115",
      category: "First Responders",
      icon: Icons.emergency_rounded,
      is24x7: true,
      description: "Largest nationwide volunteer ambulance fleet for rapid maternal hospitalization.",
      titleUrdu: "ایدھی ایمبولینس سروس",
      subtitleUrdu: "24 گھنٹے ہنگامی طبی منتقلی",
      descriptionUrdu: "پورے پاکستان میں ہسپتال فوری پہنچنے کے لیے ایدھی ایمبولینس سروس۔",
    ),
  ];

  // Personal emergency safety net
  final List<SosPersonalContact> _personalContacts = const [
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

  List<EmergencyDirectoryContact> get _filteredContacts {
    switch (_activeCategoryIndex) {
      case 1:
        return _allContacts.where((c) => c.category == "Maternal Crisis").toList();
      case 2:
        return _allContacts.where((c) => c.category == "First Responders").toList();
      default:
        return _allContacts;
    }
  }

  void _triggerContactAction(EmergencyDirectoryContact contact) {
    Clipboard.setData(ClipboardData(text: contact.dialNumber));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        width: 360,
        backgroundColor: const Color(0xFF2C3E2D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            const Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                contact.isSms
                    ? "SMS prompt copied (${contact.contactValue})"
                    : "Connecting to ${contact.title} (${contact.contactValue})...",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _triggerPersonalContactAction(SosPersonalContact contact) {
    Clipboard.setData(ClipboardData(text: contact.phoneNumber));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        width: 360,
        backgroundColor: const Color(0xFF4A7250),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            const Icon(Icons.call_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Dialing ${contact.name} (${contact.phoneNumber})...",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSafetyNetModal() {
    final isUrdu = AppLanguageService.instance.isUrdu;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFAF7F2).withValues(alpha: 0.96),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6CEBF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF638466).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.favorite_rounded, color: Color(0xFF4A7250), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isUrdu ? "میرا حفاظتی نیٹ ورک" : "My Safety Net",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2C3E2D),
                                    height: 1.4,
                                  )
                                : GoogleFonts.cormorantGaramond(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2C3E2D),
                                  ),
                          ),
                          Text(
                            isUrdu ? "ذاتی ایمرجنسی رابطے" : "Personal Emergency Circle",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 11,
                                    color: const Color(0xFF6B726E),
                                    height: 1.4,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: const Color(0xFF6B726E),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF5A665E)),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ..._personalContacts.map((contact) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: contact.isPrimary
                          ? const Color(0xFF638466).withValues(alpha: 0.6)
                          : const Color(0xFFEBE6DC),
                      width: contact.isPrimary ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: contact.isPrimary
                            ? const Color(0xFF638466).withValues(alpha: 0.15)
                            : const Color(0xFFF2ECE1),
                        child: Icon(
                          contact.isPrimary ? Icons.star_rounded : Icons.person_rounded,
                          color: contact.isPrimary ? const Color(0xFF4A7250) : const Color(0xFF707A72),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  contact.name,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF2C3E2D),
                                  ),
                                ),
                                if (contact.isPrimary) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF638466).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      isUrdu ? "خاص رابطہ" : "PRIMARY",
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 8.5,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF4A7250),
                                              height: 1.2,
                                            )
                                          : GoogleFonts.plusJakartaSans(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF4A7250),
                                            ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              contact.relationship,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                color: const Color(0xFF707A72),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              contact.phoneNumber,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF4A7250),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A7250),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _triggerPersonalContactAction(contact);
                        },
                        child: Text(
                          isUrdu ? "کال کریں" : "Call",
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;
        final contacts = _filteredContacts;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
              );
            }
          },
          child: Scaffold(
            body: Stack(
              children: [
                // LAYER 0: The requested meadow background clearly visible (pink sky & lush clover field)
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/sos_meadow_background.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                ),

                // Ultra-subtle overlay: Kept minimal so the serene landscape remains completely clear & visible
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.12),
                        ],
                        stops: const [0.0, 0.40, 1.0],
                      ),
                    ),
                  ),
                ),

                // LAYER 1: Foreground Content
                SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Header Bar
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Back Button
                            GestureDetector(
                              onTap: () {
                                if (Navigator.of(context).canPop()) {
                                  Navigator.pop(context);
                                } else {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
                                  );
                                }
                              },
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.10),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Color(0xFF2C3E2D),
                                  size: 18,
                                ),
                              ),
                            ),

                            // Title pill
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.support_agent_rounded,
                                    color: Color(0xFF2C3E2D),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isUrdu ? "ایمرجنسی ہیلپ لائنز" : "Emergency Helplines",
                                    style: isUrdu
                                        ? GoogleFonts.notoNastaliqUrdu(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF2C3E2D),
                                            height: 1.4,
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

                            // Right Action Bar: Language Toggle Pill + Safety Net Button
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const LanguageTogglePill(isDarkHeader: false),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: _showSafetyNetModal,
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.85),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.10),
                                          blurRadius: 10,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.contact_phone_rounded,
                                      color: Color(0xFF4A7250),
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Category Filter Chips
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              _buildFilterChip(isUrdu ? "تمام ہیلپ لائنز" : "All Helplines", 0, isUrdu: isUrdu),
                              const SizedBox(width: 8),
                              _buildFilterChip(isUrdu ? "ماں اور ذہنی صحت" : "Maternal & Mental Health", 1, isUrdu: isUrdu),
                              const SizedBox(width: 8),
                              _buildFilterChip(isUrdu ? "ایمرجنسی سروسز" : "First Responders", 2, isUrdu: isUrdu),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Scrollable List of Helplines (No white boxes, background completely visible)
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
                          itemCount: contacts.length,
                          separatorBuilder: (context, index) => Divider(
                            height: 22,
                            thickness: 0.8,
                            color: const Color(0xFF2C3E2D).withValues(alpha: 0.18),
                          ),
                          itemBuilder: (context, index) {
                            final item = contacts[index];
                            final isMaternal = item.category == "Maternal Crisis";
                            final primaryColor = isMaternal ? const Color(0xFF2C3E2D) : const Color(0xFFB32631);

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Icon container
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.50),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: primaryColor.withValues(alpha: 0.35),
                                        width: 1,
                                      ),
                                    ),
                                    child: Icon(item.icon, color: primaryColor, size: 22),
                                  ),
                                  const SizedBox(width: 14),

                                  // Text details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.localizedTitle(isUrdu),
                                                style: isUrdu
                                                    ? GoogleFonts.notoNastaliqUrdu(
                                                        fontSize: 12.5,
                                                        fontWeight: FontWeight.w700,
                                                        color: const Color(0xFF1E2D20),
                                                        height: 1.5,
                                                        shadows: [
                                                          Shadow(
                                                            color: Colors.white.withValues(alpha: 0.8),
                                                            blurRadius: 6,
                                                          ),
                                                        ],
                                                      )
                                                    : GoogleFonts.plusJakartaSans(
                                                        fontSize: 14.5,
                                                        fontWeight: FontWeight.w800,
                                                        color: const Color(0xFF1E2D20),
                                                        shadows: [
                                                          Shadow(
                                                            color: Colors.white.withValues(alpha: 0.8),
                                                            blurRadius: 6,
                                                          ),
                                                        ],
                                                      ),
                                              ),
                                            ),
                                            if (item.is24x7)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF2C3E2D).withValues(alpha: 0.85),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  isUrdu ? "24 گھنٹے" : "24/7",
                                                  style: isUrdu
                                                      ? GoogleFonts.notoNastaliqUrdu(
                                                          fontSize: 8.5,
                                                          fontWeight: FontWeight.w800,
                                                          color: Colors.white,
                                                          height: 1.2,
                                                        )
                                                      : GoogleFonts.plusJakartaSans(
                                                          fontSize: 9.5,
                                                          fontWeight: FontWeight.w800,
                                                          color: Colors.white,
                                                        ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.localizedSubtitle(isUrdu),
                                          style: isUrdu
                                              ? GoogleFonts.notoNastaliqUrdu(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                  color: const Color(0xFF2C3E2D),
                                                  height: 1.4,
                                                  shadows: [
                                                    Shadow(
                                                      color: Colors.white.withValues(alpha: 0.7),
                                                      blurRadius: 4,
                                                    ),
                                                  ],
                                                )
                                              : GoogleFonts.plusJakartaSans(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: const Color(0xFF2C3E2D),
                                                  shadows: [
                                                    Shadow(
                                                      color: Colors.white.withValues(alpha: 0.7),
                                                      blurRadius: 4,
                                                    ),
                                                  ],
                                                ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.contactValue,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: primaryColor,
                                            shadows: [
                                              Shadow(
                                                color: Colors.white.withValues(alpha: 0.7),
                                                blurRadius: 4,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Action button
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      elevation: 2,
                                      shadowColor: Colors.black.withValues(alpha: 0.2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    onPressed: () => _triggerContactAction(item),
                                    child: Text(
                                      item.isSms ? (isUrdu ? "میسج" : "SMS") : (isUrdu ? "کال" : "Call"),
                                      style: isUrdu
                                          ? GoogleFonts.notoNastaliqUrdu(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              height: 1.3,
                                            )
                                          : GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, int index, {bool isUrdu = false}) {
    final isSelected = _activeCategoryIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activeCategoryIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF2C3E2D)
              : Colors.white.withValues(alpha: 0.40),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF2C3E2D)
                : const Color(0xFF2C3E2D).withValues(alpha: 0.25),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF1E2D20),
                  height: 1.4,
                )
              : GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF1E2D20),
                ),
        ),
      ),
    );
  }
}
