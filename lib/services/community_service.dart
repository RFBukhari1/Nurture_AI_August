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
<<<<<<< HEAD
import 'local_storage_service.dart';
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

/// Scalable backend service managing "The Village" peer-support community feed.
///
/// Features:
/// - Real-time Cloud Firestore synchronization (`posts/{postId}`)
<<<<<<< HEAD
/// - Subcollections for `likes`, `comments`, `replies`, and `reactions`
/// - Concurrency-safe atomic transactions for `likeCount`, `commentCount`, and `replyCount`
/// - Author ownership enforcement on edits and deletes
/// - Recursive subcollection cleanup on deletion (preventing orphaned data)
/// - Context-aware content moderation and PII protection (SRDS 3.1.5, 4.2.3, 5.4.5)
/// - Shared Hive local storage caching via `LocalStorageService` (persisting across logouts)
/// - Multi-account awareness and instant stream resubscription on account switching
/// - Private and secure user reporting into `reports/{reportId}`
=======
/// - Subcollections for `likes`, `comments`, and `replies`
/// - Concurrency-safe atomic transactions for `likeCount`, `commentCount`, and `replyCount`
/// - Author ownership enforcement on edits and deletes
/// - Recursive subcollection cleanup on deletion (preventing orphaned data)
/// - Automated content moderation and PII protection (Clinical Protocol3.1.5, 4.2.3, 5.4.5)
/// - Offline caching fallback with SharedPreferences
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _postsSubscription;
<<<<<<< HEAD
  StreamSubscription<User?>? _authSubscription;
  String? _lastListeningUid;

  // Track locally reported targets for current user's session so they stay hidden
  final Set<String> _reportedTargetIds = {};
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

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

  /// Initialize and start real-time Firestore synchronization
  Future<void> init() async {
<<<<<<< HEAD
    // Load cached posts first for instant offline rendering
    if (_postsNotifier.value.isEmpty || _postsNotifier.value == _defaultSeedPosts) {
      await _loadFromLocal();
    }

    if (_isInitialized) {
      _ensurePostsStream();
      return;
    }
    _isInitialized = true;

    // Listen to Firebase Auth state changes so account switching rebinds streams cleanly
    _setupAuthListener();

    // Start real-time Firestore stream listener if Firebase is available
    _ensurePostsStream();
  }

  void _setupAuthListener() {
    _authSubscription?.cancel();
    try {
      _authSubscription = _auth.authStateChanges().listen((user) async {
        debugPrint('[CommunityService] Auth state changed: ${user?.uid}');
        if (user != null) {
          // Re-evaluate like states for existing posts in memory for this user
          await _updateLikedStatesForUser(user.uid);
          _ensurePostsStream();
          // Sync any pending offline community mutations
          try {
            await LocalStorageService.instance.syncPendingCommunityData();
          } catch (_) {}
        } else {
          // User logged out: clear like status in memory, but DO NOT delete shared posts
          _clearLikedStates();
          _postsSubscription?.cancel();
          _postsSubscription = null;
          _lastListeningUid = null;
        }
      });
    } catch (e) {
      debugPrint('[CommunityService] Auth state listener error: $e');
    }
  }

  void _ensurePostsStream() {
    final uid = currentUserId;
    if (_postsSubscription != null && _lastListeningUid == uid) {
      return;
    }
    _listenToPosts();
  }

  /// Updates like status of all in-memory posts for the newly logged-in user
  Future<void> _updateLikedStatesForUser(String uid) async {
    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    if (currentList.isEmpty) return;

    final updated = await Future.wait(currentList.map((post) async {
      try {
        final likeDoc = await _postsCollection
            .doc(post.id)
            .collection('likes')
            .doc(uid)
            .get();
        return post.copyWith(isLiked: likeDoc.exists);
      } catch (_) {
        return post;
      }
    }));

    _postsNotifier.value = updated;
  }

  void _clearLikedStates() {
    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    final updated = currentList.map((p) => p.copyWith(isLiked: false)).toList();
    _postsNotifier.value = updated;
  }

  void _listenToPosts() {
    final uid = currentUserId;
    _lastListeningUid = uid;

=======
    if (_isInitialized) return;
    _isInitialized = true;

    // Load cached posts first for instant offline rendering
    await _loadFromLocal();

    // Start real-time Firestore stream listener if Firebase is available
    try {
      _listenToPosts();
    } catch (e) {
      debugPrint('[CommunityService] Real-time listener skipped (offline/test): $e');
    }
  }

  void _listenToPosts() {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    try {
      _postsSubscription?.cancel();
      _postsSubscription = _postsCollection
          .orderBy('createdAt', descending: true)
          .limit(100)
          .snapshots()
          .listen(
        (snapshot) async {
<<<<<<< HEAD
          final currentUid = currentUserId;

          // Efficient parallel resolution of isLiked status for each document
          final List<CommunityPost> posts = await Future.wait(
            snapshot.docs.map((doc) async {
              bool isLikedByMe = false;
              if (currentUid != null && currentUid.isNotEmpty) {
                try {
                  final likeDoc =
                      await doc.reference.collection('likes').doc(currentUid).get();
                  isLikedByMe = likeDoc.exists;
                } catch (_) {
                  isLikedByMe = false;
                }
              }

              return CommunityPost.fromFirestore(
                doc,
                isLikedByMe: isLikedByMe,
              );
            }),
          );

          // Filter out posts that the user has reported in this session
          final visiblePosts = posts
              .where((p) => !_reportedTargetIds.contains(p.id))
              .toList();

          _postsNotifier.value = visiblePosts;
          await _saveToLocal(visiblePosts);
        },
        onError: (error) {
          debugPrint('[CommunityService] Firestore posts stream error: $error');
          // On network/permission error (e.g. offline), retain local shared cached posts
        },
      );
=======
        final uid = currentUserId;
        final List<CommunityPost> posts = [];

        for (final doc in snapshot.docs) {
          bool isLikedByMe = false;
          if (uid != null && uid.isNotEmpty) {
            try {
              final likeDoc = await doc.reference.collection('likes').doc(uid).get();
              isLikedByMe = likeDoc.exists;
            } catch (_) {
              isLikedByMe = false;
            }
          }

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
            isLikedByMe: isLikedByMe,
            loadedComments: commentsPreview,
          );

          posts.add(post);
        }

        _postsNotifier.value = posts;
        await _saveToLocal(posts);
      },
      onError: (error) {
        debugPrint('[CommunityService] Firestore posts stream error: $error');
      },
    );
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
    final list = _postsNotifier.value
        .where((p) => !_reportedTargetIds.contains(p.id))
        .toList();
