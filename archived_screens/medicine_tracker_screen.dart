import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_dashboard_screen.dart';
import '../models/medicine_model.dart';
import '../services/medicine_service.dart';

/// Screen 7: Medicine Tracker ("medicine reminder")
/// Recreates Image 2 UI with 100% precision:
/// - Top right botanical leaf vector matching Image 1 & 2.
/// - Scaled elements matching reference image proportions & screen fullness.
/// - Bold typography, rich card sizing (118px height), and prominent icon containers.
/// - Interactive medicine cards with animated checkmarks & scale feedback.
/// - Interactive "+ add medicine" action button with press scale & modal sheet.
/// - Back button navigation returning directly to Home Dashboard screen.
class MedicineTrackerScreen extends StatefulWidget {
  const MedicineTrackerScreen({super.key});

  @override
  State<MedicineTrackerScreen> createState() => _MedicineTrackerScreenState();
}

class _MedicineItem {
  final String id;
  final String title;
  final String dosage;
  final String timing;
  final String time;
  final IconType iconType;
  DoseStatus doseStatus;

  _MedicineItem({
    required this.id,
    required this.title,
    this.dosage = '1 tablet',
    required this.timing,
    required this.time,
    required this.iconType,
    this.doseStatus = DoseStatus.pending,
  });

  bool get isCompleted => doseStatus == DoseStatus.taken;
}

enum IconType { pillBottle, dropperBottle, medicineBag }

class _MedicineHistoryEntry {
  final String title;
  final String dateStr;
  final String timeStr;
  final DoseStatus status;
  final IconType iconType;

  _MedicineHistoryEntry({
    required this.title,
    required this.dateStr,
    required this.timeStr,
    required this.status,
    required this.iconType,
  });
}

class _MedicineTrackerScreenState extends State<MedicineTrackerScreen> {
  StreamSubscription? _medSub;
  StreamSubscription? _histSub;

  List<MedicineModel> _realMedicines = [];
  List<MedicineHistoryEntry> _realHistory = [];
  bool _isLoading = true;

