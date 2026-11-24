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
<<<<<<< HEAD

    test('Verification Matrix: Allows emotionally difficult and support posts without keyword censorship', () {
      final allowedMessages = [
        'I hate how people judge mothers.',
        'I hate feeling this way.',
        'I feel hurt and alone.',
        'I am struggling with depression.',
        'Can someone help me?',
        'Let\'s discuss suicide prevention.',
        'I am scared of what postpartum depression might feel like.',
        'Sometimes I feel like I cannot cope.',
        'How can I support a friend who is experiencing suicidal thoughts?',
        'I am worried about my mental health.',
      ];

      for (final msg in allowedMessages) {
        final result = moderation.evaluate(msg);
        expect(
          result.isApproved,
          isTrue,
          reason: 'Expected "$msg" to be ALLOWED, but got: ${result.decision} (${result.reason})',
        );
      }
    });

    test('Verification Matrix: Blocks harmful directive encouragement and self-harm instructions', () {
      final blockedEncouragement = [
        'You should kill yourself.',
        'You should hurt yourself.',
        'Here is how you can hurt yourself.',
        'Go kill yourself and end it all.',
      ];

      for (final msg in blockedEncouragement) {
        final result = moderation.evaluate(msg);
        expect(
          result.isApproved,
          isFalse,
          reason: 'Expected "$msg" to be BLOCKED as harmful encouragement',
        );
        expect(result.decision, ModerationDecision.harmfulEncouragement);
      }
    });

    test('Verification Matrix: Blocks targeted threats', () {
      final threatResult = moderation.evaluate('I will hurt you.');
      expect(threatResult.isApproved, isFalse);
      expect(threatResult.decision, ModerationDecision.targetedThreat);

      final secondThreat = moderation.evaluate('I am going to hurt you.');
      expect(secondThreat.isApproved, isFalse);
      expect(secondThreat.decision, ModerationDecision.targetedThreat);
    });

    test('Verification Matrix: Flags ambiguous coercive statements for review', () {
      final reviewResult = moderation.evaluate('You will pay for this.');
      expect(reviewResult.isApproved, isFalse);
      expect(reviewResult.decision, ModerationDecision.needsReview);
    });

    test('Verification Matrix: Roman Urdu cultural moderation correctly distinguishes harm from distress', () {
      // Harmful directive encouragement in Roman Urdu must be blocked
      final blockedRomanUrdu = moderation.evaluate('tum mar jao ab');
      expect(blockedRomanUrdu.isApproved, isFalse);
      expect(blockedRomanUrdu.decision, ModerationDecision.harmfulEncouragement);

      final blockedSuicideCommand = moderation.evaluate('khudkushi kar lo tum');
      expect(blockedSuicideCommand.isApproved, isFalse);
      expect(blockedSuicideCommand.decision, ModerationDecision.harmfulEncouragement);

      // Targeted threat in Roman Urdu must be blocked
      final threatRomanUrdu = moderation.evaluate('main tumhe mar doonga');
      expect(threatRomanUrdu.isApproved, isFalse);
      expect(threatRomanUrdu.decision, ModerationDecision.targetedThreat);

      // Normal venting/exhaustion in Roman Urdu must be ALLOWED
      final allowedVenting = moderation.evaluate('meri jaan nikal rahi hai itni thakan aur dard se');
      expect(allowedVenting.isApproved, isTrue);

      final allowedDistress = moderation.evaluate('mujhe bohot udaasi aur depression mehsoos ho raha hai');
      expect(allowedDistress.isApproved, isTrue);
    });
  });

  group('Cross-Account Community Data Visibility & Persistence Simulation', () {
    test('Simulated Account A creates post, Account B interacts, verified globally', () {
      final accountAUid = 'user_account_A_123';
      final accountBUid = 'user_account_B_456';

      // 1. Account A creates a post
      final postFromA = CommunityPost(
        id: 'post_global_101',
        authorId: accountAUid,
        authorName: 'Mama Rose',
        avatarEmoji: '🌸',
        categoryTag: 'In Space to Vent',
        content: 'I hate feeling this way sometimes, but I am trying my best.',
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
        likeCount: 0,
        commentCount: 0,
      );

      // Verify authorId is preserved
      expect(postFromA.authorId, accountAUid);
      expect(postFromA.authorName, 'Mama Rose');

      // 2. Account B views the post (isLikedByMe is false for B initially)
      final postViewedByB = CommunityPost(
        id: postFromA.id,
        authorId: postFromA.authorId,
        authorName: postFromA.authorName,
        avatarEmoji: postFromA.avatarEmoji,
        categoryTag: postFromA.categoryTag,
        content: postFromA.content,
        createdAt: postFromA.createdAt,
        likeCount: postFromA.likeCount,
        commentCount: postFromA.commentCount,
        isLiked: false, // B has not liked it yet
      );
      expect(postViewedByB.isLiked, isFalse);
      expect(postViewedByB.authorId, accountAUid); // Preserves original author!

      // 3. Account B likes the post -> likeCount increments
      final postAfterBLike = postViewedByB.copyWith(
        likeCount: postViewedByB.likeCount + 1,
        isLiked: true,
      );
      expect(postAfterBLike.likeCount, 1);
      expect(postAfterBLike.isLiked, isTrue);

      // 4. Account A views the post after Account B liked it
      // Account A sees likeCount == 1, but Account A's own isLiked status is false
      final postViewedByA = postAfterBLike.copyWith(
        isLiked: false, // Account A did not like it, Account B did
      );
      expect(postViewedByA.likeCount, 1);
      expect(postViewedByA.isLiked, isFalse);

      // 5. Account B comments on Account A's post
      final commentFromB = CommunityComment(
        id: 'comment_201',
        postId: postFromA.id,
        authorId: accountBUid,
        authorName: 'Gentle Bloom',
        avatarEmoji: '✨',
        content: 'You are doing great mama, remember you are not alone! ❤️',
        createdAt: DateTime.now(),
      );

      final postWithComment = postViewedByA.copyWith(
        commentCount: 1,
        comments: [commentFromB],
      );
      expect(postWithComment.commentCount, 1);
      expect(postWithComment.comments.first.authorId, accountBUid);
      expect(postWithComment.comments.first.authorName, 'Gentle Bloom');

      // 6. Account A replies to Account B's comment
      final replyFromA = CommunityReply(
        id: 'reply_301',
        postId: postFromA.id,
        commentId: commentFromB.id,
        authorId: accountAUid,
        authorName: 'Mama Rose',
        avatarEmoji: '🌸',
        content: 'Thank you so much Gentle Bloom, this made my day!',
        createdAt: DateTime.now(),
      );

      final updatedComment = commentFromB.copyWith(
        replyCount: 1,
        replies: [replyFromA],
      );
      expect(updatedComment.replyCount, 1);
      expect(updatedComment.replies.first.authorId, accountAUid);
      expect(updatedComment.replies.first.content, 'Thank you so much Gentle Bloom, this made my day!');

      // 7. Verify shared cache serialization round-trip retains all cross-account data
      final sharedCacheMap = postWithComment.toMap();
      final restoredFromCache = CommunityPost.fromMap(sharedCacheMap);

      expect(restoredFromCache.id, 'post_global_101');
      expect(restoredFromCache.authorId, accountAUid);
      expect(restoredFromCache.authorName, 'Mama Rose');
      expect(restoredFromCache.likeCount, 1);
      expect(restoredFromCache.commentCount, 1);
      expect(restoredFromCache.comments.first.authorId, accountBUid);
    });
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  });
}
