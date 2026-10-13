import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

// --- Models ---
class CommunityComment {
  final String id;
  final String userName;
  final String avatarEmoji;
  final String text;
  final String timeAgo;

  CommunityComment({
    required this.id,
    required this.userName,
    required this.avatarEmoji,
    required this.text,
    required this.timeAgo,
  });
}

class CommunityPost {
  final String id;
  final String userName;
  final String avatarEmoji;
  final String categoryTag;
  final String timeAgo;
  final String text;
  int supportCount;
  int congratsCount;
  int sameCount;
  bool isSupported;
  bool isCongratulated;
  bool isSame;
  final List<CommunityComment> comments;
  bool isCommentsExpanded;

  CommunityPost({
    required this.id,
    required this.userName,
    required this.avatarEmoji,
    required this.categoryTag,
    required this.timeAgo,
    required this.text,
    this.supportCount = 0,
    this.congratsCount = 0,
    this.sameCount = 0,
    this.isSupported = false,
    this.isCongratulated = false,
    this.isSame = false,
    List<CommunityComment>? comments,
    this.isCommentsExpanded = false,
  }) : this.comments = comments != null ? List<CommunityComment>.from(comments) : <CommunityComment>[];
}

class ExploreCategory {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const ExploreCategory({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  // Collapsible Our Values state
  bool _isValuesExpanded = false;

  // Text controllers for comments/replies
  final Map<String, TextEditingController> _commentControllers = {};

  TextEditingController _getCommentController(String postId) {
    return _commentControllers.putIfAbsent(postId, () => TextEditingController());
  }

  @override
  void dispose() {
    for (var controller in _commentControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // Custom Posts Data State
  final List<CommunityPost> _feedPosts = [
    CommunityPost(
      id: "1",
      userName: "DailyQuestion",
      avatarEmoji: "🌈",
      categoryTag: "In General",
      timeAgo: "23h",
      text: "How have your priorities changed in the last few years?",
      supportCount: 3,
      congratsCount: 1,
      sameCount: 5,
      comments: [
        CommunityComment(
          id: "c1",
          userName: "blooming_mama",
          avatarEmoji: "🌸",
          text: "I've started focusing more on my mental health since having a baby. Self-care is so important! ❤️",
          timeAgo: "10h ago",
        ),
        CommunityComment(
          id: "c2",
          userName: "jess_parenting",
          avatarEmoji: "🌻",
          text: "Career was #1 before, but now my little one is my absolute priority. Time flies so fast!",
          timeAgo: "6h ago",
        ),
      ],
    ),
    CommunityPost(
      id: "2",
      userName: "grumpyhoney",
      avatarEmoji: "🎭",
      categoryTag: "In Ask a Question",
      timeAgo: "3d",
      text: "do yall have any tips to quit vaping???",
      supportCount: 12,
      congratsCount: 0,
      sameCount: 8,
      comments: [
        CommunityComment(
          id: "c3",
          userName: "supportive_sis",
          avatarEmoji: "💪",
          text: "Try chewing sugar-free gum or using a stress ball when you get cravings. You've got this! 🙌",
          timeAgo: "2d ago",
        ),
      ],
    ),
    CommunityPost(
      id: "3",
      userName: "Cleo Clawscratch",
      avatarEmoji: "🐈‍⬛",
      categoryTag: "In General",
      timeAgo: "4d",
      text: "For people with ADHD and autism: Okay, so do you have problems understanding yourself? Do you ever wonder why you're different? Well, guess what, you're not alone! Let's build a safe space to share.",
      supportCount: 7,
      congratsCount: 4,
      sameCount: 2,
      comments: [],
    ),
  ];

  // Explore Categories list
  final List<ExploreCategory> _exploreCategories = const [
    ExploreCategory(
      title: "General",
      subtitle: "What's up?",
      icon: Icons.chat_bubble_outline_rounded,
      color: Color(0xFFF3C471), // Warm amber yellow
    ),
    ExploreCategory(
      title: "Ask a Question",
      subtitle: "Get & give advice",
      icon: Icons.help_outline_rounded,
      color: Color(0xFF9E77C2), // Pastel violet
    ),
    ExploreCategory(
      title: "Words of Affirmation",
      subtitle: "Positive words to uplift",
      icon: Icons.notifications_none_rounded,
      color: Color(0xFFDC6A73), // Coral pink
    ),
    ExploreCategory(
      title: "Space to Vent",
      subtitle: "Get it out of your head",
      icon: Icons.air_rounded,
      color: Color(0xFF839274), // Sage olive
    ),
    ExploreCategory(
      title: "Motivational Quotes",
      subtitle: "Words to inspire",
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFF5CA39D), // Soft teal
    ),
    ExploreCategory(
      title: "Gratitude",
      subtitle: "What do you appreciate?",
      icon: Icons.favorite_border_rounded,
      color: Color(0xFFEE8F95), // Blush rose
    ),
    ExploreCategory(
      title: "Struggling Lately",
      subtitle: "We've been there.",
      icon: Icons.cloud_queue_rounded,
      color: Color(0xFFD3626D), // Deep coral
    ),
    ExploreCategory(
      title: "Combatting Loneliness",
      subtitle: "You are not alone.",
      icon: Icons.radar_rounded,
      color: Color(0xFF5D8EA2), // Muted slate blue
    ),
  ];

  // User tab selection in "Me" page: 'posts' or 'replies'
  String _myActivityTab = 'posts';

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

  void _openCreatePostModal() {
    final textController = TextEditingController();
    String selectedTag = "General";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                    "create a post 🌸",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Tag dropdown selection
                  Text(
                    "Select Category",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF5A665E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFEEE8DF)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedTag,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF2C3E2D)),
                        items: _exploreCategories.map((cat) {
                          return DropdownMenuItem<String>(
                            value: cat.title,
                            child: Text(
                              cat.title,
                              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF2C3E2D)),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              selectedTag = val;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Post Input
                  TextField(
                    controller: textController,
                    maxLines: 4,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      color: const Color(0xFF2C3E2D),
                    ),
                    decoration: InputDecoration(
                      hintText: "What's on your mind today, mama?",
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF9E9E9E),
                        fontSize: 14,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: Color(0xFFEEE8DF)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: Color(0xFF849467), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Post Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        if (textController.text.trim().isEmpty) return;
                        Navigator.pop(context);

                        // Dynamically insert post in local feed state
                        setState(() {
                          _feedPosts.insert(
                            0,
                            CommunityPost(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              userName: "you",
                              avatarEmoji: "✨",
                              categoryTag: "In $selectedTag",
                              timeAgo: "just now",
                              text: textController.text.trim(),
                            ),
                          );
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFF2C3E2D),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            content: Text(
                              "Your post has been shared! 🌸",
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE07A7F), // Nurture pink/coral color
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        "Share to Feed",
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE);
    const textColor = Color(0xFF233B27); // Deep forest olive green

    return DefaultTabController(
      length: 3,
      child: Scaffold(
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
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 25,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                // LAYER 1: Custom Soft Watercolor Botanical & Blush-Sage Wash Canvas (Sample 2)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Image.network(
                      'assets/assets/images/user_input_vector_bg.jpg?v=sample2_v2',
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/images/user_input_vector_bg.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                  ),
                ),

                // --- Layout Content ---
                SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Navigation Bar Header
                      _buildHeaderNavigation(textColor),

                      // Lowercase serif title & description
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "community",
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
                              "Supporting each other",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF3A433C),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Tab selectors with subtle Style 2 cream veil
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            stops: const [0.0, 0.70, 1.0],
                            colors: [
                              const Color(0xFFF0E3CC).withValues(alpha: 0.82),
                              const Color(0xFFFAF3E6).withValues(alpha: 0.68),
                              const Color(0xFFFAF6EE).withValues(alpha: 0.35),
                            ],
                          ),
                        ),
                        child: TabBar(
                          dividerColor: Colors.transparent,
                          indicatorColor: const Color(0xFF233B27),
                          indicatorWeight: 2.5,
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelColor: textColor,
                          unselectedLabelColor: const Color(0xFF3A433C),
                          labelStyle: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                          unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.5,
                          ),
                          tabs: const [
                            Tab(text: "Feed"),
                            Tab(text: "Explore"),
                            Tab(text: "Me"),
                          ],
                        ),
                      ),

                      // Tab Views
                      Expanded(
                        child: TabBarView(
                          physics: const BouncingScrollPhysics(),
                          children: [
                            _buildFeedTabContent(),
                            _buildExploreTabContent(),
                            _buildMeTabContent(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Floating Action Button
                Positioned(
                  bottom: 24,
                  right: 20,
                  child: FloatingActionButton(
                    onPressed: _openCreatePostModal,
                    backgroundColor: const Color(0xFFE07A7F), // Nurture Coral Pink
                    elevation: 6,
                    shape: const CircleBorder(),
                    child: const Icon(
                      Icons.create_rounded, // Feather/write replacement icon
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Header Navigation & Statistics Pill Widgets ---
  Widget _buildHeaderNavigation(Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Button
          GestureDetector(
            onTap: _navigateBackToHome,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF0E3CC).withValues(alpha: 0.85),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Color(0xFF233B27),
                size: 16,
              ),
            ),
          ),

          // Streak statistics row
          Row(
            children: [
              _buildStatBadge("🔥", "0"),
              const SizedBox(width: 6),
              _buildStatBadge("⚡", "0"),
              const SizedBox(width: 6),
              _buildStatBadge("💎", "0/9"),
              const SizedBox(width: 10),
              // Upgrade Button
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Upgrade premium features coming soon! 🌸", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                      backgroundColor: const Color(0xFF2C3E2D),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE07A7F),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE07A7F).withValues(alpha: 0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    "UPGRADE",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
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

  Widget _buildStatBadge(String emoji, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E3CC).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12.5)),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF233B27),
            ),
          ),
        ],
      ),
    );
  }

  // --- 1. Feed Tab View (Single Scrollable Style 2 Container) ---
  Widget _buildFeedTabContent() {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 14.0, bottom: 24.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            stops: const [0.0, 0.65, 1.0],
            colors: [
              const Color(0xFFF0E3CC).withValues(alpha: 0.94),
              const Color(0xFFFAF3E6).withValues(alpha: 0.82),
              const Color(0xFFFAF6EE).withValues(alpha: 0.28),
            ],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withValues(alpha: 0.75), width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 6.0, bottom: 72.0),
          itemCount: _feedPosts.length + 2, // Collapsible values + mind row + all posts
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildValuesSection(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Divider(height: 1, thickness: 1, color: const Color(0xFF849467).withValues(alpha: 0.22)),
                  ),
                ],
              );
            } else if (index == 1) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildWhatsOnYourMindCard(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Divider(height: 1, thickness: 1, color: const Color(0xFF849467).withValues(alpha: 0.22)),
                  ),
                ],
              );
            } else {
              final postIndex = index - 2;
              final post = _feedPosts[postIndex];
              final isLast = postIndex == _feedPosts.length - 1;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildPostCard(post),
                  if (!isLast)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Divider(height: 12, thickness: 1.2, color: const Color(0xFF849467).withValues(alpha: 0.25)),
                    ),
                ],
              );
            }
          },
        ),
      ),
    );
  }

  // Collapsible Our Values row inside unified container
  Widget _buildValuesSection() {
    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _isValuesExpanded = !_isValuesExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const Text("❤️", style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text(
                  "Our Values",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF233B27),
                  ),
                ),
                const Spacer(),
                AnimatedRotation(
                  turns: _isValuesExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF3A433C),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isValuesExpanded) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Divider(height: 1, color: const Color(0xFF849467).withValues(alpha: 0.18)),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildValuePoint("🤝 Respect", "Treat all mothers with kindness, dignity, and warmth. We are a judgement-free zone."),
                const SizedBox(height: 8),
                _buildValuePoint("🔒 Safety", "We protect confidentiality. Please preserve user privacy at all times."),
                const SizedBox(height: 8),
                _buildValuePoint("🌸 Support", "Lift up one another. Offer soft congrats, same feelings, or general comfort."),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildValuePoint(String title, String desc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF233B27),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          desc,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            color: const Color(0xFF3A433C),
            height: 1.35,
          ),
        ),
      ],
    );
  }

  Widget _buildWhatsOnYourMindCard() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openCreatePostModal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.68),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text("🐱", style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "What's on your mind?",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF5A665E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard(CommunityPost post) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Post Header
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 6),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.68),
                  shape: BoxShape.circle,
                ),
                child: Center(child: Text(post.avatarEmoji, style: const TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 12),
              // Name & Tag
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.userName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF233B27),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      post.categoryTag,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF5D6E46),
                      ),
                    ),
                  ],
                ),
              ),
              // Time & Actions
              Text(
                post.timeAgo,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF4A554D),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                icon: const Icon(Icons.share_outlined, color: Color(0xFF3A433C), size: 18),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Link copied to clipboard! 🌸", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                      backgroundColor: const Color(0xFF2C3E2D),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // Post Content
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
          child: Text(
            post.text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF233B27),
              height: 1.45,
            ),
          ),
        ),

        const SizedBox(height: 4),

        // Reaction Actions Row (Support, Congrats, Same)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: _buildReactionButton(
                  icon: "🙌",
                  label: "support",
                  count: post.supportCount,
                  isActive: post.isSupported,
                  onTap: () {
                    setState(() {
                      post.isSupported = !post.isSupported;
                      post.supportCount += post.isSupported ? 1 : -1;
                    });
                  },
                ),
              ),
              Expanded(
                child: _buildReactionButton(
                  icon: "🎉",
                  label: "congrats",
                  count: post.congratsCount,
                  isActive: post.isCongratulated,
                  onTap: () {
                    setState(() {
                      post.isCongratulated = !post.isCongratulated;
                      post.congratsCount += post.isCongratulated ? 1 : -1;
                    });
                  },
                ),
              ),
              Expanded(
                child: _buildReactionButton(
                  icon: "❤️",
                  label: "same!",
                  count: post.sameCount,
                  isActive: post.isSame,
                  onTap: () {
                    setState(() {
                      post.isSame = !post.isSame;
                      post.sameCount += post.isSame ? 1 : -1;
                    });
                  },
                ),
              ),
              Expanded(
                child: _buildReactionButton(
                  icon: "💬",
                  label: post.comments.length == 1 ? "reply" : "replies",
                  count: post.comments.length,
                  isActive: post.isCommentsExpanded,
                  onTap: () {
                    setState(() {
                      post.isCommentsExpanded = !post.isCommentsExpanded;
                    });
                  },
                ),
              ),
            ],
          ),
        ),

        // Collapsible Comment/Reply Section
        if (post.isCommentsExpanded) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Divider(height: 1, color: const Color(0xFF849467).withValues(alpha: 0.18)),
          ),

          // Comment list
          if (post.comments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: Text(
                  "Be the first to reply! 🌸",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: const Color(0xFF3A433C),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 4.0),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: post.comments.length,
                itemBuilder: (context, commentIndex) {
                  final comment = post.comments[commentIndex];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.68),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(comment.avatarEmoji, style: const TextStyle(fontSize: 14)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    comment.userName,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF233B27),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    comment.timeAgo,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.5,
                                      color: const Color(0xFF4A554D),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                comment.text,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: const Color(0xFF233B27),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          // Comment Input row
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 12.0, top: 4.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _getCommentController(post.id),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFF233B27),
                    ),
                    decoration: InputDecoration(
                      hintText: "Write a reply...",
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF5A665E),
                        fontSize: 12.5,
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.65),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFF849467), width: 1.0),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE07A7F),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      final controller = _getCommentController(post.id);
                      final commentText = controller.text.trim();
                      if (commentText.isEmpty) return;

                      setState(() {
                        post.comments.add(
                          CommunityComment(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            userName: "you",
                            avatarEmoji: "🐱",
                            text: commentText,
                            timeAgo: "just now",
                          ),
                        );
                        controller.clear();
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: const Color(0xFF2C3E2D),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          duration: const Duration(seconds: 1),
                          content: Text(
                            "Reply posted! 🌸",
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReactionButton({
    required String icon,
    required String label,
    required int count,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF233B27),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              "$count $label",
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                color: isActive ? const Color(0xFFDC6A73) : const Color(0xFF3A433C),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Explore Tab View (Single Scrollable Style 2 Container) ---
  Widget _buildExploreTabContent() {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 14.0, bottom: 24.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            stops: const [0.0, 0.65, 1.0],
            colors: [
              const Color(0xFFF0E3CC).withValues(alpha: 0.94),
              const Color(0xFFFAF3E6).withValues(alpha: 0.82),
              const Color(0xFFFAF6EE).withValues(alpha: 0.28),
            ],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withValues(alpha: 0.75), width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListView.separated(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 8.0, bottom: 72.0),
          itemCount: _exploreCategories.length,
          separatorBuilder: (context, index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Divider(height: 1, thickness: 1, color: const Color(0xFF849467).withValues(alpha: 0.22)),
          ),
          itemBuilder: (context, index) {
            final category = _exploreCategories[index];
            return _buildExploreCategoryCard(category);
          },
        ),
      ),
    );
  }

  Widget _buildExploreCategoryCard(ExploreCategory category) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: category.color.withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(category.icon, color: category.color, size: 22),
        ),
      ),
      title: Text(
        category.title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14.5,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF233B27),
        ),
      ),
      subtitle: Text(
        category.subtitle,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF3A433C),
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF5A665E), size: 14),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Filtering feed for ${category.title}... 🌸", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFF2C3E2D),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1),
          ),
        );
      },
    );
  }

  // --- 3. Me Tab View (Single Scrollable Style 2 Container) ---
  Widget _buildMeTabContent() {
    final myPosts = _feedPosts.where((p) => p.userName == "you").toList();
    
    int myRepliesCount = 0;
    final List<MapEntry<CommunityComment, CommunityPost>> myReplies = [];
    for (var post in _feedPosts) {
      for (var comment in post.comments) {
        if (comment.userName == "you") {
          myRepliesCount++;
          myReplies.add(MapEntry(comment, post));
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 14.0, bottom: 24.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            stops: const [0.0, 0.65, 1.0],
            colors: [
              const Color(0xFFF0E3CC).withValues(alpha: 0.94),
              const Color(0xFFFAF3E6).withValues(alpha: 0.82),
              const Color(0xFFFAF6EE).withValues(alpha: 0.28),
            ],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withValues(alpha: 0.75), width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 18.0, bottom: 80.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Me Activity Details inside unified container
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "YOUR COMMUNITY ACTIVITY",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF5D6E46),
                        letterSpacing: 0.6,
                      ),
                    ),
                    Divider(height: 18, color: const Color(0xFF849467).withValues(alpha: 0.22)),
                    Text(
                      "You've made ${myPosts.length} posts and $myRepliesCount replies. Keep it up! 🌸",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF233B27),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "We're glad you're here!",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: const Color(0xFF3A433C),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Custom selector switch (My Posts / My Replies)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _buildMeToggleItem('posts', "My Posts")),
                      Expanded(child: _buildMeToggleItem('replies', "My Replies")),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Divider(height: 1, color: const Color(0xFF849467).withValues(alpha: 0.22)),
              ),
              const SizedBox(height: 16),

              // Content or Empty state list
              if (_myActivityTab == 'posts') ...[
                if (myPosts.isEmpty) ...[
                  const SizedBox(height: 12),
                  const Text("🌸", style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text(
                    "No posts, yet!",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF233B27),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      "Tap the edit button below to share your first message.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF3A433C),
                      ),
                    ),
                  ),
                ] else ...[
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: myPosts.length,
                    separatorBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Divider(height: 12, thickness: 1.2, color: const Color(0xFF849467).withValues(alpha: 0.25)),
                    ),
                    itemBuilder: (context, index) {
                      return _buildPostCard(myPosts[index]);
                    },
                  ),
                ],
              ] else ...[
                if (myReplies.isEmpty) ...[
                  const SizedBox(height: 12),
                  const Text("🌸", style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text(
                    "No replies, yet!",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF233B27),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      "Replied messages will show up here.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF3A433C),
                      ),
                    ),
                  ),
                ] else ...[
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: myReplies.length,
                    separatorBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Divider(height: 12, thickness: 1.2, color: const Color(0xFF849467).withValues(alpha: 0.25)),
                    ),
                    itemBuilder: (context, index) {
                      final replyEntry = myReplies[index];
                      final comment = replyEntry.key;
                      final post = replyEntry.value;
                      return _buildUserReplyCard(comment, post);
                    },
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserReplyCard(CommunityComment comment, CommunityPost post) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.68),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(comment.avatarEmoji, style: const TextStyle(fontSize: 14)),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "You commented",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF233B27),
                ),
              ),
              const Spacer(),
              Text(
                comment.timeAgo,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: const Color(0xFF4A554D),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            comment.text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              color: const Color(0xFF233B27),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.70)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "On ${post.userName}'s post:",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF5D6E46),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  post.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: const Color(0xFF3A433C),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeToggleItem(String value, String label) {
    final isActive = _myActivityTab == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _myActivityTab = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFFAF6EE).withValues(alpha: 0.92) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isActive
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 1))]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isActive ? const Color(0xFF233B27) : const Color(0xFF4A554D),
            ),
          ),
        ),
      ),
    );
  }
}
