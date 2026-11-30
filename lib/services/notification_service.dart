import 'dart:async';
import 'dart:io' show Platform;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/medicine_model.dart';
import '../models/notification_preferences.dart';
import '../screens/epds_quiz_screen.dart';
import '../screens/home_dashboard_screen.dart';
import 'local_storage_service.dart';
import 'medicine_service.dart';

/// Top-level background notification action handler required by flutter_local_notifications
/// when the user taps an action button (e.g. "Taken" or "Remind Later") while the app is closed.
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  debugPrint(
    '[NotificationService] Background action: ${notificationResponse.actionId}, payload: ${notificationResponse.payload}',
  );
}

/// Centralized, offline-first notification and reminder service for NurtureAI.
///
/// Features:
/// - Works 100% offline without requiring internet or Firebase Cloud Messaging.
/// - Schedules daily recurring medicine intake alarms with "Taken" and "Remind Later" actions.
/// - Schedules daily recurring EPDS maternal mental health check-ins.
/// - Suppresses EPDS check-in notification for the day once completed.
/// - Deterministic notification IDs prevent duplicates.
/// - Automatic multi-user isolation: cancels prior user's notifications on logout
///   and restores current user's notifications on login.
/// - Stores notification preferences and completion state locally in Hive.
/// - Syncs notification preferences to Cloud Firestore when internet is available.
class NotificationService {
  NotificationService._privateConstructor();
  static final NotificationService instance = NotificationService._privateConstructor();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  /// Global navigator key allowing notification taps to navigate from any context.
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  bool _isInitialized = false;

  // Channels
  static const String channelMedicineId = 'nurture_medicines';
  static const String channelMedicineName = 'Medicine Reminders';
  static const String channelMedicineDesc = 'Timely reminders for scheduled medications';

  static const String channelEpdsId = 'nurture_epds_v2';
  static const String channelEpdsName = 'Daily Emotional Check-in';
  static const String channelEpdsDesc = 'Gentle daily check-in reminders for maternal wellness';

  // Fixed Notification IDs
  static const int epdsNotificationId = 101;
  static const int testNotificationId = 999;

  /// Initializes timezone database and local notifications plugin.
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // 1. Initialize timezone data matching device's local timezone offset
      tz.initializeTimeZones();
      try {
        final offset = DateTime.now().timeZoneOffset;
        tz.Location? loc;
        if (offset.inMinutes == 300) {
          loc = tz.timeZoneDatabase.locations['Asia/Karachi'];
        }
        loc ??= tz.timeZoneDatabase.locations.values.firstWhere(
          (l) =>
              l.currentTimeZone.offset == offset.inMilliseconds &&
              !l.currentTimeZone.isDst,
          orElse: () => tz.timeZoneDatabase.locations.values.firstWhere(
            (l) => l.currentTimeZone.offset == offset.inMilliseconds,
            orElse: () => tz.local,
          ),
        );
        tz.setLocalLocation(loc);
        debugPrint('[NotificationService] Timezone initialized. Local: ${loc.name} (Offset: ${offset.inMinutes}m)');
      } catch (e) {
        debugPrint('[NotificationService] Timezone initialization fallback: $e');
      }

