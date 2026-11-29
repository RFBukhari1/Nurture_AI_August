import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/community_post.dart';
import 'auth_service.dart';
import 'community_moderation_service.dart';

/// Scalable backend service managing "The Village" peer-support community feed.
///
/// Features:
/// - Real-time Cloud Firestore synchronization (`posts/{postId}`)
/// - Subcollections for `likes`, `comments`, and `replies`
/// - Concurrency-safe atomic transactions for `likeCount`, `commentCount`, and `replyCount`
/// - Author ownership enforcement on edits and deletes
/// - Recursive subcollection cleanup on deletion (preventing orphaned data)
/// - Automated content moderation and PII protection (Clinical Protocol3.1.5, 4.2.3, 5.4.5)
/// - Offline caching fallback with SharedPreferences
class CommunityService {
  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;
  final CommunityModerationService _moderation = CommunityModerationService.instance;

  static const String _storageKey = 'village_community_posts_v2';

  CommunityService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestoreOverride = firestore,
        _authOverride = auth;

  static CommunityService instance = CommunityService();

  // ValueNotifier for backwards-compatibility with existing UI ValueListenableBuilder
  final ValueNotifier<List<CommunityPost>> _postsNotifier =
      ValueNotifier<List<CommunityPost>>([]);

  ValueListenable<List<CommunityPost>> get postsListenable => _postsNotifier;

  bool _isInitialized = false;
  String? _activeUid;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _postsSubscription;
  StreamSubscription<User?>? _authSubscription;
  final Set<String> _likeInFlight = <String>{};

  // List of anonymous avatars and maternal aliases (ensuring zero PII per Clinical Protocol4.2.3)
  static const List<String> _anonymousAvatars = ['🌸', '🌿', '✨', '🌻', '🕊️', '🌙', '🌼', '🌱'];
  static const List<String> _anonymousNames = [
    'Mama Rose',
    'Gentle Bloom',
    'Newborn Mama',
    'Morning Meadow',
    'Cozy Nest',
    'Blooming Daisy',
    'Quiet Grace',
    'Little Sprouts',
  ];

