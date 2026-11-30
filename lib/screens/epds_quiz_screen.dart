import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'epds_result_screen.dart';
import '../services/epds_scoring_service.dart';
import '../services/epds_service.dart';
import '../repositories/epds_repository.dart';
import '../services/tts_service.dart';
import '../services/app_language_service.dart';
import '../services/notification_service.dart';

/// Single EPDS Option model
class EpdsOption {
  final String text;
  final String urduText;
  final String emoji;
  final int points;

  const EpdsOption({
    required this.text,
    required this.urduText,
    required this.emoji,
    required this.points,
  });
}

/// Single EPDS Question model
class EpdsQuestion {
  final int id;
  final String question;
  final String urduQuestion;
  final IconData icon;
  final List<EpdsOption> options;

  const EpdsQuestion({
    required this.id,
    required this.question,
    required this.urduQuestion,
    required this.icon,
    required this.options,
  });

  /// Scene background illustration for this question (Q1..Q10)
  String get backgroundAsset => 'assets/images/epds_wide_q$id.png';

  /// Custom illustrated mood emoji asset for an option based on question group & points (0..3)
  String optionEmojiAsset(int points) {
    final clampedPts = points.clamp(0, 3);
    if (id <= 2) {
      return 'assets/images/epds_icon_q1_2_pts$clampedPts.png';
    } else if (id <= 5) {
      return 'assets/images/epds_icon_q3_5_pts$clampedPts.png';
    } else if (id <= 9) {
      return 'assets/images/epds_icon_q6_9_pts$clampedPts.png';
    } else {
      return 'assets/images/epds_icon_q10_pts$clampedPts.png';
    }
  }
}