      // 2. Platform initialization settings
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // 3. Initialize plugin with tap/action handler
      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _handleNotificationResponse,
        onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      );

      // 4. Create Android Notification Channels
      if (!kIsWeb) {
        final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              channelMedicineId,
              channelMedicineName,
              description: channelMedicineDesc,
              importance: Importance.high,
              enableVibration: true,
              playSound: true,
            ),
          );

          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              channelEpdsId,
              channelEpdsName,
              description: channelEpdsDesc,
              importance: Importance.high,
              enableVibration: true,
              playSound: true,
            ),
          );
        }
      }

      _isInitialized = true;
      debugPrint('[NotificationService] Local notifications initialized successfully.');
    } catch (e) {
      debugPrint('[NotificationService] Initialization error: $e');
      _isInitialized = true;
    }
  }

  // ===========================================================================
  // 1. PERMISSIONS
  // ===========================================================================

  /// Requests notification permissions on Android (API 33+) and iOS.
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;

    try {
      if (Platform.isAndroid) {
        final android = _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await android?.requestNotificationsPermission() ?? false;
        try {
          await android?.requestExactAlarmsPermission();
        } catch (_) {}
        return granted;
      } else if (Platform.isIOS) {
        final ios = _localNotifications.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        return await ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
    } catch (e) {
      debugPrint('[NotificationService] Error requesting permissions: $e');
    }
    return false;
  }

  /// Checks if notification permissions are granted.
  Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return false;
    try {
      if (Platform.isAndroid) {
        final android = _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await android?.areNotificationsEnabled() ?? true;
      }
    } catch (_) {}
    return true;
  }

  // ===========================================================================
  // 2. DETERMINISTIC NOTIFICATION ID GENERATORS
  // ===========================================================================

  /// Generates a stable, unique integer ID for a specific medicine scheduled time.
  int getMedicineNotificationId(String medicineId, String timeStr) {
    return (medicineId.hashCode ^ timeStr.hashCode).abs() % 1000000 + 1000;
  }

  /// Generates a stable integer ID for a medicine snooze notification.
  int getMedicineSnoozeId(String medicineId) {
    return (medicineId.hashCode ^ 'snooze'.hashCode).abs() % 1000000 + 500000;
  }

  // ===========================================================================
  // 3. MEDICINE REMINDERS (OFFLINE-FIRST)
  // ===========================================================================

  /// Schedules a zoned notification using AlarmClock mode (exempt from Doze &
  /// Xiaomi/MIUI battery throttling), falling back to exactAllowWhileIdle and
  /// inexactAllowWhileIdle if restricted by the OS.
  Future<void> _scheduleZonedWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    DateTimeComponents? matchDateTimeComponents,
    String? payload,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }
    final modes = <AndroidScheduleMode>[
      AndroidScheduleMode.alarmClock,
      AndroidScheduleMode.exactAllowWhileIdle,
      AndroidScheduleMode.inexactAllowWhileIdle,
    ];
    Object? lastError;
    for (final mode in modes) {
      try {
        await _localNotifications.zonedSchedule(
          id,
          title,
          body,
          scheduledDate,
          details,
          androidScheduleMode: mode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: matchDateTimeComponents,
          payload: payload,
        );
        debugPrint('[NotificationService] Scheduled ID=$id at $scheduledDate with mode=$mode');
        return;
      } catch (e) {
        lastError = e;
        debugPrint('[NotificationService] Schedule mode $mode failed ($e); trying next fallback.');
      }
    }
    if (lastError != null) {
      throw lastError;
    }
  }

  /// Schedules daily recurring local alarms for all scheduled times of a [MedicineModel].
  Future<void> scheduleMedicineReminders(MedicineModel medicine) async {
    if (kIsWeb || !medicine.isActive) return;
    if (!_isInitialized) await initialize();

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final prefs = await LocalStorageService.instance.getNotificationPreferences(uid);
      if (!prefs.notificationsEnabled || !prefs.medicineRemindersEnabled) {
        debugPrint('[NotificationService] Medicine reminders disabled by user preferences.');
        return;
      }
    }

    if (!await areNotificationsEnabled()) {
      await requestPermissions();
    }

    for (final timeStr in medicine.scheduledTimes) {
      await _scheduleSingleDoseReminder(medicine: medicine, timeStr: timeStr);
    }
  }

  /// Internal: schedules a daily recurring notification at a specific time.
  Future<void> _scheduleSingleDoseReminder({
    required MedicineModel medicine,
    required String timeStr,
  }) async {
    final notificationId = getMedicineNotificationId(medicine.medicineId, timeStr);
    final scheduledTime = _parseNextOccurrence(timeStr);

    final title = 'Time for your medicine 💊';
    final dosageText = medicine.dosage.isNotEmpty ? ' (${medicine.dosage} ${medicine.unit})' : '';
    final body = "It's time to take your ${medicine.name}$dosageText. Take care of yourself!";

    // Action payload: type|medicineId|medicineName|timeStr
    final payload = 'medicine|${medicine.medicineId}|${medicine.name}|$timeStr';

    final androidDetails = AndroidNotificationDetails(
      channelMedicineId,
      channelMedicineName,
      channelDescription: channelMedicineDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.reminder,
      actions: const [
        AndroidNotificationAction(
          'action_taken',
          'Taken 🌸',
          showsUserInterface: true,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          'action_snooze',
          'Remind Later ⏰',
          showsUserInterface: false,
          cancelNotification: true,
        ),
      ],
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      categoryIdentifier: 'MEDICINE_ACTIONS',
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _scheduleZonedWithFallback(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: scheduledTime,
        details: details,
        matchDateTimeComponents: DateTimeComponents.time, // Repeats daily!
        payload: payload,
      );
      debugPrint('[NotificationService] Scheduled recurring reminder for ${medicine.name} at $timeStr -> $scheduledTime (ID: $notificationId)');
    } catch (e) {
      debugPrint('[NotificationService] Error scheduling medicine reminder: $e');
    }
  }

  /// Cancels all scheduled dose notifications for a specific medicine.
  Future<void> cancelMedicineReminders(String medicineId, {List<String>? scheduledTimes}) async {
    if (kIsWeb) return;

    if (scheduledTimes != null) {
      for (final time in scheduledTimes) {
        final id = getMedicineNotificationId(medicineId, time);
        await _localNotifications.cancel(id);
      }
    } else {
      // Cancel standard common offsets
      for (int hour = 0; hour < 24; hour++) {
        final fakeTime = '${hour.toString().padLeft(2, '0')}:00';
        await _localNotifications.cancel(getMedicineNotificationId(medicineId, fakeTime));
      }
    }
    // Also cancel any active snooze
    await cancelSnoozeReminder(medicineId);
    debugPrint('[NotificationService] Cancelled medicine reminders for: $medicineId');
  }

  /// Schedules a one-time snooze follow-up notification after [delayMinutes].
  Future<void> scheduleSnoozeReminder({
    required String medicineId,
    required String medicineName,
    required String timeStr,
    int delayMinutes = 15,
  }) async {
    if (kIsWeb) return;

    final snoozeId = getMedicineSnoozeId(medicineId);
    final now = tz.TZDateTime.now(tz.local);
    final snoozeTime = now.add(Duration(minutes: delayMinutes));

    final title = 'Gentle Reminder: $medicineName 💊';
    final body = "A quick reminder to take your $medicineName. Sending hugs! 🌸";
    final payload = 'medicine|$medicineId|$medicineName|$timeStr';

    final androidDetails = AndroidNotificationDetails(
      channelMedicineId,
      channelMedicineName,
      channelDescription: channelMedicineDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      actions: const [
        AndroidNotificationAction(
          'action_taken',
          'Taken 🌸',
          showsUserInterface: true,
          cancelNotification: true,
        ),
      ],
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
    );

    try {
      await _scheduleZonedWithFallback(
        id: snoozeId,
        title: title,
        body: body,
        scheduledDate: snoozeTime,
        details: details,
        payload: payload,
      );
      debugPrint('[NotificationService] Scheduled snooze for $medicineName in $delayMinutes minutes (ID: $snoozeId)');
    } catch (e) {
      debugPrint('[NotificationService] Error scheduling snooze: $e');
    }
  }

  /// Cancels an active snooze reminder for a medicine.
  Future<void> cancelSnoozeReminder(String medicineId) async {
    final snoozeId = getMedicineSnoozeId(medicineId);
    await _localNotifications.cancel(snoozeId);
  }

  // ===========================================================================
  // 4. DAILY EPDS ASSESSMENT CHECK-IN REMINDERS
  // ===========================================================================

  /// Schedules the daily recurring EPDS check-in reminder.
  /// If the user already completed their assessment today, starts tomorrow.
  Future<void> scheduleDailyEpdsReminder({
    required int hour,
    required int minute,
    String? lastCompletedDateStr,
  }) async {
    if (kIsWeb) return;

    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    // Check if user already completed EPDS today
    final alreadyCompletedToday = lastCompletedDateStr == todayStr;

    final tzNow = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      tzNow.year,
      tzNow.month,
      tzNow.day,
      hour,
      minute,
    );

    // If already passed today or already completed today, schedule for tomorrow
    if (scheduledDate.isBefore(tzNow) || alreadyCompletedToday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const title = 'A little check-in for you 🌷';
    const body = 'Take a moment for yourself. How have you been feeling today?';
    const payload = 'epds';

    final androidDetails = const AndroidNotificationDetails(
      channelEpdsId,
      channelEpdsName,
      channelDescription: channelEpdsDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      category: AndroidNotificationCategory.reminder,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
    );

    try {
      await _scheduleZonedWithFallback(
        id: epdsNotificationId,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        details: details,
        matchDateTimeComponents: DateTimeComponents.time, // Repeats daily!
        payload: payload,
      );
      debugPrint('[NotificationService] Scheduled daily EPDS reminder for $hour:${minute.toString().padLeft(2, '0')} -> $scheduledDate (Already completed today: $alreadyCompletedToday)');
    } catch (e) {
      debugPrint('[NotificationService] Error scheduling EPDS reminder: $e');
    }
  }

  /// Cancels the daily EPDS check-in reminder.
  Future<void> cancelEpdsReminder() async {
    await _localNotifications.cancel(epdsNotificationId);
    debugPrint('[NotificationService] Cancelled daily EPDS reminder.');
  }

  /// Marks that the user completed an EPDS assessment today.
  /// Suppresses reminder for the rest of today and reschedules for tomorrow.
  Future<void> markEpdsCompletedForToday(String uid) async {
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    await LocalStorageService.instance.recordEpdsCompletedDate(uid, todayStr);
    final prefs = await LocalStorageService.instance.getNotificationPreferences(uid);

    if (prefs.notificationsEnabled && prefs.epdsReminderEnabled) {
      await scheduleDailyEpdsReminder(
        hour: prefs.epdsReminderHour,
        minute: prefs.epdsReminderMinute,
        lastCompletedDateStr: todayStr,
      );
    }
    debugPrint('[NotificationService] Recorded EPDS completion for $todayStr; today reminder suppressed.');
  }

  // ===========================================================================
  // 5. TEST NOTIFICATION
  // ===========================================================================

  /// Sends an immediate test notification for user verification.
  Future<void> sendTestNotification({
    String title = 'NurtureAI Reminder 🌸',
    String body = 'Notifications are active! Your reminders will appear on schedule.',
  }) async {
    if (kIsWeb) return;
    if (!_isInitialized) await initialize();
    if (!await areNotificationsEnabled()) {
      await requestPermissions();
    }

    final androidDetails = const AndroidNotificationDetails(
      channelMedicineId,
      channelMedicineName,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
    );

    await _localNotifications.show(
      testNotificationId,
      title,
      body,
      details,
      payload: 'test',
    );
  }

  // ===========================================================================
  // 6. RESCHEDULING & MULTI-USER ISOLATION
  // ===========================================================================

  /// Reschedules all active reminders for [uid] based on MedicineService + Hive local storage.
  /// Called upon user login, app startup, or when preferences change.
  Future<void> rescheduleAllForUser(String uid) async {
    if (kIsWeb) return;
    if (!_isInitialized) await initialize();

    // 1. Cancel all prior notifications to prevent cross-account leak
    await cancelAllReminders();

    // 2. Read preferences from Hive
    final prefs = await LocalStorageService.instance.getNotificationPreferences(uid);
    if (!prefs.notificationsEnabled) {
      debugPrint('[NotificationService] All notifications disabled for user $uid');
      return;
    }

    // 3. Ensure Android 13+ notification permission is requested when enabled
    if (!await areNotificationsEnabled()) {
      await requestPermissions();
    }

    // 4. Reschedule active medicines from MedicineService (SharedPreferences/Firestore/SQLite)
    //    merged with any Hive cached medicines so nothing is ever missed.
    if (prefs.medicineRemindersEnabled) {
      final Map<String, MedicineModel> merged = {};
      try {
        final serviceMeds = await MedicineService.instance.getMedicines();
        for (final m in serviceMeds) {
          if (m.isActive) merged[m.medicineId] = m;
        }
      } catch (e) {
        debugPrint('[NotificationService] Error loading medicines from MedicineService: $e');
      }
      try {
        final hiveMeds = await LocalStorageService.instance.getCachedMedicines(uid);
        for (final m in hiveMeds) {
          if (m.isActive) merged.putIfAbsent(m.medicineId, () => m);
        }
      } catch (e) {
        debugPrint('[NotificationService] Error loading medicines from Hive: $e');
      }

      for (final med in merged.values) {
        await scheduleMedicineReminders(med);
      }
      debugPrint('[NotificationService] Rescheduled ${merged.length} active medicines for $uid');
    }

    // 5. Reschedule daily EPDS reminder
    if (prefs.epdsReminderEnabled) {
      await scheduleDailyEpdsReminder(
        hour: prefs.epdsReminderHour,
        minute: prefs.epdsReminderMinute,
        lastCompletedDateStr: prefs.lastEpdsCompletedDateStr,
      );
    }
  }

  /// Cancels all scheduled and pending local notifications.
  /// Called on user logout to guarantee multi-user data isolation.
  Future<void> cancelAllReminders() async {
    await _localNotifications.cancelAll();
    debugPrint('[NotificationService] Cancelled all local notifications.');
  }

  // ===========================================================================
  // 7. PREFERENCE UPDATES & CLOUD SYNC
  // ===========================================================================

  /// Fetches notification preferences for [userId] or the current user.
  Future<NotificationPreferences> getPreferences({String? userId}) async {
    final uid = userId ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      return NotificationPreferences.defaults();
    }
    return await LocalStorageService.instance.getNotificationPreferences(uid);
  }

  /// Updates notification preferences in Hive local storage, reschedules alarms,
  /// and synchronizes with Cloud Firestore when internet is available.
  Future<void> updatePreferences(
    NotificationPreferences newPreferences, {
    String? uid,
  }) async {
    final effectiveUid = uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (effectiveUid == null || effectiveUid.isEmpty) return;

    // 1. Save to local Hive cache immediately
    await LocalStorageService.instance.saveNotificationPreferences(effectiveUid, newPreferences);

    // 2. Re-apply scheduling based on updated preferences
    await rescheduleAllForUser(effectiveUid);

    // 3. Synchronize with Firestore in background
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(effectiveUid)
          .set({'notification_preferences': newPreferences.toMap()}, SetOptions(merge: true));
      debugPrint('[NotificationService] Synced notification preferences to Firestore for $effectiveUid');
    } catch (e) {
      debugPrint('[NotificationService] Firestore sync failed, queueing offline: $e');
      await LocalStorageService.instance.queuePendingSync(PendingSyncItem(
        id: 'sync_notif_prefs_$effectiveUid',
        uid: effectiveUid,
        collection: 'notification_preferences',
        documentId: effectiveUid,
        action: 'update',
        payload: newPreferences.toMap(),
        createdAt: DateTime.now(),
      ));
    }
  }

  // ===========================================================================
  // 8. NOTIFICATION RESPONSE & NAVIGATION HANDLER
  // ===========================================================================

  void _handleNotificationResponse(NotificationResponse response) async {
    final actionId = response.actionId;
    final payload = response.payload ?? '';

    debugPrint('[NotificationService] Notification action received: $actionId, payload: $payload');

    final parts = payload.split('|');
    final type = parts.isNotEmpty ? parts[0] : '';

    if (type == 'medicine') {
      final medicineId = parts.length > 1 ? parts[1] : '';
      final medicineName = parts.length > 2 ? parts[2] : 'Medicine';
      final timeStr = parts.length > 3 ? parts[3] : '08:00 AM';

      if (actionId == 'action_taken') {
        // Record intake immediately in offline-first tracking
        final now = DateTime.now();
        final todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

        try {
          await MedicineService.instance.markDoseTaken(
            medicineId: medicineId,
            medicineName: medicineName,
            dateStr: todayStr,
            timeStr: timeStr,
            isTaken: true,
          );
          await cancelSnoozeReminder(medicineId);
          debugPrint('[NotificationService] Action: Marked $medicineName dose as taken from notification.');
        } catch (e) {
          debugPrint('[NotificationService] Error marking dose taken from notification: $e');
        }
      } else if (actionId == 'action_snooze') {
        // Schedule snooze reminder based on user's snooze preference
        final uid = FirebaseAuth.instance.currentUser?.uid;
        int snoozeMinutes = 15;
        if (uid != null) {
          final prefs = await LocalStorageService.instance.getNotificationPreferences(uid);
          snoozeMinutes = prefs.snoozeIntervalMinutes;
        }

        await scheduleSnoozeReminder(
          medicineId: medicineId,
          medicineName: medicineName,
          timeStr: timeStr,
          delayMinutes: snoozeMinutes,
        );
      } else {
        // Tapped notification body -> navigate to Home Dashboard Screen
        _navigateToScreen(const HomeDashboardScreen());
      }
    } else if (type == 'epds') {
      // Tapped EPDS check-in notification -> navigate to EPDS Quiz Screen
      _navigateToScreen(const EpdsQuizScreen());
    }
  }

  void _navigateToScreen(Widget screen) {
    final nav = navigatorKey.currentState;
    if (nav != null) {
      nav.push(MaterialPageRoute(builder: (_) => screen));
    }
  }

  // ===========================================================================
  // 9. TIME PARSING UTILITIES
  // ===========================================================================

  /// Parses strings like "08:00 AM", "8:30 PM", "14:15", or Urdu-localized times
  /// into the next `tz.TZDateTime` occurrence.
  tz.TZDateTime _parseNextOccurrence(String timeStr) {
    int hour = 8;
    int minute = 0;

    // Normalize Urdu / Arabic-Indic digits to ASCII digits
    var normalized = timeStr.trim();
    const urduDigits = '۰۱۲۳۴۵۶۷۸۹';
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    for (int i = 0; i < 10; i++) {
      normalized = normalized
          .replaceAll(urduDigits[i], '$i')
          .replaceAll(arabicDigits[i], '$i');
    }

    final clean = normalized.toUpperCase();
    final isPm = clean.contains('PM') ||
        normalized.contains('شام') ||
        normalized.contains('رات') ||
        normalized.contains('دوپہر');
    final isAm = clean.contains('AM') || normalized.contains('صبح');

    final numbersOnly = clean.replaceAll(RegExp(r'[^0-9:]'), '');
    final parts = numbersOnly.split(':');

    if (parts.isNotEmpty) {
      hour = int.tryParse(parts[0]) ?? 8;
    }
    if (parts.length > 1) {
      minute = int.tryParse(parts[1]) ?? 0;
    }

    if (isPm && hour < 12) {
      hour += 12;
    } else if (isAm && hour == 12) {
      hour = 0;
    }

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }
}