=======
    final list = _postsNotifier.value.where((p) => !p.isReported).toList();
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
      final List<CommunityPost> posts = await Future.wait(
        snapshot.docs.map((doc) async {
          bool isLikedByMe = false;
          if (uid != null && uid.isNotEmpty) {
            try {
              final likeDoc = await doc.reference.collection('likes').doc(uid).get();
              isLikedByMe = likeDoc.exists;
            } catch (_) {
              isLikedByMe = false;
            }
          }
          return CommunityPost.fromFirestore(doc, isLikedByMe: isLikedByMe);
        }),
      );

      return posts.where((post) {
        if (_reportedTargetIds.contains(post.id)) return false;
        if (category == null ||
            category == 'All' ||
            category.isEmpty ||
            post.categoryTag.toLowerCase().contains(category.toLowerCase())) {
          return true;
        }
        return false;
      }).toList();
=======
      final List<CommunityPost> posts = [];

      for (final doc in snapshot.docs) {
        bool isLikedByMe = false;
        if (uid != null && uid.isNotEmpty) {
          try {
            final likeDoc = await doc.reference.collection('likes').doc(uid).get();
            isLikedByMe = likeDoc.exists;
          } catch (_) {
            isLikedByMe = false;
          }
        }

        final post = CommunityPost.fromFirestore(doc, isLikedByMe: isLikedByMe);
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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    });
  }

  /// Fetches a single post by [postId]
  Future<CommunityPost?> getPostById(String postId) async {
    try {
      final doc = await _postsCollection.doc(postId).get();
      if (!doc.exists) return null;

      final uid = currentUserId;
      bool isLikedByMe = false;
      if (uid != null && uid.isNotEmpty) {
        final likeDoc = await doc.reference.collection('likes').doc(uid).get();
        isLikedByMe = likeDoc.exists;
      }

      return CommunityPost.fromFirestore(doc, isLikedByMe: isLikedByMe);
    } catch (e) {
      debugPrint('[CommunityService] Error getting post $postId: $e');
      return null;
    }
  }

