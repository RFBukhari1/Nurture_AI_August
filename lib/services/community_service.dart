import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/community_post.dart';
import 'community_moderation_service.dart';

/// Service managing "The Village" peer-support community feed.
///
/// Designed to function completely offline / locally today,
/// with seamless plug-and-play readiness for Firebase Firestore tomorrow.
class CommunityService {
  CommunityService._internal();
  static final CommunityService instance = CommunityService._internal();

  static const String _storageKey = 'village_community_posts_v1';
  final CommunityModerationService _moderation = CommunityModerationService.instance;

  final ValueNotifier<List<CommunityPost>> _postsNotifier =
      ValueNotifier<List<CommunityPost>>([]);

  ValueListenable<List<CommunityPost>> get postsListenable => _postsNotifier;

  bool _isInitialized = false;

  // List of anonymous avatars and maternal aliases (ensuring zero PII per SRDS 4.2.3)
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

  /// Initialize and load posts from local storage (or seed defaults)
  Future<void> init() async {
    if (_isInitialized) return;
    await _loadFromLocal();
    _isInitialized = true;
  }

  /// Get current posts, optionally filtered by category
  List<CommunityPost> getPosts({String? category}) {
    final list = _postsNotifier.value.where((p) => !p.isReported).toList();
    if (category == null || category == 'All' || category.isEmpty) {
      return list;
    }
    return list.where((p) => p.categoryTag.toLowerCase().contains(category.toLowerCase())).toList();
  }

  /// Create a new anonymous post with automated content moderation
  Future<ModerationResult> createPost({
    required String text,
    required String categoryTag,
  }) async {
    await init();

    // 1. Run Automated String-Matching Content Moderation (SRDS 3.1.5 & 5.4.5)
    final moderationResult = _moderation.evaluate(text);
    if (!moderationResult.isApproved) {
      return moderationResult;
    }

    // 2. Generate random opaque anonymous identity (SRDS 4.2.3)
    final random = Random();
    final name = _anonymousNames[random.nextInt(_anonymousNames.length)];
    final avatar = _anonymousAvatars[random.nextInt(_anonymousAvatars.length)];

    final newPost = CommunityPost(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      authorName: name,
      avatarEmoji: avatar,
      categoryTag: categoryTag.startsWith('In ') ? categoryTag : 'In $categoryTag',
      text: text.trim(),
      createdAt: DateTime.now(),
      supportCount: 0,
      congratsCount: 0,
      sameCount: 0,
    );

    // 3. Prepend in reverse-chronological order
    final updated = [newPost, ..._postsNotifier.value];
    _postsNotifier.value = updated;
    await _saveToLocal(updated);

    return ModerationResult.approved;
  }

  /// Toggle supportive reactions (Support, Congrats, Same)
  Future<void> toggleReaction({
    required String postId,
    required String reactionType,
  }) async {
    await init();
    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    final index = currentList.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = currentList[index];
    if (reactionType == 'support') {
      post.isSupported = !post.isSupported;
      post.supportCount += post.isSupported ? 1 : -1;
    } else if (reactionType == 'congrats') {
      post.isCongratulated = !post.isCongratulated;
      post.congratsCount += post.isCongratulated ? 1 : -1;
    } else if (reactionType == 'same') {
      post.isSame = !post.isSame;
      post.sameCount += post.isSame ? 1 : -1;
    }

    _postsNotifier.value = currentList;
    await _saveToLocal(currentList);
  }

  /// Add a comment to an existing post
  Future<ModerationResult> addComment({
    required String postId,
    required String text,
  }) async {
    await init();

    // Moderation check on comments as well
    final moderationResult = _moderation.evaluate(text);
    if (!moderationResult.isApproved) {
      return moderationResult;
    }

    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    final index = currentList.indexWhere((p) => p.id == postId);
    if (index == -1) return ModerationResult.approved;

    final random = Random();
    final name = _anonymousNames[random.nextInt(_anonymousNames.length)];
    final avatar = _anonymousAvatars[random.nextInt(_anonymousAvatars.length)];

    final newComment = CommunityComment(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      authorName: name,
      avatarEmoji: avatar,
      text: text.trim(),
      createdAt: DateTime.now(),
    );

    currentList[index].comments.add(newComment);
    currentList[index].isCommentsExpanded = true;

    _postsNotifier.value = currentList;
    await _saveToLocal(currentList);

    return ModerationResult.approved;
  }

  /// Flag / report a post violating guidelines (SRDS 3.1.5)
  Future<void> reportPost({
    required String postId,
    required String reason,
  }) async {
    await init();
    final currentList = List<CommunityPost>.from(_postsNotifier.value);
    final index = currentList.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    // Mark as reported locally so it hides from user's feed
    currentList[index].isReported = true;
    _postsNotifier.value = currentList;
    await _saveToLocal(currentList);
  }

  /// Pull-to-refresh simulation / future Firestore synchronizer
  Future<void> refresh() async {
    await Future.delayed(const Duration(milliseconds: 600));
    await _loadFromLocal();
  }

  // --- Local Storage Serialization ---

  Future<void> _saveToLocal(List<CommunityPost> posts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listMaps = posts.map((p) => p.toMap()).toList();
      await prefs.setString(_storageKey, jsonEncode(listMaps));
    } catch (e) {
      debugPrint('[CommunityService] Error saving posts locally: $e');
    }
  }

  Future<void> _loadFromLocal() async {
    try {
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
    } catch (e) {
      debugPrint('[CommunityService] Error loading posts locally: $e');
    }

    // If no posts are saved, seed default welcome posts
    _postsNotifier.value = _defaultSeedPosts;
    await _saveToLocal(_defaultSeedPosts);
  }

  static final List<CommunityPost> _defaultSeedPosts = [
    CommunityPost(
      id: 'seed_1',
      authorName: 'Gentle Bloom',
      avatarEmoji: '🌈',
      categoryTag: 'In General',
      text: 'How have your priorities changed in the last few months since your little one arrived? Sending hugs to everyone here today!',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      supportCount: 8,
      congratsCount: 3,
      sameCount: 5,
      comments: [
        CommunityComment(
          id: 'c_seed_1',
          authorName: 'Mama Rose',
          avatarEmoji: '🌸',
          text: 'I started focusing so much more on resting whenever I can. Self-care is essential! ❤️',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ],
    ),
    CommunityPost(
      id: 'seed_2',
      authorName: 'Quiet Grace',
      avatarEmoji: '🌙',
      categoryTag: 'In Space to Vent',
      text: 'Baby has been clustering all night and sleep feels so far away. Just needed to write it out where people understand.',
      createdAt: DateTime.now().subtract(const Duration(hours: 7)),
      supportCount: 15,
      congratsCount: 0,
      sameCount: 12,
      comments: [
        CommunityComment(
          id: 'c_seed_2',
          authorName: 'Morning Meadow',
          avatarEmoji: '🕊️',
          text: 'You are doing wonderful, mama. Cluster feeding days are tough, but this phase passes. Keep hydrated!',
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        ),
      ],
    ),
    CommunityPost(
      id: 'seed_3',
      authorName: 'Blooming Daisy',
      avatarEmoji: '🌻',
      categoryTag: 'In Words of Affirmation',
      text: 'Remember today: You are the exact mother your baby needs. Be gentle with your body and your heart. 🌿✨',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      supportCount: 22,
      congratsCount: 9,
      sameCount: 4,
    ),
  ];
}
