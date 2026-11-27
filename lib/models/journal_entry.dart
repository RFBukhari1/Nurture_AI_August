import 'package:cloud_firestore/cloud_firestore.dart';

class JournalEntry {
  final String? id;
  final String dateStr;
  final String content;
  final String leafAsset;
  final String mood;
  final DateTime createdAt;

  JournalEntry({
    this.id,
    required this.dateStr,
    required this.content,
    required this.leafAsset,
    required this.mood,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  DateTime get dateTime => createdAt;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'dateStr': dateStr,
      'content': content,
      'leafAsset': leafAsset,
      'mood': mood,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory JournalEntry.fromMap(Map<String, dynamic> data) {
    DateTime parsedDate;
    final rawCreated = data['createdAt'];
    if (rawCreated is String) {
      parsedDate = DateTime.tryParse(rawCreated) ?? DateTime.now();
    } else if (rawCreated is Timestamp) {
      parsedDate = rawCreated.toDate();
    } else {
      parsedDate = DateTime.now();
    }

    return JournalEntry(
      id: data['id'] as String?,
      dateStr: data['dateStr'] as String? ?? '',
      content: data['content'] as String? ?? '',
      leafAsset: data['leafAsset'] as String? ?? 'assets/images/leaf_green_1.png',
      mood: data['mood'] as String? ?? 'Neutral / Okay',
      createdAt: parsedDate,
    );
  }

  factory JournalEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JournalEntry.fromMap({...data, 'id': doc.id});
  }
}
