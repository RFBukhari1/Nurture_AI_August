import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/activity_catalogue.dart';
import '../models/activity.dart';
import '../repositories/activity_repository.dart';
import '../services/activity_recommendation_service.dart';
import '../utils/activity_icon_helper.dart';
import 'crisis_contacts_screen.dart';
import 'home_dashboard_screen.dart';
import 'initial_questionnaire_screen.dart';

/// Screen 8: Coping Toolkit & Personalized Activities ("take a moment for you")
///
/// Features:
/// - Three-section editorial structure: "For You" (Top 3), "Explore" (Categories), "Completed" (History).
/// - 100% Bilingual English / Urdu with interactive language toggle and RTL support.
/// - Uncompromising snapshot safety override with immediate crisis pathway support.
/// - Guided step-by-step modal with pulse animation and recommendation feedback logging.
/// - Retains botanical NurtureAI visual aesthetics (warm ivory, forest green, sage, organic blobs).
class ActivitiesScreen extends StatefulWidget {
  final String? userId;

  const ActivitiesScreen({super.key, this.userId});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final ActivityRecommendationService _recommendationService =
      ActivityRecommendationService();
  final ActivityRepository _activityRepository = LocalActivityRepository();

  final ScrollController _categoryScrollController = ScrollController();
  final ScrollController _forYouScrollController = ScrollController();
  final ScrollController _exploreScrollController = ScrollController();
  final ScrollController _completedScrollController = ScrollController();

  int _selectedTabIndex = 0; // 0: For You, 1: Explore, 2: Completed
  ActivityCategory _selectedExploreCategory = ActivityCategory.mood;
  bool _isUrdu = false;
  bool _isLoading = true;

  ActivityRecommendationResult? _recommendationResult;
  List<ActivityCompletion> _completionHistory = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _categoryScrollController.dispose();
    _forYouScrollController.dispose();
    _exploreScrollController.dispose();
    _completedScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final recResult =
          await _recommendationService.getRecommendations(userId: widget.userId);
      final history = await _activityRepository.getCompletionHistory(
        userId: widget.userId,
        limit: 50,
      );

