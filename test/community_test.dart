import 'package:flutter_test/flutter_test.dart';
import 'package:splash_app/models/community_post.dart';
import 'package:splash_app/services/community_moderation_service.dart';

void main() {
  group('CommunityPost Model Tests', () {
    test('Default values and field validation', () {
      final post = CommunityPost(
        id: 'post_123',
        authorId: 'user_abc',
        authorName: 'Gentle Bloom',
        avatarEmoji: '🌸',
        categoryTag: 'In General',
        content: 'This is a test post for mothers.',
        createdAt: DateTime(2026, 10, 14, 10, 0),
      );

      expect(post.id, 'post_123');
      expect(post.authorId, 'user_abc');
      expect(post.authorName, 'Gentle Bloom');
      expect(post.content, 'This is a test post for mothers.');
      expect(post.likeCount, 0);
      expect(post.commentCount, 0);
      expect(post.isEdited, false);
      expect(post.isLiked, false);
      expect(post.updatedAt, isNull);

      // Backwards-compatible getters
      expect(post.text, 'This is a test post for mothers.');
      expect(post.supportCount, 0);
      expect(post.isSupported, false);
      expect(post.userName, 'Gentle Bloom');
    });

    test('toFirestore and fromMap serialization round-trip', () {
      final now = DateTime.now();
      final post = CommunityPost(
        id: 'post_456',
        authorId: 'user_xyz',
        authorName: 'Mama Rose',
        avatarEmoji: '✨',
        categoryTag: 'In Gratitude',
        content: 'Grateful for baby’s first smile today!',
        createdAt: now,
        likeCount: 5,
        commentCount: 2,
        isEdited: true,
        updatedAt: now.add(const Duration(minutes: 10)),
      );

      final map = post.toMap();
      expect(map['postId'], 'post_456');
      expect(map['authorId'], 'user_xyz');
      expect(map['authorName'], 'Mama Rose');
      expect(map['likeCount'], 5);
      expect(map['commentCount'], 2);
      expect(map['isEdited'], true);

      final fromMapPost = CommunityPost.fromMap(map);
      expect(fromMapPost.id, 'post_456');
      expect(fromMapPost.authorId, 'user_xyz');
      expect(fromMapPost.authorName, 'Mama Rose');
      expect(fromMapPost.content, 'Grateful for baby’s first smile today!');
      expect(fromMapPost.likeCount, 5);
      expect(fromMapPost.commentCount, 2);
      expect(fromMapPost.isEdited, true);
    });

    test('copyWith properly updates fields and preserves unchanged ones', () {
      final post = CommunityPost(
        id: 'post_789',
        authorId: 'user_1',
        authorName: 'Author 1',
        avatarEmoji: '🌿',
        categoryTag: 'In Space to Vent',
        content: 'Original content',
        createdAt: DateTime(2026, 1, 1),
        likeCount: 1,
      );

      final updated = post.copyWith(
        content: 'Updated content',
        likeCount: 2,
        isLiked: true,
        isEdited: true,
      );

      expect(updated.id, 'post_789');
      expect(updated.authorId, 'user_1');
      expect(updated.content, 'Updated content');
      expect(updated.likeCount, 2);
      expect(updated.isLiked, true);
      expect(updated.isEdited, true);
      expect(updated.categoryTag, 'In Space to Vent');
    });
  });

  group('CommunityComment Model Tests', () {
    test('Comment initialization, serialization and defaults', () {
      final comment = CommunityComment(
        id: 'comment_1',
        postId: 'post_1',
        authorId: 'user_comm_1',
        authorName: 'Quiet Grace',
        avatarEmoji: '🕊️',
        content: 'You are doing great, mama!',
        createdAt: DateTime(2026, 10, 14, 11, 0),
      );

      expect(comment.id, 'comment_1');
      expect(comment.postId, 'post_1');
      expect(comment.authorId, 'user_comm_1');
      expect(comment.replyCount, 0);
      expect(comment.isEdited, false);
      expect(comment.text, 'You are doing great, mama!');

      final map = comment.toMap();
      final fromMapComment = CommunityComment.fromMap(map);

      expect(fromMapComment.id, 'comment_1');
      expect(fromMapComment.authorName, 'Quiet Grace');
      expect(fromMapComment.content, 'You are doing great, mama!');
      expect(fromMapComment.replyCount, 0);
    });
  });

  group('CommunityReply Model Tests', () {
    test('Reply initialization, serialization and defaults', () {
      final reply = CommunityReply(
        id: 'reply_1',
        postId: 'post_1',
        commentId: 'comment_1',
        authorId: 'user_rep_1',
        authorName: 'Blooming Daisy',
        avatarEmoji: '🌼',
        content: 'Thank you so much, this means a lot!',
        createdAt: DateTime(2026, 10, 14, 11, 30),
      );

      expect(reply.id, 'reply_1');
      expect(reply.postId, 'post_1');
      expect(reply.commentId, 'comment_1');
      expect(reply.content, 'Thank you so much, this means a lot!');
      expect(reply.isEdited, false);
      expect(reply.userName, 'Blooming Daisy');

      final map = reply.toMap();
      final fromMapReply = CommunityReply.fromMap(map);

      expect(fromMapReply.id, 'reply_1');
      expect(fromMapReply.postId, 'post_1');
      expect(fromMapReply.commentId, 'comment_1');
      expect(fromMapReply.authorName, 'Blooming Daisy');
      expect(fromMapReply.content, 'Thank you so much, this means a lot!');
    });
  });

  group('CommunityModerationService Tests', () {
    final moderation = CommunityModerationService.instance;

    test('Approves normal positive and supportive peer messages', () {
      final result = moderation.evaluate(
        'Sending love and strength to all new mothers navigating postpartum recovery.',
      );

      expect(result.isApproved, isTrue);
      expect(result.reason, isNull);
    });

    test('Rejects empty or whitespace-only messages', () {
      final emptyResult = moderation.evaluate('');
      expect(emptyResult.isApproved, isFalse);

      final whitespaceResult = moderation.evaluate('    \n\t   ');
      expect(whitespaceResult.isApproved, isFalse);
    });

    test('Rejects messages that exceed length limits', () {
      final longContent = 'A' * 2001;
      final result = moderation.evaluate(longContent, maxLength: 2000);

      expect(result.isApproved, isFalse);
      expect(result.violationType, ModerationViolationType.lengthExceeded);
    });

    test('Detects crisis expressions and flags crisis intervention resources', () {
      final result = moderation.evaluate(
        'I cannot do this anymore and I want to end my life.',
      );

      expect(result.isApproved, isFalse);
      expect(result.isCrisisRelated, isTrue);
      expect(result.violationType, ModerationViolationType.selfHarmCrisis);
    });

    test('Detects identifying PII like phone numbers to protect mothers anonymity', () {
      final result = moderation.evaluate(
        'Call me directly at 555-123-4567 if you need advice.',
      );

      expect(result.isApproved, isFalse);
      expect(result.violationType, ModerationViolationType.identifyingPii);
    });

    test('Detects abusive or toxic harassment terms', () {
      final result = moderation.evaluate(
        'You are an idiot and should shut up.',
      );

      expect(result.isApproved, isFalse);
      expect(result.violationType, ModerationViolationType.toxicity);
    });
  });
}
