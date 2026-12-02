import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'community_comment.dart';

export 'community_comment.dart';
export 'community_reply.dart';

/// A peer community post in "The Village" stored in Firestore at:
/// `posts/{postId}`
///
/// Subcollections:
/// - `posts/{postId}/likes/{userId}`
/// - `posts/{postId}/comments/{commentId}`
/// - `posts/{postId}/comments/{commentId}/replies/{replyId}`
class CommunityPost {
  final String id;
  final String authorId;
  final String authorName;
  final String avatarEmoji;
  final String categoryTag;
  final String content;
  final DateTime createdAt;
  final DateTime? updatedAt;
  int likeCount;
  int commentCount;
  bool isEdited;
  bool isLiked;
  bool isReported;
  final Set<String> likedByUids;
  final List<CommunityComment> comments;
  bool isCommentsExpanded;

  CommunityPost({
    required this.id,
    this.authorId = '',
    required this.authorName,
    this.avatarEmoji = '🌸',
    this.categoryTag = 'In General',
    required this.content,
    required this.createdAt,
    this.updatedAt,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isEdited = false,
    this.isLiked = false,
    this.isReported = false,
    Set<String>? likedByUids,
    List<CommunityComment>? comments,
    this.isCommentsExpanded = false,
    // Backwards-compatibility for UI seed data
    int? supportCount,
    int? congratsCount,
    int? sameCount,
    bool? isSupported,
    bool? isCongratulated,
    bool? isSame,
    String? text,
  })  : likedByUids = likedByUids != null ? Set<String>.from(likedByUids) : <String>{},
        comments = comments != null ? List<CommunityComment>.from(comments) : <CommunityComment>[] {
    if (supportCount != null && likeCount == 0) {
      likeCount = supportCount;
    }
    if (isSupported != null && !isLiked) {
      isLiked = isSupported;
    }
  }

  // Backwards-compatible aliases for existing UI
  String get text => content;
  String get userName => authorName;

  int get supportCount => likeCount;
  set supportCount(int val) => likeCount = val;

  bool get isSupported => isLiked;
  set isSupported(bool val) => isLiked = val;

  int congratsCount = 0;
  int sameCount = 0;
  bool isCongratulated = false;
  bool isSame = false;

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${createdAt.day}/${createdAt.month}';
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'avatarEmoji': avatarEmoji,
      'categoryTag': categoryTag,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'isEdited': isEdited,
      'isReported': isReported,
    };
  }

  factory CommunityPost.fromFirestore(
    DocumentSnapshot doc, {
    bool isLikedByMe = false,
    Set<String>? likedByUids,
    List<CommunityComment>? loadedComments,
  }) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    DateTime parseTime(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    final postContent = data['content'] as String? ?? (data['text'] as String? ?? '');
    final rawLikeCount = (data['likeCount'] as num?)?.toInt() ??
        ((data['supportCount'] as num?)?.toInt() ?? 0);
    final lCount = rawLikeCount < 0 ? 0 : rawLikeCount;
    final rawCommentCount = (data['commentCount'] as num?)?.toInt() ??
        ((data['comments'] as List<dynamic>?)?.length ?? 0);
    final cCount = rawCommentCount < 0 ? 0 : rawCommentCount;

    return CommunityPost(
      id: doc.id,
      authorId: data['authorId'] as String? ?? '',
      authorName: data['authorName'] as String? ?? 'Anonymous Mama',
      avatarEmoji: data['avatarEmoji'] as String? ?? '🌸',
      categoryTag: data['categoryTag'] as String? ?? 'In General',
      content: postContent,
      createdAt: parseTime(data['createdAt']),
      updatedAt: data['updatedAt'] != null ? parseTime(data['updatedAt']) : null,
      likeCount: lCount,
      commentCount: cCount,
      isEdited: data['isEdited'] as bool? ?? false,
      isLiked: isLikedByMe,
      isReported: data['isReported'] as bool? ?? false,
      likedByUids: likedByUids,
      comments: loadedComments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'postId': id,
      'authorId': authorId,
      'authorName': authorName,
      'avatarEmoji': avatarEmoji,
      'categoryTag': categoryTag,
      'content': content,
      'text': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'likeCount': likeCount,
      'commentCount': commentCount,
      'isEdited': isEdited,
      'isLiked': isLiked,
      'isReported': isReported,
      'likedByUids': likedByUids.toList(),
      'supportCount': likeCount,
      'congratsCount': congratsCount,
      'sameCount': sameCount,
      'isSupported': isLiked,
      'isCongratulated': isCongratulated,
      'isSame': isSame,
      'comments': comments.map((c) => c.toMap()).toList(),
    };
  }

  factory CommunityPost.fromMap(Map<String, dynamic> map, {String? currentUid}) {
    DateTime parseTime(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    final postContent = map['content'] as String? ?? (map['text'] as String? ?? '');
    final rawLikeCount = (map['likeCount'] as num?)?.toInt() ??
        ((map['supportCount'] as num?)?.toInt() ?? 0);
    final lCount = rawLikeCount < 0 ? 0 : rawLikeCount;
    final rawCommentCount = (map['commentCount'] as num?)?.toInt() ??
        ((map['comments'] as List<dynamic>?)?.length ?? 0);
    final cCount = rawCommentCount < 0 ? 0 : rawCommentCount;
    final likedSet = (map['likedByUids'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
        <String>{};
    final resolvedIsLiked = (currentUid != null && currentUid.isNotEmpty)
        ? likedSet.contains(currentUid)
        : (map['isLiked'] as bool? ?? (map['isSupported'] as bool? ?? false));

    return CommunityPost(
      id: map['postId'] as String? ?? (map['id'] as String? ?? ''),
      authorId: map['authorId'] as String? ?? '',
      authorName: map['authorName'] as String? ?? 'Anonymous Mama',
      avatarEmoji: map['avatarEmoji'] as String? ?? '🌸',
      categoryTag: map['categoryTag'] as String? ?? 'In General',
      content: postContent,
      createdAt: parseTime(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? parseTime(map['updatedAt']) : null,
      likeCount: lCount,
      commentCount: cCount,
      isEdited: map['isEdited'] as bool? ?? false,
      isLiked: resolvedIsLiked,
      isReported: map['isReported'] as bool? ?? false,
      likedByUids: likedSet,
      comments: (map['comments'] as List<dynamic>?)
              ?.map((item) => CommunityComment.fromMap(Map<String, dynamic>.from(item as Map)))
              .toList() ??
          [],
    );
  }

  String toJson() => jsonEncode(toMap());
  factory CommunityPost.fromJson(String source) =>
      CommunityPost.fromMap(jsonDecode(source) as Map<String, dynamic>);

  CommunityPost copyWith({
    String? content,
    String? authorName,
    String? avatarEmoji,
    String? categoryTag,
    DateTime? updatedAt,
    int? likeCount,
    int? commentCount,
    bool? isEdited,
    bool? isLiked,
    bool? isReported,
    Set<String>? likedByUids,
    List<CommunityComment>? comments,
    bool? isCommentsExpanded,
  }) {
    return CommunityPost(
      id: id,
      authorId: authorId,
      authorName: authorName ?? this.authorName,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      categoryTag: categoryTag ?? this.categoryTag,
      content: content ?? this.content,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      isEdited: isEdited ?? this.isEdited,
      isLiked: isLiked ?? this.isLiked,
      isReported: isReported ?? this.isReported,
      likedByUids: likedByUids ?? this.likedByUids,
      comments: comments ?? this.comments,
      isCommentsExpanded: isCommentsExpanded ?? this.isCommentsExpanded,
    );
  }
}
