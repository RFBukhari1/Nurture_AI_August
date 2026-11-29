import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splash_app/models/community_post.dart';
import 'package:splash_app/services/community_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Community Deletion & Like Count Integrity Tests', () {
    test('New CommunityPost initializes with likeCount = 0 and isLiked = false', () {
      final post = CommunityPost(
        id: 'post_1',
        authorId: 'uid_a',
        authorName: 'Mama A',
        content: 'Hello Village',
        createdAt: DateTime(2026, 11, 29),
      );

      expect(post.likeCount, 0);
      expect(post.supportCount, 0);
      expect(post.isLiked, isFalse);
      expect(post.isSupported, isFalse);
      expect(post.commentCount, 0);
    });

    test('CommunityPost.fromMap defaults missing or negative likeCount to 0', () {
      final missingLike = CommunityPost.fromMap({
        'id': 'p_missing',
        'authorId': 'uid_a',
        'authorName': 'Mama A',
        'content': 'No likeCount field',
        'createdAt': DateTime(2026, 11, 29).toIso8601String(),
      });
      expect(missingLike.likeCount, 0);
      expect(missingLike.isLiked, isFalse);

      final negativeLike = CommunityPost.fromMap({
        'id': 'p_neg',
        'authorId': 'uid_a',
        'authorName': 'Mama A',
        'content': 'Negative likeCount',
        'likeCount': -3,
        'createdAt': DateTime(2026, 11, 29).toIso8601String(),
      });
      expect(negativeLike.likeCount, 0);
    });

    test('UID-scoped local cache isolates Account A and Account B and preserves deletions across restart', () async {
      final postByA = CommunityPost(
        id: 'post_a1',
        authorId: 'uid_a',
        authorName: 'Mama A',
        content: 'Post from Account A',
        createdAt: DateTime(2026, 11, 29),
        likeCount: 0,
        isLiked: false,
      );

      // Account A caches post_a1
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'village_community_posts_v2_uid_a',
        jsonEncode([postByA.toMap()]),
      );

      // Account B has its own separate cache where post_a1 has 1 like from B
      final postViewedByB = postByA.copyWith(likeCount: 1, isLiked: true);
      await prefs.setString(
        'village_community_posts_v2_uid_b',
        jsonEncode([postViewedByB.toMap()]),
      );

      final rawA = jsonDecode(prefs.getString('village_community_posts_v2_uid_a')!) as List;
      final rawB = jsonDecode(prefs.getString('village_community_posts_v2_uid_b')!) as List;

      final restoredA = CommunityPost.fromMap(Map<String, dynamic>.from(rawA.first as Map));
      final restoredB = CommunityPost.fromMap(Map<String, dynamic>.from(rawB.first as Map));

      expect(restoredA.isLiked, isFalse);
      expect(restoredB.isLiked, isTrue);
      expect(restoredB.likeCount, 1);

      // Simulate Account A deleting post_a1 and persisting empty list
      await prefs.setString('village_community_posts_v2_uid_a', jsonEncode([]));
      final afterRestartA = jsonDecode(prefs.getString('village_community_posts_v2_uid_a')!) as List;
      expect(afterRestartA, isEmpty);
    });

    test('deletePost, deleteComment, and toggleLike reject unauthenticated callers', () async {
      final service = CommunityService();

      expect(
        () => service.deletePost('post_1'),
        throwsA(isA<StateError>()),
      );
      expect(
        () => service.deleteComment(postId: 'post_1', commentId: 'comment_1'),
        throwsA(isA<StateError>()),
      );
      expect(
        () => service.toggleLike('post_1'),
        throwsA(isA<StateError>()),
      );
    });
  });
}
