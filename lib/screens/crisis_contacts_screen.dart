import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import '../models/personal_contact.dart';
import '../services/contact_service.dart';

// --- Models ---
class CrisisContact {
  final String title;
  final String description;
  final String contactValue;
  final String category; // "Mental Health", "Maternal", "Hotline"
  final bool isSMS;

  const CrisisContact({
    required this.title,
    required this.description,
    required this.contactValue,
    required this.category,
    this.isSMS = false,
  });
}



class CrisisContactsScreen extends StatefulWidget {
  const CrisisContactsScreen({super.key});

  @override
  State<CrisisContactsScreen> createState() => _CrisisContactsScreenState();
}

class _CrisisContactsScreenState extends State<CrisisContactsScreen> {
  String _selectedCategory = "All";

  // Pre-populated national & maternal hotlines
  final List<CrisisContact> _crisisContacts = const [
    CrisisContact(
      title: "988 Suicide & Crisis Lifeline",
      description: "Free, confidential, 24/7 support for anyone in suicidal crisis or emotional distress. Call or text.",
      contactValue: "988",
      category: "Mental Health",
    ),
    CrisisContact(
      title: "Maternal Mental Health Hotline",
      description: "Immediate, free, 24/7 confidential support for pregnant and postpartum moms. Call or text.",
      contactValue: "1-833-852-6262",
      category: "Maternal",
    ),
    CrisisContact(
      title: "Crisis Text Line",
      description: "Text HOME to 741741 to connect with a crisis counselor 24/7.",
      contactValue: "741741",
      category: "Mental Health",
      isSMS: true,
    ),
    CrisisContact(
      title: "Postpartum Support International",
      description: "Perinatal mental health helpline offering resources and local support. Call or text.",
      contactValue: "1-800-944-4773",
      category: "Maternal",
    ),
    CrisisContact(
      title: "National Domestic Violence Hotline",
      description: "24/7 access to resources and support for safety and relationship help. Call or text START.",
      contactValue: "1-800-799-7233",
      category: "Hotline",
    ),
    CrisisContact(
      title: "Substance Abuse & Mental Health (SAMHSA)",
      description: "Free, confidential national helpline for treatment referral and info, 24/7.",
      contactValue: "1-800-662-4357",
      category: "Mental Health",
    ),
  ];

  final ContactService _contactService = ContactService();

