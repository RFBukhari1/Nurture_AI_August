import 'package:cloud_firestore/cloud_firestore.dart';

class CompanionMessage {
  final String? id;
  final String text;
  final bool isUser;
  final DateTime createdAt;

  CompanionMessage({
    this.id,
    required this.text,
    required this.isUser,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isUser': isUser,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory CompanionMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CompanionMessage(
      id: doc.id,
      text: data['text'] as String? ?? '',
      isUser: data['isUser'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
