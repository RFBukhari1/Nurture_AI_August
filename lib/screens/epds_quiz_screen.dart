import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'epds_result_screen.dart';
import '../services/epds_scoring_service.dart';
import '../repositories/epds_repository.dart';
import '../services/tts_service.dart';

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
}

/// The 10 standard EPDS questions with exact wording & scoring (Bilingual English & Urdu)
const List<EpdsQuestion> kEpdsQuestions = [
  EpdsQuestion(
    id: 1,
    question: "I have been able to laugh and see the funny side of things",
    urduQuestion: "میں ہنس سکی ہوں اور باتوں کے پرلطف پہلو دیکھ سکی ہوں",
    icon: Icons.emoji_emotions_rounded,
    options: [
      EpdsOption(
        text: "As much as I always could",
        urduText: "جتنا میں ہمیشہ کر سکتی تھی",
        emoji: "😄",
        points: 0,
      ),
      EpdsOption(
        text: "Not quite so much now",
        urduText: "اب اتنا زیادہ نہیں",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "Definitely not so much now",
        urduText: "اب یقیناً بہت کم",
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
    urduQuestion: "میں چیزوں کا خوشی اور شوق سے انتظار کرتی رہی ہوں",
    icon: Icons.auto_awesome_rounded,
    options: [
      EpdsOption(
        text: "As much as I ever did",
        urduText: "جتنا ہمیشہ کرتی تھی",
        emoji: "😊",
        points: 0,
      ),
      EpdsOption(
        text: "Rather less than I used to",
        urduText: "پہلے سے کچھ کم",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "Definitely less than I used to",
        urduText: "پہلے کے مقابلے میں یقیناً کم",
        emoji: "😕",
        points: 2,
      ),
      EpdsOption(
        text: "Hardly at all",
        urduText: "شاید ہی کبھی",
        emoji: "😞",
        points: 3,
      ),
    ],
  ),
  EpdsQuestion(
    id: 3,
    question: "I have felt scared or panicky for no very good reason",
    urduQuestion: "بغیر کسی خاص وجہ کے مجھے خوف یا گھبراہٹ محسوس ہوئی ہے",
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
        urduText: "نہیں، زیادہ نہیں",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "No, not at all",
        urduText: "نہیں، بالکل نہیں",
        emoji: "😌",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 4,
    question: "I have blamed myself unnecessarily when things went wrong",
    urduQuestion: "جب معاملات خراب ہوئے تو میں نے بلاوجہ خود کو قصوروار ٹھہرایا",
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
        urduText: "ہاں، کچھ وقت",
        emoji: "🙁",
        points: 2,
      ),
      EpdsOption(
        text: "Not very often",
        urduText: "زیادہ تر نہیں",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "No, never",
        urduText: "نہیں، کبھی نہیں",
        emoji: "😌",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 5,
    question: "I have been anxious or worried for no good reason",
    urduQuestion: "میں بغیر کسی معقول وجہ کے بے چین یا پریشان رہی ہوں",
    icon: Icons.psychology_rounded,
    options: [
      EpdsOption(
        text: "No, not at all",
        urduText: "نہیں، بالکل نہیں",
        emoji: "😌",
        points: 0,
      ),
      EpdsOption(
        text: "Hardly ever",
        urduText: "شاید ہی کبھی",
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
        urduText: "ہاں، بہت اکثر",
        emoji: "😰",
        points: 3,
      ),
    ],
  ),
  EpdsQuestion(
    id: 6,
    question: "Things have been getting on top of me",
    urduQuestion: "معاملات اور ذمہ داریاں مجھ پر حاوی ہوتی رہی ہیں",
    icon: Icons.waves_rounded,
    options: [
      EpdsOption(
        text: "Yes, most of the time I haven't coped at all",
        urduText: "ہاں، اکثر اوقات میں بالکل نہیں سنبھال سکی",
        emoji: "😫",
        points: 3,
      ),
      EpdsOption(
        text: "Yes, sometimes I haven't coped as well",
        urduText: "ہاں، کبھی کبھار میں اچھی طرح نہیں سنبھال سکی",
        emoji: "😣",
        points: 2,
      ),
      EpdsOption(
        text: "No, most of the time I have coped well",
        urduText: "نہیں، بیشتر اوقات میں نے اچھے طریقے سے سنبھالا",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "No, I have been coping as well as ever",
        urduText: "نہیں، میں ہمیشہ کی طرح بخوبی سنبھالتی رہی ہوں",
        emoji: "😊",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 7,
    question: "I have been so unhappy that I have had difficulty sleeping",
    urduQuestion: "میں اتنی اداس رہی ہوں کہ مجھے سونے میں دشواری ہوئی ہے",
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
        urduText: "زیادہ تر نہیں",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "No, not at all",
        urduText: "نہیں، بالکل نہیں",
        emoji: "😴",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 8,
    question: "I have felt sad or miserable",
    urduQuestion: "میں نے اداسی یا مایوسی محسوس کی ہے",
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
        urduText: "ہاں، کافی حد تک",
        emoji: "😔",
        points: 2,
      ),
      EpdsOption(
        text: "Not very often",
        urduText: "زیادہ تر نہیں",
        emoji: "😐",
        points: 1,
      ),
      EpdsOption(
        text: "No, not at all",
        urduText: "نہیں، بالکل نہیں",
        emoji: "😊",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 9,
    question: "I have been so unhappy that I have been crying",
    urduQuestion: "میں اتنی غمگین رہی ہوں کہ روتی رہی ہوں",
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
        urduText: "ہاں، اکثر اوقات",
        emoji: "😢",
        points: 2,
      ),
      EpdsOption(
        text: "Only occasionally",
        urduText: "صرف کبھی کبھار",
        emoji: "🥺",
        points: 1,
      ),
      EpdsOption(
        text: "No, never",
        urduText: "نہیں، کبھی نہیں",
        emoji: "😊",
        points: 0,
      ),
    ],
  ),
  EpdsQuestion(
    id: 10,
    question: "The thought of harming myself has occurred to me",
    urduQuestion: "خود کو نقصان پہنچانے کا خیال میرے ذہن میں آیا ہے",
    icon: Icons.health_and_safety_rounded,
    options: [
      EpdsOption(
        text: "Yes, quite often",
        urduText: "ہاں، کافی اکثر",
        emoji: "💔",
        points: 3,
      ),
      EpdsOption(
        text: "Sometimes",
        urduText: "کبھی کبھار",
        emoji: "😟",
        points: 2,
      ),
      EpdsOption(
        text: "Hardly ever",
        urduText: "شاید ہی کبھی",
        emoji: "🙂",
        points: 1,
      ),
      EpdsOption(
        text: "Never",
        urduText: "کبھی نہیں",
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
            content: Text(
              _isUrdu
                  ? "براہ کرم جمع کرانے سے پہلے سوال ${i + 1} کا جواب دیں۔"
                  : "Please answer Question ${i + 1} before submitting.",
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
      final assessment = EpdsScoringService.evaluateAssessment(responses: responses);

      try {
        await LocalEpdsRepository().saveAssessment(assessment);
      } catch (e) {
        debugPrint('Error saving EPDS assessment: $e');
        // Storage issue must never block user from receiving their evaluation or crisis pathway
      }

      if (!mounted) return;

      // Always display the EPDS score on the result screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => EpdsResultScreen(
            assessment: assessment,
            totalScore: assessment.totalScore,
            anxietyScore: _anxietyScore,
            q10Score: assessment.item10Score,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isUrdu
                  ? "جائزہ مکمل نہیں ہو سکا۔ براہ کرم تمام سوالات چیک کریں۔"
                  : "Unable to evaluate assessment. Please verify all questions.",
            ),
            backgroundColor: const Color(0xFFB32631),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isUrdu ? "ایڈنبرگ" : "epds",
                    style: _isUrdu
                        ? GoogleFonts.notoSansArabic(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.1,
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
                        ? GoogleFonts.notoSansArabic(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.1,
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
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    _isUrdu ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                "اردو",
                                style: GoogleFonts.notoSansArabic(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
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

                  // Top Right Circle Outline Icon
                  GestureDetector(
                    onTap: () {
                      _ttsService.stop();
                      Navigator.of(context).pop();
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
                          Icons.spa_outlined,
                          color: Colors.white,
                          size: 17,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Progress Section: "Question X of 10" + "% (Y questions left)"
          Directionality(
            textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isUrdu
                      ? "سوال ${_currentIndex + 1} از ${kEpdsQuestions.length}"
                      : "Question ${_currentIndex + 1} of ${kEpdsQuestions.length}",
                  style: _isUrdu
                      ? GoogleFonts.notoSansArabic(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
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
                      ? GoogleFonts.notoSansArabic(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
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

          const SizedBox(height: 6),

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

          const SizedBox(height: 12),

          // Question Theme Topic Icon Badge
          Center(
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  question.icon,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Main Question Prompt Text
          Directionality(
            textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
            child: Center(
              child: Text(
                _isUrdu ? question.urduQuestion : question.question,
                textAlign: TextAlign.center,
                style: _isUrdu
                    ? GoogleFonts.notoSansArabic(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.35,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 17.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.28,
                        letterSpacing: -0.1,
                      ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 4 Options List with Emojis & Audio Read Button
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(question.options.length, (index) {
                final option = question.options[index];
                final isSelected = selectedOptionIndex == index;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(24),
                    border: isSelected
                        ? null
                        : Border.all(
                            color: Colors.white.withValues(alpha: 0.40),
                            width: 1.2,
                          ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 10,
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
                        // Clickable option text and emoji area (tapping selects option)
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _onSelectOption(_currentIndex, index),
                            child: Row(
                              children: [
                                Text(
                                  option.emoji,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _isUrdu ? option.urduText : option.text,
                                    style: _isUrdu
                                        ? GoogleFonts.notoSansArabic(
                                            fontSize: 13.5,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.w600,
                                            color: isSelected
                                                ? const Color(0xFF243015)
                                                : Colors.white,
                                            height: 1.25,
                                          )
                                        : GoogleFonts.plusJakartaSans(
                                            fontSize: 13.5,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.w600,
                                            color: isSelected
                                                ? const Color(0xFF243015)
                                                : Colors.white,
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
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: isOptPlaying
                                          ? (isSelected
                                              ? const Color(0xFF243015)
                                              : Colors.white)
                                          : (isSelected
                                              ? const Color(0xFF243015)
                                                  .withValues(alpha: 0.10)
                                              : Colors.white.withValues(alpha: 0.16)),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.volume_up_rounded,
                                        size: 16,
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
                );
              }),
            ),
          ),

          const SizedBox(height: 12),

          // Bottom Action Row (Back outline pill & White solid Circle Arrow button)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back Button
              GestureDetector(
                onTap: _previousQuestion,
                child: Container(
                  height: 46,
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
                          ? GoogleFonts.notoSansArabic(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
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

              // Next / Proceed Button (White Circle with Arrow)
              GestureDetector(
                onTap: selectedOptionIndex != null
                    ? _nextQuestion
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _isUrdu
                                  ? "براہ کرم آگے بڑھنے کے لیے ایک آپشن منتخب کریں۔"
                                  : "Please select an option to proceed",
                            ),
                            duration: const Duration(seconds: 1),
                            backgroundColor: const Color(0xFF4A5634),
                          ),
                        );
                      },
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: selectedOptionIndex != null ? 1.0 : 0.6,
                  child: Container(
                    width: 48,
                    height: 48,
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
                    child: const Center(
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFF243015),
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