/// The 10 standard EPDS questions with exact wording & scoring (Bilingual English & Urdu)
const List<EpdsQuestion> kEpdsQuestions = [
  EpdsQuestion(
    id: 1,
    question: "I have been able to laugh and see the funny side of things",
    urduQuestion: "میں کھل کر ہنس پائی ہوں اور باتوں میں خوشی محسوس کر سکی ہوں",
    icon: Icons.emoji_emotions_rounded,
    options: [
      EpdsOption(
        text: "As much as I always could",
        urduText: "جتنا پہلے ہنستی تھی",
        emoji: "😄",
        points: 0,
      ),
      EpdsOption(
        text: "Not quite so much now",
        urduText: "اب اتنا نہیں",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "Definitely not so much now",
        urduText: "اب پہلے سے کافی کم",
        emoji: "😐",
        points: 2,
      ),
      EpdsOption(
        text: "Not at all",
        urduText: "بالکل بھی نہیں",
        emoji: "😔",
        points: 3,
      ),
    ],
  ),
  EpdsQuestion(
    id: 2,
    question: "I have looked forward with enjoyment to things",
    urduQuestion: "مجھے اچھی باتوں اور کاموں کا شوق اور خوشی رہی ہے",
    icon: Icons.auto_awesome_rounded,
    options: [
      EpdsOption(
        text: "As much as I ever did",
        urduText: "جتنی پہلے ہوتی تھی",
        emoji: "😊",
        points: 0,
      ),
      EpdsOption(
        text: "Rather less than I used to",
        urduText: "پہلے سے تھوڑا کم",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "Definitely less than I used to",
        urduText: "پہلے سے کافی کم",
        emoji: "😕",
        points: 2,
      ),
      EpdsOption(
        text: "Hardly at all",
        urduText: "بالکل نہ ہونے کے برابر",
        emoji: "😞",
        points: 3,
      ),
    ],
  ),
  EpdsQuestion(
    id: 3,
    question: "I have felt scared or panicky for no very good reason",
    urduQuestion: "مجھے بلاوجہ ڈر یا گھبراہٹ محسوس ہوئی ہے",
    icon: Icons.notifications_active_rounded,
    options: [
      EpdsOption(
        text: "Yes, quite a lot",
        urduText: "ہاں، بہت زیادہ",
        emoji: "😰",
        points: 3,
      ),
      EpdsOption(
        text: "Yes, sometimes",
        urduText: "ہاں، کبھی کبھی",
        emoji: "😟",
        points: 2,
      ),
      EpdsOption(
        text: "No, not much",
        urduText: "نہیں، کچھ خاص نہیں",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "No, not at all",
        urduText: "نہیں، بالکل بھی نہیں",
        emoji: "😌",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 4,
    question: "I have blamed myself unnecessarily when things went wrong",
    urduQuestion: "کچھ بھی غلط ہونے پر میں نے بلاوجہ خود کو ہی قصوروار سمجھا ہے",
    icon: Icons.psychology_alt_rounded,
    options: [
      EpdsOption(
        text: "Yes, most of the time",
        urduText: "ہاں، زیادہ تر وقت",
        emoji: "😣",
        points: 3,
      ),
      EpdsOption(
        text: "Yes, some of the time",
        urduText: "ہاں، کبھی کبھی",
        emoji: "🙁",
        points: 2,
      ),
      EpdsOption(
        text: "Not very often",
        urduText: "بہت کم",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "No, never",
        urduText: "نہیں، کبھی بھی نہیں",
        emoji: "😌",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 5,
    question: "I have been anxious or worried for no good reason",
    urduQuestion: "میں کسی وجہ کے بغیر ہی پریشان یا بے چین رہی ہوں",
    icon: Icons.psychology_rounded,
    options: [
      EpdsOption(
        text: "No, not at all",
        urduText: "نہیں، بالکل بھی نہیں",
        emoji: "😌",
        points: 0,
      ),
      EpdsOption(
        text: "Hardly ever",
        urduText: "بہت ہی کم",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "Yes, sometimes",
        urduText: "ہاں، کبھی کبھی",
        emoji: "😟",
        points: 2,
      ),
      EpdsOption(
        text: "Yes, very often",
        urduText: "ہاں، اکثر",
        emoji: "😰",
        points: 3,
      ),
    ],
  ),
  EpdsQuestion(
    id: 6,
    question: "Things have been getting on top of me",
    urduQuestion: "مجھے لگا ہے کہ کام اور ذمہ داریاں مجھ سے سنبھالی نہیں جا رہیں",
    icon: Icons.waves_rounded,
    options: [
      EpdsOption(
        text: "Yes, most of the time I haven't coped at all",
        urduText: "ہاں، زیادہ تر وقت مجھ سے کچھ بھی نہیں سنبھالا گیا",
        emoji: "😫",
        points: 3,
      ),
      EpdsOption(
        text: "Yes, sometimes I haven't coped as well",
        urduText: "ہاں، کبھی کبھی میں ٹھیک سے نہیں سنبھال پائی",
        emoji: "😣",
        points: 2,
      ),
      EpdsOption(
        text: "No, most of the time I have coped well",
        urduText: "نہیں، زیادہ تر میں نے سب ٹھیک سے سنبھال لیا",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "No, I have been coping as well as ever",
        urduText: "نہیں، میں پہلے کی طرح سب کچھ آرام سے سنبھال رہی ہوں",
        emoji: "😊",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 7,
    question: "I have been so unhappy that I have had difficulty sleeping",
    urduQuestion: "میں اتنی اداس یا پریشان رہی ہوں کہ مجھے ٹھیک سے نیند نہیں آئی",
    icon: Icons.bedtime_rounded,
    options: [
      EpdsOption(
        text: "Yes, most of the time",
        urduText: "ہاں، زیادہ تر وقت",
        emoji: "😫",
        points: 3,
      ),
      EpdsOption(
        text: "Yes, sometimes",
        urduText: "ہاں، کبھی کبھی",
        emoji: "😕",
        points: 2,
      ),
      EpdsOption(
        text: "Not very often",
        urduText: "بہت کم",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "No, not at all",
        urduText: "نہیں، بالکل بھی نہیں",
        emoji: "😴",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 8,
    question: "I have felt sad or miserable",
    urduQuestion: "میرا دل اداس اور بوجھل رہا ہے",
    icon: Icons.cloud_rounded,
    options: [
      EpdsOption(
        text: "Yes, most of the time",
        urduText: "ہاں، زیادہ تر وقت",
        emoji: "😢",
        points: 3,
      ),
      EpdsOption(
        text: "Yes, quite often",
        urduText: "ہاں، اکثر",
        emoji: "😔",
        points: 2,
      ),
      EpdsOption(
        text: "Not very often",
        urduText: "بہت کم",
        emoji: "😐",
        points: 1,
      ),
      EpdsOption(
        text: "No, not at all",
        urduText: "نہیں، بالکل بھی نہیں",
        emoji: "😊",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 9,
    question: "I have been so unhappy that I have been crying",
    urduQuestion: "میں اتنی اداس رہی ہوں کہ مجھے رونا آتا رہا ہے",
    icon: Icons.water_drop_rounded,
    options: [
      EpdsOption(
        text: "Yes, most of the time",
        urduText: "ہاں، زیادہ تر وقت",
        emoji: "😭",
        points: 3,
      ),
      EpdsOption(
        text: "Yes, quite often",
        urduText: "ہاں، اکثر",
        emoji: "😢",
        points: 2,
      ),
      EpdsOption(
        text: "Only occasionally",
        urduText: "صرف کبھی کبھی",
        emoji: "🥺",
        points: 1,
      ),
      EpdsOption(
        text: "No, never",
        urduText: "نہیں، کبھی بھی نہیں",
        emoji: "😊",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 10,
    question: "The thought of harming myself has occurred to me",
    urduQuestion: "میرے دل میں خود کو نقصان پہنچانے کا خیال آیا ہے",
    icon: Icons.health_and_safety_rounded,
    options: [
      EpdsOption(
        text: "Yes, quite often",
        urduText: "ہاں، اکثر",
        emoji: "💔",
        points: 3,
      ),
      EpdsOption(
        text: "Sometimes",
        urduText: "کبھی کبھی",
        emoji: "😟",
        points: 2,
      ),
      EpdsOption(
        text: "Hardly ever",
        urduText: "بہت ہی کم",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "Never",
        urduText: "کبھی بھی نہیں",
        emoji: "😊",
        points: 0,
      ),
    ],
  ),
];

class EpdsQuizScreen extends StatefulWidget {
  final int initialQuestionIndex;

  const EpdsQuizScreen({
    super.key,
    this.initialQuestionIndex = 0,
  });

  @override
  State<EpdsQuizScreen> createState() => _EpdsQuizScreenState();
}

class _EpdsQuizScreenState extends State<EpdsQuizScreen> {
  late int _currentIndex;
  final Map<int, int> _selectedOptionIndices = {};
  bool _isSubmitting = false;
  bool _isUrdu = false;
  final TtsService _ttsService = TtsService();
  String? _playingText;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialQuestionIndex;
    _isUrdu = AppLanguageService.instance.isUrdu;
  }

  @override
  void dispose() {
    _ttsService.stop();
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

  void _onSelectOption(int questionIndex, int optionIndex) {
    setState(() {
      _selectedOptionIndices[questionIndex] = optionIndex;
    });
  }

  Future<void> _nextQuestion() async {
    _ttsService.stop();
    _playingText = null;
    if (_currentIndex < kEpdsQuestions.length - 1) {
      setState(() {
        _currentIndex++;
      });
      return;
    }

    // On final question: ensure all 10 questions are answered
    for (int i = 0; i < kEpdsQuestions.length; i++) {
      if (!_selectedOptionIndices.containsKey(i)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
        width: 340,
        content: Text(
              _isUrdu
                  ? "جمع کرنے سے پہلے سوال ${i + 1} کا جواب دے دیں۔"
                  : "Please answer Question ${i + 1} before submitting.",
              style: _isUrdu ? GoogleFonts.notoNastaliqUrdu(fontSize: 13, height: 1.8) : null,
            ),
            backgroundColor: const Color(0xFFB32631),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() {
          _currentIndex = i;
        });
        return;
      }
    }

    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
    });

    try {
      final responses = List.generate(10, (i) => _selectedOptionIndices[i]!);
      final localEvaluation = EpdsScoringService.evaluateAssessment(responses: responses);

      // Save to Firebase backend (Firestore: users/{uid}/epds_assessments/{assessmentId})
      final savedAssessment = await EpdsService.instance.saveAssessment(
        responses: responses,
        totalScore: localEvaluation.totalScore,
        item10Score: localEvaluation.item10Score,
        riskLevel: localEvaluation.riskLevel,
        completedAt: localEvaluation.completedAt,
      );

      // Also persist to local SQLite for offline access
      try {
        await LocalEpdsRepository().saveAssessment(savedAssessment);
      } catch (e) {
        debugPrint('Local SQLite caching error: $e');
      }

      // Suppress today's EPDS reminder and schedule tomorrow's check-in
      final currentUid = FirebaseAuth.instance.currentUser?.uid;
      if (currentUid != null) {
        NotificationService.instance.markEpdsCompletedForToday(currentUid).catchError((_) {});
      }

      if (!mounted) return;

      // Navigate to EPDS Result Screen with the exact matching assessment data
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => EpdsResultScreen(
            assessment: savedAssessment,
            totalScore: savedAssessment.totalScore,
            anxietyScore: _anxietyScore,
            q10Score: savedAssessment.item10Score,
          ),
        ),
      );
    } catch (e) {
      debugPrint('[EpdsQuizScreen] Assessment save error: $e');
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });

        String userMessage;
        if (e is FirebaseAuthException && e.code == 'unauthenticated') {
          userMessage = _isUrdu
              ? "نتیجہ محفوظ کرنے کے لیے براہ کرم پہلے لاگ ان کریں۔"
              : "Please log in to save your EPDS assessment.";
        } else if (e is FirebaseException && e.code == 'permission-denied') {
          userMessage = _isUrdu
              ? "نتیجہ محفوظ کرنے کی اجازت نہیں ہے۔"
              : "Permission denied while saving assessment.";
        } else {
          userMessage = _isUrdu
              ? "نتیجہ محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔"
              : "Failed to save assessment. Please check your connection and try again.";
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
        width: 340,
        content: Text(
              userMessage,
              style: _isUrdu ? GoogleFonts.notoNastaliqUrdu(fontSize: 13, height: 1.8) : null,
            ),
            backgroundColor: const Color(0xFFB32631),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _previousQuestion() {
    _ttsService.stop();
    _playingText = null;
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    } else {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const HomeDashboardScreen(),
          ),
        );
      }
    }
  }

  int get _anxietyScore {
    int score = 0;
    // Questions 3, 4, 5 correspond to indices 2, 3, 4
    for (int i = 2; i <= 4; i++) {
      final selectedOpt = _selectedOptionIndices[i];
      if (selectedOpt != null) {
        score += EpdsScoringService.scoreItem(i, selectedOpt);
      }
    }
    return score;
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF859567);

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
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SafeArea(
            child: _buildQuestionView(),
          ),
        ),
      ),
    );
  }

  /// Single Screen Question View (Fits 100% without scrolling)
  Widget _buildQuestionView() {
    final question = kEpdsQuestions[_currentIndex];
    final selectedOptionIndex = _selectedOptionIndices[_currentIndex];
    final questionsLeft = kEpdsQuestions.length - (_currentIndex + 1);
    final progressPercent =
        ((_currentIndex + 1) / kEpdsQuestions.length * 100).round();

    return Padding(
      key: ValueKey<int>(_currentIndex),
      padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          // Header Row with "epds assessment" title, Read Question Audio button, Language Toggle, and Close/Lotus button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      _ttsService.stop();
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const HomeDashboardScreen(),
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 1.2,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isUrdu ? "ایڈنبرگ" : "epds",
                        style: _isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.55,
                              )
                            : GoogleFonts.cormorantGaramond(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.05,
                                letterSpacing: -0.2,
                              ),
                      ),
                      Text(
                        _isUrdu ? "جائزہ" : "assessment",
                        style: _isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.55,
                              )
                            : GoogleFonts.cormorantGaramond(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.05,
                                letterSpacing: -0.2,
                              ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Speaker Audio Button to read question prompt
                  Builder(
                    builder: (context) {
                      final qText = _isUrdu ? question.urduQuestion : question.question;
                      final isQPlaying = _playingText == qText;

                      return Semantics(
                        button: true,
                        label: _isUrdu ? "سوال سنیں" : "Read question",
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _playSpeech(qText),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: isQPlaying
                                    ? Colors.white
                                    : Colors.black.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.30),
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.volume_up_rounded,
                                  color: isQPlaying
                                      ? const Color(0xFF243015)
                                      : Colors.white,
                                  size: 17,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),

                  // Language Toggle Switch (EN | اردو)
                  Container(
                    height: 34,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.30),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (_isUrdu) {
                                _ttsService.stop();
                                AppLanguageService.instance.setLanguage('en');
                                setState(() {
                                  _playingText = null;
                                  _isUrdu = false;
                                });
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    !_isUrdu ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                "EN",
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: !_isUrdu
                                      ? const Color(0xFF243015)
                                      : Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ),
                        ),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (!_isUrdu) {
                                _ttsService.stop();
                                AppLanguageService.instance.setLanguage('ur');
                                setState(() {
                                  _playingText = null;
                                  _isUrdu = true;
                                });
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    _isUrdu ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                "اردو",
                                style: GoogleFonts.notoNastaliqUrdu(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  height: 1.4,
                                  color: _isUrdu
                                      ? const Color(0xFF243015)
                                      : Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Top Right Circle Outline Icon (Close to Home)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      _ttsService.stop();
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const HomeDashboardScreen(),
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 1.2,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Progress Section: "Question X of 10" + "% (Y questions left)"
          Directionality(
            textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isUrdu
                      ? "${kEpdsQuestions.length} میں سے سوال ${_currentIndex + 1}"
                      : "Question ${_currentIndex + 1} of ${kEpdsQuestions.length}",
                  style: _isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          height: 1.6,
                          color: Colors.white.withValues(alpha: 0.90),
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.90),
                        ),
                ),
                Text(
                  _isUrdu
                      ? "$progressPercent% (${questionsLeft == 0 ? 'آخری سوال' : '$questionsLeft سوال باقی'})"
                      : "$progressPercent% (${questionsLeft == 0 ? 'Final question' : '$questionsLeft left'})",
                  style: _isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          height: 1.6,
                          color: Colors.white.withValues(alpha: 0.95),
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withValues(alpha: 0.95),
                        ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 5),

          // Horizontal Animated Linear Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              tween: Tween<double>(
                begin: 0,
                end: (_currentIndex + 1) / kEpdsQuestions.length,
              ),
              builder: (context, progressVal, _) {
                return LinearProgressIndicator(
                  value: progressVal,
                  minHeight: 5,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                );
              },
            ),
          ),

          const SizedBox(height: 2),

          // Scene Background Illustration (full horizontal width between progress bar and question text, unobstructed)
          Expanded(
            flex: 42,
            child: SizedBox(
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Full-width horizontal illustration blended at top and bottom into sage green
                  Positioned(
                    top: -4,
                    bottom: -2,
                    left: -22,
                    right: -22,
                    child: Image.asset(
                      question.backgroundAsset,
                      fit: BoxFit.fill,
                      alignment: Alignment.center,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Icon(
                          question.icon,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 5),

          // Main Question Prompt Text + Inline Audio Button (below the picture, never overlapping it)
          Directionality(
            textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    _isUrdu ? question.urduQuestion : question.question,
                    textAlign: TextAlign.center,
                    style: _isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 14.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.6,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 15.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.18,
                            letterSpacing: -0.1,
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                Builder(
                  builder: (context) {
                    final qText = _isUrdu ? question.urduQuestion : question.question;
                    final isQPlaying = _playingText == qText;

                    return Semantics(
                      button: true,
                      label: _isUrdu ? "سوال سنیں" : "Listen to question",
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _playSpeech(qText),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: isQPlaying
                                  ? const Color(0xFF243015)
                                  : Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                Icons.volume_up_rounded,
                                color: isQPlaying
                                    ? Colors.white
                                    : const Color(0xFF4A5634),
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 5),

          // 4 Options List with Large Custom Illustrated Mood Portraits & Audio Read Button
          Expanded(
            flex: 58,
            child: Column(
              children: List.generate(question.options.length, (index) {
                final option = question.options[index];
                final isSelected = selectedOptionIndex == index;
                final emojiAsset = question.optionEmojiAsset(option.points);

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: double.infinity,
                      padding: const EdgeInsetsDirectional.only(
                        start: 3,
                        end: 8,
                        top: 2,
                        bottom: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(18),
                        border: isSelected
                            ? null
                            : Border.all(
                                color: Colors.white.withValues(alpha: 0.45),
                                width: 1.2,
                              ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.10),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: Directionality(
                        textDirection:
                            _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                        child: Row(
                          children: [
                            // Clickable option custom emoji portrait and text area
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _onSelectOption(_currentIndex, index),
                                child: Row(
                                  children: [
                                    // Large custom illustrated mood portrait badge filling card height
                                    AspectRatio(
                                      aspectRatio: 1.22,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFDFBF7),
                                          borderRadius: BorderRadius.circular(15),
                                          border: Border.all(
                                            color: isSelected
                                                ? const Color(0xFFE6DEC8)
                                                : Colors.white.withValues(alpha: 0.6),
                                            width: 1,
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(14),
                                          child: Image.asset(
                                            emojiAsset,
                                            fit: BoxFit.cover,
                                            alignment: Alignment.topCenter,
                                            errorBuilder: (context, error, stackTrace) => Center(
                                              child: Text(
                                                option.emoji,
                                                style: const TextStyle(fontSize: 22),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _isUrdu ? option.urduText : option.text,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: _isUrdu
                                            ? GoogleFonts.notoNastaliqUrdu(
                                                fontSize: 12.5,
                                                fontWeight: isSelected
                                                    ? FontWeight.bold
                                                    : FontWeight.w600,
                                                color: isSelected
                                                    ? const Color(0xFF243015)
                                                    : Colors.white,
                                                height: 1.6,
                                              )
                                            : GoogleFonts.plusJakartaSans(
                                                fontSize: 13.0,
                                                fontWeight: isSelected
                                                    ? FontWeight.bold
                                                    : FontWeight.w600,
                                                color: isSelected
                                                    ? const Color(0xFF243015)
                                                    : Colors.white,
                                                height: 1.18,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Dedicated Audio Speaker Button (independent tap target)
                            Builder(
                              builder: (context) {
                                final optionText = _isUrdu ? option.urduText : option.text;
                                final isOptPlaying = _playingText == optionText;

                                return Semantics(
                                  button: true,
                                  label: _isUrdu ? "آپشن سنیں" : "Read option",
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => _playSpeech(optionText),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        width: 30,
                                        height: 30,
                                        margin: const EdgeInsets.only(right: 4, left: 4),
                                        decoration: BoxDecoration(
                                          color: isOptPlaying
                                              ? (isSelected
                                                  ? const Color(0xFF243015)
                                                  : Colors.white)
                                              : (isSelected
                                                  ? const Color(0xFF243015)
                                                      .withValues(alpha: 0.10)
                                                  : Colors.white.withValues(alpha: 0.18)),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.volume_up_rounded,
                                            size: 15,
                                            color: isOptPlaying
                                                ? (isSelected
                                                    ? Colors.white
                                                    : const Color(0xFF243015))
                                                : (isSelected
                                                    ? const Color(0xFF243015)
                                                    : Colors.white),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 6),

          // Bottom Action Row (Back outline pill & Next + White solid Circle Arrow button)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back Button
              GestureDetector(
                onTap: _previousQuestion,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.40),
                      width: 1.2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _isUrdu ? "واپس" : "Back",
                      style: _isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 13.0,
                              fontWeight: FontWeight.w600,
                              height: 1.6,
                              color: Colors.white,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ),
              ),

              // Next / Proceed Button ("Next" label + White Circle with Arrow)
              GestureDetector(
                onTap: _isSubmitting
                    ? null
                    : (selectedOptionIndex != null
                        ? _nextQuestion
                        : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
        width: 340,
        content: Text(
                                  _isUrdu
                                      ? "آگے جانے کے لیے کوئی ایک جواب چنیں۔"
                                      : "Please select an option to proceed",
                                  style: _isUrdu ? GoogleFonts.notoNastaliqUrdu(fontSize: 13, height: 1.8) : null,
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor: const Color(0xFF4A5634),
                              ),
                            );
                          }),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _isSubmitting
                      ? 0.7
                      : (selectedOptionIndex != null ? 1.0 : 0.6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isSubmitting
                            ? (_isUrdu ? "محفوظ ہو رہا ہے..." : "Saving...")
                            : (_isUrdu ? "آگے" : "Next"),
                        style: _isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                height: 1.6,
                                color: Colors.white,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Color(0xFF243015),
                                  ),
                                )
                              : const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Color(0xFF243015),
                                  size: 22,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