  FirebaseFirestore get _firestore => _firestoreOverride ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  String? get currentUserId {
    try {
      return _auth.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>> get _postsCollection =>
      _firestore.collection('posts');

  String get _scopedStorageKey => '${_storageKey}_${currentUserId ?? 'guest'}';

  /// Initialize and start real-time Firestore synchronization
  Future<void> init() async {
    final uid = currentUserId;
    if (_isInitialized) {
      if (_activeUid != uid) {
        await resetForAccountSwitch();
      }
      return;
    }
    _isInitialized = true;
    _activeUid = uid;

    // Listen to auth state changes so switching accounts clears stale state
    try {
      _authSubscription ??= _auth.authStateChanges().listen((user) {
        final nextUid = user?.uid;
        if (nextUid != _activeUid) {
          resetForAccountSwitch();
        }
      });
    } catch (_) {}

    // Load cached posts first for instant offline rendering
    await _loadFromLocal();

    // Start real-time Firestore stream listener if Firebase is available
    try {
      _listenToPosts();
    } catch (e) {
      debugPrint('[CommunityService] Real-time listener skipped (offline/test): $e');
    }
  }

  /// Resets in-memory state, local cache binding, and Firestore listener on account switch.
  Future<void> resetForAccountSwitch() async {
    _activeUid = currentUserId;
    await _postsSubscription?.cancel();
    _postsSubscription = null;
    _postsNotifier.value = [];
    await _loadFromLocal();
    try {
      _listenToPosts();
    } catch (e) {
      debugPrint('[CommunityService] Real-time listener skipped on switch: $e');
    }
  }

  Future<({int count, bool isLikedByMe})> _resolvePostLikes(
    DocumentReference<Map<String, dynamic>> postRef,
    String? uid,
    int fallbackCount,
  ) async {
    try {
      final likesSnapshot = await postRef.collection('likes').get();
      final count = likesSnapshot.docs.length;
      final likedByMe = uid != null &&
          uid.isNotEmpty &&
          likesSnapshot.docs.any((d) => d.id == uid);
      return (count: count, isLikedByMe: likedByMe);
    } catch (_) {
      return (count: max(0, fallbackCount), isLikedByMe: false);
    }
  }

  void _listenToPosts() {
    try {
      _postsSubscription?.cancel();
      _postsSubscription = _postsCollection
          .orderBy('createdAt', descending: true)
          .limit(100)
          .snapshots()
          .listen(
        (snapshot) async {
          final uid = currentUserId;
          final List<CommunityPost> posts = [];

          for (final doc in snapshot.docs) {
            final rawCount = (doc.data()['likeCount'] as num?)?.toInt() ?? 0;
            final likesInfo = await _resolvePostLikes(doc.reference, uid, rawCount);

            // Fetch top comments preview for UI compatibility
            List<CommunityComment> commentsPreview = [];
            try {
              final commentsSnapshot = await doc.reference
                  .collection('comments')
                  .orderBy('createdAt', descending: false)
                  .limit(20)
                  .get();

              commentsPreview = commentsSnapshot.docs
                  .map((cDoc) => CommunityComment.fromFirestore(cDoc, postId: doc.id))
                  .toList();
            } catch (_) {}

            final post = CommunityPost.fromFirestore(
              doc,
              isLikedByMe: likesInfo.isLikedByMe,
              loadedComments: commentsPreview,
            );
            post.likeCount = likesInfo.count;

            posts.add(post);
          }

          _postsNotifier.value = posts;
          await _saveToLocal(posts);
        },
        onError: (error) {
          debugPrint('[CommunityService] Firestore posts stream error: $error');
        },
      );
    } catch (e) {
      debugPrint('[CommunityService] Could not listen to posts: $e');
    }
  }

  /// Resolves authenticated user display name, falling back to a gentle anonymous maternal alias
  Future<String> _resolveAuthorName(User? user, Random random) async {
    if (user != null) {
      try {
        final profile = await AuthService.instance.getUserProfile(user.uid);
        if (profile != null && profile.name.trim().isNotEmpty) {
          return profile.name.trim();
        } else if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
          return user.displayName!.trim();
        }
      } catch (_) {}
    }
    return _anonymousNames[random.nextInt(_anonymousNames.length)];
  }

  // ==========================================
  // 1. POST OPERATIONS
  // ==========================================

  /// Get current posts, optionally filtered by category
  List<CommunityPost> getPosts({String? category}) {
    final list = _postsNotifier.value.where((p) => !p.isReported).toList();
    if (category == null || category == 'All' || category.isEmpty) {
      return list;
    }
    return list
        .where((p) => p.categoryTag.toLowerCase().contains(category.toLowerCase()))
        .toList();
  }

  /// Real-time stream of posts ordered by `createdAt` descending
  Stream<List<CommunityPost>> getPostsStream({String? category, int limit = 50}) {
    Query<Map<String, dynamic>> query =
        _postsCollection.orderBy('createdAt', descending: true).limit(limit);

    return query.snapshots().asyncMap((snapshot) async {
      final uid = currentUserId;
      final List<CommunityPost> posts = [];

      for (final doc in snapshot.docs) {
        final rawCount = (doc.data()['likeCount'] as num?)?.toInt() ?? 0;
        final likesInfo = await _resolvePostLikes(doc.reference, uid, rawCount);

        final post = CommunityPost.fromFirestore(
          doc,
          isLikedByMe: likesInfo.isLikedByMe,
        );
        post.likeCount = likesInfo.count;
        if (!post.isReported) {
          if (category == null ||
              category == 'All' ||
              category.isEmpty ||
              post.categoryTag.toLowerCase().contains(category.toLowerCase())) {
            posts.add(post);
          }
        }
      }
      return posts;
    });
  }

  /// Fetches a single post by [postId]
  Future<CommunityPost?> getPostById(String postId) async {
    try {
      final doc = await _postsCollection.doc(postId).get();
      if (!doc.exists) return null;

      final uid = currentUserId;
      final rawCount = (doc.data()?['likeCount'] as num?)?.toInt() ?? 0;
      final likesInfo = await _resolvePostLikes(doc.reference, uid, rawCount);

      final post = CommunityPost.fromFirestore(doc, isLikedByMe: likesInfo.isLikedByMe);
      post.likeCount = likesInfo.count;
      return post;
    } catch (e) {
      debugPrint('[CommunityService] Error getting post $postId: $e');
      return null;
    }
  }

  /// Creates a new post in Firestore with automated moderation and anonymous aliases
  Future<ModerationResult> createPost({
    required String text,
    required String categoryTag,
    String? avatarEmoji,
  }) async {
    await init();
    final content = text.trim();

    if (content.isEmpty) {
      return const ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.toxicity,
        reason: 'Post content cannot be empty.',
      );
    }

    if (content.length > 2000) {
      return const ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.lengthExceeded,
        reason: 'Post exceeds the maximum limit of 2,000 characters.',
      );
    }

