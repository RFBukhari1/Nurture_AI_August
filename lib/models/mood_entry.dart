import 'package:cloud_firestore/cloud_firestore.dart';

/// User mood log entry model
class MoodEntry {
  final String id;
  final String userId;
  final String mood; // 'calm', 'happy', 'sad', 'anxious', 'tired', 'stressed'
  final int? energyLevel; // 1 (low) .. 5 (high)
  final int? stressLevel; // 1 (low) .. 5 (high)
  final int? availableTimeMinutes; // e.g. 5, 10, 15, 30
  final String? note;
  final DateTime timestamp;
  final DateTime createdAt;

  const MoodEntry({
    required this.id,
    required this.userId,
    required this.mood,
    this.energyLevel,
    this.stressLevel,
    this.availableTimeMinutes,
    this.note,
    required this.timestamp,
    required this.createdAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'mood': mood,
      'energyLevel': energyLevel,
      'stressLevel': stressLevel,
      'availableTimeMinutes': availableTimeMinutes,
      'note': note,
      'timestamp': Timestamp.fromDate(timestamp),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory MoodEntry.fromFirestore(Map<String, dynamic> data, String docId) {
    DateTime parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return MoodEntry(
      id: docId,
      userId: data['userId'] as String? ?? '',
      mood: (data['mood'] as String? ?? 'calm').toLowerCase(),
      energyLevel: data['energyLevel'] as int?,
      stressLevel: data['stressLevel'] as int?,
      availableTimeMinutes: data['availableTimeMinutes'] as int?,
      note: data['note'] as String?,
      timestamp: parseDate(data['timestamp']),
      createdAt: parseDate(data['createdAt']),
    );
  }
}
