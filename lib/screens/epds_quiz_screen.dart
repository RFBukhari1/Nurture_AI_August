import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/epds_service.dart';
import 'home_dashboard_screen.dart';
import 'login_screen.dart';

/// Single EPDS Option model
class EpdsOption {
  final String text;
  final int points;

  const EpdsOption({required this.text, required this.points});
}

/// Single EPDS Question model
class EpdsQuestion {
  final int id;
  final String question;
  final List<EpdsOption> options;

  const EpdsQuestion({
    required this.id,
    required this.question,
    required this.options,
  });
}

/// The 10 standard EPDS questions with exact wording & scoring
const List<EpdsQuestion> kEpdsQuestions = [
  EpdsQuestion(
    id: 1,
    question: "I have been able to laugh and see the funny side of things",
    options: [
      EpdsOption(text: "As much as I always could", points: 0),
      EpdsOption(text: "Not quite so much now", points: 1),
      EpdsOption(text: "Definitely not so much now", points: 2),
      EpdsOption(text: "Not at all", points: 3),
    ],
  ),
  EpdsQuestion(
    id: 2,
    question: "I have looked forward with enjoyment to things",
    options: [
      EpdsOption(text: "As much as I ever did", points: 0),
      EpdsOption(text: "Rather less than I used to", points: 1),
      EpdsOption(text: "Definitely less than I used to", points: 2),
      EpdsOption(text: "Hardly at all", points: 3),
    ],
  ),
  EpdsQuestion(
    id: 3,
    question: "I have felt scared or panicky for no very good reason",
    options: [
      EpdsOption(text: "Yes, quite a lot", points: 3),
      EpdsOption(text: "Yes, sometimes", points: 2),
      EpdsOption(text: "No, not much", points: 1),
      EpdsOption(text: "No, not at all", points: 0),
    ],
  ),
  EpdsQuestion(
    id: 4,
    question: "I have blamed myself unnecessarily when things went wrong",
    options: [
      EpdsOption(text: "Yes, most of the time", points: 3),
      EpdsOption(text: "Yes, some of the time", points: 2),
      EpdsOption(text: "Not very often", points: 1),
      EpdsOption(text: "No, never", points: 0),
    ],
  ),
  EpdsQuestion(
    id: 5,
    question: "I have been anxious or worried for no good reason",
    options: [
      EpdsOption(text: "No, not at all", points: 0),
      EpdsOption(text: "Hardly ever", points: 1),
      EpdsOption(text: "Yes, sometimes", points: 2),
      EpdsOption(text: "Yes, very often", points: 3),
    ],
  ),
  EpdsQuestion(
    id: 6,
    question: "Things have been getting on top of me",
    options: [
      EpdsOption(
        text: "Yes, most of the time I haven't coped at all",
        points: 3,
      ),
      EpdsOption(text: "Yes, sometimes I haven't coped as well", points: 2),
      EpdsOption(text: "No, most of the time I have coped well", points: 1),
      EpdsOption(text: "No, I have been coping as well as ever", points: 0),
    ],
  ),
  EpdsQuestion(
    id: 7,
    question: "I have been so unhappy that I have had difficulty sleeping",
    options: [
      EpdsOption(text: "Yes, most of the time", points: 3),
      EpdsOption(text: "Yes, sometimes", points: 2),
      EpdsOption(text: "Not very often", points: 1),
      EpdsOption(text: "No, not at all", points: 0),
    ],
  ),
  EpdsQuestion(
    id: 8,
    question: "I have felt sad or miserable",
    options: [
      EpdsOption(text: "Yes, most of the time", points: 3),
      EpdsOption(text: "Yes, quite often", points: 2),
      EpdsOption(text: "Not very often", points: 1),
      EpdsOption(text: "No, not at all", points: 0),
    ],
  ),
  EpdsQuestion(
    id: 9,
    question: "I have been so unhappy that I have been crying",
    options: [
      EpdsOption(text: "Yes, most of the time", points: 3),
      EpdsOption(text: "Yes, quite often", points: 2),
      EpdsOption(text: "Only occasionally", points: 1),
      EpdsOption(text: "No, never", points: 0),
    ],
  ),
  EpdsQuestion(
    id: 10,
    question: "The thought of harming myself has occurred to me",
    options: [
      EpdsOption(text: "Yes, quite often", points: 3),
      EpdsOption(text: "Sometimes", points: 2),
      EpdsOption(text: "Hardly ever", points: 1),
      EpdsOption(text: "Never", points: 0),
    ],
  ),
];

