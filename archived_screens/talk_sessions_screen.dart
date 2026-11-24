import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

/// Screen: Talk Sessions ("18. Talk Sessions")
/// Recreates Reference Image 18 UI with 100% precision:
/// - Exact typography, colors, scaling, and element placement.
/// - Top right leaf branch vector (assets/images/top_botanical_branch.png).
/// - Lowercase serif headline: "talk\nsessions"
/// - Subtitle: "Connect with\nour experts."
/// - 4 Interactive Category Buttons:
///   1. Anxiety Support
///   2. Postpartum Care
///   3. Sleep & Rest
///   4. Relationships
/// - Interactive detail sheet for booking and selecting expert counselors.
/// - Back button navigating directly to Home Dashboard screen.
class TalkSessionsScreen extends StatefulWidget {
  const TalkSessionsScreen({super.key});

  @override
  State<TalkSessionsScreen> createState() => _TalkSessionsScreenState();
}

class _TalkCategoryItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String description;
  final List<String> experts;
  final List<String> availableSlots;

  const _TalkCategoryItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.description,
    required this.experts,
    required this.availableSlots,
  });
}

class _TalkSessionsScreenState extends State<TalkSessionsScreen> {
  final List<_TalkCategoryItem> _categories = const [
    _TalkCategoryItem(
      id: 'anxiety_support',
      title: 'Anxiety Support',
      subtitle: 'Manage overwhelming thoughts & panic',
      icon: Icons.favorite_border_rounded,
      description:
          '1-on-1 private sessions with certified perinatal mental health specialists to guide you through anxiety, intrusive thoughts, and emotional balance.',
      experts: [
        'Dr. Elena Rostova (Perinatal Psychologist)',
        'Sarah Jenkins, LMFT (Maternal Wellness Coach)',
      ],
      availableSlots: ['Today 3:30 PM', 'Tomorrow 10:00 AM', 'Tomorrow 4:15 PM'],
    ),
    _TalkCategoryItem(
      id: 'postpartum_care',
      title: 'Postpartum Care',
      subtitle: 'Physical & emotional recovery support',
      icon: Icons.volunteer_activism_outlined,
      description:
          'Empathetic guidance for early postpartum recovery, hormonal shifts, identity transition, and postpartum mood adjustment.',
      experts: [
        'Maya Lin, MSW (Postpartum Doula & Therapist)',
        'Dr. Rachel Vance (OB/GYN & Behavioral Specialist)',
      ],
      availableSlots: ['Today 5:00 PM', 'Tomorrow 11:30 AM', 'Friday 2:00 PM'],
    ),
    _TalkCategoryItem(
      id: 'sleep_rest',
      title: 'Sleep & Rest',
      subtitle: 'Maternal fatigue & sleep hygiene',
      icon: Icons.bedtime_outlined,
      description:
          'Practical strategies to restore sleep quality, manage nighttime exhaustion, and build sustainable rest routines with a newborn.',
      experts: [
        'Dr. Aris Thorne (Sleep & Behavioral Medicine)',
        'Clara Bennett, RN (Infant & Maternal Sleep Specialist)',
      ],
      availableSlots: ['Tonight 8:00 PM', 'Tomorrow 1:00 PM', 'Friday 10:00 AM'],
    ),
    _TalkCategoryItem(
      id: 'relationships',
      title: 'Relationships',
      subtitle: 'Partner communication & family dynamics',
      icon: Icons.people_outline_rounded,
      description:
          'Navigate relationship shifts after childbirth, foster open partner communication, and set healthy boundaries with family.',
      experts: [
        'David & Nora Kellar (Couples & Family Therapists)',
        'Amara Brooks, LMFT (Relational Dynamics Coach)',
      ],
      availableSlots: ['Tomorrow 9:00 AM', 'Tomorrow 6:00 PM', 'Saturday 11:00 AM'],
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

  void _onOpenCategory(_TalkCategoryItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) => _TalkCategoryDetailSheet(item: item),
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
              // LAYER 0: Scaled Up Faint Organic Blob Vector behind top text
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

              // LAYER 1: Bottom Right Green-Pink Organic Blob Vector (Light Opacity)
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

              // LAYER 2: Botanical Leaf Vector Artwork at top right (Scaled Up)
              Positioned(
                top: -10,
                right: -30,
                width: 320,
                height: 340,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/top_botanical_branch.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topRight,
                  ),
                ),
              ),

              // LAYER 2: Foreground Content & Interactive Navigation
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

                      // Headline Typography: "talk\nsessions"
                      Text(
                        'talk\nsessions',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF233B27),
                          height: 1.05,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Subtitle Typography: "Connect with\nour experts."
                      Text(
                        'Connect with\nour experts.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C302E),
                          height: 1.25,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // List of 4 Interactive Category Buttons
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: _categories.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final category = _categories[index];
                            return _CategoryButtonTile(
                              item: category,
                              onTap: () => _onOpenCategory(category),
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

/// Interactive Pill Button Tile matching reference design
class _CategoryButtonTile extends StatefulWidget {
  final _TalkCategoryItem item;
  final VoidCallback onTap;

  const _CategoryButtonTile({
    required this.item,
    required this.onTap,
  });

  @override
  State<_CategoryButtonTile> createState() => _CategoryButtonTileState();
}

class _CategoryButtonTileState extends State<_CategoryButtonTile> {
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
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          decoration: BoxDecoration(
            color: _isPressed
                ? Colors.white
                : const Color(0x66FFFFFF), // Semi-transparent off-white
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(
              color: const Color(0x1F233B27),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isPressed ? 0.06 : 0.02),
                blurRadius: _isPressed ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.item.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2C302E),
                    letterSpacing: 0.1,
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

/// Bottom Sheet for Category Details & Expert Booking
class _TalkCategoryDetailSheet extends StatefulWidget {
  final _TalkCategoryItem item;

  const _TalkCategoryDetailSheet({required this.item});

  @override
  State<_TalkCategoryDetailSheet> createState() =>
      _TalkCategoryDetailSheetState();
}

class _TalkCategoryDetailSheetState extends State<_TalkCategoryDetailSheet> {
  int _selectedSlotIndex = 0;
  bool _isBooking = false;

  void _confirmBooking() {
    setState(() => _isBooking = true);

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${widget.item.title} session booked for ${widget.item.availableSlots[_selectedSlotIndex]}!',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF233B27),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.all(20),
          duration: const Duration(seconds: 4),
        ),
      );
    });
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
                    widget.item.icon,
                    color: const Color(0xFF233B27),
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.title,
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF233B27),
                        ),
                      ),
                      Text(
                        widget.item.subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: const Color(0xFF6B726E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Description
            Text(
              widget.item.description,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: const Color(0xFF4A554D),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),

            // Available Specialists
            Text(
              'Featured Specialists',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C302E),
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: widget.item.experts.map((expert) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFD87D82),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          expert,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            color: const Color(0xFF2C302E),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Slot Picker
            Text(
              'Select Next Slot',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C302E),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                widget.item.availableSlots.length,
                (index) {
                  final slot = widget.item.availableSlots[index];
                  final isSelected = _selectedSlotIndex == index;
                  return ChoiceChip(
                    label: Text(slot),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedSlotIndex = index);
                      }
                    },
                    selectedColor: const Color(0xFF233B27),
                    backgroundColor: Colors.white,
                    labelStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.white : const Color(0xFF2C302E),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF233B27)
                            : const Color(0x1F233B27),
                      ),
                    ),
                    showCheckmark: false,
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // Book Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isBooking ? null : _confirmBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF233B27),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: _isBooking
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        'Confirm 1-on-1 Session',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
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