<<<<<<< HEAD
  /// Creates a new post in Firestore with automated context-aware moderation and anonymous aliases
=======
  /// Creates a new post in Firestore with automated moderation and anonymous aliases
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
        decision: ModerationDecision.emptyContent,
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        violationType: ModerationViolationType.toxicity,
        reason: 'Post content cannot be empty.',
      );
    }

    if (content.length > 2000) {
      return const ModerationResult(
        isApproved: false,
<<<<<<< HEAD
        decision: ModerationDecision.lengthExceeded,
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        violationType: ModerationViolationType.lengthExceeded,
        reason: 'Post exceeds the maximum limit of 2,000 characters.',
      );
    }

<<<<<<< HEAD
    // Context-aware moderation check (allows emotional expressions, blocks directive harm & threats)
=======
    // Automated moderation check
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
        'supportCount': 0,
        'congratsCount': 0,
        'sameCount': 0,
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        'isEdited': false,
        'isReported': false,
      });

      // Update local notifier immediately for responsive UI
      final updated = [post, ..._postsNotifier.value];
      _postsNotifier.value = updated;
      await _saveToLocal(updated);
    } catch (e) {
<<<<<<< HEAD
      debugPrint('[CommunityService] Firestore save error, queueing offline: $e');
      // Queue for offline synchronization
      await LocalStorageService.instance.queueSharedCommunitySync(
        PendingSyncItem(
          id: 'sync_post_${docRef.id}',
          uid: uid,
          collection: 'posts',
          documentId: docRef.id,
          action: 'create',
          payload: {
            'authorId': uid,
            'authorName': authorName,
            'avatarEmoji': avatar,
            'categoryTag': formattedCategory,
            'content': content,
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': null,
            'likeCount': 0,
            'commentCount': 0,
            'supportCount': 0,
            'congratsCount': 0,
            'sameCount': 0,
            'isEdited': false,
            'isReported': false,
          },
          createdAt: DateTime.now(),
        ),
      );

=======
      debugPrint('[CommunityService] Firestore save error (falling back locally): $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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

<<<<<<< HEAD
    final modResult = _moderation.evaluate(content);
    if (!modResult.isApproved) {
      throw ArgumentError(modResult.reason ?? 'Content violates safety guidelines.');
    }

=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
      await _saveToLocal(list);
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    }
  }

  /// Deletes a post and recursively deletes its `likes`, `comments`, and nested `replies`
  Future<void> deletePost(String postId) async {
    final uid = currentUserId;
    if (uid == null) {
      throw StateError('User must be signed in to delete a post.');
    }

    final postRef = _postsCollection.doc(postId);
    final postDoc = await postRef.get();
    if (!postDoc.exists) return;

    if (postDoc.data()?['authorId'] != uid) {
      throw StateError('Permission denied: You can only delete your own posts.');
    }

    try {
      // 1. Delete all likes in subcollection
      final likesSnapshot = await postRef.collection('likes').get();
      for (final doc in likesSnapshot.docs) {
        await doc.reference.delete();
      }

      // 2. Delete all comments and their nested replies
      final commentsSnapshot = await postRef.collection('comments').get();
      for (final commentDoc in commentsSnapshot.docs) {
        final repliesSnapshot = await commentDoc.reference.collection('replies').get();
        for (final replyDoc in repliesSnapshot.docs) {
          await replyDoc.reference.delete();
        }
        await commentDoc.reference.delete();
      }

      // 3. Delete the parent post document
      await postRef.delete();
    } catch (e) {
      debugPrint('[CommunityService] Error deleting post $postId from Firestore: $e');
    }

    // Update local state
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
    if (uid == null) {
      throw StateError('User must be signed in to like a post.');
    }

    final postRef = _postsCollection.doc(postId);
    final likeRef = postRef.collection('likes').doc(uid);

    bool nowLiked = false;

    try {
      nowLiked = await _firestore.runTransaction<bool>((transaction) async {
        final postSnapshot = await transaction.get(postRef);
        if (!postSnapshot.exists) {
          throw StateError('Post does not exist.');
        }

        final likeSnapshot = await transaction.get(likeRef);
        final currentCount = (postSnapshot.data()?['likeCount'] as num?)?.toInt() ?? 0;

        if (likeSnapshot.exists) {
          // Unlike
          transaction.delete(likeRef);
          final newCount = max(0, currentCount - 1);
<<<<<<< HEAD
          transaction.update(postRef, {
            'likeCount': newCount,
            'supportCount': newCount,
          });
=======
          transaction.update(postRef, {'likeCount': newCount});
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
          return false;
        } else {
          // Like
          transaction.set(likeRef, {
            'userId': uid,
            'createdAt': FieldValue.serverTimestamp(),
          });
<<<<<<< HEAD
          final newCount = currentCount + 1;
          transaction.update(postRef, {
            'likeCount': newCount,
            'supportCount': newCount,
          });
=======
          transaction.update(postRef, {'likeCount': currentCount + 1});
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
          return true;
        }
      });
    } catch (e) {
      debugPrint('[CommunityService] Transaction like error (handling locally): $e');
<<<<<<< HEAD
=======
      // Local optimistic toggle fallback
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      final list = List<CommunityPost>.from(_postsNotifier.value);
      final idx = list.indexWhere((p) => p.id == postId);
      if (idx != -1) {
        nowLiked = !list[idx].isLiked;
        list[idx].isLiked = nowLiked;
<<<<<<< HEAD
        list[idx].likeCount = max(0, list[idx].likeCount + (nowLiked ? 1 : -1));
=======
        list[idx].likeCount += nowLiked ? 1 : -1;
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        _postsNotifier.value = list;
      }
      return nowLiked;
    }

    // Update local state
    final list = List<CommunityPost>.from(_postsNotifier.value);
    final idx = list.indexWhere((p) => p.id == postId);
    if (idx != -1) {
      list[idx].isLiked = nowLiked;
      list[idx].likeCount = max(0, list[idx].likeCount + (nowLiked ? 1 : -1));
      _postsNotifier.value = list;
      await _saveToLocal(list);
    }

    return nowLiked;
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
<<<<<<< HEAD
        transaction.update(postRef, {
          'likeCount': currentCount + 1,
          'supportCount': currentCount + 1,
        });
=======
        transaction.update(postRef, {'likeCount': currentCount + 1});
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
        final newCount = max(0, currentCount - 1);
        transaction.update(postRef, {
          'likeCount': newCount,
          'supportCount': newCount,
        });
=======
        transaction.update(postRef, {'likeCount': max(0, currentCount - 1)});
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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

<<<<<<< HEAD
  /// Reactions toggle: 'support' (standard like), 'congrats', and 'same'.
  /// Synchronizes counter values in Cloud Firestore so they appear across accounts.
=======
  /// Backwards-compatible reaction toggle for existing UI ('support', 'congrats', 'same')
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  Future<void> toggleReaction({
    required String postId,
    required String reactionType,
  }) async {
    await init();
    if (reactionType == 'support') {
      await toggleLike(postId);
      return;
    }

<<<<<<< HEAD
    final uid = currentUserId;
    if (uid == null) throw StateError('User must be signed in to react.');

    final postRef = _postsCollection.doc(postId);

    try {
      await _firestore.runTransaction((transaction) async {
        final postSnapshot = await transaction.get(postRef);
        if (!postSnapshot.exists) return;

        final data = postSnapshot.data() ?? {};
        if (reactionType == 'congrats') {
          final current = (data['congratsCount'] as num?)?.toInt() ?? 0;
          final userReactionRef = postRef.collection('reactions').doc('${uid}_congrats');
          final userReactDoc = await transaction.get(userReactionRef);
          if (userReactDoc.exists) {
            transaction.delete(userReactionRef);
            transaction.update(postRef, {'congratsCount': max(0, current - 1)});
          } else {
            transaction.set(userReactionRef, {
              'userId': uid,
              'reactionType': 'congrats',
              'createdAt': FieldValue.serverTimestamp(),
            });
            transaction.update(postRef, {'congratsCount': current + 1});
          }
        } else if (reactionType == 'same') {
          final current = (data['sameCount'] as num?)?.toInt() ?? 0;
          final userReactionRef = postRef.collection('reactions').doc('${uid}_same');
          final userReactDoc = await transaction.get(userReactionRef);
          if (userReactDoc.exists) {
            transaction.delete(userReactionRef);
            transaction.update(postRef, {'sameCount': max(0, current - 1)});
          } else {
            transaction.set(userReactionRef, {
              'userId': uid,
              'reactionType': 'same',
              'createdAt': FieldValue.serverTimestamp(),
            });
            transaction.update(postRef, {'sameCount': current + 1});
          }
        }
      });
    } catch (e) {
      debugPrint('[CommunityService] Error toggling reaction in Firestore: $e');
    }

    // Local optimistic feedback
    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    final index = currentList.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = currentList[index];
      if (reactionType == 'congrats') {
        post.isCongratulated = !post.isCongratulated;
        post.congratsCount = max(0, post.congratsCount + (post.isCongratulated ? 1 : -1));
      } else if (reactionType == 'same') {
        post.isSame = !post.isSame;
        post.sameCount = max(0, post.sameCount + (post.isSame ? 1 : -1));
      }
      _postsNotifier.value = currentList;
      await _saveToLocal(currentList);
    }
=======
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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
        decision: ModerationDecision.emptyContent,
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        violationType: ModerationViolationType.toxicity,
        reason: 'Comment cannot be empty.',
      );
    }

    if (content.length > 1000) {
      return const ModerationResult(
        isApproved: false,
<<<<<<< HEAD
        decision: ModerationDecision.lengthExceeded,
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
      debugPrint('[CommunityService] Error adding comment to Firestore, queueing offline: $e');
      await LocalStorageService.instance.queueSharedCommunitySync(
        PendingSyncItem(
          id: 'sync_comment_${commentRef.id}',
          uid: uid,
          collection: 'posts/$postId/comments',
          documentId: commentRef.id,
          action: 'create',
          payload: {
            'commentId': commentRef.id,
            'postId': postId,
            'authorId': uid,
            'authorName': authorName,
            'avatarEmoji': avatar,
            'content': content,
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': null,
            'isEdited': false,
            'replyCount': 0,
          },
          createdAt: DateTime.now(),
        ),
      );
=======
      debugPrint('[CommunityService] Error adding comment to Firestore: $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
            .where((doc) => !_reportedTargetIds.contains(doc.id))
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
            .map((doc) => CommunityComment.fromFirestore(doc, postId: postId))
            .toList());
  }

<<<<<<< HEAD
  /// Real-time stream of all comments authored by the current user across all posts
=======
  /// Real-time stream of all comments authored by the current user (across all posts).
  /// Uses Firestore collectionGroup query. Requires a Firestore index on
  /// collectionGroup('comments') with field: authorId ASC, createdAt DESC.
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
          .where((doc) => !_reportedTargetIds.contains(doc.id))
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
    if (content.isEmpty) throw ArgumentError('Comment cannot be empty.');
    if (content.length > 1000) throw ArgumentError('Comment exceeds 1,000 chars.');

    final modResult = _moderation.evaluate(content);
    if (!modResult.isApproved) {
      throw ArgumentError(modResult.reason ?? 'Content violates safety guidelines.');
    }

    final uid = currentUserId;
    if (uid == null) throw StateError('User must be signed in to edit a comment.');
=======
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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

    final commentRef =
        _postsCollection.doc(postId).collection('comments').doc(commentId);
    final commentDoc = await commentRef.get();
<<<<<<< HEAD
    if (!commentDoc.exists) throw StateError('Comment not found.');
=======
    if (!commentDoc.exists) {
      throw StateError('Comment not found.');
    }
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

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
    if (uid == null) {
      throw StateError('User must be signed in to delete a comment.');
    }

    final postRef = _postsCollection.doc(postId);
    final commentRef = postRef.collection('comments').doc(commentId);

    final commentDoc = await commentRef.get();
    if (!commentDoc.exists) return;

    if (commentDoc.data()?['authorId'] != uid) {
      throw StateError('Permission denied: You can only delete your own comment.');
    }

    try {
      // 1. Delete all replies under this comment
      final repliesSnapshot = await commentRef.collection('replies').get();
      for (final rDoc in repliesSnapshot.docs) {
        await rDoc.reference.delete();
      }

      // 2. Delete comment and decrement post commentCount
      await _firestore.runTransaction((transaction) async {
        final postDoc = await transaction.get(postRef);
        transaction.delete(commentRef);

        if (postDoc.exists) {
          final count = (postDoc.data()?['commentCount'] as num?)?.toInt() ?? 0;
          transaction.update(postRef, {'commentCount': max(0, count - 1)});
        }
      });
    } catch (e) {
      debugPrint('[CommunityService] Error deleting comment $commentId: $e');
    }

    // Update local state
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
<<<<<<< HEAD
        decision: ModerationDecision.emptyContent,
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        violationType: ModerationViolationType.toxicity,
        reason: 'Reply cannot be empty.',
      );
    }

    if (content.length > 1000) {
      return const ModerationResult(
        isApproved: false,
<<<<<<< HEAD
        decision: ModerationDecision.lengthExceeded,
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
      debugPrint('[CommunityService] Error adding reply to Firestore, queueing offline: $e');
      await LocalStorageService.instance.queueSharedCommunitySync(
        PendingSyncItem(
          id: 'sync_reply_${replyRef.id}',
          uid: uid,
          collection: 'posts/$postId/comments/$commentId/replies',
          documentId: replyRef.id,
          action: 'create',
          payload: {
            'replyId': replyRef.id,
            'postId': postId,
            'commentId': commentId,
            'authorId': uid,
            'authorName': authorName,
            'avatarEmoji': avatar,
            'content': content,
            'createdAt': DateTime.now().toIso8601String(),
            'updatedAt': null,
            'isEdited': false,
          },
          createdAt: DateTime.now(),
        ),
      );
=======
      debugPrint('[CommunityService] Error adding reply to Firestore: $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
            .where((doc) => !_reportedTargetIds.contains(doc.id))
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
          .where((doc) => !_reportedTargetIds.contains(doc.id))
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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

<<<<<<< HEAD
    final modResult = _moderation.evaluate(content);
    if (!modResult.isApproved) {
      throw ArgumentError(modResult.reason ?? 'Content violates safety guidelines.');
    }

=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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

<<<<<<< HEAD
  /// Submits a user report for a post, comment, or reply into Firestore's secure `reports` collection.
  /// Prevents duplicate reports from the same user for the same content.
  Future<bool> reportContent({
    required String targetType, // 'post', 'comment', 'reply'
    required String targetId,
    required String postId,
    String? commentId,
    String? replyId,
    required String reason,
  }) async {
    await init();
    final uid = currentUserId;
    if (uid == null || uid.isEmpty) {
      throw StateError('User must be signed in to submit a report.');
    }

    final reportDocId = '${uid}_$targetId';
    final reportRef = _firestore.collection('reports').doc(reportDocId);

    try {
      final existing = await reportRef.get();
      if (existing.exists) {
        debugPrint('[CommunityService] Target $targetId already reported by $uid.');
        _reportedTargetIds.add(targetId);
        _filterReportedFromNotifier(targetId);
        return true;
      }

      await reportRef.set({
        'reportId': reportDocId,
        'reporterUid': uid,
        'targetType': targetType,
        'targetId': targetId,
        'postId': postId,
        'commentId': commentId,
        'replyId': replyId,
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'pending_review',
      });

      _reportedTargetIds.add(targetId);
      _filterReportedFromNotifier(targetId);
      return true;
    } catch (e) {
      debugPrint('[CommunityService] Error submitting report to Firestore: $e');
      _reportedTargetIds.add(targetId);
      _filterReportedFromNotifier(targetId);
      return false;
    }
  }

  void _filterReportedFromNotifier(String targetId) {
    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    currentList.removeWhere((p) => p.id == targetId);
    _postsNotifier.value = currentList;
  }

  /// Flags / reports a post (backwards-compatible wrapper calling `reportContent`)
=======
  /// Flags / reports a post violating community guidelines
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  Future<void> reportPost({
    required String postId,
    required String reason,
  }) async {
<<<<<<< HEAD
    await reportContent(
      targetType: 'post',
      targetId: postId,
      postId: postId,
      reason: reason,
    );
  }

  /// Pull-to-refresh: refreshes feed from Firestore and updates Hive cache
=======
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
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  Future<void> refresh() async {
    try {
      final snapshot = await _postsCollection
          .orderBy('createdAt', descending: true)
          .limit(100)
          .get();

      final uid = currentUserId;
<<<<<<< HEAD
      final List<CommunityPost> posts = await Future.wait(
        snapshot.docs.map((doc) async {
          bool isLikedByMe = false;
          if (uid != null && uid.isNotEmpty) {
            try {
              final likeDoc = await doc.reference.collection('likes').doc(uid).get();
              isLikedByMe = likeDoc.exists;
            } catch (_) {
              isLikedByMe = false;
            }
          }
          return CommunityPost.fromFirestore(doc, isLikedByMe: isLikedByMe);
        }),
      );

      final visiblePosts = posts
          .where((p) => !_reportedTargetIds.contains(p.id))
          .toList();

      _postsNotifier.value = visiblePosts;
      await _saveToLocal(visiblePosts);
=======
      final List<CommunityPost> posts = [];

      for (final doc in snapshot.docs) {
        bool isLikedByMe = false;
        if (uid != null && uid.isNotEmpty) {
          try {
            final likeDoc = await doc.reference.collection('likes').doc(uid).get();
            isLikedByMe = likeDoc.exists;
          } catch (_) {
            isLikedByMe = false;
          }
        }

        final post = CommunityPost.fromFirestore(doc, isLikedByMe: isLikedByMe);
        posts.add(post);
      }

      _postsNotifier.value = posts;
      await _saveToLocal(posts);
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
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
<<<<<<< HEAD
      await LocalStorageService.instance.saveSharedCommunityPosts(posts);
    } catch (e) {
      debugPrint('[CommunityService] Error saving to Hive shared box: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final listMaps = posts.map((p) => p.toMap()).toList();
      await prefs.setString(_storageKey, jsonEncode(listMaps));
    } catch (_) {}
=======
      final prefs = await SharedPreferences.getInstance();
      final listMaps = posts.map((p) => p.toMap()).toList();
      await prefs.setString(_storageKey, jsonEncode(listMaps));
    } catch (e) {
      debugPrint('[CommunityService] Error saving posts locally: $e');
    }
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  }

  Future<void> _loadFromLocal() async {
    try {
<<<<<<< HEAD
      final hivePosts = await LocalStorageService.instance.getSharedCommunityPosts();
      if (hivePosts.isNotEmpty) {
        _postsNotifier.value = hivePosts;
        return;
      }
    } catch (e) {
      debugPrint('[CommunityService] Error loading from Hive shared box: $e');
    }

    try {
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final posts = decoded
            .map((item) => CommunityPost.fromMap(Map<String, dynamic>.from(item as Map)))
            .toList();
        _postsNotifier.value = posts;
        return;
      }
<<<<<<< HEAD
    } catch (_) {}
=======
    } catch (e) {
      debugPrint('[CommunityService] Error loading posts locally: $e');
    }
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

    _postsNotifier.value = _defaultSeedPosts;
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