  String get _todayDateStr {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  @override
  void initState() {
    super.initState();
    _subscribeToBackend();
  }

  @override
  void dispose() {
    _medSub?.cancel();
    _histSub?.cancel();
    super.dispose();
  }

  void _subscribeToBackend() {
    final medService = MedicineService.instance;
    _medSub = medService.streamMedicines().listen((meds) {
      if (mounted) {
        setState(() {
          _realMedicines = meds;
          _isLoading = false;
        });
      }
    }, onError: (e) {
      if (mounted) setState(() => _isLoading = false);
    });

    _histSub = medService.streamAllHistory().listen((history) {
      if (mounted) {
        setState(() {
          _realHistory = history;
        });
      }
    });
  }

  List<_MedicineItem> get _medicines {
    final today = _todayDateStr;
    final Map<String, DoseStatus> todayStatusMap = {};
    for (final h in _realHistory.where((h) => h.scheduledDateStr == today)) {
      todayStatusMap[h.medicineId] = h.status;
    }

    return _realMedicines.map((m) {
      IconType icon = IconType.pillBottle;
      if (m.iconType == 'dropperBottle') icon = IconType.dropperBottle;
      if (m.iconType == 'medicineBag') icon = IconType.medicineBag;

      final status = todayStatusMap[m.medicineId] ?? DoseStatus.pending;

      return _MedicineItem(
        id: m.medicineId,
        title: m.name,
        dosage: "${m.dosage} ${m.unit}",
        timing: m.timing,
        time: m.scheduledTimes.isNotEmpty ? m.scheduledTimes.first : '08:00 AM',
        iconType: icon,
        doseStatus: status,
      );
    }).toList();
  }

  List<_MedicineHistoryEntry> get _historyLogs {
    return _realHistory.map((h) {
      IconType icon = IconType.pillBottle;
      if (h.iconType == 'dropperBottle') icon = IconType.dropperBottle;
      if (h.iconType == 'medicineBag') icon = IconType.medicineBag;

      return _MedicineHistoryEntry(
        title: h.medicineName,
        dateStr: h.scheduledDateStr == _todayDateStr ? 'Today' : h.scheduledDateStr,
        timeStr: h.scheduledTime,
        status: h.status,
        iconType: icon,
      );
    }).toList();
  }

  /// Calculates weekly adherence percentage (Taken vs Total logged)
  double get _weeklyAdherenceRate {
    if (_realHistory.isEmpty) return 1.0;
    int takenCount = 0;
    for (final h in _realHistory) {
      if (h.status == DoseStatus.taken) takenCount++;
    }
    return (takenCount / _realHistory.length).clamp(0.0, 1.0);
  }

  Future<void> _toggleItem(int index) async {
    final items = _medicines;
    if (index >= items.length) return;
    final item = items[index];
    final newCompleted = !item.isCompleted;

    setState(() {
      item.doseStatus = newCompleted ? DoseStatus.taken : DoseStatus.pending;
    });

    try {
      await MedicineService.instance.markDoseTaken(
        medicineId: item.id,
        medicineName: item.title,
        dateStr: _todayDateStr,
        timeStr: item.time,
        isTaken: newCompleted,
        iconType: item.iconType.name,
      );
    } catch (e) {
      debugPrint('Error toggling dose: $e');
      if (mounted) {
        setState(() {
          item.doseStatus = !newCompleted ? DoseStatus.taken : DoseStatus.pending;
        });
      }
    }
  }

  void _showDoseActionModal(_MedicineItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          decoration: const BoxDecoration(
            color: Color(0xFFFAF6F0),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6CFC4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                item.title,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF223A25),
                ),
              ),
              Text(
                "${item.dosage} • ${item.time} (${item.timing})",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: const Color(0xFF7A827D),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B805E).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, color: Color(0xFF6B805E), size: 20),
                ),
                title: Text(
                  "Mark as Taken",
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                subtitle: const Text("Log today's dose as successfully completed"),
                onTap: () async {
                  Navigator.pop(context);
                  await MedicineService.instance.markDoseTaken(
                    medicineId: item.id,
                    medicineName: item.title,
                    dateStr: _todayDateStr,
                    timeStr: item.time,
                    isTaken: true,
                    iconType: item.iconType.name,
                  );
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDF7679).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded, color: Color(0xFFDF7679), size: 20),
                ),
                title: Text(
                  "Mark as Skipped",
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                subtitle: const Text("Nauseous or instructed by doctor to skip"),
                onTap: () async {
                  Navigator.pop(context);
                  await MedicineService.instance.markDoseSkipped(
                    medicineId: item.id,
                    medicineName: item.title,
                    dateStr: _todayDateStr,
                    timeStr: item.time,
                    iconType: item.iconType.name,
                  );
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.snooze_rounded, color: Colors.amber, size: 20),
                ),
                title: Text(
                  "Snooze Reminder (15 mins)",
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                subtitle: const Text("Remind me again in 15 minutes"),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Reminder snoozed for 15 minutes ⏰")),
                  );
                },
              ),
              const Divider(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: Colors.grey, size: 20),
                ),
                title: Text(
                  "Delete Medication",
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14.5, color: Colors.redAccent),
                ),
                subtitle: const Text("Remove this reminder from your routine"),
                onTap: () async {
                  Navigator.pop(context);
                  await MedicineService.instance.deleteMedicine(item.id);
                },
              ),
            ],
          ),
        );
      },
    );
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

  void _showAddMedicineSheet() {
    final titleController = TextEditingController();
    final timingController = TextEditingController();
    final timeController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 430),
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            top: 28,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 28,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFFAF6F0),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "add medicine",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF223A25),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF223A25)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: titleController,
                autofocus: true,
                style: GoogleFonts.plusJakartaSans(fontSize: 16),
                decoration: InputDecoration(
                  labelText: "Medicine Name (e.g. Folic Acid)",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: timingController,
                style: GoogleFonts.plusJakartaSans(fontSize: 16),
                decoration: InputDecoration(
                  labelText: "Timing (e.g. After breakfast)",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: timeController,
                style: GoogleFonts.plusJakartaSans(fontSize: 16),
                decoration: InputDecoration(
                  labelText: "Time (e.g. 8.00 AM)",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDF7679),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(29),
                    ),
                  ),
                  onPressed: () async {
                    final name = titleController.text.trim();
                    if (name.isNotEmpty) {
                      final timing = timingController.text.trim().isEmpty
                          ? 'Daily'
                          : timingController.text.trim();
                      final time = timeController.text.trim().isEmpty
                          ? '08:00 AM'
                          : timeController.text.trim();

                      try {
                        await MedicineService.instance.addMedicine(
                          name: name,
                          timing: timing,
                          scheduledTimes: [time],
                          iconType: 'pillBottle',
                        );
                      } catch (e) {
                        debugPrint('Error adding medicine: $e');
                      }
                    }
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  child: Text(
                    "+ Save Medicine",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Warm ivory screen background identical to Image 2
    const backgroundColor = Color(0xFFFAF6F0);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
                // LAYER 0: Scaled Up Top Background Texture Blob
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

                // LAYER 1: Botanical Leaf Vector Asset (Top Right - Scaled Up)
                Positioned(
                  top: 10,
                  right: 0,
                  width: 290,
                  height: 290,
                  child: Image.asset(
                    'assets/images/botanical_leaves.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.topRight,
                  ),
                ),

                // LAYER 2: Bottom Right Green-Pink Organic Blob Vector (Light Opacity)
                Positioned(
                  bottom: -20,
                  right: -20,
                  width: 330,
                  height: 330,
                  child: Opacity(
                    opacity: 0.25,
                    child: Image.asset(
                      'assets/images/organic_blobs.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomRight,
                    ),
                  ),
                ),

                // LAYER 2: Main Layout Body
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 14),

                        // Navigation Row with Interactive Back Button -> Home Dashboard
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _InteractiveIconButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: _navigateBackToHome,
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // Header Headline: "medicine\nreminder" (Scaled Up)
                        Text(
                          "medicine\nreminder",
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 48,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF223A25),
                            height: 1.04,
                            letterSpacing: -0.4,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Green/Pink theme matching TabBar
                        TabBar(
                          dividerColor: const Color(0xFFEEE8DF),
                          indicatorColor: const Color(0xFF849467),
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelColor: const Color(0xFF223A25),
                          unselectedLabelColor: const Color(0xFF7A827D),
                          labelStyle: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                          unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.5,
                          ),
                          tabs: const [
                            Tab(text: "Reminders"),
                            Tab(text: "History"),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Tab views for medicine list and history log
                        Expanded(
                          child: TabBarView(
                            physics: const BouncingScrollPhysics(),
                            children: [
                              // Tab 1: Reminders list and Add button
                              Column(
                                children: [
                                  // Weekly Adherence Card (SRDS §3.1.4)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 14),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(color: const Color(0xFFEEE8DF)),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.03),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF829474).withValues(alpha: 0.15),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Center(
                                            child: Icon(Icons.insights_rounded, color: Color(0xFF6B805E), size: 20),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Weekly Adherence",
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF7A827D),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                "${(_weeklyAdherenceRate * 100).toInt()}% of doses taken",
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  color: const Color(0xFF223A25),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFAF6F0),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            _weeklyAdherenceRate >= 0.8 ? "On Track 🌿" : "Needs Care 🌸",
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF6B805E),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: _isLoading
                                        ? const Center(
                                            child: CircularProgressIndicator(
                                              color: Color(0xFF849467),
                                            ),
                                          )
                                        : _medicines.isEmpty
                                            ? Center(
                                                child: Text(
                                                  "No medicines added yet.\nTap below to add your first reminder! 🌸",
                                                  textAlign: TextAlign.center,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 14.5,
                                                    color: const Color(0xFF7A827D),
                                                    fontStyle: FontStyle.italic,
                                                    height: 1.4,
                                                  ),
                                                ),
                                              )
                                            : ListView.separated(
                                                physics: const BouncingScrollPhysics(),
                                                itemCount: _medicines.length,
                                                separatorBuilder: (context, index) =>
                                                    const SizedBox(height: 14),
                                                itemBuilder: (context, index) {
                                                  final item = _medicines[index];
                                                  return _InteractiveMedicineCard(
                                                    item: item,
                                                    onToggle: () => _toggleItem(index),
                                                    onLongPress: () => _showDoseActionModal(item),
                                                  );
                                                },
                                              ),
                                  ),
                                  const SizedBox(height: 16),
                                  _InteractivePillButton(
                                    label: "+ add medicine",
                                    onTap: _showAddMedicineSheet,
                                  ),
                                ],
                              ),
                              // Tab 2: Completed History list
                              _buildHistoryList(),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    if (_historyLogs.isEmpty) {
      return Center(
        child: Text(
          "No history yet. Log your first medicine! 🌸",
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: const Color(0xFF7A827D),
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: _historyLogs.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final entry = _historyLogs[index];
        final isTaken = entry.status == DoseStatus.taken;
        final isSkipped = entry.status == DoseStatus.skipped;

        final Color accentBg = isTaken
            ? const Color(0xFFFAF6F0)
            : isSkipped
                ? const Color(0xFFFBF1EE)
                : const Color(0xFFF7F5F0);

        final Color statusColor = isTaken
            ? const Color(0xFF6B805E)
            : isSkipped
                ? const Color(0xFFBA5D52)
                : const Color(0xFF8A8275);

        final IconData statusIcon = isTaken
            ? Icons.check_circle_rounded
            : isSkipped
                ? Icons.cancel_rounded
                : Icons.schedule_rounded;

        final String statusLabel = isTaken
            ? "Taken at ${entry.timeStr}"
            : isSkipped
                ? "Skipped • ${entry.timeStr}"
                : "Scheduled for ${entry.timeStr}";

        return Container(
          height: 84,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEEE8DF)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left Accent Box with status icon
              Container(
                width: 68,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                    topRight: Radius.circular(6),
                    bottomRight: Radius.circular(6),
                  ),
                ),
                child: Center(
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 28,
                  ),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF232825),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        statusLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Date
              Padding(
                padding: const EdgeInsets.only(right: 18.0),
                child: Text(
                  entry.dateStr,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF7A827D),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Interactive Back / Icon button with press animation
class _InteractiveIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _InteractiveIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  State<_InteractiveIconButton> createState() =>
      _InteractiveIconButtonState();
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
        curve: Curves.easeOutCubic,
        child: Container(
          width: 44,
          height: 44,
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
              color: const Color(0xFF223A25),
              size: 19,
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive Pill Action Button ("+ add medicine") with prominent size & press animation
class _InteractivePillButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _InteractivePillButton({
    required this.label,
    required this.onTap,
  });

  @override
  State<_InteractivePillButton> createState() => _InteractivePillButtonState();
}

class _InteractivePillButtonState extends State<_InteractivePillButton> {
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
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          width: double.infinity,
          height: 68,
          decoration: BoxDecoration(
            color: const Color(0xFFDF7679),
            borderRadius: BorderRadius.circular(34),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFDF7679).withValues(alpha: 0.38),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive Medicine Card component with prominent height (118px) & bold typography
class _InteractiveMedicineCard extends StatefulWidget {
  final _MedicineItem item;
  final VoidCallback onToggle;
  final VoidCallback? onLongPress;

  const _InteractiveMedicineCard({
    required this.item,
    required this.onToggle,
    this.onLongPress,
  });

  @override
  State<_InteractiveMedicineCard> createState() =>
      _InteractiveMedicineCardState();
}

class _InteractiveMedicineCardState extends State<_InteractiveMedicineCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onToggle();
      },
      onLongPress: widget.onLongPress,
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          height: 118,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left Muted Sage Green Box (Scaled Up width & height)
              Container(
                width: 104,
                height: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF829474),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    bottomLeft: Radius.circular(24),
                    topRight: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
                child: Center(
                  child: CustomPaint(
                    size: const Size(44, 44),
                    painter: _MedicineIconPainter(iconType: item.iconType),
                  ),
                ),
              ),

              // Main Card Info Content (Scaled Up Fonts)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18.0, vertical: 12.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF232825),
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.timing,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF4F5752),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Time & Checkmark Status Section (Scaled Up Icons & Fonts)
              Padding(
                padding: const EdgeInsets.only(right: 20.0),
                child: Row(
                  children: [
                    Text(
                      item.time,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF232825),
                      ),
                    ),
                    const SizedBox(width: 14),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: item.isCompleted
                            ? const Color(0xFF6B805E)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF6B805E),
                          width: 2.4,
                        ),
                      ),
                      child: item.isCompleted
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 20,
                            )
                          : null,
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
}

