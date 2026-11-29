import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/explainable_wellness_service.dart';
import '../services/postpartum_neural_model.dart';
import '../screens/activities_screen.dart';
import '../screens/companion_screen.dart';
import '../screens/journal_screen.dart';
import '../screens/sos_emergency_screen.dart';

/// Frosted-glass Explainable AI (XAI) Wellness Card for the Progress Dashboard.
/// Displays the on-device MLP + Bayesian Wellness Index, confidence badge,
/// detected bilingual emotion tags, expandable counterfactual attributions,
/// and a tailored action shortcut.
class ExplainableWellnessCard extends StatefulWidget {
  final ExplainableWellnessReport report;
  final bool isUrdu;

  const ExplainableWellnessCard({
    super.key,
    required this.report,
    required this.isUrdu,
  });

  @override
  State<ExplainableWellnessCard> createState() => _ExplainableWellnessCardState();
}

class _ExplainableWellnessCardState extends State<ExplainableWellnessCard> {
  bool _isExpanded = true;

  Color get _statusColor {
    if (widget.report.isCrisisOverride) return const Color(0xFFB32631);
    if (widget.report.wellnessIndex < 45) return const Color(0xFFDC6A73);
    if (widget.report.wellnessIndex < 70) return const Color(0xFFB57A1A);
    return const Color(0xFF3E6844);
  }

  void _openRecommendedAction() {
    Widget target;
    switch (widget.report.recommendedActionId) {
      case 'sos':
        target = const SosEmergencyScreen();
        break;
      case 'companion':
        target = const CompanionScreen();
        break;
      case 'activities':
        target = const ActivitiesScreen();
        break;
      default:
        target = const JournalScreen();
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => target));
  }

  String _actionLabel(bool isUrdu) {
    switch (widget.report.recommendedActionId) {
      case 'sos':
        return isUrdu ? "فوری ہیلپ لائن سے رابطہ کریں" : "Open Emergency Support";
      case 'companion':
        return isUrdu ? "AI ساتھی سے دل کی بات کریں" : "Talk to AI Companion";
      case 'activities':
        return isUrdu ? "پرسکون مشق شروع کریں" : "Try a Calming Exercise";
      default:
        return isUrdu ? "جرنل میں آج کا احساس لکھیں" : "Add a Reflection";
    }
  }

  IconData _actionIcon() {
    switch (widget.report.recommendedActionId) {
      case 'sos':
        return Icons.support_agent_rounded;
      case 'companion':
        return Icons.psychology_rounded;
      case 'activities':
        return Icons.spa_rounded;
      default:
        return Icons.edit_note_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final isUrdu = widget.isUrdu;
    final accent = _statusColor;
    final emotionTags = isUrdu ? report.emotionTagsUr : report.emotionTagsEn;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: report.isCrisisOverride
            ? const Color(0xFFFFF0F1).withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.44),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: report.isCrisisOverride
              ? const Color(0xFFDC6A73).withValues(alpha: 0.65)
              : Colors.white.withValues(alpha: 0.70),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Hybrid AI Pill + Bayesian Confidence Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C3E2D).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome_rounded, size: 13, color: Color(0xFF2C3E2D)),
                    const SizedBox(width: 5),
                    Text(
                      isUrdu ? "ہائبرڈ AI ویلنیس انڈیکس" : "Hybrid AI Wellness Index",
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2C3E2D),
                              height: 1.3,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF2C3E2D),
                            ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF2C3E2D).withValues(alpha: 0.16)),
                ),
                child: Text(
                  isUrdu
                      ? "${report.confidencePercent}% اعتماد • ${report.activeModalities}/4 ذرائع"
                      : "${report.confidencePercent}% conf • ${report.activeModalities}/4 sources",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF3E4B40),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Score + Status Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular Wellness Dial
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: report.wellnessIndex / 100.0,
                      strokeWidth: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.60),
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                      strokeCap: StrokeCap.round,
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${report.wellnessIndex}',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1E2D20),
                              height: 0.95,
                            ),
                          ),
                          Text(
                            '/100',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF4F5C52),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isUrdu ? report.statusUr : report.statusEn,
                        style: isUrdu
                            ? GoogleFonts.notoNastaliqUrdu(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: accent,
                                height: 1.4,
                              )
                            : GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isUrdu ? report.narrativeUr : report.narrativeEn,
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 11,
                              color: const Color(0xFF233226),
                              height: 1.55,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFF233226),
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Detected Emotion Chips (from Journal & Chat NLP)
          if (emotionTags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: emotionTags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.58),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF638466).withValues(alpha: 0.30),
                    ),
                  ),
                  child: Text(
                    '#$tag',
                    style: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2C3E2D),
                            height: 1.3,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2C3E2D),
                          ),
                  ),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 12),

          // Expandable "Why am I seeing this?" Counterfactual XAI Section
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isUrdu
                      ? "یہ نتیجہ کیسے بنا؟ (وضاحتی AI تجزیہ)"
                      : "Why am I seeing this? (Counterfactual XAI)",
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2C3E2D),
                          height: 1.3,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2C3E2D),
                        ),
                ),
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: const Color(0xFF2C3E2D),
                ),
              ],
            ),
          ),

          if (_isExpanded) ...[
            const SizedBox(height: 10),
            ...report.attributions.map((attr) {
              final impactPct = (attr.deltaRisk * 100).round();
              final barFraction = attr.deltaRisk.abs().clamp(0.04, 1.0);
              final isRiskDriver = attr.deltaRisk > 0.02;
              final barColor = isRiskDriver
                  ? const Color(0xFFDC6A73)
                  : const Color(0xFF4A7250);

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            isUrdu ? attr.labelUr : attr.labelEn,
                            style: isUrdu
                                ? GoogleFonts.notoNastaliqUrdu(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2D20),
                                    height: 1.3,
                                  )
                                : GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1E2D20),
                                  ),
                          ),
                        ),
                        Text(
                          impactPct > 0
                              ? '+$impactPct% risk'
                              : (impactPct < 0 ? '$impactPct% risk' : 'Neutral'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: barColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: barFraction,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.55),
                        valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isUrdu ? attr.detailUr : attr.detailEn,
                      style: isUrdu
                          ? GoogleFonts.notoNastaliqUrdu(
                              fontSize: 9.5,
                              color: const Color(0xFF455248),
                              height: 1.35,
                            )
                          : GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              color: const Color(0xFF455248),
                            ),
                    ),
                  ],
                ),
              );
            }),

            // Model Provenance Footer (Examiner-ready technical transparency)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.memory_rounded, size: 13, color: Color(0xFF4A7250)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'On-Device MLP (8→16→8→1) • ${(PostpartumNeuralModel.testAccuracy * 100).toStringAsFixed(1)}% Acc • ${(PostpartumNeuralModel.testF1Score * 100).toStringAsFixed(1)}% F1 • ${PostpartumNeuralModel.testRocAuc.toStringAsFixed(2)} AUC (n=${PostpartumNeuralModel.trainingSampleSize})',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF3E4D41),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Smart Next-Step Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _openRecommendedAction,
              icon: Icon(_actionIcon(), size: 17),
              label: Text(
                _actionLabel(isUrdu),
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent.withValues(alpha: 0.85),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
