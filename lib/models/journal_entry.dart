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
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'dateStr': dateStr,
      'content': content,
      'leafAsset': leafAsset,
      'mood': mood,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory JournalEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JournalEntry(
      id: doc.id,
      dateStr: data['dateStr'] as String? ?? '',
      content: data['content'] as String? ?? '',
      leafAsset: data['leafAsset'] as String? ?? 'assets/images/leaf_green_1.png',
      mood: data['mood'] as String? ?? 'Neutral / Okay',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
