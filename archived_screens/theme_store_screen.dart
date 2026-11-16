import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';

/// Screen 15: Theme Store ("your décore")
/// Recreates Reference Image 15 UI with 100% precision:
/// - Exact typography, colors, scaling, and element placement.
/// - Faint top background organic blob vector (assets/images/organic_blobs.png).
/// - Lowercase serif headline: "your\ndécore"
/// - Subtitle: "Choose your\nspace, your energy."
/// - 2x2 Grid of Interactive Theme Cards:
///   1. Matcha Calm (Sage Green)
///   2. Blush Bloom (Blush Pink - selected by default in screenshot)
///   3. Rose Petal (Rose Pink)
///   4. Soft Sakura (Warm Sakura Pink)
/// - Interactive checkmark badge indicating selected theme.
/// - Back button navigating directly to Home Dashboard screen.
class ThemeStoreScreen extends StatefulWidget {
  const ThemeStoreScreen({super.key});

  @override
  State<ThemeStoreScreen> createState() => _ThemeStoreScreenState();
}

class _ThemeCardItem {
  final String id;
  final String title;
  final Color cardColor;
  final Color textColor;

  const _ThemeCardItem({
    required this.id,
    required this.title,
    required this.cardColor,
    required this.textColor,
  });
}

class _ThemeStoreScreenState extends State<ThemeStoreScreen> {
  // Default selected theme is "Blush Bloom" as shown in Reference Image 15
  String _selectedThemeId = 'blush_bloom';

  final List<_ThemeCardItem> _themes = const [
    _ThemeCardItem(
      id: 'matcha_calm',
      title: 'Matcha Calm',
      cardColor: Color(0xFF849467),
      textColor: Colors.white,
    ),
    _ThemeCardItem(
      id: 'blush_bloom',
      title: 'Blush Bloom',
      cardColor: Color(0xFFF9C9C5),
      textColor: Color(0xFF2C302E),
    ),
    _ThemeCardItem(
      id: 'rose_petal',
      title: 'Rose Petal',
      cardColor: Color(0xFFF8C4C0),
      textColor: Color(0xFF2C302E),
    ),
    _ThemeCardItem(
      id: 'soft_sakura',
      title: 'Soft Sakura',
      cardColor: Color(0xFFF4B8B5),
      textColor: Color(0xFF2C302E),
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

  void _selectTheme(_ThemeCardItem item) {
    setState(() {
      _selectedThemeId = item.id;
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.palette_outlined, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${item.title} theme applied ✨',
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
        duration: const Duration(seconds: 2),
      ),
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
              // LAYER 0: Scaled Up Top Background Organic Blob Vector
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

              // LAYER 1: Top Right Botanical Leaves Vector (Scaled Up)
              Positioned(
                top: 10,
                right: -10,
                height: 260,
                child: Image.asset(
                  'assets/images/botanical_leaves.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.topRight,
                ),
              ),

              // LAYER 2: Bottom Right Green-Pink Organic Blob Vector (Light Opacity)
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

                      // Headline Typography: "your\ndécore"
                      Text(
                        'your\ndécore',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF233B27),
                          height: 1.05,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Subtitle Typography: "Choose your\nspace, your energy."
                      Text(
                        'Choose your\nspace, your energy.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C302E),
                          height: 1.25,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // 2x2 Grid of Theme Cards
                      Expanded(
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _themes.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.0,
                          ),
                          itemBuilder: (context, index) {
                            final theme = _themes[index];
                            final isSelected = theme.id == _selectedThemeId;

                            return _ThemeTileCard(
                              item: theme,
                              isSelected: isSelected,
                              onTap: () => _selectTheme(theme),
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

/// Interactive Theme Tile Card matching reference design with checkmark badge
class _ThemeTileCard extends StatefulWidget {
  final _ThemeCardItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeTileCard({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_ThemeTileCard> createState() => _ThemeTileCardState();
}

class _ThemeTileCardState extends State<_ThemeTileCard> {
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
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Theme Card Container
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: widget.item.cardColor,
                borderRadius: BorderRadius.circular(24.0),
                boxShadow: [
                  BoxShadow(
                    color: widget.item.cardColor.withValues(alpha: 0.35),
                    blurRadius: widget.isSelected ? 14 : 6,
                    offset: Offset(0, widget.isSelected ? 6 : 3),
                  ),
                ],
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text(
                    widget.item.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: widget.item.textColor,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),
            ),

            // Top Right Checkmark Badge for Selected Theme
            if (widget.isSelected)
              Positioned(
                top: 10,
                right: 10,
                child: AnimatedScale(
                  scale: 1.0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.elasticOut,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6A7F50), // Olive checkmark badge background
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