    // Automated moderation check
    final moderationResult = _moderation.evaluate(content);
    if (!moderationResult.isApproved) {
      return moderationResult;
    }

    final user = currentUser;
    final uid = user?.uid ?? 'anonymous_user';

    final random = Random();
    final authorName = await _resolveAuthorName(user, random);
    final avatar = avatarEmoji ?? _anonymousAvatars[random.nextInt(_anonymousAvatars.length)];
    final formattedCategory =
        categoryTag.startsWith('In ') ? categoryTag : 'In $categoryTag';

    final docRef = _postsCollection.doc();
    final now = DateTime.now();

    final post = CommunityPost(
      id: docRef.id,
      authorId: uid,
      authorName: authorName,
      avatarEmoji: avatar,
      categoryTag: formattedCategory,
      content: content,
      createdAt: now,
      likeCount: 0,
      commentCount: 0,
      isEdited: false,
      isLiked: false,
      isReported: false,
    );

    try {
      await docRef.set({
        'authorId': uid,
        'authorName': authorName,
        'avatarEmoji': avatar,
        'categoryTag': formattedCategory,
        'content': content,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': null,
        'likeCount': 0,
        'commentCount': 0,
        'isEdited': false,
        'isReported': false,
      });

      // Update local notifier immediately without duplicating if stream already emitted
      final existing = _postsNotifier.value.where((p) => p.id != post.id).toList();
      final updated = [post, ...existing];
      _postsNotifier.value = updated;
      await _saveToLocal(updated);
    } catch (e) {
      debugPrint('[CommunityService] Firestore save error (falling back locally): $e');
      final updated = [post, ..._postsNotifier.value];
      _postsNotifier.value = updated;
      await _saveToLocal(updated);
    }