      if (mounted) {
        setState(() {
          _recommendationResult = recResult;
          _completionHistory = history;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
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

  void _openActivitySheet(Activity activity, {String? reason}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) => _ActivityDetailSheet(
        activity: activity,
        isUrdu: _isUrdu,
        userId: widget.userId,
        recommendationReason: reason,
        onCompleted: () {
          _loadData(); // Reload recommendations and history
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              // LAYER 1: Background Texture Blob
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

              // LAYER 2: Botanical Leaves
              Positioned(
                top: 10,
                right: 0,
                height: 240,
                child: Image.asset(
                  'assets/images/botanical_leaves.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.topRight,
                ),
              ),

              // LAYER 3: Main Content Layout
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),

                    // Top Bar: Back Button & Language Toggle
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _InteractiveIconButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            onTap: _navigateBackToHome,
                          ),
                          _buildLanguageToggle(),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Editorial Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isUrdu
                                ? "اپنی ذات کے لیے\nچند لمحات"
                                : "take a\nmoment\nfor you",
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 42,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF233B27),
                              height: 1.05,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _recommendationResult?.localizedGreeting(_isUrdu) ??
                                (_isUrdu
                                    ? "آج اپنی ذات کے لیے ایک پرسکون لمحہ نکالیں۔"
                                    : "Gentle practices curated for your wellbeing today."),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF555C57),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Tab Selector: [ For You | Explore | Completed ]
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22.0),
                      child: _buildSegmentedTabBar(),
                    ),

                    const SizedBox(height: 12),

                    // Active Section Content
                    Expanded(
                      child: _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF233B27),
                              ),
                            )
                          : _buildSelectedTabContent(),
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

  // --- Header Language Toggle ---
  Widget _buildLanguageToggle() {
    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLanguageChip(label: 'EN', isActive: !_isUrdu, onSelect: () {
            setState(() => _isUrdu = false);
          }),
          _buildLanguageChip(label: 'اردو', isActive: _isUrdu, onSelect: () {
            setState(() => _isUrdu = true);
          }),
        ],
      ),
    );
  }

  Widget _buildLanguageChip({
    required String label,
    required bool isActive,
    required VoidCallback onSelect,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSelect,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF233B27) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.white : const Color(0xFF555C57),
          ),
        ),
      ),
    );
  }

  // --- Segmented Tab Bar ---
  Widget _buildSegmentedTabBar() {
    final tabs = [
      _isUrdu ? 'آپ کے لیے' : 'For You',
      _isUrdu ? 'تمام سرگرمیاں' : 'Explore',
      _isUrdu ? 'مکمل شدہ' : 'Completed',
    ];

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEBE4D8),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = _selectedTabIndex == index;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _selectedTabIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF233B27)
                          : const Color(0xFF6B726B),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // --- Tab Content Router ---
  Widget _buildSelectedTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildForYouSection();
      case 1:
        return _buildExploreSection();
      case 2:
        return _buildCompletedSection();
      default:
        return _buildForYouSection();
    }
  }

  // ===========================================================================
  // SECTION 1: FOR YOU (Top 3 Personalized Recommendations)
  // ===========================================================================
  Widget _buildForYouSection() {
    final rec = _recommendationResult;
    final topRecs = rec?.topRecommendations ?? [];

    return Scrollbar(
      controller: _forYouScrollController,
      thumbVisibility: true,
      child: ListView(
        controller: _forYouScrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(22.0, 8.0, 22.0, 60.0),
        children: [
        // Safety Pathway Banner (Prioritized at top if active safety concern is present)
        if (rec?.hasActiveSafetyConcern == true) _buildSafetyBanner(),

        // Unpersonalized Prompt (if user hasn't completed Initial Questionnaire)
        if (rec?.hasQuestionnaire == false) _buildNoQuestionnaireCard(),

        // Subtitle indicator
        if (topRecs.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Text(
              rec?.curationSubtitle(_isUrdu) ??
                  (_isUrdu
                      ? "آپ کی ضروریات کے مطابق منتخب کردہ:"
                      : "Based on what you've shared, these might feel useful today:"),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF5A665A),
              ),
            ),
          ),
          ...topRecs.map((recommended) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14.0),
              child: _PersonalizedActivityCard(
                activity: recommended.activity,
                explanation: recommended.localizedExplanation(_isUrdu),
                isUrdu: _isUrdu,
                onTap: () => _openActivitySheet(
                  recommended.activity,
                  reason: recommended.localizedExplanation(_isUrdu),
                ),
              ),
            );
          }),
        ] else ...[
          const SizedBox(height: 40),
          Center(
            child: Text(
              _isUrdu
                  ? "اس وقت کوئی تجویز دستیاب نہیں۔"
                  : "No recommendations available right now.",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                color: const Color(0xFF7A847B),
              ),
            ),
          ),
        ],

        const SizedBox(height: 24),
      ],
    ),
  );
}

  // Active Safety Pathway Banner
  Widget _buildSafetyBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFDC6A73).withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.support_agent_rounded,
                color: Color(0xFFB54D55),
                size: 24,
              ),
              const SizedBox(width: 10),
              Text(
                _isUrdu ? "مدد اور رہنمائی دستیاب ہے" : "Support Is Always Here",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFB54D55),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _recommendationResult?.safetyMessageEn ??
                (_isUrdu
                    ? "ہم آپ کے ساتھ ہیں اور آپ کی مدد چاہتے ہیں۔ براہ کرم ماہرین سے رابطہ کریں۔"
                    : "We hear you and want you to be supported. Reach out to dedicated maternal care right now."),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              height: 1.4,
              color: const Color(0xFF4C3B3C),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC6A73),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.phone_in_talk_rounded, size: 18),
              label: Text(
                _isUrdu ? "مدد کے وسائل دیکھیں" : "View Crisis & Support Contacts",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CrisisContactsScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Card inviting user to complete Initial Questionnaire
  Widget _buildNoQuestionnaireCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF829474).withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.spa_rounded,
                color: Color(0xFF3B533A),
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                _isUrdu ? "اپنا جائزہ مکمل کریں" : "Personalize Your Toolkit",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF233B27),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _isUrdu
                ? "اپنی ترجیحات اور ضروریات کے مطابق مشورے حاصل کرنے کے لیے مختصر ابتدائی جائزہ مکمل کریں۔"
                : "Complete your initial check-in so NurtureAI can tailor gentle coping activities to your specific needs.",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              height: 1.35,
              color: const Color(0xFF555C57),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF233B27),
                side: const BorderSide(color: Color(0xFF233B27), width: 1.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const InitialQuestionnaireScreen(),
                  ),
                ).then((_) => _loadData());
              },
              child: Text(
                _isUrdu ? "ابھی جائزہ لیں" : "Start 3-Minute Check-In",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SECTION 2: EXPLORE (All 35 Activities by Category)
  // ===========================================================================
  Widget _buildExploreSection() {
    final activities = ActivityCatalogue.getByCategory(_selectedExploreCategory);

    return Column(
      children: [
        // Horizontal Scrollable Category Chips with desktop navigation arrows
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0),
          child: Row(
            children: [
              _buildCategoryScrollBtn(
                icon: Icons.chevron_left_rounded,
                onTap: () => _scrollCategories(-150),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ListView.separated(
                    controller: _categoryScrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: ActivityCategory.values.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = ActivityCategory.values[index];
                      final isSelected = _selectedExploreCategory == cat;
                      final catColor = ActivityIconHelper.getCategoryColor(cat);

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() => _selectedExploreCategory = cat);
                          _autoScrollToCategoryIndex(index);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? catColor : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? catColor
                                  : const Color(0xFFDDD8CE),
                              width: 1.2,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: catColor.withValues(alpha: 0.28),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Center(
                            child: Text(
                              ActivityIconHelper.getCategoryLabel(cat,
                                  isUrdu: _isUrdu),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF2C332D),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _buildCategoryScrollBtn(
                icon: Icons.chevron_right_rounded,
                onTap: () => _scrollCategories(150),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Activities List for Selected Category with visible Scrollbar and 60px bottom padding
        Expanded(
          child: Scrollbar(
            controller: _exploreScrollController,
            thumbVisibility: true,
            child: ListView.separated(
              controller: _exploreScrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 60),
              itemCount: activities.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final act = activities[index];
                return _CompactActivityCard(
                  activity: act,
                  isUrdu: _isUrdu,
                  onTap: () => _openActivitySheet(act),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryScrollBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            icon,
            size: 18,
            color: const Color(0xFF233B27),
          ),
        ),
      ),
    );
  }

  void _scrollCategories(double offset) {
    if (!_categoryScrollController.hasClients) return;
    final target = (_categoryScrollController.offset + offset).clamp(
      0.0,
      _categoryScrollController.position.maxScrollExtent,
    );
    _categoryScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  void _autoScrollToCategoryIndex(int index) {
    if (!_categoryScrollController.hasClients) return;
    final targetOffset = (index * 95.0 - 50.0).clamp(
      0.0,
      _categoryScrollController.position.maxScrollExtent,
    );
    _categoryScrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  // ===========================================================================
  // SECTION 3: COMPLETED (Session History & User Feedback)
  // ===========================================================================
  Widget _buildCompletedSection() {
    if (_completionHistory.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.spa_outlined,
                size: 56,
                color: const Color(0xFF829474).withValues(alpha: 0.6),
              ),
              const SizedBox(height: 16),
              Text(
                _isUrdu ? "ابھی کوئی سرگرمی مکمل نہیں ہوئی" : "No Completed Sessions Yet",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF233B27),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isUrdu
                    ? "جب آپ کوئی سرگرمی مکمل کریں گی، وہ یہاں محفوظ ہو جائے گی۔"
                    : "Activities you complete will appear here with your personal reflection feedback.",
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: const Color(0xFF6B726B),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scrollbar(
      controller: _completedScrollController,
      thumbVisibility: true,
      child: ListView.separated(
        controller: _completedScrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 60),
      itemCount: _completionHistory.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final completion = _completionHistory[index];
        final activity = ActivityCatalogue.getById(completion.activityId);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              if (activity != null)
                ActivityIconHelper.buildSemanticIcon(
                  activity: activity,
                  size: 42,
                  iconSize: 20,
                )
              else
                const Icon(Icons.check_circle_outline, color: Color(0xFF233B27)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity?.localizedTitle(_isUrdu) ?? completion.activityId,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF233B27),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatCompletedDate(completion.completedAt),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: const Color(0xFF7A847B),
                      ),
                    ),
                  ],
                ),
              ),
              if (completion.feedback != null)
                _buildFeedbackBadge(completion.feedback!),
            ],
          ),
        );
      },
    ),
  );
}

  Widget _buildFeedbackBadge(String feedback) {
    String label = feedback;
    Color color = const Color(0xFF5E8B63);

    if (feedback == 'yes') {
      label = _isUrdu ? 'مفید رہا' : 'Helpful';
      color = const Color(0xFF5E8B63);
    } else if (feedback == 'a_little') {
      label = _isUrdu ? 'تھوڑا مفید' : 'A little';
      color = const Color(0xFFD48B68);
    } else if (feedback == 'not_really') {
      label = _isUrdu ? 'زیادہ نہیں' : 'Not really';
      color = const Color(0xFF8D7B9D);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  String _formatCompletedDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 60) {
      return _isUrdu ? "${diff.inMinutes} منٹ قبل" : "${diff.inMinutes}m ago";
    }
    if (diff.inHours < 24) {
      return _isUrdu ? "${diff.inHours} گھنٹے قبل" : "${diff.inHours}h ago";
    }
    return "${date.day}/${date.month}/${date.year}";
  }
}

