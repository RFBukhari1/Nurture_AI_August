import 'package:cloud_firestore/cloud_firestore.dart';

class PersonalContact {
  final String? id;
  final String name;
  final String relationship;
  final String phoneNumber;
  final DateTime createdAt;

  PersonalContact({
    this.id,
    required this.name,
    required this.relationship,
    required this.phoneNumber,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'relationship': relationship,
      'phoneNumber': phoneNumber,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory PersonalContact.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PersonalContact(
      id: doc.id,
      name: data['name'] as String? ?? '',
      relationship: data['relationship'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
