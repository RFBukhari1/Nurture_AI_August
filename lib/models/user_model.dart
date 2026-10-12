import 'package:cloud_firestore/cloud_firestore.dart';

/// Representation of a NurtureAI user profile stored in Cloud Firestore (`users/{uid}`).
class UserModel {
  final String uid;
  final String name;
  final String? email;
  final String? phoneNumber;
  final String authMethod; // 'phone' or 'email'
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.uid,
    required this.name,
    this.email,
    this.phoneNumber,
    required this.authMethod,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'authMethod': authMethod,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    DateTime parseTimestamp(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return UserModel(
      uid: uid,
      name: map['name'] as String? ?? 'Nurture Mom',
      email: map['email'] as String?,
      phoneNumber: map['phoneNumber'] as String?,
      authMethod: map['authMethod'] as String? ?? 'phone',
      createdAt: parseTimestamp(map['createdAt']),
      updatedAt: parseTimestamp(map['updatedAt']),
    );
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    String? authMethod,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      authMethod: authMethod ?? this.authMethod,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
