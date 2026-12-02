import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_dashboard_screen.dart';
import '../models/journal_entry.dart';
import '../services/app_language_service.dart';
import '../services/journal_service.dart';
import '../widgets/language_toggle_pill.dart';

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

  static const int _leavesPerTree = 12;

  List<JournalEntry> _entries = [];
  StreamSubscription<List<JournalEntry>>? _journalSub;
  final PageController _treePageController = PageController();
  int _currentTreeIndex = 0;

  int get _treeCount => (_entries.length ~/ _leavesPerTree) + 1;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _journalSub?.cancel();
    _treePageController.dispose();
    super.dispose();
  }

  void _jumpToLatestTreeIfNeeded({bool animate = false}) {
    final targetPage = (_treeCount - 1).clamp(0, _treeCount - 1);
    if (_treePageController.hasClients) {
      if (animate) {
        _treePageController.animateToPage(
          targetPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      } else {
        _treePageController.jumpToPage(targetPage);
      }
    }
    _currentTreeIndex = targetPage;
  }

  Future<void> _loadEntries() async {
    final loaded = await JournalService.instance.getEntries();
    if (mounted) {
      setState(() {
        _entries = List.from(loaded);
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _jumpToLatestTreeIfNeeded();
      });
    }
    _journalSub = JournalService.instance.entriesStream.listen((updated) {
      if (mounted) {
        setState(() {
          _entries = List.from(updated);
          if (_currentTreeIndex >= _treeCount) {
            _currentTreeIndex = _treeCount - 1;
          }
        });
      }
    });
  }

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

  String _getMoodMeaning(String mood, [bool isUrdu = false]) {
    if (isUrdu) {
      switch (mood) {
        case "Calm / Peaceful":
          return "پرسکون، مطمئن اور ٹھہراؤ کا احساس";
        case "Happy / Loved":
          return "خوشی، اپنائیت، پیار اور شادمانی";
        case "Neutral / Okay":
          return "معمول کا دن، پرسکون اور متوازن";
        case "Sad / Difficult":
          return "بوجھل لمحات، جذبات کو سنبھالنے کا وقت";
        default:
          return "";
      }
    }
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

  String _getMoodLabel(String mood, [bool isUrdu = false]) {
    if (!isUrdu) return mood;
    switch (mood) {
      case "Calm / Peaceful":
        return "پرسکون";
      case "Happy / Loved":
        return "خوشگوار و پرامید";
      case "Neutral / Okay":
        return "معمول کے مطابق";
      case "Sad / Difficult":
        return "بوجھل / اداس";
      default:
        return mood;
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

  void _openEntryDetails(JournalEntry entry, [bool isUrdu = false]) {
    showDialog(
      context: context,
      builder: (context) {
        final meaning = _getMoodMeaning(entry.mood, isUrdu);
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
                              _getMoodLabel(entry.mood, isUrdu),
                              style: isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: _getMoodColor(entry.mood),
                                      height: 1.3,
                                    )
                                  : GoogleFonts.plusJakartaSans(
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
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 10,
                                fontStyle: FontStyle.italic,
                                color: const Color(0xFF8A918D),
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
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
                    _getDisplayDate(entry, isUrdu),
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2C3E2D),
                            height: 1.4,
                          )
                        : GoogleFonts.cormorantGaramond(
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
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 13,
                            height: 1.6,
                            color: const Color(0xFF4A504C),
                          )
                        : GoogleFonts.plusJakartaSans(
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

  String _getDisplayDate(JournalEntry entry, bool isUrdu) {
    if (isUrdu) {
      const urduMonths = ["جنوری", "فروری", "مارچ", "اپریل", "مئی", "جون", "جولائی", "اگست", "ستمبر", "اکتوبر", "نومبر", "دسمبر"];
      final now = DateTime.now();
      final dt = entry.dateTime;
      final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
      final isYesterday = dt.year == now.year && dt.month == now.month && dt.day == (now.day - 1);
      final m = urduMonths[dt.month - 1];
      if (isToday || entry.dateStr.toLowerCase().contains("today")) {
        return "آج، ${dt.day} $m";
      }
      if (isYesterday || entry.dateStr.toLowerCase().contains("yesterday")) {
        return "کل، ${dt.day} $m";
      }
      return "${dt.day} $m، ${dt.year}";
    } else {
      return _formatJournalDate(entry.dateTime, false);
    }
  }

  String _formatJournalDate(DateTime dt, [bool isUrdu = false]) {
    final now = DateTime.now();
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final isYesterday = dt.year == now.year && dt.month == now.month && dt.day == now.day - 1;
    if (isUrdu) {
      const urduMonths = ["جنوری", "فروری", "مارچ", "اپریل", "مئی", "جون", "جولائی", "اگست", "ستمبر", "اکتوبر", "نومبر", "دسمبر"];
      final m = urduMonths[dt.month - 1];
      if (isToday) return "آج، ${dt.day} $m";
      if (isYesterday) return "کل، ${dt.day} $m";
      return "${dt.day} $m، ${dt.year}";
    }
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    final m = months[dt.month - 1];
    if (isToday) return "Today, $m ${dt.day}";
    if (isYesterday) return "Yesterday, $m ${dt.day}";
    return "$m ${dt.day}, ${dt.year}";
  }

  void _showAddEntrySheet([bool isUrdu = false]) {
    final entryController = TextEditingController();
    String selectedMood = "Calm / Peaceful";
    int selectedShadeIndex = 1;
    String selectedAsset = "assets/images/leaf_green_1.png";
    DateTime selectedDate = DateTime.now();

    String getMoodExample(String mood) {
      if (isUrdu) {
        switch (mood) {
          case "Calm / Peaceful":
            return "”شام بہت پرسکون گزری۔“ • مطمئن اور پرسکون";
          case "Happy / Loved":
            return "”میری بچی نے آج مجھے کھلکھلا کر ہنسایا۔“ • خوشی و پیار";
          case "Neutral / Okay":
            return "”آج گھر کے کام نمٹائے۔“ • عام و معمول کا دن";
          case "Sad / Difficult":
            return "”آج طبیعت تھوڑی بوجھل محسوس ہوئی۔“ • دل سنبھالنے کے لمحات";
          default:
            return "";
        }
      }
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
                    isUrdu ? "نئی یاد 🌿" : "New Memory 🌿",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2C3E2D),
                            height: 1.3,
                          )
                        : GoogleFonts.cormorantGaramond(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2C3E2D),
                          ),
                  ),
                  Text(
                    isUrdu
                        ? "اپنے یادوں کے درخت پر ایک نیا پتہ شامل کریں۔"
                        : "Add a memory leaf to your growing tree.",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 11,
                            color: const Color(0xFF6B726E),
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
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
                                isUrdu
                                    ? "تاریخ: ${_formatJournalDate(selectedDate, isUrdu)}"
                                    : "Date: ${_formatJournalDate(selectedDate, isUrdu)}",
                                style: isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF2C3E2D),
                                        height: 1.3,
                                      )
                                    : GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF2C3E2D),
                                      ),
                              ),
                            ],
                          ),
                          Text(
                            isUrdu ? "تبدیل کریں 📅" : "Change 📅",
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFDC6A73),
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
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
                      decoration: InputDecoration(
                        hintText: isUrdu
                            ? "آج آپ کیسا محسوس کر رہی ہیں، دل کی بات یہاں لکھیں..."
                            : "What are you feeling or thinking about today...",
                        hintStyle: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(color: const Color(0xFFB0B9B4), fontSize: 11.5, height: 1.4)
                            : const TextStyle(color: Color(0xFFB0B9B4), fontSize: 14),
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
                    isUrdu ? "یاد کا رنگ اور کیفیت منتخب کریں" : "Choose Memory Color & Mood",
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2C3E2D),
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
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
                        }, isUrdu),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMoodChip(setModalState, "Happy / Loved", "assets/images/leaf_pink_1.png", selectedMood, (m, a) {
                          setModalState(() {
                            selectedMood = m;
                            selectedAsset = "assets/images/${_getMoodPrefix(m)}_$selectedShadeIndex.png";
                          });
                        }, isUrdu),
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
                        }, isUrdu),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMoodChip(setModalState, "Sad / Difficult", "assets/images/leaf_peach_1.png", selectedMood, (m, a) {
                          setModalState(() {
                            selectedMood = m;
                            selectedAsset = "assets/images/${_getMoodPrefix(m)}_$selectedShadeIndex.png";
                          });
                        }, isUrdu),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Shade / Intensity selection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isUrdu ? "یاد کی شدت اور گہرائی" : "Memory Shade / Intensity",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2C3E2D),
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2C3E2D),
                              ),
                      ),
                      Text(
                        isUrdu ? "گہرا ➔ ہلکا" : "Strong ➔ Soft",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF8A918D),
                                height: 1.3,
                              )
                            : GoogleFonts.plusJakartaSans(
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
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF4A504C),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF4A504C),
                            ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Save Button
                  StatefulBuilder(
                    builder: (btnCtx, setBtnState) {
                      bool isSaving = false;
                      return SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            final trimmed = entryController.text.trim();
                            if (isSaving || trimmed.isEmpty) {
                              return;
                            }
                            setBtnState(() => isSaving = true);

                            final newEntry = JournalEntry(
                              createdAt: selectedDate,
                              dateStr: _formatJournalDate(selectedDate, isUrdu),
                              content: trimmed,
                              leafAsset: selectedAsset,
                              mood: selectedMood,
                            );

                            // Dismiss the popup sheet immediately
                            final messenger = ScaffoldMessenger.of(this.context);
                            Navigator.of(btnCtx).pop();

                            // Persist locally & sync to Firestore; tree updates immediately via stream/state
                            JournalService.instance.saveEntry(newEntry).then((_) {
                              if (mounted) {
                                setState(() {
                                  _entries = List.from(
                                    JournalService.instance.currentEntries,
                                  );
                                });
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  if (mounted && _treePageController.hasClients) {
                                    final placedTreeIndex =
                                        ((_entries.length - 1) ~/ _leavesPerTree)
                                            .clamp(0, _treeCount - 1);
                                    _treePageController.animateToPage(
                                      placedTreeIndex,
                                      duration: const Duration(milliseconds: 350),
                                      curve: Curves.easeOutCubic,
                                    );
                                  }
                                });
                              }
                            });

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
                                      ? "آپ کے یادوں کے درخت پر ایک نیا خوبصورت پتہ اگ آیا ہے! 🌿"
                                      : "A new leaf has grown on your memory tree! 🌿",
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
                            backgroundColor: const Color(0xFF2C3E2D),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            isUrdu ? "یاد محفوظ کریں" : "Save Memory",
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
                      );
                    },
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

  Widget _buildMoodChip(StateSetter setModalState, String mood, String asset, String currentMood, Function(String, String) onSelect, [bool isUrdu = false]) {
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
                _getMoodLabel(mood, isUrdu),
                overflow: TextOverflow.ellipsis,
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 10,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? themeColor : const Color(0xFF6B726E),
                        height: 1.3,
                      )
                    : GoogleFonts.plusJakartaSans(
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

    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;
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
                          const LanguageTogglePill(isDarkHeader: false),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Title
                      Text(
                        isUrdu ? "آپ کی\nڈائری" : "your\njournal",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                                height: 1.35,
                              )
                            : GoogleFonts.cormorantGaramond(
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
                        isUrdu
                            ? "اپنی یادوں کے پودے کو پروان چڑھتے دیکھیں۔"
                            : "Watch your memories grow.",
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF6B726E),
                                height: 1.35,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF6B726E),
                              ),
                      ),

                      // Multi-Tree Swipeable Container (12 leaves per tree; sliding right reveals an empty tree when filled)
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: PageView.builder(
                                controller: _treePageController,
                                physics: const BouncingScrollPhysics(),
                                itemCount: _treeCount,
                                onPageChanged: (idx) {
                                  setState(() => _currentTreeIndex = idx);
                                },
                                itemBuilder: (context, treeIndex) {
                                  final start = treeIndex * _leavesPerTree;
                                  final end = min(start + _leavesPerTree, _entries.length);
                                  final treeEntries = start < _entries.length
                                      ? _entries.sublist(start, end)
                                      : const <JournalEntry>[];

                                  return Center(
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(vertical: 10),
                                      width: 360,
                                      height: 490,
                                      child: LayoutBuilder(
                                        builder: (context, constraints) {
                                          final double containerWidth = constraints.maxWidth;
                                          final double containerHeight = constraints.maxHeight;

                                          // The tree image dimensions are 465 x 653.
                                          const double imageWidth = 465.0;
                                          const double imageHeight = 653.0;
                                          const double imageRatio = imageWidth / imageHeight;

                                          final double containerRatio =
                                              containerWidth / containerHeight;

                                          double actualTreeWidth;
                                          double actualTreeHeight;
                                          double treeLeftOffset;
                                          double treeTopOffset;

                                          if (imageRatio > containerRatio) {
                                            actualTreeWidth = containerWidth;
                                            actualTreeHeight = containerWidth / imageRatio;
                                            treeLeftOffset = 0;
                                            treeTopOffset = containerHeight - actualTreeHeight;
                                          } else {
                                            actualTreeHeight = containerHeight;
                                            actualTreeWidth = containerHeight * imageRatio;
                                            treeLeftOffset =
                                                (containerWidth - actualTreeWidth) / 2;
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

                                              // Leaves on branches for this tree (up to 12)
                                              ...List.generate(treeEntries.length, (localIndex) {
                                                final entry = treeEntries[localIndex];
                                                final preset = _presetCoordinates[localIndex];

                                                final double left =
                                                    treeLeftOffset + preset.x * actualTreeWidth;
                                                final double top =
                                                    treeTopOffset + preset.y * actualTreeHeight;

                                                return Positioned(
                                                  left: left - 14,
                                                  top: top - 14,
                                                  child: GestureDetector(
                                                    onTap: () => _openEntryDetails(entry, isUrdu),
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
                                                          tag: 'journal_leaf_${treeIndex}_$localIndex',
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
                                  );
                                },
                              ),
                            ),
                            if (_treeCount > 1)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Icons.chevron_left_rounded,
                                        color: _currentTreeIndex > 0
                                            ? const Color(0xFF3E5943)
                                            : const Color(0xFF9EACA1),
                                      ),
                                      onPressed: _currentTreeIndex > 0
                                          ? () {
                                              _treePageController.previousPage(
                                                duration: const Duration(milliseconds: 300),
                                                curve: Curves.easeOutCubic,
                                              );
                                            }
                                          : null,
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFAF6EE).withValues(alpha: 0.9),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: const Color(0xFF829474).withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: Text(
                                        isUrdu
                                            ? "درخت ${_currentTreeIndex + 1} از $_treeCount"
                                            : "Tree ${_currentTreeIndex + 1} of $_treeCount",
                                        style: isUrdu
                                            ? GoogleFonts.notoNastaliqUrdu(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF233B27),
                                                height: 1.3,
                                              )
                                            : GoogleFonts.plusJakartaSans(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF233B27),
                                              ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.chevron_right_rounded,
                                        color: _currentTreeIndex < _treeCount - 1
                                            ? const Color(0xFF3E5943)
                                            : const Color(0xFF9EACA1),
                                      ),
                                      onPressed: _currentTreeIndex < _treeCount - 1
                                          ? () {
                                              _treePageController.nextPage(
                                                duration: const Duration(milliseconds: 300),
                                                curve: Curves.easeOutCubic,
                                              );
                                            }
                                          : null,
                                    ),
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

              // FAB Dusty Rose Button for new entry
              Positioned(
                bottom: 36,
                right: 28,
                child: FloatingActionButton(
                  onPressed: () => _showAddEntrySheet(isUrdu),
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
      },
    );
  }
}