// =============================================================================
// COMPONENT: Large Editorial Personalized Card (For You)
// =============================================================================
class _PersonalizedActivityCard extends StatefulWidget {
  final Activity activity;
  final String explanation;
  final bool isUrdu;
  final VoidCallback onTap;

  const _PersonalizedActivityCard({
    required this.activity,
    required this.explanation,
    required this.isUrdu,
    required this.onTap,
  });

  @override
  State<_PersonalizedActivityCard> createState() =>
      _PersonalizedActivityCardState();
}

class _PersonalizedActivityCardState extends State<_PersonalizedActivityCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final act = widget.activity;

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
        child: Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category & Duration Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: ActivityIconHelper.getCategoryColor(act.category)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      ActivityIconHelper.getCategoryLabel(act.category,
                          isUrdu: widget.isUrdu),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: ActivityIconHelper.getCategoryColor(act.category),
                      ),
                    ),
                  ),
                  Text(
                    "${act.estimatedMinutes} ${widget.isUrdu ? 'منٹ' : 'min'}",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6B726B),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Icon & Title Row
              Row(
                children: [
                  ActivityIconHelper.buildSemanticIcon(
                    activity: act,
                    size: 46,
                    iconSize: 22,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          act.localizedTitle(widget.isUrdu),
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF233B27),
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          act.localizedShortDescription(widget.isUrdu),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: const Color(0xFF555C57),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Human-readable explainable reason pill
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF6EE),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFE8E1D3),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 15,
                      color: Color(0xFF829474),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.explanation,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF555C57),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Start Session Button
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF233B27),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: widget.onTap,
                  child: Text(
                    widget.isUrdu ? "آغاز کریں" : "Start Activity",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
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
}