    return ModerationResult.approved;
  }

  /// Updates an existing post's text. Only the post author may edit.
  Future<void> updatePost({
    required String postId,
    required String newContent,
  }) async {
    final content = newContent.trim();
    if (content.isEmpty) {
      throw ArgumentError('Post content cannot be empty.');
    }
    if (content.length > 2000) {
      throw ArgumentError('Post content exceeds the 2,000 character limit.');
    }

    final uid = currentUserId;
    if (uid == null) {
      throw StateError('User must be signed in to edit a post.');
    }

    final postDoc = await _postsCollection.doc(postId).get();
    if (!postDoc.exists) {
      throw StateError('Post not found.');
    }

    final data = postDoc.data()!;
    if (data['authorId'] != uid) {
      throw StateError('Permission denied: You can only edit your own posts.');
    }

    await _postsCollection.doc(postId).update({
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
      'isEdited': true,
    });

    // Update local state
    final list = List<CommunityPost>.from(_postsNotifier.value);
    final idx = list.indexWhere((p) => p.id == postId);
    if (idx != -1) {
      list[idx] = list[idx].copyWith(
        content: content,
        updatedAt: DateTime.now(),
        isEdited: true,
      );
      _postsNotifier.value = list;
    }
  }

  Future<void> _commitBatchDeletes(List<DocumentReference<Map<String, dynamic>>> refs) async {
    const int chunkSize = 400;
    for (int i = 0; i < refs.length; i += chunkSize) {
      final batch = _firestore.batch();
      final end = min(i + chunkSize, refs.length);
      for (int j = i; j < end; j++) {
        batch.delete(refs[j]);
      }
      await batch.commit();
    }
  }

  /// Deletes a post and recursively deletes its `likes`, `comments`, and nested `replies`
  Future<void> deletePost(String postId) async {
    final uid = currentUserId;
    if (uid == null || uid.isEmpty) {
      throw StateError('User must be signed in to delete a post.');
    }

    final postRef = _postsCollection.doc(postId);
    final postDoc = await postRef.get();

    if (postDoc.exists) {
      if (postDoc.data()?['authorId'] != uid) {
        throw StateError('Permission denied: You can only delete your own posts.');
      }

      final refsToDelete = <DocumentReference<Map<String, dynamic>>>[];

      // 1. Collect all likes in subcollection
      final likesSnapshot = await postRef.collection('likes').get();
      for (final doc in likesSnapshot.docs) {
        refsToDelete.add(doc.reference);
      }

      // 2. Collect all comments and their nested replies
      final commentsSnapshot = await postRef.collection('comments').get();
      for (final commentDoc in commentsSnapshot.docs) {
        final repliesSnapshot = await commentDoc.reference.collection('replies').get();
        for (final replyDoc in repliesSnapshot.docs) {
          refsToDelete.add(replyDoc.reference);
        }
        refsToDelete.add(commentDoc.reference);
      }

      // 3. Collect the parent post document last
      refsToDelete.add(postRef);

      await _commitBatchDeletes(refsToDelete);
    }

    // Update local state only after Firestore deletion succeeds (or doc already absent)
    final list = List<CommunityPost>.from(_postsNotifier.value);
    list.removeWhere((p) => p.id == postId);
    _postsNotifier.value = list;
    await _saveToLocal(list);
  }

  // ==========================================
  // 2. LIKE / UNLIKE OPERATIONS
  // ==========================================

  /// Toggles like status for the signed-in user atomically.
  /// Returns `true` if now liked, `false` if unliked.
  Future<bool> toggleLike(String postId) async {
    final uid = currentUserId;
    if (uid == null || uid.isEmpty) {
      throw StateError('User must be signed in to like a post.');
    }

    if (_likeInFlight.contains(postId)) {
      final existing = _postsNotifier.value.where((p) => p.id == postId);
      return existing.isNotEmpty ? existing.first.isLiked : false;
    }

    _likeInFlight.add(postId);
    final postRef = _postsCollection.doc(postId);
    final likeRef = postRef.collection('likes').doc(uid);

    try {
      final result = await _firestore.runTransaction<({bool liked, int count})>(
        (transaction) async {
          final postSnapshot = await transaction.get(postRef);
          if (!postSnapshot.exists) {
            throw StateError('Post does not exist.');
          }

          final likeSnapshot = await transaction.get(likeRef);
          final currentCount =
              max(0, (postSnapshot.data()?['likeCount'] as num?)?.toInt() ?? 0);

          if (likeSnapshot.exists) {
            // Unlike
            transaction.delete(likeRef);
            final newCount = max(0, currentCount - 1);
            transaction.update(postRef, {'likeCount': newCount});
            return (liked: false, count: newCount);
          } else {
            // Like
            transaction.set(likeRef, {
              'userId': uid,
              'createdAt': FieldValue.serverTimestamp(),
            });
            final newCount = currentCount + 1;
            transaction.update(postRef, {'likeCount': newCount});
            return (liked: true, count: newCount);
          }
        },
      );

      // Update local state with exact authoritative values from transaction
      final list = List<CommunityPost>.from(_postsNotifier.value);
      final idx = list.indexWhere((p) => p.id == postId);
      if (idx != -1) {
        list[idx].isLiked = result.liked;
        list[idx].likeCount = result.count;
        _postsNotifier.value = list;
        await _saveToLocal(list);
      }

      return result.liked;
    } catch (e) {
      debugPrint('[CommunityService] Transaction like error: $e');
      rethrow;
    } finally {
      _likeInFlight.remove(postId);
    }
  }

  /// Explicitly likes a post (idempotent: does nothing if already liked)
  Future<void> likePost(String postId) async {
    final uid = currentUserId;
    if (uid == null) throw StateError('User must be signed in.');

    final postRef = _postsCollection.doc(postId);
    final likeRef = postRef.collection('likes').doc(uid);

    await _firestore.runTransaction((transaction) async {
      final postDoc = await transaction.get(postRef);
      if (!postDoc.exists) return;

      final likeDoc = await transaction.get(likeRef);
      if (!likeDoc.exists) {
        transaction.set(likeRef, {
          'userId': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
        final currentCount = (postDoc.data()?['likeCount'] as num?)?.toInt() ?? 0;
        transaction.update(postRef, {'likeCount': currentCount + 1});
      }
    });
  }

  /// Explicitly unlikes a post (idempotent: does nothing if not liked)
  Future<void> unlikePost(String postId) async {
    final uid = currentUserId;
    if (uid == null) throw StateError('User must be signed in.');

    final postRef = _postsCollection.doc(postId);
    final likeRef = postRef.collection('likes').doc(uid);

    await _firestore.runTransaction((transaction) async {
      final postDoc = await transaction.get(postRef);
      if (!postDoc.exists) return;

      final likeDoc = await transaction.get(likeRef);
      if (likeDoc.exists) {
        transaction.delete(likeRef);
        final currentCount = (postDoc.data()?['likeCount'] as num?)?.toInt() ?? 0;
        transaction.update(postRef, {'likeCount': max(0, currentCount - 1)});
      }
    });
  }

  /// Checks if current user has liked [postId]
  Future<bool> isPostLikedByCurrentUser(String postId) async {
    final uid = currentUserId;
    if (uid == null) return false;
    try {
      final doc = await _postsCollection
          .doc(postId)
          .collection('likes')
          .doc(uid)
          .get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  /// Stream of current user's like state for [postId]
  Stream<bool> isPostLikedStream(String postId) {
    final uid = currentUserId;
    if (uid == null) return Stream.value(false);

    return _postsCollection
        .doc(postId)
        .collection('likes')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists);
  }

  /// Backwards-compatible reaction toggle for existing UI ('support', 'congrats', 'same')
  Future<void> toggleReaction({
    required String postId,
    required String reactionType,
  }) async {
    await init();
    if (reactionType == 'support') {
      await toggleLike(postId);
      return;
    }

    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    final index = currentList.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = currentList[index];
    if (reactionType == 'congrats') {
      post.isCongratulated = !post.isCongratulated;
      post.congratsCount += post.isCongratulated ? 1 : -1;
    } else if (reactionType == 'same') {
      post.isSame = !post.isSame;
      post.sameCount += post.isSame ? 1 : -1;
    }

    _postsNotifier.value = currentList;
    await _saveToLocal(currentList);
  }

  // ==========================================
  // 3. COMMENT OPERATIONS
  // ==========================================

  /// Adds a top-level comment to a post and updates `commentCount` safely
  Future<ModerationResult> addComment({
    required String postId,
    required String text,
    String? avatarEmoji,
  }) async {
    await init();
    final content = text.trim();

    if (content.isEmpty) {
      return const ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.toxicity,
        reason: 'Comment cannot be empty.',
      );
    }

    if (content.length > 1000) {
      return const ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.lengthExceeded,
        reason: 'Comment exceeds the 1,000 character limit.',
      );
    }

    final moderationResult = _moderation.evaluate(content);
    if (!moderationResult.isApproved) {
      return moderationResult;
    }

    final user = currentUser;
    final uid = user?.uid ?? 'anonymous_user';

    final random = Random();
    final authorName = await _resolveAuthorName(user, random);
    final avatar = avatarEmoji ?? _anonymousAvatars[random.nextInt(_anonymousAvatars.length)];

    final postRef = _postsCollection.doc(postId);
    final commentRef = postRef.collection('comments').doc();
    final now = DateTime.now();

    final newComment = CommunityComment(
      id: commentRef.id,
      postId: postId,
      authorId: uid,
      authorName: authorName,
      avatarEmoji: avatar,
      content: content,
      createdAt: now,
      replyCount: 0,
    );

    try {
      await _firestore.runTransaction((transaction) async {
        final postSnapshot = await transaction.get(postRef);
        if (!postSnapshot.exists) {
          throw StateError('Cannot comment: Post does not exist.');
        }

        transaction.set(commentRef, {
          'commentId': commentRef.id,
          'postId': postId,
          'authorId': uid,
          'authorName': authorName,
          'avatarEmoji': avatar,
          'content': content,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': null,
          'isEdited': false,
          'replyCount': 0,
        });

        final currentCount =
            (postSnapshot.data()?['commentCount'] as num?)?.toInt() ?? 0;
        transaction.update(postRef, {'commentCount': currentCount + 1});
      });
    } catch (e) {
      debugPrint('[CommunityService] Error adding comment to Firestore: $e');
    }

    // Update local state for immediate feedback
    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    final index = currentList.indexWhere((p) => p.id == postId);
    if (index != -1) {
      currentList[index].comments.add(newComment);
      currentList[index].commentCount += 1;
      currentList[index].isCommentsExpanded = true;
      _postsNotifier.value = currentList;
      await _saveToLocal(currentList);
    }

    return ModerationResult.approved;
  }

  /// Real-time stream of comments for [postId] (chronological: oldest first)
  Stream<List<CommunityComment>> getCommentsStream(String postId) {
    return _postsCollection
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CommunityComment.fromFirestore(doc, postId: postId))
            .toList());
  }

  /// Real-time stream of all comments authored by the current user (across all posts).
  /// Uses Firestore collectionGroup query. Requires a Firestore index on
  /// collectionGroup('comments') with field: authorId ASC, createdAt DESC.
  Stream<List<CommunityComment>> getMyCommentsStream() {
    final uid = currentUserId;
    if (uid == null || uid.isEmpty) return Stream.value([]);

    return _firestore
        .collectionGroup('comments')
        .where('authorId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final postId = (doc.data()['postId'] as String?) ?? '';
              return CommunityComment.fromFirestore(doc, postId: postId);
            }).toList());
  }

  /// Fetches comments list for [postId]
  Future<List<CommunityComment>> getComments(String postId) async {
    try {
      final snapshot = await _postsCollection
          .doc(postId)
          .collection('comments')
          .orderBy('createdAt', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => CommunityComment.fromFirestore(doc, postId: postId))
          .toList();
    } catch (e) {
      debugPrint('[CommunityService] Error fetching comments for $postId: $e');
      return [];
    }
  }

  /// Updates an existing comment. Only the comment author may edit.
  Future<void> updateComment({
    required String postId,
    required String commentId,
    required String newContent,
  }) async {
    final content = newContent.trim();
    if (content.isEmpty) {
      throw ArgumentError('Comment cannot be empty.');
    }
    if (content.length > 1000) {
      throw ArgumentError('Comment exceeds the 1,000 character limit.');
    }

    final uid = currentUserId;
    if (uid == null) {
      throw StateError('User must be signed in to edit a comment.');
    }

    final commentRef =
        _postsCollection.doc(postId).collection('comments').doc(commentId);
    final commentDoc = await commentRef.get();
    if (!commentDoc.exists) {
      throw StateError('Comment not found.');
    }

    if (commentDoc.data()?['authorId'] != uid) {
      throw StateError('Permission denied: You can only edit your own comment.');
    }

    await commentRef.update({
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
      'isEdited': true,
    });
  }

  /// Deletes a comment, deletes all its replies, and updates post `commentCount` safely
  Future<void> deleteComment({
    required String postId,
    required String commentId,
  }) async {
    final uid = currentUserId;
    if (uid == null || uid.isEmpty) {
      throw StateError('User must be signed in to delete a comment.');
    }

    final postRef = _postsCollection.doc(postId);
    final commentRef = postRef.collection('comments').doc(commentId);

    final commentDoc = await commentRef.get();
    if (commentDoc.exists) {
      if (commentDoc.data()?['authorId'] != uid) {
        throw StateError('Permission denied: You can only delete your own comment.');
      }

      // 1. Delete all replies under this comment in batches
      final repliesSnapshot = await commentRef.collection('replies').get();
      if (repliesSnapshot.docs.isNotEmpty) {
        await _commitBatchDeletes(
          repliesSnapshot.docs.map((d) => d.reference).toList(),
        );
      }

      // 2. Delete comment and decrement post commentCount atomically
      await _firestore.runTransaction((transaction) async {
        final postDoc = await transaction.get(postRef);
        transaction.delete(commentRef);

        if (postDoc.exists) {
          final count = (postDoc.data()?['commentCount'] as num?)?.toInt() ?? 0;
          transaction.update(postRef, {'commentCount': max(0, count - 1)});
        }
      });
    }

    // Update local state only after Firestore deletion succeeds
    final list = List<CommunityPost>.from(_postsNotifier.value);
    final pIdx = list.indexWhere((p) => p.id == postId);
    if (pIdx != -1) {
      list[pIdx].comments.removeWhere((c) => c.id == commentId);
      list[pIdx].commentCount = max(0, list[pIdx].commentCount - 1);
      _postsNotifier.value = list;
      await _saveToLocal(list);
    }
  }

  // ==========================================
  // 4. REPLY OPERATIONS
  // ==========================================

  /// Adds a nested reply to an existing comment and updates `replyCount` safely
  Future<ModerationResult> addReply({
    required String postId,
    required String commentId,
    required String text,
    String? avatarEmoji,
  }) async {
    await init();
    final content = text.trim();

    if (content.isEmpty) {
      return const ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.toxicity,
        reason: 'Reply cannot be empty.',
      );
    }

    if (content.length > 1000) {
      return const ModerationResult(
        isApproved: false,
        violationType: ModerationViolationType.lengthExceeded,
        reason: 'Reply exceeds the 1,000 character limit.',
      );
    }

    final moderationResult = _moderation.evaluate(content);
    if (!moderationResult.isApproved) {
      return moderationResult;
    }

    final user = currentUser;
    final uid = user?.uid ?? 'anonymous_user';

    final random = Random();
    final authorName = await _resolveAuthorName(user, random);
    final avatar = avatarEmoji ?? _anonymousAvatars[random.nextInt(_anonymousAvatars.length)];

    final commentRef =
        _postsCollection.doc(postId).collection('comments').doc(commentId);
    final replyRef = commentRef.collection('replies').doc();

    try {
      await _firestore.runTransaction((transaction) async {
        final commentSnapshot = await transaction.get(commentRef);
        if (!commentSnapshot.exists) {
          throw StateError('Cannot reply: Parent comment does not exist.');
        }

        transaction.set(replyRef, {
          'replyId': replyRef.id,
          'postId': postId,
          'commentId': commentId,
          'authorId': uid,
          'authorName': authorName,
          'avatarEmoji': avatar,
          'content': content,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': null,
          'isEdited': false,
        });

        final currentCount =
            (commentSnapshot.data()?['replyCount'] as num?)?.toInt() ?? 0;
        transaction.update(commentRef, {'replyCount': currentCount + 1});
      });
    } catch (e) {
      debugPrint('[CommunityService] Error adding reply to Firestore: $e');
    }

    return ModerationResult.approved;
  }

  /// Real-time stream of replies under a comment
  Stream<List<CommunityReply>> getRepliesStream({
    required String postId,
    required String commentId,
  }) {
    return _postsCollection
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .collection('replies')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CommunityReply.fromFirestore(doc,
                postId: postId, commentId: commentId))
            .toList());
  }

  /// Fetches replies under a comment
  Future<List<CommunityReply>> getReplies({
    required String postId,
    required String commentId,
  }) async {
    try {
      final snapshot = await _postsCollection
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .collection('replies')
          .orderBy('createdAt', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => CommunityReply.fromFirestore(doc,
              postId: postId, commentId: commentId))
          .toList();
    } catch (e) {
      debugPrint('[CommunityService] Error fetching replies: $e');
      return [];
    }
  }

  /// Updates a reply. Only the reply author may edit.
  Future<void> updateReply({
    required String postId,
    required String commentId,
    required String replyId,
    required String newContent,
  }) async {
    final content = newContent.trim();
    if (content.isEmpty) throw ArgumentError('Reply cannot be empty.');
    if (content.length > 1000) throw ArgumentError('Reply exceeds 1,000 chars.');

    final uid = currentUserId;
    if (uid == null) throw StateError('User must be signed in.');

    final replyRef = _postsCollection
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .collection('replies')
        .doc(replyId);

    final replyDoc = await replyRef.get();
    if (!replyDoc.exists) throw StateError('Reply not found.');

    if (replyDoc.data()?['authorId'] != uid) {
      throw StateError('Permission denied: You can only edit your own reply.');
    }

    await replyRef.update({
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
      'isEdited': true,
    });
  }

  /// Deletes a reply and updates the parent comment's `replyCount`
  Future<void> deleteReply({
    required String postId,
    required String commentId,
    required String replyId,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw StateError('User must be signed in.');

    final commentRef =
        _postsCollection.doc(postId).collection('comments').doc(commentId);
    final replyRef = commentRef.collection('replies').doc(replyId);

    final replyDoc = await replyRef.get();
    if (!replyDoc.exists) return;

    if (replyDoc.data()?['authorId'] != uid) {
      throw StateError('Permission denied: You can only delete your own reply.');
    }

    await _firestore.runTransaction((transaction) async {
      final commentDoc = await transaction.get(commentRef);
      transaction.delete(replyRef);

      if (commentDoc.exists) {
        final currentCount =
            (commentDoc.data()?['replyCount'] as num?)?.toInt() ?? 0;
        transaction.update(commentRef, {'replyCount': max(0, currentCount - 1)});
      }
    });
  }

  // ==========================================
  // 5. REPORTING & REFRESH
  // ==========================================

  /// Flags / reports a post violating community guidelines
  Future<void> reportPost({
    required String postId,
    required String reason,
  }) async {
    await init();
    try {
      await _postsCollection.doc(postId).update({
        'isReported': true,
        'reportReason': reason,
        'reportedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}

    // Mark as reported locally so it hides from user's feed
    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    final index = currentList.indexWhere((p) => p.id == postId);
    if (index != -1) {
      currentList[index].isReported = true;
      _postsNotifier.value = currentList;
      await _saveToLocal(currentList);
    }
  }

  /// Pull-to-refresh: refreshes feed from Firestore
  Future<void> refresh() async {
    try {
      final snapshot = await _postsCollection
          .orderBy('createdAt', descending: true)
          .limit(100)
          .get();

      final uid = currentUserId;
      final List<CommunityPost> posts = [];

      for (final doc in snapshot.docs) {
        final rawCount = (doc.data()['likeCount'] as num?)?.toInt() ?? 0;
        final likesInfo = await _resolvePostLikes(doc.reference, uid, rawCount);

        final post = CommunityPost.fromFirestore(
          doc,
          isLikedByMe: likesInfo.isLikedByMe,
        );
        post.likeCount = likesInfo.count;
        posts.add(post);
      }

      _postsNotifier.value = posts;
      await _saveToLocal(posts);
    } catch (e) {
      debugPrint('[CommunityService] Error during refresh: $e');
      await _loadFromLocal();
    }
  }

  // ==========================================
  // 6. LOCAL STORAGE SERIALIZATION
  // ==========================================

  Future<void> _saveToLocal(List<CommunityPost> posts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listMaps = posts.map((p) => p.toMap()).toList();
      await prefs.setString(_scopedStorageKey, jsonEncode(listMaps));
    } catch (e) {
      debugPrint('[CommunityService] Error saving posts locally: $e');
    }
  }

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_scopedStorageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final posts = decoded
            .map((item) => CommunityPost.fromMap(Map<String, dynamic>.from(item as Map)))
            .toList();
        _postsNotifier.value = posts;
        return;
      }
    } catch (e) {
      debugPrint('[CommunityService] Error loading posts locally: $e');
    }

    // Do not inject seed posts for authenticated users if cache is empty; Firestore stream will populate.
    _postsNotifier.value =
        (currentUserId == null || currentUserId!.isEmpty) ? _defaultSeedPosts : [];
  }

  static final List<CommunityPost> _defaultSeedPosts = [
    CommunityPost(
      id: 'seed_1',
      authorId: 'seed_author_1',
      authorName: 'Gentle Bloom',
      avatarEmoji: '🌈',
      categoryTag: 'In General',
      content:
          'How have your priorities changed in the last few months since your little one arrived? Sending hugs to everyone here today!',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      likeCount: 8,
      commentCount: 1,
      comments: [
        CommunityComment(
          id: 'c_seed_1',
          postId: 'seed_1',
          authorId: 'seed_author_2',
          authorName: 'Mama Rose',
          avatarEmoji: '🌸',
          content:
              'I started focusing so much more on resting whenever I can. Self-care is essential! ❤️',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
    ),
    CommunityPost(
      id: 'seed_2',
      authorId: 'seed_author_3',
      authorName: 'Quiet Grace',
      avatarEmoji: '🌙',
      categoryTag: 'In Space to Vent',
      content:
          'Baby has been clustering all night and sleep feels so far away. Just needed to write it out where people understand.',
      createdAt: DateTime.now().subtract(const Duration(hours: 7)),
      likeCount: 15,
      commentCount: 1,
      comments: [
        CommunityComment(
          id: 'c_seed_2',
          postId: 'seed_2',
          authorId: 'seed_author_4',
          authorName: 'Morning Meadow',
          avatarEmoji: '🕊️',
          content:
              'You are doing wonderful, mama. Cluster feeding days are tough, but this phase passes. Keep hydrated!',
          createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        ),
      ],
    ),
  ];
}
