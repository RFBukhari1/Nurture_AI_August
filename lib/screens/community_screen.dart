import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

/// Screen: Community ("community")
/// Recreates Reference Image 3 UI with 100% pixel precision:
/// - Top-left lowercase serif title: "community"
/// - Subtitle: "You're not alone here."
/// - Interactive filter chips: "all", "following", "saved".
/// - Top-right green hill with pink flowers & leaves vector artwork (community_top_vector.png).
/// - Bottom-left botanical leaves branch vector artwork (community_bottom_vector.png).
/// - Interactive community encouragement cards ("You've got this 💜...", "A reminder to be kind to yourself today 🌸").
/// - Interactive heart like counter buttons.
/// - Floating action button (+) to post new encouragement.
/// - Top-left back button navigating directly to Home Dashboard.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  // Filter chips state
  String _selectedFilter = "all";

  // Post 1 state
  int _post1Likes = 24;
  bool _post1Liked = false;

  // Post 2 state
  int _post2Likes = 18;
  bool _post2Liked = false;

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

  void _openCreatePostModal() {
    final controller = TextEditingController();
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
                "Share Encouragement 💜",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2C3E2D),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Send a gentle note of love to fellow mamas.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: const Color(0xFF6B726E),
                ),
              ),
              const SizedBox(height: 20),

              // Post Text Input
              TextField(
                controller: controller,
                maxLines: 4,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  color: const Color(0xFF2C3E2D),
                ),
                decoration: InputDecoration(
                  hintText: "Write your message of love & support...",
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF9E9E9E),
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Post Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: const Color(0xFF2C3E2D),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: Text(
                          "Your message was shared with the community! 🌸",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C3E2D),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    "Post to Community",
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
    const backgroundColor = Color(0xFFFAF6EE); // Warm soft off-white cream
    const textColor = Color(0xFF2C3E2D); // Deep forest olive green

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
              // LAYER 0: Top-Left Green & Pink Organic Watercolor Blob (Behind Top Text)
              Positioned(
                top: -45,
                left: -35,
                width: 420,
                height: 420,
                child: Opacity(
                  opacity: 0.32,
                  child: IgnorePointer(
                    child: Image.asset(
                      'assets/images/organic_blobs.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.topLeft,
                    ),
                  ),
                ),
              ),

              // LAYER 1: Right-Side Green Hill Vector Artwork (Bottom Touches Bottom of Screen)
              Positioned(
                top: 100,
                bottom: 0,
                right: -10,
                width: 290,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/community_top_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                  ),
                ),
              ),

              // LAYER 2: Bottom-Left Botanical Leaves Branch Vector Artwork
              Positioned(
                bottom: -10,
                left: -25,
                width: 170,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/community_bottom_vector.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomLeft,
                  ),
                ),
              ),

              // LAYER 3: Top Navigation Bar with Back Button
              Positioned(
                top: 45,
                left: 24,
                right: 24,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back Button to Home Dashboard
                    GestureDetector(
                      onTap: _navigateBackToHome,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: textColor,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // LAYER 4: Title & Subtitle
              Positioned(
                top: 100,
                left: 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title: "community"
                    Text(
                      "community",
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                        color: textColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Subtitle: "You're not alone here."
                    Text(
                      "You're not alone here.",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Filter Chips Bar (all, following, saved)
                    Row(
                      children: [
                        _buildFilterChip("all"),
                        const SizedBox(width: 20),
                        _buildFilterChip("following"),
                        const SizedBox(width: 20),
                        _buildFilterChip("saved"),
                      ],
                    ),
                  ],
                ),
              ),

              // LAYER 5: Community Post Card 1 ("You've got this 💜...")
              Positioned(
                top: 240,
                left: 24,
                width: 175,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDEAE8), // Soft pastel pink card color
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "You've got this 💜\nparenting is love,\nlearning and growth-\none day at a time.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Heart Like Counter Button
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _post1Liked = !_post1Liked;
                            _post1Likes += _post1Liked ? 1 : -1;
                          });
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.favorite_rounded,
                              color: const Color(0xFFDC6A73),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "$_post1Likes",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // LAYER 6: Community Post Card 2 ("A reminder to be kind to yourself today 🌸")
              Positioned(
                top: 440,
                left: 110,
                width: 170,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDEAE8), // Soft pastel pink card color
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "A reminder to be\nkind to yourself\ntoday 🌸",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Heart Like Counter Button for Card 2
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _post2Liked = !_post2Liked;
                            _post2Likes += _post2Liked ? 1 : -1;
                          });
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.favorite_rounded,
                              color: const Color(0xFFDC6A73),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "$_post2Likes",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // LAYER 7: Floating Action Button (+) to Add New Post
              Positioned(
                bottom: 36,
                right: 28,
                child: GestureDetector(
                  onTap: _openCreatePostModal,
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC6A73), // Soft coral pink button color matching image
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFDC6A73).withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 32,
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

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF859567) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF2C3E2D),
          ),
        ),
      ),
    );
  }
}
