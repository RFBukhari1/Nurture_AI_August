import 'package:cloud_firestore/cloud_firestore.dart';

enum IconType { pillBottle, dropperBottle, medicineBag }

IconType _parseIconType(String value) {
  switch (value) {
    case 'pillBottle':
      return IconType.pillBottle;
    case 'dropperBottle':
      return IconType.dropperBottle;
    case 'medicineBag':
      return IconType.medicineBag;
    default:
      return IconType.pillBottle;
  }
}

String _formatIconType(IconType type) {
  switch (type) {
    case IconType.pillBottle:
      return 'pillBottle';
    case IconType.dropperBottle:
      return 'dropperBottle';
    case IconType.medicineBag:
      return 'medicineBag';
  }
}

class MedicineItem {
  final String id;
  final String title;
  final String timing;
  final String time;
  final IconType iconType;
  final bool isCompleted;

  MedicineItem({
    required this.id,
    required this.title,
    required this.timing,
    required this.time,
    required this.iconType,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'timing': timing,
      'time': time,
      'iconType': _formatIconType(iconType),
      'isCompleted': isCompleted,
    };
  }

  factory MedicineItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicineItem(
      id: doc.id,
      title: data['title'] as String? ?? '',
      timing: data['timing'] as String? ?? '',
      time: data['time'] as String? ?? '',
      iconType: _parseIconType(data['iconType'] as String? ?? ''),
      isCompleted: data['isCompleted'] as bool? ?? false,
    );
  }
}

class MedicineHistoryEntry {
  final String id;
  final String title;
  final String dateStr;
  final String timeStr;
  final String status;
  final IconType iconType;
  final DateTime takenAt;

  MedicineHistoryEntry({
    required this.id,
    required this.title,
    required this.dateStr,
    required this.timeStr,
    required this.status,
    required this.iconType,
    required this.takenAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'dateStr': dateStr,
      'timeStr': timeStr,
      'status': status,
      'iconType': _formatIconType(iconType),
      'takenAt': FieldValue.serverTimestamp(),
    };
  }

  factory MedicineHistoryEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicineHistoryEntry(
      id: doc.id,
      title: data['title'] as String? ?? '',
      dateStr: data['dateStr'] as String? ?? '',
      timeStr: data['timeStr'] as String? ?? '',
      status: data['status'] as String? ?? '',
      iconType: _parseIconType(data['iconType'] as String? ?? ''),
      takenAt: (data['takenAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
