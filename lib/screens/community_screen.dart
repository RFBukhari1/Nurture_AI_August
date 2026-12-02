import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/community_post.dart';
import '../services/app_language_service.dart';
import '../widgets/language_toggle_pill.dart'; // also exports community_comment.dart and community_reply.dart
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

  String _getCategoryTitle(String title, bool isUrdu) {
    if (!isUrdu) return title;
    switch (title) {
      case "All":
        return "تمام";
      case "General":
        return "عام بات چیت";
      case "Ask a Question":
        return "سوال پوچھیں";
      case "Words of Affirmation":
        return "حوصلہ افزا کلمات";
      case "Space to Vent":
        return "دل کا بوجھ ہلکا کریں";
      case "Motivational Quotes":
        return "حوصلہ افزا اقوال";
      case "Gratitude":
        return "شکر گزاری";
      case "Struggling Lately":
        return "تکلیف یا آزمائش";
      case "Combatting Loneliness":
        return "تنہائی کا علاج";
      default:
        return title;
    }
  }

  String _getCategorySubtitle(String subtitle, bool isUrdu) {
    if (!isUrdu) return subtitle;
    switch (subtitle) {
      case "What's up?":
        return "کیا حال چال ہے؟";
      case "Get & give advice":
        return "مشورہ لیں اور دیں";
      case "Positive words to uplift":
        return "دل کو تسلی دینے والی باتیں";
      case "Get it out of your head":
        return "اپنے دل کی بات کھل کر کہیں";
      case "Words to inspire":
        return "امید اور حوصلہ افزائی";
      case "What do you appreciate?":
        return "کن باتوں پر شکر گزار ہیں؟";
      case "We've been there.":
        return "ہم سب اس راہ سے گزرے ہیں";
      case "You are not alone.":
        return "آپ اکیلی نہیں ہیں";
      default:
        return subtitle;
    }
  }

  String _formatTimeAgo(DateTime createdAt, bool isUrdu) {
    final diff = DateTime.now().difference(createdAt);
    if (!isUrdu) {
      if (diff.inMinutes < 1) return 'just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m';
      if (diff.inHours < 24) return '${diff.inHours}h';
      if (diff.inDays < 7) return '${diff.inDays}d';
      return '${createdAt.day}/${createdAt.month}';
    }
    if (diff.inMinutes < 1) return 'ابھی ابھی';
    if (diff.inMinutes < 60) return '${diff.inMinutes} منٹ پہلے';
    if (diff.inHours < 24) return '${diff.inHours} گھنٹے پہلے';
    if (diff.inDays < 7) return '${diff.inDays} دن پہلے';
    return '${createdAt.day}/${createdAt.month}';
  }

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
    CommunityService.instance.init().then((_) {
      if (mounted) {
        CommunityService.instance.refresh();
      }
    });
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
        String title = "Community Safety";
        String icon = "🛡️ ";
        if (result.isCrisisRelated) {
          title = "We are here for you 🕊️";
          icon = "❤️ ";
        } else if (result.category == ModerationCategory.identifyingPii) {
          title = "Privacy Protection 🔒";
          icon = "🛡️ ";
        } else if (result.needsReview) {
          title = "A Quick Check";
          icon = "💬 ";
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
                result.reason ??
                    "We couldn't publish this message right now. Please review and try again.",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: const Color(0xFF2C3E2D),
                  height: 1.4,
                ),
              ),
              if (result.category == ModerationCategory.identifyingPii &&
                  result.flaggedWords.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC6A73).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFDC6A73).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    "Detected personal details: ${result.flaggedWords.join(', ')}",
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
                    : (result.category == ModerationCategory.identifyingPii
                        ? "To protect your confidentiality, The Village never displays phone numbers, emails, or personal identifiers."
                        : "You are always welcome to share difficult emotions and personal experiences here—we only step in when a message could harm or threaten someone else."),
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
                    MaterialPageRoute(
                      builder: (context) => const CrisisContactsScreen(),
                    ),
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
                "Review Message",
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
    _showReportContentDialog(
      contentType: 'post',
      contentId: post.id,
      postId: post.id,
      label: 'Post',
    );
  }

  void _showReportContentDialog({
    required String contentType,
    required String contentId,
    required String postId,
    String? commentId,
    String? replyId,
    required String label,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    String selectedReason = "Encouragement of self-harm";
    final reasons = [
      "Encouragement of self-harm",
      "Threats or coercion",
      "Harassment or disrespect",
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
                      "Report $label",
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
                    "Help us protect The Village. Why are you reporting this ${label.toLowerCase()}?",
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
                    try {
                      final created = await CommunityService.instance.submitReport(
                        contentType: contentType,
                        contentId: contentId,
                        postId: postId,
                        commentId: commentId,
                        replyId: replyId,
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
                            created
                                ? "$label reported for review. Thank you for protecting our village 🌸"
                                : "You have already reported this ${label.toLowerCase()}.",
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(
                          width: 340,
                          backgroundColor: const Color(0xFFDC6A73),
                          behavior: SnackBarBehavior.floating,
                          content: Text(
                            "Could not submit report. Please try again.",
                            style: GoogleFonts.plusJakartaSans(color: Colors.white),
                          ),
                        ),
                      );
                    }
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
                try {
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
                        content: Text(
                          "Reply posted! 🌸",
                          style: GoogleFonts.plusJakartaSans(color: Colors.white),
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
                        behavior: SnackBarBehavior.floating,
                        content: Text(
                          "Could not post reply. Please try again.",
                          style: GoogleFonts.plusJakartaSans(color: Colors.white),
                        ),
                      ),
                    );
                  }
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

  void _openCreatePostModal([bool isUrdu = false]) {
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
                        isUrdu ? "نئی پوسٹ شیئر کریں 🌸" : "create a post 🌸",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2C3E2D),
                                height: 1.3,
                              )
                            : GoogleFonts.cormorantGaramond(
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
                          isUrdu ? "پوشیدہ / گمنام 🔒" : "Anonymous 🔒",
                          style: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2C3E2D),
                                  height: 1.3,
                                )
                              : GoogleFonts.plusJakartaSans(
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
                    isUrdu ? "موضوع منتخب کریں" : "Select Category",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF5A665E),
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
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
                              _getCategoryTitle(cat.title, isUrdu),
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(fontSize: 12, color: const Color(0xFF2C3E2D), height: 1.3)
                                  : GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF2C3E2D)),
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
                      hintText: isUrdu
                          ? "پیاری امی! دل کی بات کھل کر کہیں۔ یہاں آپ کی بات سننے والی مائیں موجود ہیں..."
                          : "What's on your mind today, mama?",
                      hintStyle: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(color: const Color(0xFF9E9E9E), fontSize: 11.5, height: 1.4)
                          : GoogleFonts.plusJakartaSans(color: const Color(0xFF9E9E9E), fontSize: 14),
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
                        isUrdu ? "🛡️ محفوظ اور باوقار ماحول" : "🛡️ Moderated for safety",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 10,
                                color: const Color(0xFF6B726E),
                                fontStyle: FontStyle.italic,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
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

                        // Check moderation synchronously before dismissing the sheet
                        final preCheck = CommunityModerationService.instance
                            .evaluate(content, maxLength: 2000);
                        if (!preCheck.isApproved) {
                          _showModerationWarningDialog(preCheck);
                          return;
                        }

                        // Close the popup sheet immediately once content passes moderation
                        final messenger = ScaffoldMessenger.of(this.context);
                        Navigator.of(context).pop();

                        try {
                          final result = await CommunityService.instance.createPost(
                            text: content,
                            categoryTag: selectedTag,
                          );

                          if (!result.isApproved) {
                            if (mounted) {
                              _showModerationWarningDialog(result);
                            }
                            return;
                          }
                          if (mounted) setState(() {});
                        } catch (e) {
                          messenger.showSnackBar(
                            SnackBar(
                              width: 340,
                              backgroundColor: const Color(0xFFDC6A73),
                              behavior: SnackBarBehavior.floating,
                              content: Text(
                                'Could not publish post to Community. Please try again.',
                                style: GoogleFonts.plusJakartaSans(color: Colors.white),
                              ),
                            ),
                          );
                          return;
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
                              isUrdu
                                  ? "آپ کی پوسٹ شیئر کر دی گئی ہے! 🌸"
                                  : "Your post has been shared to The Village! 🌸",
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11.5,
                                      height: 1.3,
                                    )
                                  : GoogleFonts.plusJakartaSans(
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
                        isUrdu ? "گہوارے میں شیئر کریں" : "Share to Feed",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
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

    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;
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
                      _buildHeaderNavigation(textColor, isUrdu),

                      // Lowercase serif title & description
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUrdu ? "ماؤں کا گہوارہ" : "community",
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      height: 1.35,
                                      color: textColor,
                                    )
                                  : GoogleFonts.cormorantGaramond(
                                      fontSize: 42,
                                      fontWeight: FontWeight.bold,
                                      height: 1.0,
                                      color: textColor,
                                      letterSpacing: -0.5,
                                    ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isUrdu
                                  ? "ایک دوسرے کا سہارا، ماں سے ماں تک"
                                  : "Supporting each other",
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF3A433C),
                                      height: 1.35,
                                    )
                                  : GoogleFonts.plusJakartaSans(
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
                          labelStyle: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  height: 1.3,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.5,
                                ),
                          unselectedLabelStyle: isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  height: 1.3,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.5,
                                ),
                          tabs: [
                            Tab(text: isUrdu ? "چہل پہل / فیڈ" : "Feed"),
                            Tab(text: isUrdu ? "موضوعات" : "Explore"),
                            Tab(text: isUrdu ? "میری سرگرمیاں" : "Me"),
                          ],
                        ),
                      ),

                      // Tab Views
                      Expanded(
                        child: TabBarView(
                          physics: const BouncingScrollPhysics(),
                          children: [
                            _buildFeedTabContent(isUrdu),
                            _buildExploreTabContent(isUrdu),
                            _buildMeTabContent(isUrdu),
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
                    onPressed: () => _openCreatePostModal(isUrdu),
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
      },
    );
  }

  // --- Header Navigation & Statistics Pill Widgets ---
  Widget _buildHeaderNavigation(Color textColor, [bool isUrdu = false]) {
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
              child: Icon(
                isUrdu ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
                color: const Color(0xFF233B27),
                size: 16,
              ),
            ),
          ),

          // Global Urdu Language Toggle Pill + Badges
          Row(
            children: [
              const LanguageTogglePill(isDarkHeader: false),
              const SizedBox(width: 8),
              _buildStatBadge("🔥", "0"),
              const SizedBox(width: 4),
              _buildStatBadge("⚡", "0"),
              const SizedBox(width: 4),
              _buildStatBadge("💎", "0/9"),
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

  Widget _buildCategoryFilterChips([bool isUrdu = false]) {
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
                  _getCategoryTitle(cat, isUrdu),
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 10.5,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected ? Colors.white : const Color(0xFF2C3E2D),
                          height: 1.3,
                        )
                      : GoogleFonts.plusJakartaSans(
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
  Widget _buildFeedTabContent([bool isUrdu = false]) {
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
                        _buildValuesSection(isUrdu),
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
                        _buildWhatsOnYourMindCard(isUrdu),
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
                        _buildCategoryFilterChips(isUrdu),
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
                        _buildPostCard(post, isUrdu),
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
  Widget _buildValuesSection([bool isUrdu = false]) {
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
                  isUrdu ? "ہماری اقدار" : "Our Values",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF233B27),
                          height: 1.3,
                        )
                      : GoogleFonts.plusJakartaSans(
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
                _buildValuePoint(
                  isUrdu ? "🤝 احترام و ہمدردی" : "🤝 Respect",
                  isUrdu
                      ? "تمام ماؤں سے شفقت، عزت اور محبت سے پیش آئیں۔ یہاں کسی پر کوئی تنقید نہیں کی جاتی۔"
                      : "Treat all mothers with kindness, dignity, and warmth. We are a judgement-free zone.",
                  isUrdu,
                ),
                const SizedBox(height: 8),
                _buildValuePoint(
                  isUrdu ? "🔒 تحفظ و رازداری" : "🔒 Safety",
                  isUrdu
                      ? "ہم تمام ماؤں کے رازوں اور ذاتی معلومات کی مکمل حفاظت کرتے ہیں۔"
                      : "We protect confidentiality. Please preserve user privacy at all times.",
                  isUrdu,
                ),
                const SizedBox(height: 8),
                _buildValuePoint(
                  isUrdu ? "🌸 سہارا و تسلی" : "🌸 Support",
                  isUrdu
                      ? "ایک دوسرے کا حوصلہ بڑھائیں، مبارکباد دیں اور ہمدردی و سکون کا پیغام دیں۔"
                      : "Lift up one another. Offer soft congrats, same feelings, or general comfort.",
                  isUrdu,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildValuePoint(String title, String desc, [bool isUrdu = false]) {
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

  Widget _buildWhatsOnYourMindCard([bool isUrdu = false]) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openCreatePostModal(isUrdu),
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
                isUrdu ? "پیاری امی! دل کی بات کھل کر کہیں۔.." : "What's on your mind?",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF5A665E),
                        height: 1.3,
                      )
                    : GoogleFonts.plusJakartaSans(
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

  Widget _buildPostCard(CommunityPost post, [bool isUrdu = false]) {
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
                      post.userName == "you" ? (isUrdu ? "آپ" : "you") : post.userName,
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF233B27),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF233B27),
                            ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      _getCategoryTitle(post.categoryTag, isUrdu),
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF5D6E46),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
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
                _formatTimeAgo(post.createdAt, isUrdu),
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
                  final isAuthor = currentUid != null &&
                      currentUid.isNotEmpty &&
                      currentUid == post.authorId;

                  if (isAuthor) {
                    return [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_outlined, color: Color(0xFF233B27), size: 18),
                            const SizedBox(width: 8),
                            Text(
                              isUrdu ? "پوسٹ میں ترمیم" : "Edit Post",
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF233B27),
                                      height: 1.3,
                                    )
                                  : GoogleFonts.plusJakartaSans(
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
                              isUrdu ? "پوسٹ حذف کریں" : "Delete Post",
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFDC6A73),
                                      height: 1.3,
                                    )
                                  : GoogleFonts.plusJakartaSans(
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
                            isUrdu ? "پوسٹ کی رپورٹ کریں" : "Report Post",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFDC6A73),
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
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
                  label: isUrdu ? "سہارا" : "support",
                  count: post.supportCount,
                  isActive: post.isSupported,
                  onTap: () async {
                    await CommunityService.instance.toggleReaction(
                      postId: post.id,
                      reactionType: 'support',
                    );
                  },
                  isUrdu: isUrdu,
                ),
              ),
              Expanded(
                child: _buildReactionButton(
                  icon: "🎉",
                  label: isUrdu ? "مبارک" : "congrats",
                  count: post.congratsCount,
                  isActive: post.isCongratulated,
                  onTap: () async {
                    await CommunityService.instance.toggleReaction(
                      postId: post.id,
                      reactionType: 'congrats',
                    );
                  },
                  isUrdu: isUrdu,
                ),
              ),
              Expanded(
                child: _buildReactionButton(
                  icon: "❤️",
                  label: isUrdu ? "میرے ساتھ بھی" : "same!",
                  count: post.sameCount,
                  isActive: post.isSame,
                  onTap: () async {
                    await CommunityService.instance.toggleReaction(
                      postId: post.id,
                      reactionType: 'same',
                    );
                  },
                  isUrdu: isUrdu,
                ),
              ),
              Expanded(
                child: _buildReactionButton(
                  icon: "💬",
                  label: isUrdu ? "جواب" : (post.commentCount == 1 ? "reply" : "replies"),
                  count: post.commentCount,
                  isActive: post.isCommentsExpanded,
                  onTap: () {
                    setState(() {
                      post.isCommentsExpanded = !post.isCommentsExpanded;
                    });
                  },
                  isUrdu: isUrdu,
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
                                    if (CommunityService.instance.currentUserId != null &&
                                        CommunityService.instance.currentUserId!.isNotEmpty)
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
                                          } else if (val == 'report') {
                                            _showReportContentDialog(
                                              contentType: 'comment',
                                              contentId: comment.id,
                                              postId: post.id,
                                              commentId: comment.id,
                                              label: 'Comment',
                                            );
                                          }
                                        },
                                        itemBuilder: (context) {
                                          final isCommentAuthor =
                                              CommunityService.instance.currentUserId == comment.authorId;
                                          if (isCommentAuthor) {
                                            return [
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
                                            ];
                                          }
                                          return [
                                            PopupMenuItem(
                                              value: 'report',
                                              height: 32,
                                              child: Text("Report", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFFDC6A73))),
                                            ),
                                          ];
                                        },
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
                                          final isReplyAuthor = CommunityService.instance.currentUserId != null &&
                                              CommunityService.instance.currentUserId!.isNotEmpty &&
                                              CommunityService.instance.currentUserId == reply.authorId;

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
                                                          if (CommunityService.instance.currentUserId != null &&
                                                              CommunityService.instance.currentUserId!.isNotEmpty)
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
                                                                } else if (val == 'report') {
                                                                  _showReportContentDialog(
                                                                    contentType: 'reply',
                                                                    contentId: reply.id,
                                                                    postId: post.id,
                                                                    commentId: comment.id,
                                                                    replyId: reply.id,
                                                                    label: 'Reply',
                                                                  );
                                                                }
                                                              },
                                                              itemBuilder: (context) => isReplyAuthor
                                                                  ? [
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
                                                                    ]
                                                                  : [
                                                                      PopupMenuItem(
                                                                        value: 'report',
                                                                        height: 28,
                                                                        child: Text("Report", style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFFDC6A73))),
                                                                      ),
                                                                    ],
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
                      hintText: isUrdu ? "پیار بھرا جواب لکھیں..." : "Write a reply...",
                      hintStyle: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(color: const Color(0xFF5A665E), fontSize: 11, height: 1.3)
                          : GoogleFonts.plusJakartaSans(color: const Color(0xFF5A665E), fontSize: 12.5),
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

                      try {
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
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              width: 340,
                              backgroundColor: const Color(0xFFDC6A73),
                              behavior: SnackBarBehavior.floating,
                              content: Text(
                                'Could not post comment. Please try again.',
                                style: GoogleFonts.plusJakartaSans(color: Colors.white),
                              ),
                            ),
                          );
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
    bool isUrdu = false,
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
  Widget _buildExploreTabContent([bool isUrdu = false]) {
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
            return _buildExploreCategoryCard(category, isUrdu);
          },
        ),
      ),
    );
  }

  Widget _buildExploreCategoryCard(ExploreCategory category, [bool isUrdu = false]) {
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
        _getCategoryTitle(category.title, isUrdu),
        style: isUrdu
            ? GoogleFonts.notoNastaliqUrdu(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF233B27),
                height: 1.3,
              )
            : GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF233B27),
              ),
      ),
      subtitle: Text(
        _getCategorySubtitle(category.subtitle, isUrdu),
        style: isUrdu
            ? GoogleFonts.notoNastaliqUrdu(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF3A433C),
                height: 1.3,
              )
            : GoogleFonts.plusJakartaSans(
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
  Widget _buildMeTabContent([bool isUrdu = false]) {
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
                      isUrdu ? "آپ کی کمیونٹی سرگرمیاں" : "YOUR COMMUNITY ACTIVITY",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF5D6E46),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF5D6E46),
                              letterSpacing: 0.6,
                            ),
                    ),
                    Divider(height: 18, color: const Color(0xFF849467).withValues(alpha: 0.22)),
                    Text(
                      isUrdu
                          ? "آپ نے ${myPosts.length} پوسٹس کیں۔ آپ کا ساتھ قابل قدر ہے! 🌸"
                          : "You've made ${myPosts.length} posts. Keep it up! 🌸",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF233B27),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF233B27),
                              height: 1.4,
                            ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isUrdu ? "ہمیں آپ کے ہونے پر فخر ہے!" : "We're glad you're here!",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11,
                              color: const Color(0xFF3A433C),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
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
                      Expanded(child: _buildMeToggleItem('posts', isUrdu ? "میری پوسٹس" : "My Posts", isUrdu)),
                      Expanded(child: _buildMeToggleItem('replies', isUrdu ? "میرے جوابات" : "My Replies", isUrdu)),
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
                    isUrdu ? "ابھی کوئی پوسٹ نہیں کی!" : "No posts, yet!",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF233B27),
                            height: 1.3,
                          )
                        : GoogleFonts.cormorantGaramond(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF233B27),
                          ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      isUrdu
                          ? "اپنا پہلا پیغام شیئر کرنے کے لیے نیچے بٹن دبائیں۔"
                          : "Tap the edit button below to share your first message.",
                      textAlign: TextAlign.center,
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3A433C),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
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
                            isUrdu ? "ابھی کوئی جواب نہیں دیا!" : "No replies, yet!",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF233B27),
                                    height: 1.3,
                                  )
                                : GoogleFonts.cormorantGaramond(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF233B27),
                                  ),
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Text(
                              isUrdu
                                  ? "آپ کے دیے گئے جوابات یہاں نظر آئیں گے۔"
                                  : "Replied messages will show up here.",
                              textAlign: TextAlign.center,
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF3A433C),
                                      height: 1.3,
                                    )
                                  : GoogleFonts.plusJakartaSans(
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

  Widget _buildMeToggleItem(String value, String label, [bool isUrdu = false]) {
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
            style: isUrdu
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isActive ? const Color(0xFF233B27) : const Color(0xFF4A554D),
                    height: 1.3,
                  )
                : GoogleFonts.plusJakartaSans(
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
