import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_dashboard_screen.dart';

class JournalEntry {
  final String dateStr;
  final String content;
  final String leafAsset;
  final String mood; // e.g. "Gratitude", "Joy", "Peace", "Reflection"

  JournalEntry({
    required this.dateStr,
    required this.content,
    required this.leafAsset,
    required this.mood,
  });
}

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final List<Point<double>> _presetCoordinates = const [
    Point(0.299, 0.110), // 1. UL (Upper Left)
    Point(0.794, 0.153), // 2. UR (Upper Right)
    Point(0.135, 0.391), // 3. ML (Middle Left)
    Point(0.897, 0.404), // 4. MR (Middle Right)
    Point(0.348, 0.372), // 5. IL (Inner Left)
    Point(0.615, 0.299), // 6. IR (Inner Right)
    Point(0.348, 0.168), // 7. UL (2)
    Point(0.609, 0.063), // 8. UR (2)
    Point(0.200, 0.401), // 9. ML (2)
    Point(0.798, 0.417), // 10. MR (2)
    Point(0.318, 0.542), // 11. IL (2)
    Point(0.677, 0.525), // 12. IR (2)
  ];

  final List<JournalEntry> _entries = [];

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

  String _getMoodMeaning(String mood) {
    switch (mood) {
      case "Calm / Peaceful":
        return "Relaxed, grounded, content";
      case "Happy / Loved":
        return "Joy, affection, warmth, connection";
      case "Neutral / Okay":
        return "Ordinary, stable, neutral";
      case "Sad / Difficult":
        return "Difficult moments, processing feelings";
      default:
        return "";
    }
  }

  Color _getMoodColor(String mood) {
    switch (mood) {
      case "Calm / Peaceful":
      case "Growth & Learning":
      case "Peace":
        return const Color(0xFF849467); // Sage green
      case "Happy / Loved":
      case "Happy & Joyful":
      case "Joy":
        return const Color(0xFFE07A7F); // Soft pink
      case "Neutral / Okay":
      case "Simple & Everyday":
      case "Reflection":
        return const Color(0xFFC7A878); // Warm beige
      case "Sad / Difficult":
      case "Calm & Grateful":
      case "Gratitude":
        return const Color(0xFFE28B68); // Muted peach/coral
      default:
        return const Color(0xFF7A827D);
    }
  }

  void _openEntryDetails(JournalEntry entry) {
    showDialog(
      context: context,
      builder: (context) {
        final meaning = _getMoodMeaning(entry.mood);
        return Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6EE), // warm ivory cream
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFEEE8DF), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Mood Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _getMoodColor(entry.mood).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(entry.leafAsset, width: 18, height: 18),
                            const SizedBox(width: 6),
                            Text(
                              entry.mood,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _getMoodColor(entry.mood),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Close button
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF7A827D),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  if (meaning.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        meaning,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontStyle: FontStyle.italic,
                          color: const Color(0xFF8A918D),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  // Date
                  Text(
                    entry.dateStr,
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Divider
                  Container(
                    width: 50,
                    height: 2.5,
                    decoration: BoxDecoration(
                      color: _getMoodColor(entry.mood),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Content
                  Text(
                    entry.content,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      height: 1.6,
                      color: const Color(0xFF4A504C),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getMoodPrefix(String mood) {
    switch (mood) {
      case "Calm / Peaceful":
      case "Growth & Learning":
      case "Peace":
        return "leaf_green";
      case "Happy / Loved":
      case "Happy & Joyful":
      case "Joy":
        return "leaf_pink";
      case "Neutral / Okay":
      case "Simple & Everyday":
      case "Reflection":
        return "leaf_beige";
      case "Sad / Difficult":
      case "Calm & Grateful":
      case "Gratitude":
        return "leaf_peach";
      default:
        return "leaf_green";
    }
  }

  String _formatJournalDate(DateTime dt) {
    final now = DateTime.now();
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final isYesterday = dt.year == now.year && dt.month == now.month && dt.day == now.day - 1;
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    final m = months[dt.month - 1];
    if (isToday) return "Today, $m ${dt.day}";
    if (isYesterday) return "Yesterday, $m ${dt.day}";
    return "$m ${dt.day}, ${dt.year}";
  }

  void _showAddEntrySheet() {
    final entryController = TextEditingController();
    String selectedMood = "Calm / Peaceful";
    int selectedShadeIndex = 1;
    String selectedAsset = "assets/images/leaf_green_1.png";
    DateTime selectedDate = DateTime.now();

    String getMoodExample(String mood) {
      switch (mood) {
        case "Calm / Peaceful":
          return "“I had a peaceful evening.” • Relaxed, grounded, content";
        case "Happy / Loved":
          return "“My daughter made me laugh today.” • Joy, affection, warmth";
        case "Neutral / Okay":
          return "“Went grocery shopping today.” • Ordinary, stable";
        case "Sad / Difficult":
          return "“I felt overwhelmed today.” • Difficult moments, low mood";
        default:
          return "";
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFFAF6EE),
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 24,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 28,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  // Center drag handle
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
                    "New Memory 🌿",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                  ),
                  Text(
                    "Add a memory leaf to your growing tree.",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFF6B726E),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Interactive Date Selector
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setModalState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFEEE8DF), width: 1.2),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_rounded, size: 16, color: Color(0xFF6E7E64)),
                              const SizedBox(width: 8),
                              Text(
                                "Date: ${_formatJournalDate(selectedDate)}",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2C3E2D),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            "Change 📅",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFDC6A73),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Multi-line Text Area
                  Container(
                    height: 120,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFEEE8DF), width: 1.5),
                    ),
                    child: TextField(
                      controller: entryController,
                      maxLines: null,
                      decoration: const InputDecoration(
                        hintText: "What are you feeling or thinking about today...",
                        hintStyle: TextStyle(color: Color(0xFFB0B9B4), fontSize: 14),
                        border: InputBorder.none,
                      ),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        color: const Color(0xFF2C3E2D),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Leaf Color / Mood Selection
                  Text(
                    "Choose Memory Color & Mood",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2C3E2D),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: _buildMoodChip(setModalState, "Calm / Peaceful", "assets/images/leaf_green_1.png", selectedMood, (m, a) {
                          setModalState(() {
                            selectedMood = m;
                            selectedAsset = "assets/images/${_getMoodPrefix(m)}_$selectedShadeIndex.png";
                          });
                        }),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMoodChip(setModalState, "Happy / Loved", "assets/images/leaf_pink_1.png", selectedMood, (m, a) {
                          setModalState(() {
                            selectedMood = m;
                            selectedAsset = "assets/images/${_getMoodPrefix(m)}_$selectedShadeIndex.png";
                          });
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMoodChip(setModalState, "Neutral / Okay", "assets/images/leaf_beige_1.png", selectedMood, (m, a) {
                          setModalState(() {
                            selectedMood = m;
                            selectedAsset = "assets/images/${_getMoodPrefix(m)}_$selectedShadeIndex.png";
                          });
                        }),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMoodChip(setModalState, "Sad / Difficult", "assets/images/leaf_peach_1.png", selectedMood, (m, a) {
                          setModalState(() {
                            selectedMood = m;
                            selectedAsset = "assets/images/${_getMoodPrefix(m)}_$selectedShadeIndex.png";
                          });
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Shade / Intensity selection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Memory Shade / Intensity",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C3E2D),
                        ),
                      ),
                      Text(
                        "Strong ➔ Soft",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF8A918D),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFEEE8DF), width: 1.2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(5, (shadeIdx) {
                        final shadeNum = shadeIdx + 1;
                        final assetPath = "assets/images/${_getMoodPrefix(selectedMood)}_$shadeNum.png";
                        final isShadeSelected = selectedShadeIndex == shadeNum;
                        final moodColor = _getMoodColor(selectedMood);

                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              selectedShadeIndex = shadeNum;
                              selectedAsset = assetPath;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isShadeSelected ? moodColor : Colors.transparent,
                                width: isShadeSelected ? 2.2 : 0,
                              ),
                              boxShadow: isShadeSelected
                                  ? [
                                      BoxShadow(
                                        color: moodColor.withValues(alpha: 0.3),
                                        blurRadius: 6,
                                        spreadRadius: 1,
                                      )
                                    ]
                                  : null,
                            ),
                            child: Image.asset(
                              assetPath,
                              width: 28,
                              height: 28,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Mood Helper description
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: _getMoodColor(selectedMood).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getMoodColor(selectedMood).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      getMoodExample(selectedMood),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF4A504C),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        if (entryController.text.trim().isEmpty) return;

                        setState(() {
                          _entries.add(
                            JournalEntry(
                              dateStr: _formatJournalDate(selectedDate),
                              content: entryController.text.trim(),
                              leafAsset: selectedAsset,
                              mood: selectedMood,
                            ),
                          );
                        });

                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
        width: 340,
        backgroundColor: const Color(0xFF2C3E2D),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            content: Text(
                              "A new leaf has grown on your memory tree! 🌿",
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
                        "Save Memory",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
        );
      },
    );
  }

  Widget _buildMoodChip(StateSetter setModalState, String mood, String asset, String currentMood, Function(String, String) onSelect) {
    final isSelected = mood == currentMood;
    final themeColor = _getMoodColor(mood);

    return GestureDetector(
      onTap: () {
        onSelect(mood, asset);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? themeColor.withValues(alpha: 0.15) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? themeColor : const Color(0xFFEEE8DF),
            width: isSelected ? 1.8 : 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(asset, width: 20, height: 20),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                mood,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? themeColor : const Color(0xFF6B726E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFAF6EE);
    const textColor = Color(0xFF2C3E2D);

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
              // Background organic blob (top-left)
              Positioned(
                top: -40,
                left: -35,
                width: 360,
                height: 360,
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

              // Background organic blob (bottom-right)
              Positioned(
                bottom: -20,
                right: -20,
                width: 330,
                height: 330,
                child: Opacity(
                  opacity: 0.25,
                  child: IgnorePointer(
                    child: Image.asset(
                      'assets/images/organic_blobs.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              // Main layout column
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 14),

                      // Navigation row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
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

                      const SizedBox(height: 18),

                      // Title
                      Text(
                        "your\njournal",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          height: 1.04,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Subtitle
                      Text(
                        "Watch your memories grow.",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF6B726E),
                        ),
                      ),

                      // Tree and leaves container
                      Expanded(
                        child: Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 16),
                            width: 360,
                            height: 490,
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final double containerWidth = constraints.maxWidth;
                                final double containerHeight = constraints.maxHeight;

                                // The tree image dimensions are 465 x 653.
                                const double imageWidth = 465.0;
                                const double imageHeight = 653.0;
                                const double imageRatio = imageWidth / imageHeight; // 0.712

                                final double containerRatio = containerWidth / containerHeight;

                                double actualTreeWidth;
                                double actualTreeHeight;
                                double treeLeftOffset;
                                double treeTopOffset;

                                if (imageRatio > containerRatio) {
                                  // Width-limited scaling
                                  actualTreeWidth = containerWidth;
                                  actualTreeHeight = containerWidth / imageRatio;
                                  treeLeftOffset = 0;
                                  treeTopOffset = containerHeight - actualTreeHeight; // bottom aligned
                                } else {
                                  // Height-limited scaling
                                  actualTreeHeight = containerHeight;
                                  actualTreeWidth = containerHeight * imageRatio;
                                  treeLeftOffset = (containerWidth - actualTreeWidth) / 2;
                                  treeTopOffset = 0;
                                }

                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    // The bare tree artwork
                                    Positioned.fill(
                                      child: Image.asset(
                                        'assets/images/bare_tree.png',
                                        fit: BoxFit.contain,
                                        alignment: Alignment.bottomCenter,
                                      ),
                                    ),

                                    // Leaves on branches
                                    ...List.generate(_entries.length, (index) {
                                      final entry = _entries[index];
                                      final coordIndex = index % _presetCoordinates.length;
                                      final preset = _presetCoordinates[coordIndex];

                                      // Calculate coordinates on the actual scaled image box
                                      final double left = treeLeftOffset + preset.x * actualTreeWidth;
                                      final double top = treeTopOffset + preset.y * actualTreeHeight;

                                      // Apply a slight jitter for items above 12 so they look like distinct clusters of leaves
                                      final double jitterX = index >= 12 ? (sin(index) * 10) : 0.0;
                                      final double jitterY = index >= 12 ? (cos(index) * 10) : 0.0;

                                      return Positioned(
                                        left: left + jitterX - 14, // offset half size (leaf size is 28)
                                        top: top + jitterY - 14,
                                        child: GestureDetector(
                                          onTap: () => _openEntryDetails(entry),
                                          child: MouseRegion(
                                            cursor: SystemMouseCursors.click,
                                            child: AnimatedContainer(
                                              duration: const Duration(milliseconds: 200),
                                              width: 28,
                                              height: 28,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                              ),
                                              child: Hero(
                                                tag: 'journal_leaf_$index',
                                                child: Image.asset(entry.leafAsset),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // FAB Dusty Rose Button for new entry
              Positioned(
                bottom: 36,
                right: 28,
                child: FloatingActionButton(
                  onPressed: _showAddEntrySheet,
                  backgroundColor: const Color(0xFFE07A7F), // Coral/pink FAB
                  elevation: 6,
                  shape: const CircleBorder(),
                  child: const Icon(Icons.add, color: Colors.white, size: 28),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
