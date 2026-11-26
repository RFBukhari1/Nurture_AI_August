import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/activity_catalogue.dart';
import '../models/activity.dart';
import '../repositories/activity_repository.dart';
import '../services/activity_recommendation_service.dart';
import '../services/app_language_service.dart';
import '../services/tts_service.dart';
import '../utils/activity_icon_helper.dart';
import 'crisis_contacts_screen.dart';
import 'home_dashboard_screen.dart';
import 'initial_questionnaire_screen.dart';

/// Screen 8: Coping Toolkit & Personalized Activities ("take a moment for you")
///
/// Features:
/// - Three-section editorial structure: "For You" (Top 3), "Explore" (Categories), "Completed" (History).
/// - 100% Bilingual English / Urdu with interactive language toggle, RTL support, and TTS audio.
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
  final TtsService _ttsService = TtsService();

  final ScrollController _categoryScrollController = ScrollController();
  final ScrollController _forYouScrollController = ScrollController();
  final ScrollController _exploreScrollController = ScrollController();
  final ScrollController _completedScrollController = ScrollController();

  int _selectedTabIndex = 0; // 0: For You, 1: Explore, 2: Completed
  ActivityCategory _selectedExploreCategory = ActivityCategory.mood;
  bool _isUrdu = false;
  bool _isLoading = true;
  String? _playingText;

  ActivityRecommendationResult? _recommendationResult;
  List<ActivityCompletion> _completionHistory = [];

  @override
  void initState() {
    super.initState();
    _isUrdu = AppLanguageService.instance.isUrdu;
    _loadData();
  }

  @override
  void dispose() {
    _ttsService.stop();
    _categoryScrollController.dispose();
    _forYouScrollController.dispose();
    _exploreScrollController.dispose();
    _completedScrollController.dispose();
    super.dispose();
  }

  void _playSpeech(String text) {
    setState(() {
      if (_playingText == text) {
        _playingText = null;
        _ttsService.stop();
      } else {
        _playingText = text;
        _ttsService.speak(text, isUrdu: _isUrdu);
      }
    });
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
    _ttsService.stop();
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
    _ttsService.stop();
    setState(() => _playingText = null);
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
    const backgroundColor = Color(0xFFFAF6EE);

    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;
        _isUrdu = isUrdu;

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
              // --- Background Vectors ---
              Positioned(
                top: -45,
                left: -35,
                width: 420,
                height: 420,
                child: Opacity(
                  opacity: 0.55,
                  child: IgnorePointer(
                    child: Image.asset(
                      'assets/images/organic_blobs.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.topLeft,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 120,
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

              // LAYER 3: Main Continuous Content Layout
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 48.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      // Top Bar: Back Button, Header Audio Button & Language Toggle
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _InteractiveIconButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: _navigateBackToHome,
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Builder(
                                  builder: (context) {
                                    final headerSpeech = _isUrdu
                                        ? "اپنے لیے چند لمحات۔ ${_recommendationResult?.localizedGreeting(true) ?? 'آج تھوڑا سا وقت اپنے سکون کے لیے بھی نکالیں۔'}"
                                        : "Take a moment for you. ${_recommendationResult?.localizedGreeting(false) ?? 'Gentle practices curated for your wellbeing today.'}";
                                    final isHeaderPlaying =
                                        _playingText == headerSpeech;
                                    return GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => _playSpeech(headerSpeech),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 180),
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: isHeaderPlaying
                                              ? const Color(0xFF233B27)
                                              : Colors.white
                                                  .withValues(alpha: 0.30),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.55),
                                            width: 1.0,
                                          ),
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.volume_up_rounded,
                                            size: 18,
                                            color: isHeaderPlaying
                                                ? Colors.white
                                                : const Color(0xFF233B27),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 8),
                                _buildLanguageToggle(),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Editorial Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22.0),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 6.0,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              begin: _isUrdu
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              end: _isUrdu
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              stops: const [0.0, 0.68, 1.0],
                              colors: [
                                const Color(0xFFFAF6F0).withValues(alpha: 0.86),
                                const Color(0xFFFAF6F0).withValues(alpha: 0.58),
                                const Color(0xFFFAF6F0).withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: _isUrdu
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isUrdu
                                    ? "اپنے لیے\nچند لمحات"
                                    : "take a\nmoment\nfor you",
                                textAlign:
                                    _isUrdu ? TextAlign.right : TextAlign.left,
                                textDirection: _isUrdu
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                style: _isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF233B27),
                                        height: 1.55,
                                      )
                                    : GoogleFonts.cormorantGaramond(
                                        fontSize: 42,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF233B27),
                                        height: 1.05,
                                        letterSpacing: -0.4,
                                      ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _recommendationResult
                                        ?.localizedGreeting(_isUrdu) ??
                                    (_isUrdu
                                        ? "آج تھوڑا سا وقت اپنے سکون کے لیے بھی نکالیں۔"
                                        : "Gentle practices curated for your wellbeing today."),
                                textAlign:
                                    _isUrdu ? TextAlign.right : TextAlign.left,
                                textDirection: _isUrdu
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                style: _isUrdu
                                    ? GoogleFonts.notoNastaliqUrdu(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF3A433C),
                                        height: 1.75,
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
                      ),

                      const SizedBox(height: 18),

                      // Tab Selector: [ For You | Explore | Completed ]
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22.0),
                        child: _buildSegmentedTabBar(),
                      ),

                      const SizedBox(height: 14),

                      // Active Section Content flowing continuously
                      _isLoading
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 60.0),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF233B27),
                                ),
                              ),
                            )
                          : _buildSelectedTabContent(),
                    ],
                  ),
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

  // --- Header Language Toggle (Blended Translucent Pill) ---
  Widget _buildLanguageToggle() {
    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6F0).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.75),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLanguageChip(
            label: 'EN',
            isUrduChip: false,
            isActive: !_isUrdu,
            onSelect: () {
              if (_isUrdu) {
                _ttsService.stop();
                AppLanguageService.instance.setLanguage('en');
                setState(() {
                  _playingText = null;
                  _isUrdu = false;
                });
              }
            },
          ),
          _buildLanguageChip(
            label: 'اردو',
            isUrduChip: true,
            isActive: _isUrdu,
            onSelect: () {
              if (!_isUrdu) {
                _ttsService.stop();
                AppLanguageService.instance.setLanguage('ur');
                setState(() {
                  _playingText = null;
                  _isUrdu = true;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageChip({
    required String label,
    required bool isUrduChip,
    required bool isActive,
    required VoidCallback onSelect,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onSelect,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: isUrduChip ? 2 : 6,
        ),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF233B27) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            label,
            style: isUrduChip
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isActive ? Colors.white : const Color(0xFF3A433C),
                    height: 1.35,
                  )
                : GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isActive ? Colors.white : const Color(0xFF3A433C),
                  ),
          ),
        ),
      ),
    );
  }

  // --- Segmented Tab Bar (Soft Cream Gradient Veil Pill) ---
  Widget _buildSegmentedTabBar() {
    final tabs = [
      _isUrdu ? 'آپ کے لیے' : 'For You',
      _isUrdu ? 'سب دیکھیں' : 'Explore',
      _isUrdu ? 'مکمل کیے ہوئے' : 'Completed',
    ];

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: _isUrdu ? Alignment.centerRight : Alignment.centerLeft,
          end: _isUrdu ? Alignment.centerLeft : Alignment.centerRight,
          colors: [
            const Color(0xFFFAF6F0).withValues(alpha: 0.85),
            const Color(0xFFFAF6F0).withValues(alpha: 0.50),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.75),
          width: 1.0,
        ),
      ),
      child: Row(
        textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
        children: List.generate(tabs.length, (index) {
          final isSelected = _selectedTabIndex == index;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _ttsService.stop();
                setState(() {
                  _playingText = null;
                  _selectedTabIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.88)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    textDirection:
                        _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                    style: _isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 12.0,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF233B27)
                                : const Color(0xFF555C57),
                            height: 1.45,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF233B27)
                                : const Color(0xFF555C57),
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22.0),
      child: Column(
        crossAxisAlignment:
            _isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Safety Pathway Banner (Prioritized at top if active safety concern is present)
          if (rec?.hasActiveSafetyConcern == true) _buildSafetyBanner(),

          // Unpersonalized Prompt (if user hasn't completed Initial Questionnaire)
          if (rec?.hasQuestionnaire == false) _buildNoQuestionnaireCard(),

          // Subtitle indicator
          if (topRecs.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    begin:
                        _isUrdu ? Alignment.centerRight : Alignment.centerLeft,
                    end: _isUrdu ? Alignment.centerLeft : Alignment.centerRight,
                    stops: const [0.0, 0.72, 1.0],
                    colors: [
                      const Color(0xFFFAF6F0).withValues(alpha: 0.92),
                      const Color(0xFFFAF6F0).withValues(alpha: 0.75),
                      const Color(0xFFFAF6F0).withValues(alpha: 0.0),
                    ],
                  ),
                ),
                child: Text(
                  rec?.curationSubtitle(_isUrdu) ??
                      (_isUrdu
                          ? "آپ کی ضرورت کو دیکھتے ہوئے یہ چند کام آپ کے لیے چنے گئے ہیں:"
                          : "Based on what you've shared, these might feel useful today:"),
                  textAlign: _isUrdu ? TextAlign.right : TextAlign.left,
                  textDirection:
                      _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: _isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2C382E),
                          height: 1.75,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2C382E),
                        ),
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
                  playingText: _playingText,
                  onSpeak: _playSpeech,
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
                    ? "ابھی کوئی مشورہ موجود نہیں ہے۔"
                    : "No recommendations available right now.",
                textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: _isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 14,
                        color: const Color(0xFF7A847B),
                        height: 1.7,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        color: const Color(0xFF7A847B),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Active Safety Pathway Banner (Blended Translucent)
  Widget _buildSafetyBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFDC6A73).withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFDC6A73).withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            _isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
            children: [
              const Icon(
                Icons.support_agent_rounded,
                color: Color(0xFFB54D55),
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _isUrdu
                      ? "آپ اکیلی نہیں ہیں، مدد موجود ہے"
                      : "Support Is Always Here",
                  textAlign: _isUrdu ? TextAlign.right : TextAlign.left,
                  textDirection:
                      _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: _isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFB54D55),
                          height: 1.65,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFB54D55),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            (_isUrdu
                    ? _recommendationResult?.safetyMessageUr
                    : _recommendationResult?.safetyMessageEn) ??
                (_isUrdu
                    ? "ہم آپ کے ساتھ ہیں اور آپ کا خیال رکھنا چاہتے ہیں۔ پلیز ابھی کسی ماہر یا مددگار سے بات کریں۔"
                    : "We hear you and want you to be supported. Reach out to dedicated maternal care right now."),
            textAlign: _isUrdu ? TextAlign.right : TextAlign.left,
            textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
            style: _isUrdu
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 13,
                    height: 1.75,
                    color: const Color(0xFF4C3B3C),
                  )
                : GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    height: 1.4,
                    color: const Color(0xFF4C3B3C),
                  ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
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
                _isUrdu
                    ? "مدد اور رابطہ نمبر دیکھیں"
                    : "View Crisis & Support Contacts",
                textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: _isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      )
                    : GoogleFonts.plusJakartaSans(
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

  // Card inviting user to complete Initial Questionnaire (Soft Cream Gradient Veil)
  Widget _buildNoQuestionnaireCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: _isUrdu ? Alignment.centerRight : Alignment.centerLeft,
          end: _isUrdu ? Alignment.centerLeft : Alignment.centerRight,
          stops: const [0.0, 0.65, 1.0],
          colors: [
            const Color(0xFFF0E3CC).withValues(alpha: 0.94),
            const Color(0xFFFAF3E6).withValues(alpha: 0.82),
            const Color(0xFFFAF6F0).withValues(alpha: 0.32),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.80),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            _isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
            children: [
              const Icon(
                Icons.spa_rounded,
                color: Color(0xFF3B533A),
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _isUrdu
                      ? "اپنے لیے بہتر مشورے پائیں"
                      : "Personalize Your Toolkit",
                  textAlign: _isUrdu ? TextAlign.right : TextAlign.left,
                  textDirection:
                      _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: _isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF233B27),
                          height: 1.65,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF233B27),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _isUrdu
                ? "اپنی طبیعت اور ضرورت کے مطابق مشورے پانے کے لیے 3 منٹ کے آسان سوالات مکمل کریں۔"
                : "Complete your initial check-in so NurtureAI can tailor gentle coping activities to your specific needs.",
            textAlign: _isUrdu ? TextAlign.right : TextAlign.left,
            textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
            style: _isUrdu
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 12.5,
                    height: 1.75,
                    color: const Color(0xFF3A433C),
                  )
                : GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    height: 1.35,
                    color: const Color(0xFF3A433C),
                  ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.45),
                foregroundColor: const Color(0xFF233B27),
                side: const BorderSide(color: Color(0xFF233B27), width: 1.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const InitialQuestionnaireScreen(),
                      ),
                    )
                    .then((_) => _loadData());
              },
              child: Text(
                _isUrdu ? "سوالات شروع کریں" : "Start 3-Minute Check-In",
                textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: _isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      )
                    : GoogleFonts.plusJakartaSans(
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
    final activities =
        ActivityCatalogue.getByCategory(_selectedExploreCategory);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                  height: 46,
                  child: ListView.separated(
                    controller: _categoryScrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: ActivityCategory.values.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = ActivityCategory.values[index];
                      final isSelected = _selectedExploreCategory == cat;
                      final catColor =
                          ActivityIconHelper.getCategoryColor(cat);

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() => _selectedExploreCategory = cat);
                          _autoScrollToCategoryIndex(index);
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: _isUrdu ? 4 : 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? catColor
                                : const Color(0xFFFAF6F0)
                                    .withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? catColor
                                  : Colors.white.withValues(alpha: 0.75),
                              width: 1.0,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              ActivityIconHelper.getCategoryLabel(cat,
                                  isUrdu: _isUrdu),
                              textDirection: _isUrdu
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              style: _isUrdu
                                  ? GoogleFonts.notoNastaliqUrdu(
                                      fontSize: 12,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF233B27),
                                      height: 1.45,
                                    )
                                  : GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF233B27),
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

        // Activities List flowing continuously
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 6.0),
          itemCount: activities.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final act = activities[index];
            return _CompactActivityCard(
              activity: act,
              isUrdu: _isUrdu,
              playingText: _playingText,
              onSpeak: _playSpeech,
              onTap: () => _openActivitySheet(act),
            );
          },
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
          color: const Color(0xFFFAF6F0).withValues(alpha: 0.75),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.75),
            width: 1.0,
          ),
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
                _isUrdu
                    ? "ابھی تک کوئی سرگرمی پوری نہیں کی"
                    : "No Completed Sessions Yet",
                textAlign: TextAlign.center,
                textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: _isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF233B27),
                        height: 1.65,
                      )
                    : GoogleFonts.cormorantGaramond(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF233B27),
                      ),
              ),
              const SizedBox(height: 6),
              Text(
                _isUrdu
                    ? "جب آپ کوئی سرگرمی پوری کریں گی، تو وہ یہاں محفوظ ہو جائے گی۔"
                    : "Activities you complete will appear here with your personal reflection feedback.",
                textAlign: TextAlign.center,
                textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: _isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 13,
                        color: const Color(0xFF3A433C),
                        height: 1.75,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: const Color(0xFF3A433C),
                      ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 8.0),
      itemCount: _completionHistory.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final completion = _completionHistory[index];
        final activity = ActivityCatalogue.getById(completion.activityId);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: _isUrdu ? Alignment.centerRight : Alignment.centerLeft,
              end: _isUrdu ? Alignment.centerLeft : Alignment.centerRight,
              stops: const [0.0, 0.70, 1.0],
              colors: [
                const Color(0xFFFAF6F0).withValues(alpha: 0.90),
                const Color(0xFFFAF6F0).withValues(alpha: 0.72),
                const Color(0xFFFAF6F0).withValues(alpha: 0.25),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.75),
              width: 1.0,
            ),
          ),
          child: Row(
            textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
            children: [
              if (activity != null)
                ActivityIconHelper.buildSemanticIcon(
                  activity: activity,
                  size: 42,
                  iconSize: 20,
                )
              else
                const Icon(Icons.check_circle_outline,
                    color: Color(0xFF233B27)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: _isUrdu
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity?.localizedTitle(_isUrdu) ??
                          completion.activityId,
                      textAlign: _isUrdu ? TextAlign.right : TextAlign.left,
                      textDirection:
                          _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                      style: _isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF233B27),
                              height: 1.65,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF233B27),
                            ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatCompletedDate(completion.completedAt),
                      textAlign: _isUrdu ? TextAlign.right : TextAlign.left,
                      textDirection:
                          _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                      style: _isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11.5,
                              color: const Color(0xFF7A847B),
                              height: 1.6,
                            )
                          : GoogleFonts.plusJakartaSans(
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
    );
  }

  Widget _buildFeedbackBadge(String feedback) {
    String label = feedback;
    Color color = const Color(0xFF5E8B63);

    if (feedback == 'yes') {
      label = _isUrdu ? 'اچھا لگا' : 'Helpful';
      color = const Color(0xFF5E8B63);
    } else if (feedback == 'a_little') {
      label = _isUrdu ? 'تھوڑا سکون ملا' : 'A little';
      color = const Color(0xFFD48B68);
    } else if (feedback == 'not_really') {
      label = _isUrdu ? 'خاص نہیں' : 'Not really';
      color = const Color(0xFF8D7B9D);
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10,
        vertical: _isUrdu ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
        style: _isUrdu
            ? GoogleFonts.notoNastaliqUrdu(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.5,
              )
            : GoogleFonts.plusJakartaSans(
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
      return _isUrdu ? "${diff.inMinutes} منٹ پہلے" : "${diff.inMinutes}m ago";
    }
    if (diff.inHours < 24) {
      return _isUrdu ? "${diff.inHours} گھنٹے پہلے" : "${diff.inHours}h ago";
    }
    return "${date.day}/${date.month}/${date.year}";
  }
}

