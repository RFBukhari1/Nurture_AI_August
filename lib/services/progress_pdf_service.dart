import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/activity_catalogue.dart';
import '../models/activity.dart';
import '../models/epds_assessment.dart';
import '../models/initial_questionnaire_result.dart';
import '../repositories/activity_repository.dart';
import '../repositories/epds_repository.dart';
import '../repositories/initial_questionnaire_repository.dart';
import 'epds_service.dart';

/// Clinical PDF Export Service for NurtureAI Progress Dashboard.
///
/// Generates a standardized, healthcare-practitioner-shareable PDF summary
/// documenting EPDS longitudinal screening trajectories, self-harm risk indicators,
/// coping toolkit completions, and baseline questionnaire domain profiles.
///
/// Complies with Clinical ProtocolSection 3.1.7 and Section 2.4 (Healthcare Observer Role).
class ProgressPdfService {
  ProgressPdfService._();
  static final ProgressPdfService instance = ProgressPdfService._();

  /// Generates the PDF document bytes
  Future<Uint8List> generateClinicalReportBytes({
    required List<EpdsAssessment> epdsHistory,
    InitialQuestionnaireResult? questionnaireResult,
    required List<ActivityCompletion> activityCompletions,
    String? patientId,
  }) async {
    final pdf = pw.Document();

    final latestAssessment = epdsHistory.isNotEmpty ? epdsHistory.first : null;
    final idString = patientId ?? (latestAssessment?.userId ?? "NURTURE-ANON-MAMA");
    final generatedDate = DateTime.now();

    // Sort EPDS history newest first
    final sortedEpds = List<EpdsAssessment>.from(epdsHistory)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    // Calculate activity category breakdown
    final Map<String, int> categoryCounts = {};
    for (final comp in activityCompletions) {
      final act = ActivityCatalogue.getById(comp.activityId);
      final catName = act != null ? act.category.name : 'Wellness';
      categoryCounts[catName] = (categoryCounts[catName] ?? 0) + 1;
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // 1. Header Banner
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "NURTURE AI",
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex("2C3E2D"),
                      ),
                    ),
                    pw.Text(
                      "Maternal Mental Health & Wellness Clinical Summary",
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex("638466"),
                      ),
                    ),
                    pw.Text(
                      "Observer Report for Healthcare Providers",
                      style: const pw.TextStyle(
                        fontSize: 9.5,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      "Report Date: ${_formatDate(generatedDate)}",
                      style: pw.TextStyle(
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex("2C3E2D"),
                      ),
                    ),
                    pw.Text(
                      "Patient Reference: $idString",
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Divider(thickness: 1.5, color: PdfColor.fromHex("638466")),
            pw.SizedBox(height: 14),

            // 2. Executive Clinical Summary Cards
            pw.Row(
              children: [
                _buildSummaryBox(
                  title: "LATEST EPDS SCORE",
                  value: latestAssessment != null
                      ? "${latestAssessment.totalScore} / 30"
                      : "No Record",
                  subtitle: latestAssessment != null
                      ? "${_formatRiskTier(latestAssessment.riskLevel)} Tier"
                      : "Pending initial screen",
                  headerColor: _getRiskPdfColor(latestAssessment?.riskLevel),
                ),
                pw.SizedBox(width: 12),
                _buildSummaryBox(
                  title: "ITEM 10 (SELF-HARM)",
                  value: latestAssessment != null
                      ? (latestAssessment.item10Score > 0 ? "FLAGGED" : "NEGATIVE")
                      : "N/A",
                  subtitle: latestAssessment != null && latestAssessment.item10Score > 0
                      ? "Crisis Protocol Triggered"
                      : "No ideation reported",
                  headerColor: latestAssessment != null && latestAssessment.item10Score > 0
                      ? PdfColor.fromHex("DC6A73")
                      : PdfColor.fromHex("638466"),
                ),
                pw.SizedBox(width: 12),
                _buildSummaryBox(
                  title: "COPING ENGAGEMENT",
                  value: "${activityCompletions.length} Sessions",
                  subtitle: "Grounding activities logged",
                  headerColor: PdfColor.fromHex("2C3E2D"),
                ),
              ],
            ),

            pw.SizedBox(height: 20),

            // 3. EPDS Assessment Longitudinal History
            pw.Text(
              "1. Edinburgh Postnatal Depression Scale (EPDS) Longitudinal Records",
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex("2C3E2D"),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              "Validated 10-item clinical screening scale (Score range: 0–30. Scores >=13 or Item 10 >0 indicate elevated clinical risk).",
              style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 8),

            if (sortedEpds.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Text(
                  "No EPDS screening assessments completed to date.",
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                ),
              )
            else
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.8),
                columnWidths: const {
                  0: pw.FlexColumnWidth(2.0),
                  1: pw.FlexColumnWidth(1.2),
                  2: pw.FlexColumnWidth(1.5),
                  3: pw.FlexColumnWidth(1.5),
                  4: pw.FlexColumnWidth(3.0),
                },
                children: [
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColor.fromHex("F2ECE4")),
                    children: [
                      _buildTableCell("Assessment Date", isHeader: true),
                      _buildTableCell("Score", isHeader: true),
                      _buildTableCell("Item 10 Flag", isHeader: true),
                      _buildTableCell("Risk Tier", isHeader: true),
                      _buildTableCell("Clinical Interpretation", isHeader: true),
                    ],
                  ),
                  ...sortedEpds.map((epds) {
                    final isHighOrCrit = epds.riskLevel == EpdsRiskLevel.high ||
                        epds.riskLevel == EpdsRiskLevel.critical ||
                        epds.item10Score > 0;
                    return pw.TableRow(
                      decoration: pw.BoxDecoration(
                        color: isHighOrCrit ? PdfColor.fromHex("FFF5F5") : PdfColors.white,
                      ),
                      children: [
                        _buildTableCell(_formatDate(epds.completedAt)),
                        _buildTableCell("${epds.totalScore} / 30", isBold: true),
                        _buildTableCell(
                          epds.item10Score > 0 ? "Positive (>0)" : "Negative (0)",
                          textColor: epds.item10Score > 0 ? PdfColor.fromHex("DC6A73") : null,
                          isBold: epds.item10Score > 0,
                        ),
                        _buildTableCell(_formatRiskTier(epds.riskLevel)),
                        _buildTableCell(_getClinicalInterpretation(epds)),
                      ],
                    );
                  }),
                ],
              ),

            pw.SizedBox(height: 22),

            // 4. Initial Baseline Questionnaire Insights (If available)
            if (questionnaireResult != null) ...[
              pw.Text(
                "2. Baseline Postpartum Wellness Profile (Initial Intake)",
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex("2C3E2D"),
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          "Completed: ${_formatDate(questionnaireResult.completedAt)}",
                          style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold),
                        ),
                        pw.Text(
                          "Safety Status: ${questionnaireResult.safetyState.safetyLevel.toUpperCase()}",
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            fontWeight: pw.FontWeight.bold,
                            color: questionnaireResult.safetyState.hasSafetyConcern
                                ? PdfColor.fromHex("DC6A73")
                                : PdfColor.fromHex("638466"),
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      "Reported Needs & Goals: ${questionnaireResult.userGoals.join(', ')}",
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      "Identified Stressors / Triggers: ${questionnaireResult.triggers.join(', ')}",
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      "Coping Preferences: ${questionnaireResult.copingPreferences.join(', ')}",
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 22),
            ],

            // 5. Coping Toolkit Engagement Summary
            pw.Text(
              "3. Algorithmic Coping Toolkit Engagement Summary",
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex("2C3E2D"),
              ),
            ),
            pw.SizedBox(height: 6),
            if (categoryCounts.isEmpty)
              pw.Text(
                "No completed grounding sessions logged.",
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              )
            else
              pw.Wrap(
                spacing: 12,
                runSpacing: 8,
                children: categoryCounts.entries.map((entry) {
                  return pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: pw.BoxDecoration(
                      color: PdfColor.fromHex("F7F2EB"),
                      borderRadius: pw.BorderRadius.circular(6),
                      border: pw.Border.all(color: PdfColors.grey300),
                    ),
                    child: pw.Text(
                      "${entry.key.toUpperCase()}: ${entry.value} completed",
                      style: pw.TextStyle(
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex("2C3E2D"),
                      ),
                    ),
                  );
                }).toList(),
              ),

            pw.SizedBox(height: 28),

            // 6. Clinical Disclaimer (Clinical ProtocolSection 4.2.4 & 4.2.5)
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex("FAF8F5"),
                borderRadius: pw.BorderRadius.circular(6),
                border: pw.Border.all(color: PdfColor.fromHex("E5D5B5")),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "CLINICAL OBSERVER NOTICE & DISCLAIMER",
                    style: pw.TextStyle(
                      fontSize: 8.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex("2C3E2D"),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    "NurtureAI is an auxiliary psychological wellness screening tool, not a diagnostic medical device or emergency service. The Edinburgh Postnatal Depression Scale (EPDS) is a validated self-report screening instrument designed to assist healthcare professionals in identifying symptoms associated with postpartum depression. A positive screening or elevated risk tier warrants comprehensive diagnostic evaluation by a licensed healthcare provider or psychiatric clinician.",
                    style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700, lineSpacing: 1.2),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  /// Triggers the system print / PDF preview dialog
  Future<void> exportAndPrintReport(
    BuildContext context, {
    required List<EpdsAssessment> epdsHistory,
    InitialQuestionnaireResult? questionnaireResult,
    required List<ActivityCompletion> activityCompletions,
    String? patientId,
  }) async {
    final pdfBytes = await generateClinicalReportBytes(
      epdsHistory: epdsHistory,
      questionnaireResult: questionnaireResult,
      activityCompletions: activityCompletions,
      patientId: patientId,
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: "NurtureAI_Clinical_Summary_${DateTime.now().millisecondsSinceEpoch}.pdf",
    );
  }

  /// Automatically aggregates on-device & cloud records and generates the printable A4 PDF clinical report
  Future<void> exportFullClinicalSummary(
    BuildContext context, {
    String? patientId,
  }) async {
    List<EpdsAssessment> epdsHistory = [];
    try {
      epdsHistory = await EpdsService.instance.getAssessmentHistory();
    } catch (_) {}

    if (epdsHistory.isEmpty) {
      try {
        final epdsRepo = LocalEpdsRepository();
        epdsHistory = await epdsRepo.getAssessmentHistory();
      } catch (_) {}
    }

    InitialQuestionnaireResult? questionnaireResult;
    try {
      final qRepo = LocalInitialQuestionnaireRepository();
      questionnaireResult = await qRepo.getLatestResult();
    } catch (_) {}

    List<ActivityCompletion> activityCompletions = [];
    try {
      final actRepo = LocalActivityRepository();
      activityCompletions = await actRepo.getCompletionHistory(limit: 100);
    } catch (_) {}

    await exportAndPrintReport(
      context,
      epdsHistory: epdsHistory,
      questionnaireResult: questionnaireResult,
      activityCompletions: activityCompletions,
      patientId: patientId,
    );
  }

  // --- Helper Widgets & Formatters ---

  pw.Widget _buildSummaryBox({
    required String title,
    required String value,
    required String subtitle,
    required PdfColor headerColor,
  }) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
                color: headerColor,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex("2C3E2D"),
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              subtitle,
              style: const pw.TextStyle(
                fontSize: 7.5,
                color: PdfColors.grey700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildTableCell(
    String text, {
    bool isHeader = false,
    bool isBold = false,
    PdfColor? textColor,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 8.5 : 8,
          fontWeight: isHeader || isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: textColor ?? (isHeader ? PdfColor.fromHex("2C3E2D") : PdfColors.black),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return "${dt.day} ${months[dt.month - 1]} ${dt.year}";
  }

  String _formatRiskTier(EpdsRiskLevel level) {
    switch (level) {
      case EpdsRiskLevel.low:
        return "Low Risk";
      case EpdsRiskLevel.moderate:
        return "Moderate Risk";
      case EpdsRiskLevel.high:
        return "High Risk";
      case EpdsRiskLevel.critical:
        return "Critical Risk";
    }
  }

  PdfColor _getRiskPdfColor(EpdsRiskLevel? level) {
    if (level == null) return PdfColors.grey700;
    switch (level) {
      case EpdsRiskLevel.low:
        return PdfColor.fromHex("638466");
      case EpdsRiskLevel.moderate:
        return PdfColor.fromHex("D6C3A1");
      case EpdsRiskLevel.high:
      case EpdsRiskLevel.critical:
        return PdfColor.fromHex("DC6A73");
    }
  }

  String _getClinicalInterpretation(EpdsAssessment epds) {
    if (epds.item10Score > 0) {
      return "Critical: Self-harm ideation endorsed. Urgent evaluation recommended.";
    }
    if (epds.totalScore >= 13) {
      return "High probability of depressive disorder. Clinical referral suggested.";
    }
    if (epds.totalScore >= 10) {
      return "Moderate depressive symptoms. Supportive self-care and monitoring advised.";
    }
    return "Scores within normal range. Routine wellness support indicated.";
  }
}
