import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/community_post.dart'; // also exports community_comment.dart and community_reply.dart
import '../services/community_moderation_service.dart';
import '../services/community_service.dart';
import 'crisis_contacts_screen.dart';
import 'home_dashboard_screen.dart';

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

  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    CommunityService.instance.init();
  }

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

  void _showModerationWarningDialog(ModerationResult result) {
    showDialog(
      context: context,
      builder: (ctx) {
        String title = "Community Guidelines";
        String icon = "🛡️ ";
        if (result.isCrisisRelated) {
          title = "We are here for you 🕊️";
          icon = "❤️ ";
        } else if (result.violationType == ModerationViolationType.identifyingPii) {
          title = "Privacy Protection 🔒";
          icon = "🛡️ ";
<<<<<<< HEAD
        } else if (result.decision == ModerationDecision.needsReview) {
          title = "Needs More Context 💬";
          icon = "💬 ";
        } else if (result.decision == ModerationDecision.harmfulEncouragement ||
            result.decision == ModerationDecision.targetedThreat) {
          title = "Safety & Support 🛡️";
          icon = "🛡️ ";
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        }

        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 22)),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: const Color(0xFF2C3E2D),
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
<<<<<<< HEAD
                result.reason ?? "Your message could not be published.",
=======
                result.reason ?? "Your post could not be published.",
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: const Color(0xFF2C3E2D),
                  height: 1.4,
                ),
              ),
<<<<<<< HEAD
              if (result.flaggedWords.isNotEmpty &&
                  result.violationType == ModerationViolationType.identifyingPii) ...[
=======
              if (result.flaggedWords.isNotEmpty) ...[
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC6A73).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDC6A73).withValues(alpha: 0.35)),
                  ),
                  child: Text(
<<<<<<< HEAD
                    "Detected personal details: ${result.flaggedWords.join(', ')}",
=======
                    result.violationType == ModerationViolationType.identifyingPii
                        ? "Detected personal details: ${result.flaggedWords.join(', ')}"
                        : "Flagged terms: ${result.flaggedWords.join(', ')}",
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF9E264E),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                result.isCrisisRelated
                    ? "If you or your baby are in danger or feeling overwhelmed, please know you are never alone. Professional, confidential support is available 24/7."
                    : (result.violationType == ModerationViolationType.identifyingPii
                        ? "To maintain absolute safety from social stigma and protect your confidentiality, The Village never displays phone numbers, emails, or personal identifiers."
<<<<<<< HEAD
                        : (result.decision == ModerationDecision.needsReview
                            ? "Please review your message or request moderation if you feel this was flagged in error."
                            : "The Village is an emotionally supportive space for all mothers. We encourage open discussions of difficult feelings while keeping everyone safe.")),