// =============================================================================
// COMPONENT: Large Editorial Personalized Card (For You) — Blended Translucent
// =============================================================================
class _PersonalizedActivityCard extends StatefulWidget {
  final Activity activity;
  final String explanation;
  final bool isUrdu;
  final VoidCallback onTap;
  final String? playingText;
  final ValueChanged<String> onSpeak;

  const _PersonalizedActivityCard({
    required this.activity,
    required this.explanation,
    required this.isUrdu,
    required this.onTap,
    required this.playingText,
    required this.onSpeak,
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
    final speechText =
        '${act.localizedTitle(widget.isUrdu)}. ${act.localizedShortDescription(widget.isUrdu)}. ${widget.explanation}';
    final isPlaying = widget.playingText == speechText;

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
            gradient: LinearGradient(
              begin:
                  widget.isUrdu ? Alignment.centerRight : Alignment.centerLeft,
              end: widget.isUrdu ? Alignment.centerLeft : Alignment.centerRight,
              stops: const [0.0, 0.65, 1.0],
              colors: [
                const Color(0xFFF0E3CC).withValues(alpha: 0.94),
                const Color(0xFFFAF3E6).withValues(alpha: 0.82),
                const Color(0xFFFAF6F0).withValues(alpha: 0.30),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.82),
              width: 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: widget.isUrdu
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              // Category & Duration + Audio Row
              Row(
                textDirection:
                    widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: widget.isUrdu ? 2 : 3,
                    ),
                    decoration: BoxDecoration(
                      color: ActivityIconHelper.getCategoryColor(act.category)
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      ActivityIconHelper.getCategoryLabel(act.category,
                          isUrdu: widget.isUrdu),
                      textDirection:
                          widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                      style: widget.isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: ActivityIconHelper.getCategoryColor(
                                  act.category),
                              height: 1.5,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: ActivityIconHelper.getCategoryColor(
                                  act.category),
                            ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection:
                        widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                    children: [
                      Text(
                        "${act.estimatedMinutes} ${widget.isUrdu ? 'منٹ' : 'min'}",
                        textDirection: widget.isUrdu
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: widget.isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF3A433C),
                                height: 1.5,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF3A433C),
                              ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => widget.onSpeak(speechText),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isPlaying
                                ? const Color(0xFF233B27)
                                : Colors.white.withValues(alpha: 0.65),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isPlaying
                                  ? const Color(0xFF233B27)
                                  : Colors.white.withValues(alpha: 0.85),
                              width: 1.0,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.volume_up_rounded,
                              size: 16,
                              color: isPlaying
                                  ? Colors.white
                                  : const Color(0xFF233B27),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Icon & Title Row
              Row(
                textDirection:
                    widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  ActivityIconHelper.buildSemanticIcon(
                    activity: act,
                    size: 46,
                    iconSize: 22,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: widget.isUrdu
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Text(
                          act.localizedTitle(widget.isUrdu),
                          textAlign:
                              widget.isUrdu ? TextAlign.right : TextAlign.left,
                          textDirection: widget.isUrdu
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style: widget.isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF233B27),
                                  height: 1.65,
                                )
                              : GoogleFonts.cormorantGaramond(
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
                          textAlign:
                              widget.isUrdu ? TextAlign.right : TextAlign.left,
                          textDirection: widget.isUrdu
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style: widget.isUrdu
                              ? GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 12.5,
                                  color: const Color(0xFF3A433C),
                                  height: 1.7,
                                )
                              : GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: const Color(0xFF3A433C),
                                  height: 1.3,
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Human-readable explainable reason flowing directly without a nested compartment box
              Row(
                textDirection:
                    widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 15,
                      color: Color(0xFF5E7352),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.explanation,
                      textAlign:
                          widget.isUrdu ? TextAlign.right : TextAlign.left,
                      textDirection:
                          widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                      style: widget.isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3A433C),
                              height: 1.7,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3A433C),
                            ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Start Session Button
              SizedBox(
                width: double.infinity,
                height: 44,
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
                    widget.isUrdu ? "شروع کریں" : "Start Activity",
                    textDirection:
                        widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                    style: widget.isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                          )
                        : GoogleFonts.plusJakartaSans(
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
// COMPONENT: Compact Activity Card (Explore Section) — Soft Cream Gradient Veil
// =============================================================================
class _CompactActivityCard extends StatelessWidget {
  final Activity activity;
  final bool isUrdu;
  final VoidCallback onTap;
  final String? playingText;
  final ValueChanged<String> onSpeak;

  const _CompactActivityCard({
    required this.activity,
    required this.isUrdu,
    required this.onTap,
    required this.playingText,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    final speechText =
        '${activity.localizedTitle(isUrdu)}. ${activity.localizedShortDescription(isUrdu)}';
    final isPlaying = playingText == speechText;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 84),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: isUrdu ? Alignment.centerRight : Alignment.centerLeft,
            end: isUrdu ? Alignment.centerLeft : Alignment.centerRight,
            stops: const [0.0, 0.65, 1.0],
            colors: [
              const Color(0xFFF0E3CC).withValues(alpha: 0.94),
              const Color(0xFFFAF3E6).withValues(alpha: 0.82),
              const Color(0xFFFAF6F0).withValues(alpha: 0.30),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.82),
            width: 1.0,
          ),
        ),
        child: Row(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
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
                crossAxisAlignment:
                    isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.localizedTitle(isUrdu),
                    textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                    textDirection:
                        isUrdu ? TextDirection.rtl : TextDirection.ltr,
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF233B27),
                            height: 1.65,
                          )
                        : GoogleFonts.plusJakartaSans(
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
                    textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                    textDirection:
                        isUrdu ? TextDirection.rtl : TextDirection.ltr,
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 12,
                            color: const Color(0xFF3A433C),
                            height: 1.7,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: const Color(0xFF3A433C),
                            height: 1.35,
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSpeak(speechText),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isPlaying
                      ? const Color(0xFF233B27)
                      : Colors.white.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isPlaying
                        ? const Color(0xFF233B27)
                        : Colors.white.withValues(alpha: 0.7),
                    width: 1.0,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.volume_up_rounded,
                    color: isPlaying ? Colors.white : const Color(0xFF233B27),
                    size: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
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
  final TtsService _ttsService = TtsService();
  String? _playingText;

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
    _ttsService.stop();
    _pulseController.dispose();
    super.dispose();
  }

  void _playSpeech(String text) {
    setState(() {
      if (_playingText == text) {
        _playingText = null;
        _ttsService.stop();
      } else {
        _playingText = text;
        _ttsService.speak(text, isUrdu: widget.isUrdu);
      }
    });
  }

  void _startSession() {
    setState(() {
      _startedAt = DateTime.now();
      _isSessionActive = true;
    });
  }

  void _finishSession() {
    _ttsService.stop();
    setState(() {
      _playingText = null;
      _showFeedbackScreen = true;
    });
  }

  Future<void> _recordCompletionWithFeedback(String? feedback) async {
    _ttsService.stop();
    setState(() {
      _playingText = null;
      _isSaving = true;
    });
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
    widget.onCompleted();

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
        width: 340,
        content: Text(
            widget.isUrdu
                ? "شاباش! آپ نے اپنے لیے وقت نکالا۔"
                : "Activity recorded. Take care of yourself today!",
            textDirection:
                widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
            style: widget.isUrdu
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 13.5,
                    color: Colors.white,
                    height: 1.6,
                  )
                : GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.white,
                  ),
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
    final fullGuideSpeech =
        '${act.localizedTitle(widget.isUrdu)}. ${act.localizedFullDescription(widget.isUrdu)}. ${steps.join(" ")}';
    final isFullPlaying = _playingText == fullGuideSpeech;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          widget.isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        // Top handle, audio button, and close button
        Row(
          textDirection: widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: widget.isUrdu ? 2 : 3,
              ),
              decoration: BoxDecoration(
                color: ActivityIconHelper.getCategoryColor(act.category)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                ActivityIconHelper.getCategoryLabel(act.category,
                    isUrdu: widget.isUrdu),
                textDirection:
                    widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: widget.isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color:
                            ActivityIconHelper.getCategoryColor(act.category),
                        height: 1.5,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color:
                            ActivityIconHelper.getCategoryColor(act.category),
                      ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _playSpeech(fullGuideSpeech),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isFullPlaying
                          ? const Color(0xFF233B27)
                          : const Color(0xFF233B27).withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.volume_up_rounded,
                        size: 18,
                        color: isFullPlaying
                            ? Colors.white
                            : const Color(0xFF233B27),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon:
                      const Icon(Icons.close_rounded, color: Color(0xFF233B27)),
                  onPressed: () {
                    _ttsService.stop();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Title and Duration
        Row(
          textDirection: widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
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
                textAlign: widget.isUrdu ? TextAlign.right : TextAlign.left,
                textDirection:
                    widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: widget.isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF233B27),
                        height: 1.65,
                      )
                    : GoogleFonts.cormorantGaramond(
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
          textAlign: widget.isUrdu ? TextAlign.right : TextAlign.left,
          textDirection: widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
          style: widget.isUrdu
              ? GoogleFonts.notoNastaliqUrdu(
                  fontSize: 13.5,
                  height: 1.8,
                  color: const Color(0xFF4C544E),
                )
              : GoogleFonts.plusJakartaSans(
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

        // Step-by-Step Instructions with per-step audio button
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
            itemCount: steps.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final stepText = steps[index];
              final isStepPlaying = _playingText == stepText;
              return Row(
                textDirection:
                    widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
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
                      stepText,
                      textAlign:
                          widget.isUrdu ? TextAlign.right : TextAlign.left,
                      textDirection:
                          widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                      style: widget.isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 13,
                              height: 1.75,
                              color: const Color(0xFF2C332D),
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              height: 1.35,
                              color: const Color(0xFF2C332D),
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _playSpeech(stepText),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 28,
                      height: 28,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: isStepPlaying
                            ? const Color(0xFF233B27)
                            : const Color(0xFF233B27).withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.volume_up_rounded,
                          size: 14,
                          color: isStepPlaying
                              ? Colors.white
                              : const Color(0xFF233B27),
                        ),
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
                  ? (widget.isUrdu ? "پورا ہو گیا" : "Complete Session")
                  : (widget.isUrdu
                      ? "شروع کریں (${act.estimatedMinutes} منٹ)"
                      : "Start Session (${act.estimatedMinutes} min)"),
              textDirection:
                  widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
              style: widget.isUrdu
                  ? GoogleFonts.notoNastaliqUrdu(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    )
                  : GoogleFonts.plusJakartaSans(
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
    final promptSpeech = widget.isUrdu
        ? "کیا اس سے آپ کو اچھا لگا؟ آپ کے بتانے سے ہم آئندہ آپ کے لیے اور بہتر چیزیں چن سکیں گے۔"
        : "Did this feel useful? Your gentle feedback helps personalize future coping suggestions.";
    final isPromptPlaying = _playingText == promptSpeech;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            textDirection:
                widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
            children: [
              Flexible(
                child: Text(
                  widget.isUrdu
                      ? "کیا اس سے آپ کو اچھا لگا؟"
                      : "Did this feel useful?",
                  textAlign: TextAlign.center,
                  textDirection:
                      widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: widget.isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF233B27),
                          height: 1.65,
                        )
                      : GoogleFonts.cormorantGaramond(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF233B27),
                        ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _playSpeech(promptSpeech),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isPromptPlaying
                        ? const Color(0xFF233B27)
                        : const Color(0xFF233B27).withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.volume_up_rounded,
                      size: 16,
                      color: isPromptPlaying
                          ? Colors.white
                          : const Color(0xFF233B27),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.isUrdu
                ? "آپ کے بتانے سے ہم آئندہ آپ کے لیے اور بہتر چیزیں چن سکیں گے۔"
                : "Your gentle feedback helps personalize future coping suggestions.",
            textAlign: TextAlign.center,
            textDirection:
                widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
            style: widget.isUrdu
                ? GoogleFonts.notoNastaliqUrdu(
                    fontSize: 13,
                    color: const Color(0xFF6B726B),
                    height: 1.75,
                  )
                : GoogleFonts.plusJakartaSans(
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
              label: widget.isUrdu ? "🙂 ہاں، اچھا لگا" : "🙂 Yes, it helped",
              speechLabel: widget.isUrdu ? "ہاں، اچھا لگا" : "Yes, it helped",
              feedbackKey: 'yes',
              primaryColor: const Color(0xFF233B27),
            ),
            const SizedBox(height: 10),
            _buildFeedbackOption(
              label:
                  widget.isUrdu ? "♡ تھوڑا سا سکون ملا" : "♡ A little bit",
              speechLabel:
                  widget.isUrdu ? "تھوڑا سا سکون ملا" : "A little bit",
              feedbackKey: 'a_little',
              primaryColor: const Color(0xFF829474),
            ),
            const SizedBox(height: 10),
            _buildFeedbackOption(
              label: widget.isUrdu ? "→ کچھ خاص نہیں" : "→ Not really for me",
              speechLabel:
                  widget.isUrdu ? "کچھ خاص نہیں" : "Not really for me",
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
    required String speechLabel,
    required String feedbackKey,
    required Color primaryColor,
  }) {
    final isOptionPlaying = _playingText == speechLabel;
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side:
              BorderSide(color: primaryColor.withValues(alpha: 0.5), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () => _recordCompletionWithFeedback(feedbackKey),
        child: Row(
          textDirection: widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(width: 30),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                textDirection:
                    widget.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                style: widget.isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF233B27),
                        height: 1.55,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF233B27),
                      ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _playSpeech(speechLabel),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: isOptionPlaying
                      ? const Color(0xFF233B27)
                      : const Color(0xFF233B27).withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.volume_up_rounded,
                    size: 15,
                    color: isOptionPlaying
                        ? Colors.white
                        : const Color(0xFF233B27),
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
            color: Colors.white.withValues(alpha: 0.30),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.55),
              width: 1.0,
            ),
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
