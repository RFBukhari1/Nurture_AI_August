/// Notification and reminder preferences stored locally in Hive per user UID
/// and synchronized with Cloud Firestore.
class NotificationPreferences {
  final bool notificationsEnabled;
  final bool medicineRemindersEnabled;
  final bool epdsReminderEnabled;
  final int epdsReminderHour; // 0 - 23 (default 19 = 7:00 PM)
  final int epdsReminderMinute; // 0 - 59 (default 0)
  final int snoozeIntervalMinutes; // default 15 minutes
  final String? lastEpdsCompletedDateStr; // e.g. "2026-11-15"
  final DateTime updatedAt;

  const NotificationPreferences({
    this.notificationsEnabled = true,
    this.medicineRemindersEnabled = true,
    this.epdsReminderEnabled = true,
    this.epdsReminderHour = 19,
    this.epdsReminderMinute = 0,
    this.snoozeIntervalMinutes = 15,
    this.lastEpdsCompletedDateStr,
    required this.updatedAt,
  });

  factory NotificationPreferences.defaults() {
    return NotificationPreferences(
      notificationsEnabled: true,
      medicineRemindersEnabled: true,
      epdsReminderEnabled: true,
      epdsReminderHour: 19,
      epdsReminderMinute: 0,
      snoozeIntervalMinutes: 15,
      lastEpdsCompletedDateStr: null,
      updatedAt: DateTime.now(),
    );
  }

  NotificationPreferences copyWith({
    bool? notificationsEnabled,
    bool? medicineRemindersEnabled,
    bool? epdsReminderEnabled,
    int? epdsReminderHour,
    int? epdsReminderMinute,
    int? snoozeIntervalMinutes,
    String? lastEpdsCompletedDateStr,
    DateTime? updatedAt,
  }) {
    return NotificationPreferences(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      medicineRemindersEnabled:
          medicineRemindersEnabled ?? this.medicineRemindersEnabled,
      epdsReminderEnabled: epdsReminderEnabled ?? this.epdsReminderEnabled,
      epdsReminderHour: epdsReminderHour ?? this.epdsReminderHour,
      epdsReminderMinute: epdsReminderMinute ?? this.epdsReminderMinute,
      snoozeIntervalMinutes:
          snoozeIntervalMinutes ?? this.snoozeIntervalMinutes,
      lastEpdsCompletedDateStr:
          lastEpdsCompletedDateStr ?? this.lastEpdsCompletedDateStr,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'medicineRemindersEnabled': medicineRemindersEnabled,
      'epdsReminderEnabled': epdsReminderEnabled,
      'epdsReminderHour': epdsReminderHour,
      'epdsReminderMinute': epdsReminderMinute,
      'snoozeIntervalMinutes': snoozeIntervalMinutes,
      'lastEpdsCompletedDateStr': lastEpdsCompletedDateStr,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NotificationPreferences.fromMap(Map<dynamic, dynamic>? raw) {
    if (raw == null) return NotificationPreferences.defaults();
    final map = Map<String, dynamic>.from(raw);
    DateTime parsedTime = DateTime.now();
    if (map['updatedAt'] != null) {
      parsedTime =
          DateTime.tryParse(map['updatedAt'].toString()) ?? DateTime.now();
    }

    return NotificationPreferences(
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      medicineRemindersEnabled:
          map['medicineRemindersEnabled'] as bool? ?? true,
      epdsReminderEnabled: map['epdsReminderEnabled'] as bool? ?? true,
      epdsReminderHour: (map['epdsReminderHour'] as num?)?.toInt() ?? 19,
      epdsReminderMinute: (map['epdsReminderMinute'] as num?)?.toInt() ?? 0,
      snoozeIntervalMinutes:
          (map['snoozeIntervalMinutes'] as num?)?.toInt() ?? 15,
      lastEpdsCompletedDateStr: map['lastEpdsCompletedDateStr'] as String?,
      updatedAt: parsedTime,
    );
  }
}