  void _navigateBackToHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const HomeDashboardScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 200),
        ),
      );
    }
  }

  // Simulator dialog for Call/SMS action
  void _simulateContactAction(CrisisContact contact) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFEEE8DF)),
          ),
          title: Row(
            children: [
              Text(
                contact.isSMS ? "Send Text 💬" : "Initiate Call 📞",
                style: GoogleFonts.cormorantGaramond(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: const Color(0xFF2C3E2D),
                ),
              ),
            ],
          ),
          content: Text(
            contact.isSMS
                ? "Simulating text conversation with ${contact.title} (${contact.contactValue}). You can send SMS to this number."
                : "Simulating call to ${contact.title} at ${contact.contactValue}. The system dialer will open.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: const Color(0xFF5A665E),
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Close",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFE07A7F),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _simulatePersonalCall(PersonalContact contact) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFEEE8DF)),
          ),
          title: Text(
            "Call safety contact 📞",
            style: GoogleFonts.cormorantGaramond(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: const Color(0xFF2C3E2D),
            ),
          ),
          content: Text(
            "Calling ${contact.name} (${contact.relationship}) at ${contact.phoneNumber}...",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14.5,
              color: const Color(0xFF5A665E),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Close",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFE07A7F),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Add contact bottom sheet dialog
  void _openAddContactModal() {
    final nameController = TextEditingController();
    final relationController = TextEditingController();
    final phoneController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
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
              const SizedBox(height: 20),
              Text(
                "add safety contact 🌸",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2C3E2D),
                ),
              ),
              const SizedBox(height: 16),
              
              // Name input
              Text(
                "Full Name",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF5A665E),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: nameController,
                style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF2C3E2D)),
                decoration: InputDecoration(
                  hintText: "e.g. John Doe",
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF849467), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Relationship input
              Text(
                "Relationship",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF5A665E),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: relationController,
                style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF2C3E2D)),
                decoration: InputDecoration(
                  hintText: "e.g. Partner, Doctor, Therapist",
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF849467), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Phone Number input
              Text(
                "Phone Number",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF5A665E),
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF2C3E2D)),
                decoration: InputDecoration(
                  hintText: "e.g. +1 555-0199",
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF849467), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final relation = relationController.text.trim();
                    final phone = phoneController.text.trim();
                    if (name.isEmpty || relation.isEmpty || phone.isEmpty) return;

                    final newContact = PersonalContact(
                      name: name,
                      relationship: relation,
                      phoneNumber: phone,
                      createdAt: DateTime.now(),
                    );

                    try {
                      await _contactService.addContact(newContact);
                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFF2C3E2D),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            content: Text(
                              "$name added to your Safety Net! 🌸",
                              style: GoogleFonts.plusJakartaSans(color: Colors.white),
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to save: ${e.toString()}')),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE07A7F),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    "Add to Safety Net",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE); // Warm soft cream
    const textColor = Color(0xFF2C3E2D); // Deep forest green

    // Filter contacts based on chosen category
    final filteredContacts = _selectedCategory == "All"
        ? _crisisContacts
        : _crisisContacts.where((c) => c.category == _selectedCategory).toList();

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
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // --- Background Blobs & Vectors ---
              Positioned(
                top: -45,
                left: -35,
                width: 420,
                height: 420,
                child: Opacity(
                  opacity: 0.25,
                  child: IgnorePointer(
                    child: Image.asset(
                      'assets/images/organic_blobs.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.topLeft,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 100,
                right: -10,
                width: 250,
                child: Opacity(
                  opacity: 0.8,
                  child: IgnorePointer(
                    child: Image.asset(
                      'assets/images/community_top_vector.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.topRight,
                    ),
                  ),
                ),
              ),

              // --- Layout Content ---
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header navigation bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                      child: GestureDetector(
                        onTap: _navigateBackToHome,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: textColor,
                            size: 16,
                          ),
                        ),
                      ),
                    ),

                    // Page title
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "crisis support",
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                              color: textColor,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "You are not alone. Please reach out.",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF5A665E),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Main Scrollable List
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 40),
                        children: [
                          // Breathing Space grounding tool
                          const GroundingBreather(),
                          const SizedBox(height: 20),

                          // Personal Safety Net Section
                          _buildSafetyNetSection(),
                          const SizedBox(height: 20),

                          // Help Hotlines title
                          Row(
                            children: [
                              const Text("📞", style: TextStyle(fontSize: 16)),
                              const SizedBox(width: 8),
                              Text(
                                "Immediate Help Hotlines",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Filter chips
                          _buildFilterChips(),
                          const SizedBox(height: 14),

                          // Hotlines list
                          ...filteredContacts.map((contact) => _buildContactCard(contact)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Personal contacts section
  Widget _buildSafetyNetSection() {
    const greenBorderColor = Color(0xFFEEE8DF);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: greenBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
                  const Text("🤝", style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Text(
                    "My Safety Net",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _openAddContactModal,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF849467).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add, size: 14, color: Color(0xFF849467)),
                      const SizedBox(width: 2),
                      Text(
                        "Add",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF849467),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: Color(0xFFEEE8DF)),
          StreamBuilder<List<PersonalContact>>(
            stream: _contactService.getContactsStream(),
            builder: (context, snapshot) {
              final _personalContacts = snapshot.data ?? [];
              if (_personalContacts.isEmpty) {
                return Text(
              "Your safety net is empty. Add key contacts (partner, doctor, therapist) to have them one tap away during crisis. 🌸",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: const Color(0xFF7A827D),
                height: 1.4,
              ),
              );
              } else {
                return ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: _personalContacts.map((contact) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF6EE),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFEEE8DF)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    contact.name,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF2C3E2D),
                                    ),
                                  ),
                                  Text(
                                    contact.relationship,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF849467),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Call action
                            IconButton(
                              icon: const Icon(Icons.phone_in_talk_rounded, color: Color(0xFFE07A7F), size: 18),
                              onPressed: () => _simulatePersonalCall(contact),
                            ),
                            // Delete action
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFF9E9E9E), size: 18),
                              onPressed: () async {
                                if (contact.id != null) {
                                  try {
                                    await _contactService.deleteContact(contact.id!);
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Failed to delete: ${e.toString()}')),
                                      );
                                    }
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
            );
              }
            },
          ),
        ],
      ),
    );
  }

  // Filter Chips row
  Widget _buildFilterChips() {
    final categories = ["All", "Maternal", "Mental Health", "Hotline"];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(
                cat,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : const Color(0xFF5A665E),
                ),
              ),
              selected: isSelected,
              onSelected: (val) {
                if (val) {
                  setState(() {
                    _selectedCategory = cat;
                  });
                }
              },
              selectedColor: const Color(0xFF849467),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected ? const Color(0xFF849467) : const Color(0xFFEEE8DF),
                ),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  // Standard Contact Card
  Widget _buildContactCard(CrisisContact contact) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEEE8DF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF849467).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  contact.category.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF849467),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (contact.isSMS) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE07A7F).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "SMS SUPPORT",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFE07A7F),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            contact.title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2C3E2D),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            contact.description,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: const Color(0xFF6B726E),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () => _simulateContactAction(contact),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2C3E2D),
                      side: const BorderSide(color: Color(0xFFEEE8DF)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          contact.isSMS ? Icons.chat_bubble_outline_rounded : Icons.phone_in_talk_rounded,
                          size: 14,
                          color: const Color(0xFF5A665E),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          contact.isSMS ? "Text ${contact.contactValue}" : "Call ${contact.contactValue}",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2C3E2D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Grounding/Breathing Space Tool ---
class GroundingBreather extends StatefulWidget {
  const GroundingBreather({super.key});

  @override
  State<GroundingBreather> createState() => _GroundingBreatherState();
}

class _GroundingBreatherState extends State<GroundingBreather> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  String _breathLabel = "Need to center yourself? Tap to breathe.";
  Timer? _timer;
  int _breathCycle = 0; // 0: inhale, 1: hold, 2: exhale
  bool _isBreathing = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.4).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  void _startBreathing() {
    if (_isBreathing) {
      _stopBreathing();
      return;
    }

    _isBreathing = true;
    _breathCycle = 0;
    _breathLabel = "Breathe in... 🌸";
    _animationController.forward();

    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      setState(() {
        _breathCycle = (_breathCycle + 1) % 3;
        if (_breathCycle == 0) {
          _breathLabel = "Breathe in... 🌸";
          _animationController.forward();
        } else if (_breathCycle == 1) {
          _breathLabel = "Hold... ✨";
        } else {
          _breathLabel = "Breathe out... 🍃";
          _animationController.reverse();
        }
      });
    });
    setState(() {});
  }

  void _stopBreathing() {
    _timer?.cancel();
    _timer = null;
    _isBreathing = false;
    _animationController.reset();
    setState(() {
      _breathLabel = "Need to center yourself? Tap to breathe.";
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5EE), // Soft green tint background
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEEE8DF)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text("🌸", style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(
                "Grounding Breath Tool",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2C3E2D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                // Animated Breathing Circle
                AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE07A7F).withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE07A7F).withValues(alpha: 0.5), width: 1.5),
                        ),
                        child: Center(
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE07A7F),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  _breathLabel,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2C3E2D),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ElevatedButton(
                    onPressed: _startBreathing,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isBreathing ? const Color(0xFF7A827D) : const Color(0xFF849467),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      _isBreathing ? "Pause" : "Start",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
