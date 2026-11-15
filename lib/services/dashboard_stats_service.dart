import 'dart:async';
import 'package:flutter/foundation.dart';

import '../models/epds_assessment.dart';
import '../models/growth_calculation_result.dart';
import '../models/initial_questionnaire_result.dart';
import '../models/medicine_model.dart';
import '../repositories/initial_questionnaire_repository.dart';
import 'auth_service.dart';
import 'baby_growth_service.dart';
import 'epds_service.dart';
import 'medicine_service.dart';
<<<<<<< HEAD
import 'local_storage_service.dart';
=======
>>>>>>> origin/main

/// Aggregated user dashboard statistics model calculated dynamically
/// from the currently authenticated user's real Firestore subcollections.
class DashboardStatistics {
  // Medicine statistics
  final int activeMedicinesCount;
  final int dosesScheduledToday;
  final int dosesTakenToday;
  final int dosesSkippedToday;
  final double medicationAdherencePercentage;

  // Infant growth statistics
  final GrowthCalculationResult growthResult;

  // EPDS statistics
  final EpdsAssessment? latestEpds;
  final int epdsAssessmentsCount;
  final List<EpdsAssessment> epdsHistory;

  // Questionnaire statistics
  final InitialQuestionnaireResult? latestQuestionnaire;

  const DashboardStatistics({
    required this.activeMedicinesCount,
    required this.dosesScheduledToday,
    required this.dosesTakenToday,
    required this.dosesSkippedToday,
    required this.medicationAdherencePercentage,
    required this.growthResult,
    this.latestEpds,
    required this.epdsAssessmentsCount,
    required this.epdsHistory,
    this.latestQuestionnaire,
  });

  factory DashboardStatistics.empty() {
    return DashboardStatistics(
      activeMedicinesCount: 0,
      dosesScheduledToday: 0,
      dosesTakenToday: 0,
      dosesSkippedToday: 0,
      medicationAdherencePercentage: 0.0,
      growthResult: GrowthCalculationResult.empty(),
      latestEpds: null,
      epdsAssessmentsCount: 0,
      epdsHistory: const [],
      latestQuestionnaire: null,
    );
  }
}

/// Service aggregating statistics across Medicine, Infant Growth, EPDS, and Questionnaire
/// using the authenticated user's Firestore records.
class DashboardStatsService {
  DashboardStatsService._privateConstructor();
  static final DashboardStatsService instance = DashboardStatsService._privateConstructor();

  final AuthService _auth = AuthService.instance;
  final MedicineService _medService = MedicineService.instance;
  final BabyGrowthService _growthService = BabyGrowthService.instance;
  final EpdsService _epdsService = EpdsService.instance;
  final InitialQuestionnaireRepository _qRepo = LocalInitialQuestionnaireRepository();

  /// Loads complete, fresh statistics for the currently authenticated user.
  /// If unauthenticated, returns an empty statistics object.
  Future<DashboardStatistics> loadUserStatistics() async {
    final user = _auth.currentUser;
    if (user == null) {
      return DashboardStatistics.empty();
    }

    try {
      // 1. Fetch medicines
      final medicines = await _medService.getMedicines();
      final activeMeds = medicines.where((m) => m.isActive).toList();

      // 2. Fetch today's date formatted (YYYY-MM-DD)
      final now = DateTime.now();
      final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

      // 3. Count scheduled doses for today
      int scheduledDoses = 0;
      for (final med in activeMeds) {
        scheduledDoses += med.scheduledTimes.length;
      }

      // 4. Fetch all history to calculate adherence
      final historyRecords = await _medService.streamAllHistory().first;
      final todayRecords = historyRecords.where((h) => h.scheduledDateStr == todayStr).toList();

      final dosesTakenToday = todayRecords.where((h) => h.status == DoseStatus.taken).length;
      final dosesSkippedToday = todayRecords.where((h) => h.status == DoseStatus.skipped).length;

      // Adherence across all recorded history
      double adherence = 0.0;
      if (historyRecords.isNotEmpty) {
        final takenCount = historyRecords.where((h) => h.status == DoseStatus.taken).length;
        adherence = (takenCount / historyRecords.length) * 100.0;
      } else if (scheduledDoses > 0) {
        adherence = (dosesTakenToday / scheduledDoses) * 100.0;
      }

      // 5. Fetch growth records & calculate metrics
      final growthRecords = await _growthService.getGrowthRecords();
      final growthResult = _growthService.calculateGrowthMetrics(growthRecords);

      // 6. Fetch EPDS history
      final epdsHistory = await _epdsService.getAssessmentHistory();
      final latestEpds = epdsHistory.isNotEmpty ? epdsHistory.first : null;

      // 7. Fetch initial questionnaire result
      final latestQ = await _qRepo.getLatestResult();

<<<<<<< HEAD
      final stats = DashboardStatistics(
=======
      return DashboardStatistics(
>>>>>>> origin/main
        activeMedicinesCount: activeMeds.length,
        dosesScheduledToday: scheduledDoses,
        dosesTakenToday: dosesTakenToday,
        dosesSkippedToday: dosesSkippedToday,
        medicationAdherencePercentage: adherence.clamp(0.0, 100.0),
        growthResult: growthResult,
        latestEpds: latestEpds,
        epdsAssessmentsCount: epdsHistory.length,
        epdsHistory: epdsHistory,
        latestQuestionnaire: latestQ,
      );
<<<<<<< HEAD

      // Cache snapshot to Hive for instant offline rendering
      LocalStorageService.instance.saveDashboardData(user.uid, 'stats_summary', {
        'activeMedsCount': activeMeds.length,
        'scheduledDoses': scheduledDoses,
        'dosesTakenToday': dosesTakenToday,
        'adherence': adherence,
        'epdsCount': epdsHistory.length,
        'latestEpdsScore': latestEpds?.totalScore,
        'cachedAt': DateTime.now().toIso8601String(),
      });

      return stats;
=======
>>>>>>> origin/main
    } catch (e) {
      debugPrint('[DashboardStatsService] Error loading user stats: $e');
      return DashboardStatistics.empty();
    }
  }
}