=======
                        : "The Village is an emotionally safe space for all mothers. Please rephrase your thoughts to adhere to our supportive community guidelines."),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: const Color(0xFF5A665E),
                  height: 1.35,
                ),
              ),
            ],
          ),
          actions: [
            if (result.isCrisisRelated)
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CrisisContactsScreen()),
                  );
                },
                child: Text(
                  "Crisis Helpline",
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFFDC6A73),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC6A73),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                "Edit Post",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showReportDialog(CommunityPost post) {
    final messenger = ScaffoldMessenger.of(context);
<<<<<<< HEAD
    String selectedReason = "Encouragement of self-harm or suicide";
    final reasons = [
      "Encouragement of self-harm or suicide",
      "Threats or violence",
      "Harassment or bullying",
      "Hate speech or discrimination",
      "Sharing personal contact details (PII)",
      "Harmful or unsafe medical advice",
      "Other harmful behavior",
=======
    String selectedReason = "Harassment or disrespect";
    final reasons = [
      "Harassment or disrespect",
      "Harmful or unsafe medical advice",
      "Inappropriate or abusive language",
      "Self-harm or crisis concern",
      "Spam or unwanted advertising",
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    ];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFAF6EE),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  const Text("🚩 ", style: TextStyle(fontSize: 20)),
                  Expanded(
                    child: Text(
                      "Report Post",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Help us protect The Village. Why are you reporting this post?",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFF5A665E),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...reasons.map((reason) {
                    final isSelected = selectedReason == reason;
                    return InkWell(
                      onTap: () {
                        setDialogState(() => selectedReason = reason);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: isSelected
                                  ? const Color(0xFFDC6A73)
                                  : const Color(0xFF9EACA1),
                              size: 19,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                reason,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight:
                                      isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: const Color(0xFF2C3E2D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    "Cancel",
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF5A665E),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC6A73),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
<<<<<<< HEAD
                    await CommunityService.instance.reportContent(
                      targetType: 'post',
                      targetId: post.id,
=======
                    await CommunityService.instance.reportPost(
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                      postId: post.id,
                      reason: selectedReason,
                    );
                    if (mounted) {
                      setState(() {});
                    }
                    messenger.showSnackBar(
                      SnackBar(
<<<<<<< HEAD
                        width: 340,
                        backgroundColor: const Color(0xFF2C3E2D),
=======
        width: 340,
        backgroundColor: const Color(0xFF2C3E2D),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: Text(
                          "Post reported and hidden from your feed. Thank you for protecting our village 🌸",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                  child: Text(
                    "Submit Report",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

<<<<<<< HEAD
  void _showReportCommentDialog(CommunityPost post, CommunityComment comment) {
    final messenger = ScaffoldMessenger.of(context);
    String selectedReason = "Encouragement of self-harm or suicide";
    final reasons = [
      "Encouragement of self-harm or suicide",
      "Threats or violence",
      "Harassment or bullying",
      "Hate speech or discrimination",
      "Sharing personal contact details (PII)",
      "Harmful or unsafe medical advice",
      "Other harmful behavior",
    ];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFAF6EE),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  const Text("🚩 ", style: TextStyle(fontSize: 20)),
                  Expanded(
                    child: Text(
                      "Report Comment",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Help us protect The Village. Why are you reporting this comment?",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFF5A665E),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...reasons.map((reason) {
                    final isSelected = selectedReason == reason;
                    return InkWell(
                      onTap: () {
                        setDialogState(() => selectedReason = reason);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: isSelected
                                  ? const Color(0xFFDC6A73)
                                  : const Color(0xFF9EACA1),
                              size: 19,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                reason,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight:
                                      isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: const Color(0xFF2C3E2D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    "Cancel",
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF5A665E),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC6A73),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await CommunityService.instance.reportContent(
                      targetType: 'comment',
                      targetId: comment.id,
                      postId: post.id,
                      commentId: comment.id,
                      reason: selectedReason,
                    );
                    if (mounted) {
                      setState(() {});
                    }
                    messenger.showSnackBar(
                      SnackBar(
                        width: 340,
                        backgroundColor: const Color(0xFF2C3E2D),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: Text(
                          "Comment reported and hidden from your feed. Thank you for protecting our village 🌸",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                  child: Text(
                    "Submit Report",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showReportReplyDialog(CommunityPost post, CommunityComment comment, CommunityReply reply) {
    final messenger = ScaffoldMessenger.of(context);
    String selectedReason = "Encouragement of self-harm or suicide";
    final reasons = [
      "Encouragement of self-harm or suicide",
      "Threats or violence",
      "Harassment or bullying",
      "Hate speech or discrimination",
      "Sharing personal contact details (PII)",
      "Harmful or unsafe medical advice",
      "Other harmful behavior",
    ];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFFAF6EE),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  const Text("🚩 ", style: TextStyle(fontSize: 20)),
                  Expanded(
                    child: Text(
                      "Report Reply",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Help us protect The Village. Why are you reporting this reply?",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFF5A665E),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...reasons.map((reason) {
                    final isSelected = selectedReason == reason;
                    return InkWell(
                      onTap: () {
                        setDialogState(() => selectedReason = reason);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: isSelected
                                  ? const Color(0xFFDC6A73)
                                  : const Color(0xFF9EACA1),
                              size: 19,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                reason,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight:
                                      isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: const Color(0xFF2C3E2D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    "Cancel",
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF5A665E),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC6A73),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await CommunityService.instance.reportContent(
                      targetType: 'reply',
                      targetId: reply.id,
                      postId: post.id,
                      commentId: comment.id,
                      replyId: reply.id,
                      reason: selectedReason,
                    );
                    if (mounted) {
                      setState(() {});
                    }
                    messenger.showSnackBar(
                      SnackBar(
                        width: 340,
                        backgroundColor: const Color(0xFF2C3E2D),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: Text(
                          "Reply reported and hidden from your feed. Thank you for protecting our village 🌸",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                  child: Text(
                    "Submit Report",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  void _showEditPostDialog(CommunityPost post) {
    final controller = TextEditingController(text: post.content);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            "Edit Post 🌸",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF233B27),
            ),
          ),
          content: TextField(
            controller: controller,
            maxLines: 4,
            maxLength: 2000,
            style: GoogleFonts.plusJakartaSans(fontSize: 13.5, color: const Color(0xFF233B27)),
            decoration: InputDecoration(
              hintText: "Edit your thoughts...",
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.65),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.plusJakartaSans(color: const Color(0xFF5A665E))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C3E2D),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final newText = controller.text.trim();
                if (newText.isEmpty) return;
                Navigator.pop(ctx);
                try {
                  await CommunityService.instance.updatePost(postId: post.id, newContent: newText);
                  if (mounted) setState(() {});
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
        width: 340,
        content: Text("Error editing post: $e")),
                    );
                  }
                }
              },
              child: Text("Save", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showDeletePostConfirmDialog(CommunityPost post) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            "Delete Post?",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFDC6A73),
            ),
          ),
          content: Text(
            "Are you sure you want to delete this post? This will permanently remove its likes, comments, and replies.",
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF4A554D)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.plusJakartaSans(color: const Color(0xFF5A665E))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC6A73),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await CommunityService.instance.deletePost(post.id);
                  if (mounted) setState(() {});
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
        width: 340,
        content: Text("Error deleting post: $e")),
                    );
                  }
                }
              },
              child: Text("Delete", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showEditCommentDialog(CommunityPost post, CommunityComment comment) {
    final controller = TextEditingController(text: comment.content);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            "Edit Comment 🌸",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF233B27),
            ),
          ),
          content: TextField(
            controller: controller,
            maxLines: 3,
            maxLength: 1000,
            style: GoogleFonts.plusJakartaSans(fontSize: 13.5, color: const Color(0xFF233B27)),
            decoration: InputDecoration(
              hintText: "Edit your comment...",
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.65),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.plusJakartaSans(color: const Color(0xFF5A665E))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C3E2D),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final newText = controller.text.trim();
                if (newText.isEmpty) return;
                Navigator.pop(ctx);
                try {
                  await CommunityService.instance.updateComment(
                    postId: post.id,
                    commentId: comment.id,
                    newContent: newText,
                  );
                  if (mounted) setState(() {});
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
        width: 340,
        content: Text("Error editing comment: $e")),
                    );
                  }
                }
              },
              child: Text("Save", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteCommentConfirmDialog(CommunityPost post, CommunityComment comment) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            "Delete Comment?",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFDC6A73),
            ),
          ),
          content: Text(
            "Are you sure you want to delete this comment? Nested replies will also be removed.",
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF4A554D)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.plusJakartaSans(color: const Color(0xFF5A665E))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC6A73),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await CommunityService.instance.deleteComment(
                    postId: post.id,
                    commentId: comment.id,
                  );
                  if (mounted) setState(() {});
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
        width: 340,
        content: Text("Error deleting comment: $e")),
                    );
                  }
                }
              },
              child: Text("Delete", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showReplyDialog(CommunityPost post, CommunityComment comment) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            "Reply to ${comment.userName} 🌸",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF233B27),
            ),
          ),
          content: TextField(
            controller: controller,
            maxLines: 3,
            maxLength: 1000,
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF233B27)),
            decoration: InputDecoration(
              hintText: "Write a supportive reply...",
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.65),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.plusJakartaSans(color: const Color(0xFF5A665E))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C3E2D),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final replyText = controller.text.trim();
                if (replyText.isEmpty) return;
                Navigator.pop(ctx);
                final res = await CommunityService.instance.addReply(
                  postId: post.id,
                  commentId: comment.id,
                  text: replyText,
                );
                if (!res.isApproved) {
                  if (mounted) _showModerationWarningDialog(res);
                  return;
                }
                if (mounted) {
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
        width: 340,
        backgroundColor: const Color(0xFF2C3E2D),
                      content: Text("Reply posted! 🌸", style: GoogleFonts.plusJakartaSans(color: Colors.white)),
                    ),
                  );
                }
              },
              child: Text("Reply", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showEditReplyDialog(CommunityPost post, CommunityComment comment, CommunityReply reply) {
    final controller = TextEditingController(text: reply.content);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            "Edit Reply 🌸",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF233B27),
            ),
          ),
          content: TextField(
            controller: controller,
            maxLines: 3,
            maxLength: 1000,
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF233B27)),
            decoration: InputDecoration(
              hintText: "Edit your reply...",
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.65),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.plusJakartaSans(color: const Color(0xFF5A665E))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C3E2D),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                final newText = controller.text.trim();
                if (newText.isEmpty) return;
                Navigator.pop(ctx);
                try {
                  await CommunityService.instance.updateReply(
                    postId: post.id,
                    commentId: comment.id,
                    replyId: reply.id,
                    newContent: newText,
                  );
                  if (mounted) setState(() {});
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
        width: 340,
        content: Text("Error editing reply: $e")),
                    );
                  }
                }
              },
              child: Text("Save", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteReplyConfirmDialog(CommunityPost post, CommunityComment comment, CommunityReply reply) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAF6EE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            "Delete Reply?",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFDC6A73),
            ),
          ),
          content: Text(
            "Are you sure you want to delete this reply?",
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF4A554D)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: GoogleFonts.plusJakartaSans(color: const Color(0xFF5A665E))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC6A73),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await CommunityService.instance.deleteReply(
                    postId: post.id,
                    commentId: comment.id,
                    replyId: reply.id,
                  );
                  if (mounted) setState(() {});
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
        width: 340,
        content: Text("Error deleting reply: $e")),
                    );
                  }
                }
              },
              child: Text("Delete", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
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
            final currentLength = textController.text.length;
            final isOverLimit = currentLength > 500;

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "create a post 🌸",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF849467).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "Anonymous 🔒",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2C3E2D),
                          ),
                        ),
                      ),
                    ],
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
                    maxLength: 500,
                    onChanged: (val) {
                      setModalState(() {});
                    },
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
                      counterText: "",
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
                  const SizedBox(height: 6),

                  // Character counter indicator (Clinical Protocol3.1.5 max 500 chars)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "🛡️ Moderated for safety",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: const Color(0xFF6B726E),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Text(
                        "$currentLength / 500",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isOverLimit ? const Color(0xFFDC6A73) : const Color(0xFF6B726E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Post Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        final content = textController.text.trim();
                        if (content.isEmpty) return;

                        final result = await CommunityService.instance.createPost(
                          text: content,
                          categoryTag: selectedTag,
                        );

                        if (!result.isApproved) {
                          if (context.mounted) {
                            _showModerationWarningDialog(result);
                          }
                          return;
                        }

                        if (context.mounted) {
                          Navigator.pop(context);
                          setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
        width: 340,
        backgroundColor: const Color(0xFF2C3E2D),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              content: Text(
                                "Your post has been shared anonymously to The Village! 🌸",
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        }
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
        width: 340,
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

  Widget _buildCategoryFilterChips() {
    final categories = [
      'All',
      'General',
      'Ask a Question',
      'Words of Affirmation',
      'Space to Vent',
      'Gratitude',
      'Struggling Lately',
    ];

    return Container(
      height: 38,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final cat = categories[idx];
          final isSelected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = cat;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFDC6A73)
                    : Colors.white.withValues(alpha: 0.70),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFDC6A73)
                      : Colors.white.withValues(alpha: 0.90),
                ),
              ),
              child: Center(
                child: Text(
                  cat,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF2C3E2D),
                  ),
                ),
              ),
            ),
          );
        },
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
        child: ValueListenableBuilder<List<CommunityPost>>(
          valueListenable: CommunityService.instance.postsListenable,
          builder: (context, allPosts, child) {
            final posts = CommunityService.instance.getPosts(category: _selectedCategory);

            return RefreshIndicator(
              color: const Color(0xFFDC6A73),
              backgroundColor: const Color(0xFFFAF6EE),
              onRefresh: () => CommunityService.instance.refresh(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.only(top: 6.0, bottom: 72.0),
                itemCount: posts.isEmpty ? 4 : posts.length + 3,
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
                  } else if (index == 2) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildCategoryFilterChips(),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Divider(height: 1, thickness: 1, color: const Color(0xFF849467).withValues(alpha: 0.15)),
                        ),
                      ],
                    );
                  } else {
                    if (posts.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 36.0, horizontal: 24.0),
                        child: Center(
                          child: Column(
                            children: [
                              const Text("🌸", style: TextStyle(fontSize: 28)),
                              const SizedBox(height: 10),
                              Text(
                                "No posts in '$_selectedCategory' yet.",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2C3E2D),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Tap the feather button to be the first to share!",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: const Color(0xFF5A665E),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final postIndex = index - 3;
                    final post = posts[postIndex];
                    final isLast = postIndex == posts.length - 1;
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
            );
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
        width: 340,
        content: Text("Link copied to clipboard! 🌸", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                      backgroundColor: const Color(0xFF2C3E2D),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF3A433C), size: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                color: const Color(0xFFFAF6EE),
                onSelected: (val) {
                  if (val == 'report') {
                    _showReportDialog(post);
                  } else if (val == 'edit') {
                    _showEditPostDialog(post);
                  } else if (val == 'delete') {
                    _showDeletePostConfirmDialog(post);
                  }
                },
                itemBuilder: (context) {
                  final currentUid = CommunityService.instance.currentUserId;
                  final isAuthor = (currentUid != null && currentUid == post.authorId) ||
                      post.id.startsWith('local_') ||
                      post.authorName == "you";

                  if (isAuthor) {
                    return [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_outlined, color: Color(0xFF233B27), size: 18),
                            const SizedBox(width: 8),
                            Text(
                              "Edit Post",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF233B27),
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC6A73), size: 18),
                            const SizedBox(width: 8),
                            Text(
                              "Delete Post",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFDC6A73),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ];
                  }

                  return [
                    PopupMenuItem(
                      value: 'report',
                      child: Row(
                        children: [
                          const Icon(Icons.flag_outlined, color: Color(0xFFDC6A73), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            "Report Post",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFDC6A73),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ];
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
                  onTap: () async {
                    await CommunityService.instance.toggleReaction(
                      postId: post.id,
                      reactionType: 'support',
                    );
                  },
                ),
              ),
              Expanded(
                child: _buildReactionButton(
                  icon: "🎉",
                  label: "congrats",
                  count: post.congratsCount,
                  isActive: post.isCongratulated,
                  onTap: () async {
                    await CommunityService.instance.toggleReaction(
                      postId: post.id,
                      reactionType: 'congrats',
                    );
                  },
                ),
              ),
              Expanded(
                child: _buildReactionButton(
                  icon: "❤️",
                  label: "same!",
                  count: post.sameCount,
                  isActive: post.isSame,
                  onTap: () async {
                    await CommunityService.instance.toggleReaction(
                      postId: post.id,
                      reactionType: 'same',
                    );
                  },
                ),
              ),
              Expanded(
                child: _buildReactionButton(
                  icon: "💬",
                  label: post.commentCount == 1 ? "reply" : "replies",
                  count: post.commentCount,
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

          // Real-time comment list via StreamBuilder
          StreamBuilder<List<CommunityComment>>(
            stream: CommunityService.instance.getCommentsStream(post.id),
            builder: (context, snapshot) {
              final comments = snapshot.data ?? post.comments;

              if (comments.isEmpty) {
                return Padding(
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
                );
              }

              return Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 4.0),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: comments.length,
                  itemBuilder: (context, commentIndex) {
                    final comment = comments[commentIndex];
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
                                    if (comment.isEdited) ...[
                                      const SizedBox(width: 4),
                                      Text(
                                        "(edited)",
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9.5,
                                          fontStyle: FontStyle.italic,
                                          color: const Color(0xFF6B726E),
                                        ),
                                      ),
                                    ],
                                    const Spacer(),
                                    if ((CommunityService.instance.currentUserId != null &&
                                            CommunityService.instance.currentUserId == comment.authorId) ||
                                        comment.id.startsWith('c_') ||
                                        comment.authorName == "you")
                                      PopupMenuButton<String>(
                                        icon: const Icon(Icons.more_horiz_rounded, size: 14, color: Color(0xFF5A665E)),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        color: const Color(0xFFFAF6EE),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        onSelected: (val) {
                                          if (val == 'edit') {
                                            _showEditCommentDialog(post, comment);
                                          } else if (val == 'delete') {
                                            _showDeleteCommentConfirmDialog(post, comment);
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          PopupMenuItem(
                                            value: 'edit',
                                            height: 32,
                                            child: Text("Edit", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFF233B27))),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            height: 32,
                                            child: Text("Delete", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFFDC6A73))),
                                          ),
                                        ],
<<<<<<< HEAD
                                      )
                                    else
                                      PopupMenuButton<String>(
                                        icon: const Icon(Icons.more_horiz_rounded, size: 14, color: Color(0xFF5A665E)),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        color: const Color(0xFFFAF6EE),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        onSelected: (val) {
                                          if (val == 'report') {
                                            _showReportCommentDialog(post, comment);
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          PopupMenuItem(
                                            value: 'report',
                                            height: 32,
                                            child: Row(
                                              children: [
                                                const Icon(Icons.flag_outlined, color: Color(0xFFDC6A73), size: 14),
                                                const SizedBox(width: 6),
                                                Text("Report", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFFDC6A73))),
                                              ],
                                            ),
                                          ),
                                        ],
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
                                const SizedBox(height: 4),
                                // Reply button
                                GestureDetector(
                                  onTap: () => _showReplyDialog(post, comment),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.reply_rounded, size: 12, color: Color(0xFF5A665E)),
                                        const SizedBox(width: 4),
                                        Text(
                                          "reply",
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF5A665E),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // Nested Replies Stream under comment
                                StreamBuilder<List<CommunityReply>>(
                                  stream: CommunityService.instance.getRepliesStream(
                                    postId: post.id,
                                    commentId: comment.id,
                                  ),
                                  builder: (context, replySnapshot) {
                                    final replies = replySnapshot.data ?? [];
                                    if (replies.isEmpty) return const SizedBox.shrink();

                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6.0, left: 4.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: replies.map((reply) {
                                          final isReplyAuthor = (CommunityService.instance.currentUserId != null &&
                                                  CommunityService.instance.currentUserId == reply.authorId) ||
                                              reply.authorName == "you";

                                          return Padding(
                                            padding: const EdgeInsets.only(bottom: 6.0),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(reply.avatarEmoji, style: const TextStyle(fontSize: 12)),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Text(
                                                            reply.userName,
                                                            style: GoogleFonts.plusJakartaSans(
                                                              fontSize: 11,
                                                              fontWeight: FontWeight.bold,
                                                              color: const Color(0xFF233B27),
                                                            ),
                                                          ),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            reply.timeAgo,
                                                            style: GoogleFonts.plusJakartaSans(
                                                              fontSize: 9.5,
                                                              color: const Color(0xFF4A554D),
                                                            ),
                                                          ),
                                                          if (reply.isEdited) ...[
                                                            const SizedBox(width: 4),
                                                            Text(
                                                              "(edited)",
                                                              style: GoogleFonts.plusJakartaSans(
                                                                fontSize: 8.5,
                                                                fontStyle: FontStyle.italic,
                                                                color: const Color(0xFF6B726E),
                                                              ),
                                                            ),
                                                          ],
                                                          const Spacer(),
                                                          if (isReplyAuthor)
                                                            PopupMenuButton<String>(
                                                              icon: const Icon(Icons.more_horiz_rounded, size: 12, color: Color(0xFF5A665E)),
                                                              padding: EdgeInsets.zero,
                                                              constraints: const BoxConstraints(),
                                                              color: const Color(0xFFFAF6EE),
                                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                              onSelected: (val) {
                                                                if (val == 'edit') {
                                                                  _showEditReplyDialog(post, comment, reply);
                                                                } else if (val == 'delete') {
                                                                  _showDeleteReplyConfirmDialog(post, comment, reply);
                                                                }
                                                              },
                                                              itemBuilder: (context) => [
                                                                PopupMenuItem(
                                                                  value: 'edit',
                                                                  height: 28,
                                                                  child: Text("Edit", style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFF233B27))),
                                                                ),
                                                                PopupMenuItem(
                                                                  value: 'delete',
                                                                  height: 28,
                                                                  child: Text("Delete", style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFFDC6A73))),
                                                                ),
                                                              ],
<<<<<<< HEAD
                                                            )
                                                          else
                                                            PopupMenuButton<String>(
                                                              icon: const Icon(Icons.more_horiz_rounded, size: 12, color: Color(0xFF5A665E)),
                                                              padding: EdgeInsets.zero,
                                                              constraints: const BoxConstraints(),
                                                              color: const Color(0xFFFAF6EE),
                                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                                              onSelected: (val) {
                                                                if (val == 'report') {
                                                                  _showReportReplyDialog(post, comment, reply);
                                                                }
                                                              },
                                                              itemBuilder: (context) => [
                                                                PopupMenuItem(
                                                                  value: 'report',
                                                                  height: 28,
                                                                  child: Row(
                                                                    children: [
                                                                      const Icon(Icons.flag_outlined, color: Color(0xFFDC6A73), size: 12),
                                                                      const SizedBox(width: 4),
                                                                      Text("Report", style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFFDC6A73))),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
                                                            ),
                                                        ],
                                                      ),
                                                      Text(
                                                        reply.text,
                                                        style: GoogleFonts.plusJakartaSans(
                                                          fontSize: 11.5,
                                                          color: const Color(0xFF233B27),
                                                          height: 1.3,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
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
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final controller = _getCommentController(post.id);
                      final commentText = controller.text.trim();
                      if (commentText.isEmpty) return;

                      final res = await CommunityService.instance.addComment(
                        postId: post.id,
                        text: commentText,
                      );

                      if (!res.isApproved) {
                        if (context.mounted) {
                          _showModerationWarningDialog(res);
                        }
                        return;
                      }

                      controller.clear();
                      messenger.showSnackBar(
                        SnackBar(
        width: 340,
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
        width: 340,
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
    final allPosts = CommunityService.instance.postsListenable.value;
    final currentUid = CommunityService.instance.currentUserId;
    final myPosts = allPosts.where((p) {
      if (currentUid != null && currentUid.isNotEmpty && p.authorId == currentUid) return true;
      return p.id.startsWith('local_') || p.userName == "you";
    }).toList();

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
                      "You've made ${myPosts.length} posts. Keep it up! 🌸",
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
                // My Replies — real-time from Firestore collectionGroup('comments')
                StreamBuilder<List<CommunityComment>>(
                  stream: CommunityService.instance.getMyCommentsStream(),
                  builder: (context, snapshot) {
                    final myComments = snapshot.data ?? [];
                    if (myComments.isEmpty) {
                      return Column(
                        children: [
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
                        ],
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: myComments.length,
                      separatorBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Divider(height: 12, thickness: 1.2, color: const Color(0xFF849467).withValues(alpha: 0.25)),
                      ),
                      itemBuilder: (context, index) {
                        return _buildMyCommentCard(myComments[index]);
                      },
                    );
                  },
                ),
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

  /// Card shown in the Me tab's "My Replies" section.
  /// Used when data comes from the collectionGroup stream (no parent post available).
  Widget _buildMyCommentCard(CommunityComment comment) {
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
          if (comment.isEdited) ...[
            const SizedBox(height: 4),
            Text(
              "(edited)",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontStyle: FontStyle.italic,
                color: const Color(0xFF6B726E),
              ),
            ),
          ],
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