// =============================================================================
// COMPONENT: Compact Activity Card (Explore Section)
// =============================================================================
class _CompactActivityCard extends StatelessWidget {
  final Activity activity;
  final bool isUrdu;
  final VoidCallback onTap;

  const _CompactActivityCard({
    required this.activity,
    required this.isUrdu,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 84),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            ActivityIconHelper.buildSemanticIcon(
              activity: activity,
              size: 46,
              iconSize: 22,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.localizedTitle(isUrdu),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF233B27),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "${activity.estimatedMinutes} ${isUrdu ? 'منٹ' : 'min'} • ${activity.localizedShortDescription(isUrdu)}",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: const Color(0xFF6B726B),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF233B27),
                  width: 1.5,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Color(0xFF233B27),
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// COMPONENT: Guided Activity Detail Sheet & Feedback Logging
// =============================================================================
class _ActivityDetailSheet extends StatefulWidget {
  final Activity activity;
  final bool isUrdu;
  final String? userId;
  final String? recommendationReason;
  final VoidCallback onCompleted;

  const _ActivityDetailSheet({
    required this.activity,
    required this.isUrdu,
    this.userId,
    this.recommendationReason,
    required this.onCompleted,
  });

  @override
  State<_ActivityDetailSheet> createState() => _ActivityDetailSheetState();
}

class _ActivityDetailSheetState extends State<_ActivityDetailSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  final ActivityRepository _activityRepository = LocalActivityRepository();
  final ActivityRecommendationService _recommendationService = ActivityRecommendationService();

  DateTime? _startedAt;
  bool _isSessionActive = false;
  bool _showFeedbackScreen = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _startSession() {
    setState(() {
      _startedAt = DateTime.now();
      _isSessionActive = true;
    });
  }

  void _finishSession() {
    setState(() {
      _showFeedbackScreen = true;
    });
  }

