import 'package:cloud_firestore/cloud_firestore.dart';

class MoodEntry {
  final String? id;
  final String mood;
  final DateTime date;

  MoodEntry({
    this.id,
    required this.mood,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'mood': mood,
      'date': FieldValue.serverTimestamp(),
    };
  }

  factory MoodEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MoodEntry(
      id: doc.id,
      mood: data['mood'] as String? ?? 'unknown',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