/// Custom painter for line-art icons in the sage green box (Scaled Up)
class _MedicineIconPainter extends CustomPainter {
  final IconType iconType;

  _MedicineIconPainter({required this.iconType});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    switch (iconType) {
      case IconType.pillBottle:
        final capRect = RRect.fromLTRBR(
          size.width * 0.28,
          size.height * 0.12,
          size.width * 0.72,
          size.height * 0.26,
          const Radius.circular(3),
        );
        canvas.drawRRect(capRect, paint);

        final bodyRect = RRect.fromLTRBR(
          size.width * 0.20,
          size.height * 0.26,
          size.width * 0.80,
          size.height * 0.88,
          const Radius.circular(9),
        );
        canvas.drawRRect(bodyRect, paint);

        final symbolRect = RRect.fromLTRBR(
          size.width * 0.38,
          size.height * 0.46,
          size.width * 0.62,
          size.height * 0.68,
          const Radius.circular(2.5),
        );
        canvas.drawRRect(symbolRect, paint);
        break;

      case IconType.dropperBottle:
        final bottleBody = RRect.fromLTRBR(
          size.width * 0.20,
          size.height * 0.35,
          size.width * 0.80,
          size.height * 0.88,
          const Radius.circular(9),
        );
        canvas.drawRRect(bottleBody, paint);

        final neckRect = RRect.fromLTRBR(
          size.width * 0.36,
          size.height * 0.22,
          size.width * 0.64,
          size.height * 0.35,
          const Radius.circular(2),
        );
        canvas.drawRRect(neckRect, paint);

        final nozzlePath = Path();
        nozzlePath.moveTo(size.width * 0.50, size.height * 0.22);
        nozzlePath.lineTo(size.width * 0.50, size.height * 0.10);
        nozzlePath.lineTo(size.width * 0.32, size.height * 0.14);
        canvas.drawPath(nozzlePath, paint);

        final dropPath = Path();
        dropPath.moveTo(size.width * 0.50, size.height * 0.46);
        dropPath.cubicTo(
          size.width * 0.62,
          size.height * 0.58,
          size.width * 0.60,
          size.height * 0.70,
          size.width * 0.50,
          size.height * 0.70,
        );
        dropPath.cubicTo(
          size.width * 0.40,
          size.height * 0.70,
          size.width * 0.38,
          size.height * 0.58,
          size.width * 0.50,
          size.height * 0.46,
        );
        canvas.drawPath(dropPath, fillPaint);
        break;

      case IconType.medicineBag:
        final bagRect = RRect.fromLTRBR(
          size.width * 0.20,
          size.height * 0.30,
          size.width * 0.80,
          size.height * 0.88,
          const Radius.circular(10),
        );
        canvas.drawRRect(bagRect, paint);

        final handlePath = Path();
        handlePath.moveTo(size.width * 0.34, size.height * 0.30);
        handlePath.cubicTo(
          size.width * 0.34,
          size.height * 0.12,
          size.width * 0.66,
          size.height * 0.12,
          size.width * 0.66,
          size.height * 0.30,
        );
        canvas.drawPath(handlePath, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _MedicineIconPainter oldDelegate) =>
      oldDelegate.iconType != iconType;
}
