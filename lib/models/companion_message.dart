import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a chat message in NurtureAI AI Companion.
///
/// Features:
/// - Represents roles consistently: `user`, `assistant`, `system`
/// - Backward-compatible `isUser` getter and constructor parameter
/// - Optional delivery and error status (`sent`, `sending`, `failed`)
/// - Firestore timestamp mapping with fallback
/// - OpenAI compatible message conversion
class CompanionMessage {
  final String? id;
  final String text;
  final String role; // 'user', 'assistant', 'system'
  final DateTime createdAt;
  final String? status; // 'sent', 'sending', 'failed'

  CompanionMessage({
    this.id,
    required this.text,
    bool? isUser,
    String? role,
    required this.createdAt,
    this.status,
  }) : role = role ?? (isUser == true ? 'user' : 'assistant');

  /// Convenience constructor for user messages
  factory CompanionMessage.user({
    String? id,
    required String text,
    DateTime? createdAt,
    String? status,
  }) {
    return CompanionMessage(
      id: id,
      text: text,
      role: 'user',
      createdAt: createdAt ?? DateTime.now(),
      status: status ?? 'sent',
    );
  }

  /// Convenience constructor for assistant messages
  factory CompanionMessage.assistant({
    String? id,
    required String text,
    DateTime? createdAt,
    String? status,
  }) {
    return CompanionMessage(
      id: id,
      text: text,
      role: 'assistant',
      createdAt: createdAt ?? DateTime.now(),
      status: status ?? 'sent',
    );
  }

  /// Convenience constructor for system messages
  factory CompanionMessage.system({
    String? id,
    required String text,
    DateTime? createdAt,
  }) {
    return CompanionMessage(
      id: id,
      text: text,
      role: 'system',
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  /// Backward-compatible boolean check
  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';

  /// Converts this message to an OpenAI/Groq API dictionary
  Map<String, String> toOpenAiMap() {
    return {
      'role': role,
      'content': text,
    };
  }

  /// Converts this message to Firestore document map
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'text': text,
      'role': role,
      'isUser': isUser,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (status != null) {
      map['status'] = status;
    }
    return map;
  }

  /// Constructs from Firestore DocumentSnapshot
  factory CompanionMessage.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return CompanionMessage.fromMap(data, doc.id);
  }

  /// Constructs from Map with optional document ID
  factory CompanionMessage.fromMap(Map<String, dynamic> data, [String? docId]) {
    final rawRole = data['role'] as String?;
    final rawIsUser = data['isUser'] as bool?;
    final resolvedRole = rawRole ?? (rawIsUser == true ? 'user' : 'assistant');

    DateTime resolvedTime = DateTime.now();
    final rawTime = data['createdAt'];
    if (rawTime is Timestamp) {
      resolvedTime = rawTime.toDate();
    } else if (rawTime is int) {
      resolvedTime = DateTime.fromMillisecondsSinceEpoch(rawTime);
    } else if (rawTime is String) {
      resolvedTime = DateTime.tryParse(rawTime) ?? DateTime.now();
    }

    return CompanionMessage(
      id: docId ?? data['id'] as String?,
      text: data['text'] as String? ?? '',
      role: resolvedRole,
      status: data['status'] as String?,
      createdAt: resolvedTime,
    );
  }

  CompanionMessage copyWith({
    String? id,
    String? text,
    String? role,
    DateTime? createdAt,
    String? status,
  }) {
    return CompanionMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }
}
