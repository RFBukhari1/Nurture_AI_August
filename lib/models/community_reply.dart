import 'package:cloud_firestore/cloud_firestore.dart';

/// Single reply to a community comment stored in Firestore at:
/// `posts/{postId}/comments/{commentId}/replies/{replyId}`
class CommunityReply {
  final String id;
  final String postId;
  final String commentId;
  final String authorId;
  final String authorName;
  final String avatarEmoji;
  final String content;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isEdited;

  CommunityReply({
    required this.id,
    required this.postId,
    required this.commentId,
    required this.authorId,
    required this.authorName,
    this.avatarEmoji = '🌸',
    required this.content,
    required this.createdAt,
    this.updatedAt,
    this.isEdited = false,
  });

  /// Backwards-compatible getter for UI components expecting `text`
  String get text => content;

  /// Backwards-compatible getter for UI components expecting `userName`
  String get userName => authorName;

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${createdAt.day}/${createdAt.month}';
  }

  Map<String, dynamic> toFirestore() {
    return {
      'replyId': id,
      'postId': postId,
      'commentId': commentId,
      'authorId': authorId,
      'authorName': authorName,
      'avatarEmoji': avatarEmoji,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isEdited': isEdited,
    };
  }

  /// JSON & Hive-safe serialization (uses ISO-8601 strings, never raw Firestore Timestamps).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'replyId': id,
      'postId': postId,
      'commentId': commentId,
      'authorId': authorId,
      'authorName': authorName,
      'avatarEmoji': avatarEmoji,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isEdited': isEdited,
    };
  }

  factory CommunityReply.fromFirestore(
    DocumentSnapshot doc, {
    String postId = '',
    String commentId = '',
  }) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    DateTime parseTime(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return CommunityReply(
      id: doc.id,
      postId: data['postId'] as String? ?? postId,
      commentId: data['commentId'] as String? ?? commentId,
      authorId: data['authorId'] as String? ?? '',
      authorName: data['authorName'] as String? ?? 'Anonymous Mama',
      avatarEmoji: data['avatarEmoji'] as String? ?? '🌸',
      content: data['content'] as String? ?? (data['text'] as String? ?? ''),
      createdAt: parseTime(data['createdAt']),
      updatedAt: data['updatedAt'] != null ? parseTime(data['updatedAt']) : null,
      isEdited: data['isEdited'] as bool? ?? false,
    );
  }

  factory CommunityReply.fromMap(Map<String, dynamic> map) {
    DateTime parseTime(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return CommunityReply(
      id: map['id'] as String? ?? (map['replyId'] as String? ?? ''),
      postId: map['postId'] as String? ?? '',
      commentId: map['commentId'] as String? ?? '',
      authorId: map['authorId'] as String? ?? '',
      authorName: map['authorName'] as String? ?? 'Anonymous Mama',
      avatarEmoji: map['avatarEmoji'] as String? ?? '🌸',
      content: map['content'] as String? ?? (map['text'] as String? ?? ''),
      createdAt: parseTime(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? parseTime(map['updatedAt']) : null,
      isEdited: map['isEdited'] as bool? ?? false,
    );
  }

  CommunityReply copyWith({
    String? content,
    DateTime? updatedAt,
    bool? isEdited,
  }) {
    return CommunityReply(
      id: id,
      postId: postId,
      commentId: commentId,
      authorId: authorId,
      authorName: authorName,
      avatarEmoji: avatarEmoji,
      content: content ?? this.content,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isEdited: isEdited ?? this.isEdited,
    );
  }
}