class EpdsQuizScreen extends StatefulWidget {
  final int initialQuestionIndex;

  const EpdsQuizScreen({super.key, this.initialQuestionIndex = 0});

  @override
  State<EpdsQuizScreen> createState() => _EpdsQuizScreenState();
}

class _EpdsQuizScreenState extends State<EpdsQuizScreen> {
  late int _currentIndex;
  final Map<int, int> _selectedOptionIndices = {};
  bool _isSubmitted = false;

  bool _isLoading = false;
  int? _finalScore;
  String? _finalRiskLevel;
  bool? _finalSelfHarmFlag;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialQuestionIndex;
  }

  void _onSelectOption(int questionIndex, int optionIndex) {
    setState(() {
      _selectedOptionIndices[questionIndex] = optionIndex;
    });
  }

  Future<void> _saveAndShowResult() async {
    final missingAnswers =
        _selectedOptionIndices.length != kEpdsQuestions.length ||
        List.generate(
          kEpdsQuestions.length,
          (index) => _selectedOptionIndices[index],
        ).any((optionIndex) => optionIndex == null);
    if (missingAnswers) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please answer all 10 questions before submitting."),
          backgroundColor: Color(0xFF4A5634),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please log in to save your assessment."),
          backgroundColor: Color(0xFF4A5634),
        ),
      );
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => const LoginScreen()));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final epdsService = EpdsService();

      // Build the 10-item answers array for the service.
      // The service explicitly reverse-scores indices 8 and 9 (Q9 and Q10).
      // Since kEpdsQuestions already has correct points mapped, we "un-reverse"
      // 8 and 9 here so the service correctly reverses them back.
      List<int> answersForService = [];
      for (int i = 0; i < 10; i++) {
        final selectedOptionIndex = _selectedOptionIndices[i];
        if (selectedOptionIndex == null ||
            selectedOptionIndex < 0 ||
            selectedOptionIndex >= kEpdsQuestions[i].options.length) {
          throw ArgumentError('Each EPDS answer must be a valid option.');
        }
        int correctPoints =
            kEpdsQuestions[i].options[selectedOptionIndex].points;
        if (i == 8 || i == 9) {
          answersForService.add(3 - correctPoints);
        } else {
          answersForService.add(correctPoints);
        }
      }

      await epdsService.saveAssessment(
        userId: user.uid,
        answers: answersForService,
      );

      final score = epdsService.calculateScore(answersForService);
      final riskLevel = epdsService.getRiskLevel(score);
      final selfHarmFlag = epdsService.checkSelfHarm(answersForService);

      setState(() {
        _finalScore = score;
        _finalRiskLevel = riskLevel;
        _finalSelfHarmFlag = selfHarmFlag;
        _isSubmitted = true;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "We couldn't save your assessment. Please check your internet connection and try again.",
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _nextQuestion() {
    if (_currentIndex < kEpdsQuestions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      // Completed all 10 questions -> save and show result
      _saveAndShowResult();
    }
  }

  void _previousQuestion() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    } else {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeDashboardScreen()),
        );
      }
    }
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex = 0;
      _selectedOptionIndices.clear();
      _isSubmitted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Rich deep olive forest background
    const backgroundColor = Color(0xFF2F3B20);

    return Scaffold(
      backgroundColor: const Color(0xFF1E2614),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 430, maxHeight: 932),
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
          child: Stack(
            children: [
              // Background organic blob artwork
              Positioned(
                right: -60,
                bottom: -40,
                width: 320,
                height: 380,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/organic_blobs.png',
                    fit: BoxFit.contain,
                    color: Colors.white.withValues(alpha: 0.05),
                    colorBlendMode: BlendMode.modulate,
                  ),
                ),
              ),

              SafeArea(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: _isSubmitted
                      ? _buildResultView()
                      : _buildQuestionView(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Single Screen Question View (Fits 100% without scrolling)
  Widget _buildQuestionView() {
    final question = kEpdsQuestions[_currentIndex];
    final selectedOptionIndex = _selectedOptionIndices[_currentIndex];

    return Padding(
      key: ValueKey<int>(_currentIndex),
      padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          // Header Row with "epds assessment" title and top right lotus icon button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "epds",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.05,
                      letterSpacing: -0.2,
                    ),
                  ),
                  Text(
                    "assessment",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.05,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              // Top Right Circle Outline Icon
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: 40,
                  height: 40,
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
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Question progress ("Question X of 10")
          Text(
            "Question ${_currentIndex + 1} of ${kEpdsQuestions.length}",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.90),
            ),
          ),

          const SizedBox(height: 8),

          // Main Question Prompt Text
          Text(
            question.question,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18.5,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.28,
              letterSpacing: -0.1,
            ),
          ),

          const SizedBox(height: 16),

          // 4 Options List (Clean compact Column fitting 100% in 1 screen)
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(question.options.length, (index) {
                final option = question.options[index];
                final isSelected = selectedOptionIndex == index;

                return GestureDetector(
                  onTap: () => _onSelectOption(_currentIndex, index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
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
                    child: Text(
                      option.text,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w600,
                        color: isSelected
                            ? const Color(0xFF243015)
                            : Colors.white,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 14),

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
                      "Back",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              // Next / Proceed Button (White Circle with Arrow or Loading)
              GestureDetector(
                onTap: (selectedOptionIndex != null && !_isLoading)
                    ? _nextQuestion
                    : () {
                        if (selectedOptionIndex == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Please answer all questions before continuing.",
                              ),
                              duration: Duration(seconds: 1),
                              backgroundColor: Color(0xFF4A5634),
                            ),
                          );
                        }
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
                    child: Center(
                      child:
                          _isLoading &&
                              _currentIndex == kEpdsQuestions.length - 1
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Color(0xFF243015),
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Icon(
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

  /// Results Screen shown upon completing all 10 EPDS questions (Fits 100% in 1 screen)
  Widget _buildResultView() {
    final score = _finalScore ?? 0;
    final categoryTitle = _finalRiskLevel ?? '';
    final selfHarmFlag = _finalSelfHarmFlag ?? false;

    String description;
    Color alertColor;

    if (score <= 9) {
      description =
          "Your responses suggest a lower level of concern at this time. Continue taking care of yourself and reaching out for support when needed.";
      alertColor = const Color(0xFFDFF0D8);
    } else if (score <= 12) {
      description =
          "Your score indicates possible concern. It is very common post-birth. Sharing your feelings with a partner, friend, or doctor can be very helpful.";
      alertColor = const Color(0xFFFCF8E3);
    } else {
      description =
          "Your responses indicate a higher likelihood of depression and professional assessment is recommended. You are not alone, mama.";
      alertColor = const Color(0xFFF2DEDE);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 20.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              "assessment",
              style: GoogleFonts.cormorantGaramond(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              "complete",
              style: GoogleFonts.cormorantGaramond(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    "YOUR EPDS SCORE",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: const Color(0xFF6B726E),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "$score / 30",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF243015),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: alertColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      categoryTitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF243015),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      height: 1.35,
                      color: const Color(0xFF555555),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "This questionnaire is a screening tool and is not a diagnosis. If you are concerned about how you are feeling, consider speaking with a qualified healthcare professional.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      height: 1.3,
                      fontStyle: FontStyle.italic,
                      color: const Color(0xFF888888),
                    ),
                  ),
                  if (selfHarmFlag) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFCCCC)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.favorite,
                            color: Colors.redAccent,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "We're glad you told us. Your safety matters. Please consider reaching out to a qualified healthcare professional or a trusted person for immediate support.",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                height: 1.4,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFB30000),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _restartQuiz,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(
                      "Retake",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const HomeDashboardScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF243015),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(
                      "Done",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
