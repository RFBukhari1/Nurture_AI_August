import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import 'epds_result_screen.dart';
import '../services/epds_service.dart';
import '../models/epds_assessment.dart';

/// Single EPDS Option model
class EpdsOption {
  final String text;
  final int points;

  const EpdsOption({
    required this.text,
    required this.points,
  });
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
      EpdsOption(text: "Yes, most of the time I haven't coped at all", points: 3),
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
  bool _isSaving = false;
  final EpdsService _epdsService = EpdsService();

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

  void _nextQuestion() async {
    if (_currentIndex < kEpdsQuestions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      setState(() {
        _isSaving = true;
      });

      final score = _totalScore;
      String severity;
      if (score <= 9) {
        severity = "Minimal Symptoms";
      } else if (score <= 12) {
        severity = "Mild to Moderate Symptoms";
      } else {
        severity = "High Symptom Level";
      }

      List<int> answers = List.generate(
          kEpdsQuestions.length, (i) => _selectedOptionIndices[i] ?? -1);

      final assessment = EpdsAssessment(
        score: score,
        anxietyScore: _anxietyScore,
        q10Score: _q10Score,
        severity: severity,
        answers: answers,
        completedAt: DateTime.now(), // Server timestamp used in toMap()
      );

      try {
        await _epdsService.saveAssessment(assessment);
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => EpdsResultScreen(
                totalScore: score,
                anxietyScore: _anxietyScore,
                q10Score: _q10Score,
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save assessment: ${e.toString()}'),
              backgroundColor: const Color(0xFFDC6A73),
            ),
          );
          setState(() {
            _isSaving = false;
          });
        }
      }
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
          MaterialPageRoute(
            builder: (context) => const HomeDashboardScreen(),
          ),
        );
      }
    }
  }

  int get _totalScore {
    int score = 0;
    _selectedOptionIndices.forEach((questionIdx, optionIdx) {
      if (questionIdx < kEpdsQuestions.length) {
        score += kEpdsQuestions[questionIdx].options[optionIdx].points;
      }
    });
    return score;
  }

  int get _anxietyScore {
    int score = 0;
    // Questions 3, 4, 5 correspond to indices 2, 3, 4
    for (int i = 2; i <= 4; i++) {
      final selectedOpt = _selectedOptionIndices[i];
      if (selectedOpt != null) {
        score += kEpdsQuestions[i].options[selectedOpt].points;
      }
    }
    return score;
  }

  int get _q10Score {
    final selectedOpt = _selectedOptionIndices[9];
    if (selectedOpt != null) {
      return kEpdsQuestions[9].options[selectedOpt].points;
    }
    return 0;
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
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w600,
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

              // Next / Proceed Button (White Circle with Arrow)
              GestureDetector(
                onTap: (selectedOptionIndex != null && !_isSaving)
                    ? _nextQuestion
                    : () {
                        if (!_isSaving && selectedOptionIndex == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select an option to proceed"),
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
                      child: _isSaving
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
}
