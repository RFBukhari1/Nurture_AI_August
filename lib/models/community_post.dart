import 'dart:convert';

/// Single comment on a community post
class CommunityComment {
  final String id;
  final String authorName;
  final String avatarEmoji;
  final String text;
  final DateTime createdAt;

  CommunityComment({
    required this.id,
    required this.authorName,
    required this.avatarEmoji,
    required this.text,
    required this.createdAt,
  });

  String get userName => authorName;

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${createdAt.day}/${createdAt.month}';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'authorName': authorName,
      'avatarEmoji': avatarEmoji,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CommunityComment.fromMap(Map<String, dynamic> map) {
    return CommunityComment(
      id: map['id'] as String? ?? '',
      authorName: map['authorName'] as String? ?? 'Anonymous Mama',
      avatarEmoji: map['avatarEmoji'] as String? ?? '🌸',
      text: map['text'] as String? ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

/// A peer community post in "The Village"
class CommunityPost {
  final String id;
  final String authorName;
  final String avatarEmoji;
  final String categoryTag;
  final String text;
  final DateTime createdAt;
  int supportCount;
  int congratsCount;
  int sameCount;
  bool isSupported;
  bool isCongratulated;
  bool isSame;
  bool isReported;
  final List<CommunityComment> comments;
  bool isCommentsExpanded;

  CommunityPost({
    required this.id,
    required this.authorName,
    required this.avatarEmoji,
    required this.categoryTag,
    required this.text,
    required this.createdAt,
    this.supportCount = 0,
    this.congratsCount = 0,
    this.sameCount = 0,
    this.isSupported = false,
    this.isCongratulated = false,
    this.isSame = false,
    this.isReported = false,
    List<CommunityComment>? comments,
    this.isCommentsExpanded = false,
  }) : comments = comments != null ? List<CommunityComment>.from(comments) : <CommunityComment>[];

  String get userName => authorName;

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${createdAt.day}/${createdAt.month}';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'authorName': authorName,
      'avatarEmoji': avatarEmoji,
      'categoryTag': categoryTag,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'supportCount': supportCount,
      'congratsCount': congratsCount,
      'sameCount': sameCount,
      'isSupported': isSupported,
      'isCongratulated': isCongratulated,
      'isSame': isSame,
      'isReported': isReported,
      'comments': comments.map((c) => c.toMap()).toList(),
    };
  }

  factory CommunityPost.fromMap(Map<String, dynamic> map) {
    return CommunityPost(
      id: map['id'] as String? ?? '',
      authorName: map['authorName'] as String? ?? 'Anonymous Mama',
      avatarEmoji: map['avatarEmoji'] as String? ?? '🌸',
      categoryTag: map['categoryTag'] as String? ?? 'In General',
      text: map['text'] as String? ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      supportCount: (map['supportCount'] as num?)?.toInt() ?? 0,
      congratsCount: (map['congratsCount'] as num?)?.toInt() ?? 0,
      sameCount: (map['sameCount'] as num?)?.toInt() ?? 0,
      isSupported: map['isSupported'] as bool? ?? false,
      isCongratulated: map['isCongratulated'] as bool? ?? false,
      isSame: map['isSame'] as bool? ?? false,
      isReported: map['isReported'] as bool? ?? false,
      comments: (map['comments'] as List<dynamic>?)
              ?.map((item) => CommunityComment.fromMap(Map<String, dynamic>.from(item as Map)))
              .toList() ??
          [],
    );
  }

  String toJson() => jsonEncode(toMap());
  factory CommunityPost.fromJson(String source) =>
      CommunityPost.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
