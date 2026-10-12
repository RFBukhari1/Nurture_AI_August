import 'package:cloud_firestore/cloud_firestore.dart';

class BabyGrowthRecord {
  final String? id;
  final double heightCm;
  final double weightKg;
  final int monthNumber;
  final DateTime date;

  BabyGrowthRecord({
    this.id,
    required this.heightCm,
    required this.weightKg,
    required this.monthNumber,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'heightCm': heightCm,
      'weightKg': weightKg,
      'monthNumber': monthNumber,
      'date': FieldValue.serverTimestamp(),
    };
  }

  factory BabyGrowthRecord.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BabyGrowthRecord(
      id: doc.id,
      heightCm: (data['heightCm'] as num?)?.toDouble() ?? 0.0,
      weightKg: (data['weightKg'] as num?)?.toDouble() ?? 0.0,
      monthNumber: data['monthNumber'] as int? ?? 1,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
