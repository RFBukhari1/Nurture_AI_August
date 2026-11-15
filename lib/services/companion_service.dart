import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/companion_message.dart';
<<<<<<< HEAD
import 'local_storage_service.dart';
=======
>>>>>>> origin/main

/// Service managing persistent chat history for NurtureAI AI Companion.
/// Complies with Phase 7 requirements:
/// - Strictly isolated per authenticated user: `users/{uid}/chat_messages/{messageId}`
/// - Messages ordered chronologically by server timestamp
/// - Restores history per authenticated account; new accounts start empty
/// - Handles offline/unauthenticated scenarios without crashing
class CompanionService {
  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;

<<<<<<< HEAD
  CompanionService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _customAuth = auth,
      _customFirestore = firestore;
=======
  CompanionService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _customAuth = auth,
        _customFirestore = firestore;
>>>>>>> origin/main

  static final CompanionService instance = CompanionService();

  FirebaseAuth? get _auth {
    if (_customAuth != null) return _customAuth;
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore? get _firestore {
    if (_customFirestore != null) return _customFirestore;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  /// Current authenticated user ID or null
  String? get currentUserId {
    try {
      return _auth?.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  /// Subcollection reference: `users/{uid}/chat_messages`
  CollectionReference<Map<String, dynamic>>? _chatCollection(String uid) {
    return _firestore?.collection('users').doc(uid).collection('chat_messages');
  }

  /// Saves a user message to Cloud Firestore.
<<<<<<< HEAD
  Future<CompanionMessage> saveUserMessage(
    String text, {
    String? userId,
  }) async {
    return _saveMessage(text: text, role: 'user', isUser: true, userId: userId);
  }

  /// Saves an assistant response to Cloud Firestore.
  Future<CompanionMessage> saveAssistantMessage(
    String text, {
    String? userId,
  }) async {
=======
  Future<CompanionMessage> saveUserMessage(String text, {String? userId}) async {
    return _saveMessage(
      text: text,
      role: 'user',
      isUser: true,
      userId: userId,
    );
  }

  /// Saves an assistant response to Cloud Firestore.
  Future<CompanionMessage> saveAssistantMessage(String text, {String? userId}) async {
>>>>>>> origin/main
    return _saveMessage(
      text: text,
      role: 'assistant',
      isUser: false,
      userId: userId,
    );
  }

  /// Backward-compatible method matching original CompanionService API.
  Future<void> sendMessage(String text, bool isUser) async {
    if (isUser) {
      await saveUserMessage(text);
    } else {
      await saveAssistantMessage(text);
    }
  }

  /// Internal save implementation with server timestamp.
  Future<CompanionMessage> _saveMessage({
    required String text,
    required String role,
    required bool isUser,
    String? userId,
  }) async {
    final uid = userId ?? currentUserId;
    if (uid == null) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'Cannot persist message: User is not authenticated.',
      );
    }

    final collection = _chatCollection(uid);
    if (collection == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        message: 'Firestore is not initialized.',
      );
    }

    final docRef = collection.doc();
    final now = DateTime.now();

    final dataToSave = <String, dynamic>{
      'text': text,
      'role': role,
      'isUser': isUser,
      'status': 'sent',
      'createdAt': FieldValue.serverTimestamp(),
    };

<<<<<<< HEAD
    final message = CompanionMessage(
=======
    try {
      await docRef.set(dataToSave);
      debugPrint('[CompanionService] Saved $role message ${docRef.id} for user $uid');
    } catch (e) {
      debugPrint('[CompanionService] Failed to persist message: $e');
      rethrow;
    }

    return CompanionMessage(
>>>>>>> origin/main
      id: docRef.id,
      text: text,
      role: role,
      createdAt: now,
      status: 'sent',
    );
<<<<<<< HEAD

    // 1. Immediately cache in Hive local storage for offline rendering
    await LocalStorageService.instance.saveSingleChatMessage(uid, message);

    // 2. Persist to Cloud Firestore or queue for background sync
    try {
      await docRef.set(dataToSave);
      debugPrint(
        '[CompanionService] Saved $role message ${docRef.id} for user $uid',
      );
    } catch (e) {
      debugPrint(
        '[CompanionService] Failed to persist message to cloud, queuing for offline sync: $e',
      );
      await LocalStorageService.instance.queuePendingSync(
        PendingSyncItem(
          id: 'sync_chat_${docRef.id}',
          uid: uid,
          collection: 'chat_messages',
          documentId: docRef.id,
          action: 'create',
          payload: {
            'id': docRef.id,
            'text': text,
            'role': role,
            'isUser': isUser,
            'status': 'sent',
            'createdAt': now.toIso8601String(),
          },
          createdAt: now,
        ),
      );
    }

    return message;
  }

  /// Streams the authenticated user's chat messages in chronological order.
  /// Offline-First: emits Hive cached messages first and synchronizes with Firestore.
=======
  }

  /// Streams the authenticated user's chat messages in chronological order.
  /// If the user is unauthenticated or Firestore is unavailable, emits an empty list.
>>>>>>> origin/main
  Stream<List<CompanionMessage>> getMessagesStream({String? userId}) {
    final uid = userId ?? currentUserId;
    if (uid == null) {
      return Stream.value(<CompanionMessage>[]);
    }

    final collection = _chatCollection(uid);
    if (collection == null) {
<<<<<<< HEAD
      return Stream.fromFuture(
        LocalStorageService.instance.getCachedChatMessages(uid),
      );
=======
      return Stream.value(<CompanionMessage>[]);
>>>>>>> origin/main
    }

    return collection
        .orderBy('createdAt', descending: false)
        .snapshots()
<<<<<<< HEAD
        .asyncMap((snapshot) async {
          final cloudList = snapshot.docs
              .map((doc) => CompanionMessage.fromFirestore(doc))
              .toList();
          if (cloudList.isNotEmpty) {
            await LocalStorageService.instance.saveChatMessages(uid, cloudList);
          }
          return cloudList;
        })
        .handleError((error) async {
          debugPrint(
            '[CompanionService] Error in messages stream, reading from Hive cache: $error',
          );
          return await LocalStorageService.instance.getCachedChatMessages(uid);
        });
  }

  /// Fetches the recent conversation history for prompt context.
  /// Offline-First: reads Hive local storage if cloud is unavailable.
=======
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => CompanionMessage.fromFirestore(doc))
          .toList();
    }).handleError((error) {
      debugPrint('[CompanionService] Error in messages stream: $error');
      return <CompanionMessage>[];
    });
  }

  /// Fetches the recent conversation history for prompt context.
