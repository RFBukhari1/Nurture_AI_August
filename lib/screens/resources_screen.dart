import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

/// Screen 19: Resources ("helpful resources")
/// Recreates Reference Image 19 UI with 100% precision:
/// - Exact typography, colors, scaling, and element placement.
/// - 5 Interactive Resource Category Items:
///   1. Articles - Curated articles for mothers
///   2. Videos - Expert videos & guides
///   3. Guided Audios - Soothing audio sessions
///   4. Self Help - Practical self-care tools
///   5. Local Support - Community & helpline support
/// - Interactive detail modal sheets for each resource category.
/// - Interactive back button returning to Home Dashboard screen.
class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourceItem {
  final String id;
  final String title;
  final IconData icon;
  final String description;

  const _ResourceItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.description,
  });
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  final List<_ResourceItem> _resources = const [
    _ResourceItem(
      id: 'articles',
      title: 'Articles',
      icon: Icons.article_outlined,
      description: 'Curated readings on postpartum health, emotional wellness, and parenting.',
    ),
    _ResourceItem(
      id: 'videos',
      title: 'Videos',
      icon: Icons.video_library_outlined,
      description: 'Short video guides from maternal health experts and fellow mothers.',
    ),
    _ResourceItem(
      id: 'guided_audios',
      title: 'Guided Audios',
      icon: Icons.headphones_outlined,
      description: 'Soothing meditation, breathing exercises, and calming soundscapes.',
    ),
    _ResourceItem(
      id: 'self_help',
      title: 'Self Help',
      icon: Icons.self_improvement_outlined,
      description: 'Practical daily self-care checklists, stress management, and coping strategies.',
    ),
    _ResourceItem(
      id: 'local_support',
      title: 'Local Support',
      icon: Icons.location_on_outlined,
      description: 'Connect with local support groups, healthcare professionals, and 24/7 hotlines.',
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

  void _onOpenResource(_ResourceItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) => _ResourceDetailSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Warm ivory background matching Reference Image 19
    const backgroundColor = Color(0xFFFAF6F0);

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
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // LAYER 1: Scaled Up Top Background Organic Blob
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

              // LAYER 2: Top Right Botanical Leaves Vector (Scaled Up)
              Positioned(
                top: 10,
                right: 0,
                height: 260,
                child: Image.asset(
                  'assets/images/botanical_leaves.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.topRight,
                ),
              ),

              // LAYER 3: Bottom Right Green-Pink Organic Blob Vector (Light Opacity)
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

              // LAYER 2: Main Layout Body
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 14),

                      // Navigation Row with Interactive Back Button -> Home Dashboard
                      Row(
                        children: [
                          _InteractiveIconButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            onTap: _navigateBackToHome,
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Header Headline: "helpful\nresources"
                      Text(
                        "helpful\nresources",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF233B27),
                          height: 1.04,
                          letterSpacing: -0.4,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Subtitle: "Curated for you."
                      Text(
                        "Curated for you.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2B302C),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // 5 Resource Category Cards
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: _resources.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final item = _resources[index];
                            return _InteractiveResourceCard(
                              item: item,
                              onTap: () => _onOpenResource(item),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 24),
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

/// Interactive Back / Icon button with smooth press animation
class _InteractiveIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _InteractiveIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  State<_InteractiveIconButton> createState() =>
      _InteractiveIconButtonState();
}

class _InteractiveIconButtonState extends State<_InteractiveIconButton> {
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
        scale: _isPressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              widget.icon,
              color: const Color(0xFF233B27),
              size: 19,
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive Resource Category Card component with press scale feedback & chevron
class _InteractiveResourceCard extends StatefulWidget {
  final _ResourceItem item;
  final VoidCallback onTap;

  const _InteractiveResourceCard({
    required this.item,
    required this.onTap,
  });

  @override
  State<_InteractiveResourceCard> createState() =>
      _InteractiveResourceCardState();
}

class _InteractiveResourceCardState extends State<_InteractiveResourceCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          height: 84,
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left Icon Container
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF829474).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  item.icon,
                  color: const Color(0xFF233B27),
                  size: 24,
                ),
              ),

              const SizedBox(width: 18),

              // Resource Title
              Expanded(
                child: Text(
                  item.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2B302C),
                  ),
                ),
              ),

              // Right Chevron Icon
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF233B27),
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Detail modal sheet shown when tapping a resource item
class _ResourceDetailSheet extends StatelessWidget {
  final _ResourceItem item;

  const _ResourceDetailSheet({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28.0),
      decoration: const BoxDecoration(
        color: Color(0xFFFAF6F0),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(item.icon, color: const Color(0xFF233B27), size: 28),
                  const SizedBox(width: 12),
                  Text(
                    item.title,
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF233B27),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF233B27)),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            item.description,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15.5,
              height: 1.45,
              color: const Color(0xFF4C544E),
            ),
          ),
          const SizedBox(height: 24),
          _buildSampleContentList(item.id),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF233B27),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(27),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Explore All ${item.title}",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSampleContentList(String categoryId) {
    final Map<String, List<String>> samples = {
      'articles': [
        '🌸 Understanding Postpartum Emotions',
        '🌿 10 Self-Care Tips for Busy Mothers',
        '💤 Restful Sleep Strategies for New Parents',
      ],
      'videos': [
        '🎥 Gentle Postpartum Yoga Flow (15 mins)',
        '🎥 Expert Q&A: Navigating Motherhood Stress',
        '🎥 Daily Mindfulness for Moms',
      ],
      'guided_audios': [
        '🎧 5-Minute Deep Calm Breathing',
        '🎧 Evening Relaxation & Unwinding',
        '🎧 Positive Affirmations for Mothers',
      ],
      'self_help': [
        '📋 Daily Well-being Checklist',
        '✍️ Mood & Trigger Tracker Guide',
        '💚 Establishing Healthy Boundaries',
      ],
      'local_support': [
        '📞 24/7 Maternal Wellbeing Helpline',
        '👥 Local Motherhood Support Groups',
        '🏥 Certified Lactation & Postpartum Specialists',
      ],
    };

    final list = samples[categoryId] ?? [];
    return Column(
      children: list
          .map(
            (text) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2B302C),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: Color(0xFF829474),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