  Future<void> _recordCompletionWithFeedback(String? feedback) async {
    setState(() => _isSaving = true);
    final now = DateTime.now();
    final started = _startedAt ?? now.subtract(const Duration(minutes: 3));
    final durationSec = now.difference(started).inSeconds;

    final completion = ActivityCompletion(
      completionId: 'comp_${DateTime.now().millisecondsSinceEpoch}',
      activityId: widget.activity.id,
      userId: widget.userId,
      startedAt: started,
      completedAt: now,
      durationSeconds: durationSec > 0 ? durationSec : 180,
      feedback: feedback,
      createdAt: now,
    );

    await _activityRepository.recordCompletion(completion);

    // Also persist to user's Firestore recommendation_history (cloud synced)
    try {
      await _recommendationService.recordActivityCompletion(
        activityId: widget.activity.id,
        userId: widget.userId,
        startedAt: started,
        completedAt: now,
        durationSeconds: durationSec > 0 ? durationSec : 180,
        feedback: feedback,
      );
    } catch (_) {}

    widget.onCompleted();

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isUrdu
                ? "آپ کی سرگرمی مکمل ہو گئی۔ شکریہ!"
                : "Activity recorded. Take care of yourself today!",
          ),
          backgroundColor: const Color(0xFF233B27),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final act = widget.activity;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      decoration: const BoxDecoration(
        color: Color(0xFFFAF6F0),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: _showFeedbackScreen
          ? _buildFeedbackModal()
          : _buildGuidanceView(act),
    );
  }

  // View 1: Step-by-Step Guidance
  Widget _buildGuidanceView(Activity act) {
    final steps = act.localizedSteps(widget.isUrdu);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top handle and close button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: ActivityIconHelper.getCategoryColor(act.category)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                ActivityIconHelper.getCategoryLabel(act.category,
                    isUrdu: widget.isUrdu),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ActivityIconHelper.getCategoryColor(act.category),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, color: Color(0xFF233B27)),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Title and Duration
        Row(
          children: [
            ActivityIconHelper.buildSemanticIcon(
              activity: act,
              size: 42,
              iconSize: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                act.localizedTitle(widget.isUrdu),
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF233B27),
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Full Description
        Text(
          act.localizedFullDescription(widget.isUrdu),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            height: 1.4,
            color: const Color(0xFF4C544E),
          ),
        ),

        const SizedBox(height: 16),

        // Interactive Pulse Visualizer
        Center(
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final scale = _isSessionActive
                  ? 1.0 + (_pulseController.value * 0.12)
                  : 1.0;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFF829474).withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      _isSessionActive
                          ? Icons.spa_rounded
                          : Icons.play_circle_outline_rounded,
                      color: const Color(0xFF233B27),
                      size: 34,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // Step-by-Step Instructions
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
            itemCount: steps.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: const BoxDecoration(
                      color: Color(0xFF233B27),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        "${index + 1}",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      steps[index],
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        height: 1.35,
                        color: const Color(0xFF2C332D),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        const SizedBox(height: 20),

        // Primary Action Button (Start / Complete)
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF233B27),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            onPressed: _isSessionActive ? _finishSession : _startSession,
            child: Text(
              _isSessionActive
                  ? (widget.isUrdu ? "مکمل کریں" : "Complete Session")
                  : (widget.isUrdu
                      ? "شروع کریں (${act.estimatedMinutes} منٹ)"
                      : "Start Session (${act.estimatedMinutes} min)"),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // View 2: User Feedback Modal ("Did this feel useful?")
  Widget _buildFeedbackModal() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: Color(0xFF5E8B63),
            size: 52,
          ),
          const SizedBox(height: 16),
          Text(
            widget.isUrdu ? "کیا یہ عمل مفید رہا؟" : "Did this feel useful?",
            style: GoogleFonts.cormorantGaramond(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF233B27),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.isUrdu
                ? "آپ کی رائے سے آئندہ تجاویز مزید بہتر ہوں گی۔"
                : "Your gentle feedback helps personalize future coping suggestions.",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              color: const Color(0xFF6B726B),
            ),
          ),
          const SizedBox(height: 24),

          // Feedback Buttons: A little, Yes, Not really
          if (_isSaving)
            const CircularProgressIndicator(color: Color(0xFF233B27))
          else ...[
            _buildFeedbackOption(
              label: widget.isUrdu ? "🙂 ہاں، مفید رہا" : "🙂 Yes, it helped",
              feedbackKey: 'yes',
              primaryColor: const Color(0xFF233B27),
            ),
            const SizedBox(height: 10),
            _buildFeedbackOption(
              label: widget.isUrdu ? "♡ تھوڑا سا سکون ملا" : "♡ A little bit",
              feedbackKey: 'a_little',
              primaryColor: const Color(0xFF829474),
            ),
            const SizedBox(height: 10),
            _buildFeedbackOption(
              label: widget.isUrdu ? "→ زیادہ نہیں" : "→ Not really for me",
              feedbackKey: 'not_really',
              primaryColor: const Color(0xFF8D7B9D),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFeedbackOption({
    required String label,
    required String feedbackKey,
    required Color primaryColor,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: primaryColor.withValues(alpha: 0.5), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () => _recordCompletionWithFeedback(feedbackKey),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF233B27),
          ),
        ),
      ),
    );
  }
}

// Interactive Icon Button
class _InteractiveIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _InteractiveIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  State<_InteractiveIconButton> createState() => _InteractiveIconButtonState();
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
        child: Container(
          width: 42,
          height: 42,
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
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}