>>>>>>> origin/main
  Future<List<CompanionMessage>> getRecentMessages({
    int limit = 10,
    String? userId,
  }) async {
    final uid = userId ?? currentUserId;
    if (uid == null) return <CompanionMessage>[];

<<<<<<< HEAD
    final cached = await LocalStorageService.instance.getCachedChatMessages(
      uid,
    );

    final collection = _chatCollection(uid);
    if (collection == null) {
      return cached.length > limit
          ? cached.sublist(cached.length - limit)
          : cached;
    }
=======
    final collection = _chatCollection(uid);
    if (collection == null) return <CompanionMessage>[];
>>>>>>> origin/main

    try {
      final snapshot = await collection
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

<<<<<<< HEAD
      if (snapshot.docs.isNotEmpty) {
        final list = snapshot.docs
            .map((doc) => CompanionMessage.fromFirestore(doc))
            .toList();
        final reversed = list.reversed.toList();
        await LocalStorageService.instance.saveChatMessages(uid, reversed);
        return reversed;
      }
      return cached.length > limit
          ? cached.sublist(cached.length - limit)
          : cached;
    } catch (e) {
      debugPrint(
        '[CompanionService] Error fetching recent messages, using Hive cache: $e',
      );
      return cached.length > limit
          ? cached.sublist(cached.length - limit)
          : cached;
=======
      final list = snapshot.docs
          .map((doc) => CompanionMessage.fromFirestore(doc))
          .toList();

      // Reverse so it's in chronological order (oldest to newest)
      return list.reversed.toList();
    } catch (e) {
      debugPrint('[CompanionService] Error fetching recent messages: $e');
      return <CompanionMessage>[];
>>>>>>> origin/main
    }
  }

  /// Clears the chat history for the user (optional maintenance).
  Future<void> clearHistory({String? userId}) async {
    final uid = userId ?? currentUserId;
    if (uid == null) return;

    final collection = _chatCollection(uid);
    if (collection == null) return;

    final snapshot = await collection.get();
    final batch = _firestore?.batch();
    if (batch != null) {
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }
}
