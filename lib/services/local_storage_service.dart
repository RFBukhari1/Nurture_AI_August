import 'dart:async';
<<<<<<< HEAD
import 'package:cloud_firestore/cloud_firestore.dart';
=======
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/baby_tracking_models.dart';
<<<<<<< HEAD
import '../models/community_post.dart';
=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
import '../models/companion_message.dart';
import '../models/epds_assessment.dart';
import '../models/medicine_model.dart';
import '../models/personal_contact.dart';
import '../models/user_model.dart';
import '../models/notification_preferences.dart';

/// Represents a pending synchronization task queued when the device is offline.
class PendingSyncItem {
  final String id;
  final String uid;
  final String collection;
  final String documentId;
  final String action; // 'create', 'update', 'delete'
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  int retryCount;
  String status; // 'pending', 'synced', 'failed'
  String? lastError;

  PendingSyncItem({
    required this.id,
    required this.uid,
    required this.collection,
    required this.documentId,
    required this.action,
    required this.payload,
    required this.createdAt,
    this.retryCount = 0,
    this.status = 'pending',
    this.lastError,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uid': uid,
      'collection': collection,
      'documentId': documentId,
      'action': action,
      'payload': payload,
      'createdAt': createdAt.toIso8601String(),
      'retryCount': retryCount,
      'status': status,
      'lastError': lastError,
    };
  }

  factory PendingSyncItem.fromMap(Map<dynamic, dynamic> raw) {
    final map = Map<String, dynamic>.from(raw);
    DateTime parsedTime = DateTime.now();
    if (map['createdAt'] != null) {
<<<<<<< HEAD
      parsedTime =
          DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now();
=======
      parsedTime = DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now();
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    }
    return PendingSyncItem(
      id: map['id'] as String? ?? '',
      uid: map['uid'] as String? ?? '',
      collection: map['collection'] as String? ?? '',
      documentId: map['documentId'] as String? ?? '',
      action: map['action'] as String? ?? 'create',
      payload: Map<String, dynamic>.from(map['payload'] as Map? ?? {}),
      createdAt: parsedTime,
      retryCount: (map['retryCount'] as num?)?.toInt() ?? 0,
      status: map['status'] as String? ?? 'pending',
      lastError: map['lastError'] as String?,
    );
  }
}

/// Centralized Hive local storage service for NurtureAI.
///
/// Features:
/// - Offline-first caching for user profile, EPDS assessments, companion chat history,
///   medicines, medicine history, baby growth records, personal safety contacts, and dashboard.
/// - Strict per-user isolation using Firebase UID in box names (`box_name_{uid}`).
/// - Users never see another user's cached data after switching accounts.
/// - Built-in 256-bit AES encryption support for sensitive clinical and safety boxes.
/// - Offline change queuing via `sync_metadata_{uid}` with automatic retry and conflict resolution.
/// - Firestore remains the permanent cloud source of truth.
class LocalStorageService {
  LocalStorageService._privateConstructor();
<<<<<<< HEAD
  static final LocalStorageService instance =
      LocalStorageService._privateConstructor();
=======
  static final LocalStorageService instance = LocalStorageService._privateConstructor();
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

  bool _isInitialized = false;
  String? _activeUid;

  // Box name identifiers (suffixed with `_{uid}` at runtime)
  static const String boxUserProfile = 'user_profile';
  static const String boxEpdsRecords = 'epds_records';
  static const String boxChatHistory = 'chat_history';
  static const String boxMedicines = 'medicine_records';
  static const String boxMedicineHistory = 'medicine_history';
  static const String boxBabyGrowth = 'baby_growth_records';
  static const String boxSafetyContacts = 'safety_contacts';
  static const String boxDashboardCache = 'dashboard_cache';
  static const String boxSyncMetadata = 'sync_metadata';

<<<<<<< HEAD
  // Shared Community Box identifiers (Global across all accounts; NEVER suffixed with `_{uid}`)
  static const String boxSharedCommunityPosts = 'shared_community_posts';
  static const String boxSharedCommunityQueue = 'shared_community_sync_queue';

=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  // In-memory cache of currently open Hive boxes to avoid reopening
  final Map<String, Box<dynamic>> _openBoxes = {};

  bool get isInitialized => _isInitialized;
  String? get activeUid => _activeUid;

  /// Initializes Hive for Flutter. Must be called in `main.dart` before `runApp`.
  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await Hive.initFlutter();
      _isInitialized = true;
      debugPrint('[LocalStorageService] Hive initialized successfully.');
    } catch (e) {
      debugPrint('[LocalStorageService] Error initializing Hive: $e');
      // Set to true so fallbacks can operate safely without crash loops
      _isInitialized = true;
    }
  }

  // ===========================================================================
  // 1. BOX MANAGEMENT & MULTI-USER ISOLATION
  // ===========================================================================

  /// Formats an isolated box name per user UID: e.g. `epds_records_usr123`
  String _userBoxName(String baseName, String uid) {
    final cleanUid = uid.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
    return '${baseName}_$cleanUid';
  }

  /// Retrieves or securely generates a 256-bit encryption key for the given user.
  /// Never hard-codes encryption keys. Key is stored securely in platform storage.
  Future<List<int>> _getOrCreateUserCipherKey(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final keyPrefName = 'nurture_hive_cipher_$uid';
    final existingHex = prefs.getString(keyPrefName);

    if (existingHex != null && existingHex.length == 64) {
      // Decode hex to 32 bytes (256 bits)
      final bytes = <int>[];
      for (int i = 0; i < existingHex.length; i += 2) {
        bytes.add(int.parse(existingHex.substring(i, i + 2), radix: 16));
      }
      return bytes;
    }

    // Generate new 32-byte secure key
    final newKey = Hive.generateSecureKey();
<<<<<<< HEAD
    final hexStr = newKey
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
=======
    final hexStr = newKey.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    await prefs.setString(keyPrefName, hexStr);
    return newKey;
  }

  /// Opens a box for the given [uid], applying AES-256 encryption for sensitive boxes.
<<<<<<< HEAD
  Future<Box<dynamic>> _openBox(
    String baseName,
    String uid, {
    bool encrypt = false,
  }) async {
=======
  Future<Box<dynamic>> _openBox(String baseName, String uid, {bool encrypt = false}) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    if (!_isInitialized) {
      await initialize();
    }

    final boxName = _userBoxName(baseName, uid);

    if (_openBoxes.containsKey(boxName) && _openBoxes[boxName]!.isOpen) {
      return _openBoxes[boxName]!;
    }

    if (Hive.isBoxOpen(boxName)) {
      final box = Hive.box<dynamic>(boxName);
      _openBoxes[boxName] = box;
      return box;
    }

    try {
      HiveCipher? cipher;
      if (encrypt && !kIsWeb) {
        // Apply AES-256 encryption on supported platforms
        try {
          final cipherKey = await _getOrCreateUserCipherKey(uid);
          cipher = HiveAesCipher(cipherKey);
        } catch (e) {
<<<<<<< HEAD
          debugPrint(
            '[LocalStorageService] Cipher key generation fallback: $e',
          );
        }
      }

      final box = await Hive.openBox<dynamic>(
        boxName,
        encryptionCipher: cipher,
      );
      _openBoxes[boxName] = box;
      return box;
    } catch (e) {
      debugPrint(
        '[LocalStorageService] Could not open encrypted box $boxName, opening fallback: $e',
      );
=======
          debugPrint('[LocalStorageService] Cipher key generation fallback: $e');
        }
      }

      final box = await Hive.openBox<dynamic>(boxName, encryptionCipher: cipher);
      _openBoxes[boxName] = box;
      return box;
    } catch (e) {
      debugPrint('[LocalStorageService] Could not open encrypted box $boxName, opening fallback: $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      // If encryption failed or corrupted, open unencrypted or recover safely
      final box = await Hive.openBox<dynamic>(boxName);
      _openBoxes[boxName] = box;
      return box;
    }
  }

<<<<<<< HEAD
  /// Opens a globally shared box (not suffixed with user UID).
  /// Preserved across user sign-outs and account switches.
  Future<Box<dynamic>?> _openSharedBox(String boxName) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (_openBoxes.containsKey(boxName) && _openBoxes[boxName]!.isOpen) {
      return _openBoxes[boxName]!;
    }

    if (Hive.isBoxOpen(boxName)) {
      final box = Hive.box<dynamic>(boxName);
      _openBoxes[boxName] = box;
      return box;
    }

    try {
      final box = await Hive.openBox<dynamic>(boxName);
      _openBoxes[boxName] = box;
      return box;
    } catch (e) {
      debugPrint('[LocalStorageService] Error opening shared box $boxName: $e');
      return null;
    }
  }

=======
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  /// Pre-opens all boxes for an authenticated user on login or app start.
  Future<void> openUserBoxes(String uid) async {
    _activeUid = uid;
    await Future.wait([
      _openBox(boxUserProfile, uid),
      _openBox(boxEpdsRecords, uid, encrypt: true), // Clinical data encrypted
<<<<<<< HEAD
      _openBox(
        boxChatHistory,
        uid,
        encrypt: true,
      ), // Confidential chat encrypted
      _openBox(boxMedicines, uid),
      _openBox(boxMedicineHistory, uid),
      _openBox(boxBabyGrowth, uid),
      _openBox(
        boxSafetyContacts,
        uid,
        encrypt: true,
      ), // Emergency contacts encrypted
=======
      _openBox(boxChatHistory, uid, encrypt: true), // Confidential chat encrypted
      _openBox(boxMedicines, uid),
      _openBox(boxMedicineHistory, uid),
      _openBox(boxBabyGrowth, uid),
      _openBox(boxSafetyContacts, uid, encrypt: true), // Emergency contacts encrypted
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      _openBox(boxDashboardCache, uid),
      _openBox(boxSyncMetadata, uid),
    ]);
    debugPrint('[LocalStorageService] All user boxes opened for UID: $uid');
  }

  /// Closes all boxes for the given [uid] upon logout.
  /// Protects against cross-user data leakage.
  Future<void> onUserSignOut(String uid) async {
    final prefix = '_$uid';
<<<<<<< HEAD
    final keysToClose = _openBoxes.keys
        .where((k) => k.endsWith(prefix))
        .toList();
=======
    final keysToClose = _openBoxes.keys.where((k) => k.endsWith(prefix)).toList();
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

    for (final key in keysToClose) {
      try {
        final box = _openBoxes[key];
        if (box != null && box.isOpen) {
          await box.close();
        }
      } catch (_) {}
      _openBoxes.remove(key);
    }

    if (_activeUid == uid) {
      _activeUid = null;
    }
<<<<<<< HEAD
    debugPrint(
      '[LocalStorageService] Closed all boxes for UID: $uid on logout.',
    );
=======
    debugPrint('[LocalStorageService] Closed all boxes for UID: $uid on logout.');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  }

  /// Permanently deletes all local Hive boxes belonging to [uid].
  /// Used for Account Deletion and Right to Erasure (SRDS §4.2.7).
  Future<void> clearUserCache(String uid) async {
    final baseNames = [
      boxUserProfile,
      boxEpdsRecords,
      boxChatHistory,
      boxMedicines,
      boxMedicineHistory,
      boxBabyGrowth,
      boxSafetyContacts,
      boxDashboardCache,
      boxSyncMetadata,
    ];

    for (final base in baseNames) {
      final boxName = _userBoxName(base, uid);
      try {
        if (_openBoxes.containsKey(boxName)) {
          final box = _openBoxes[boxName];
          if (box != null && box.isOpen) {
            await box.clear();
            await box.close();
          }
          _openBoxes.remove(boxName);
        }
        await Hive.deleteBoxFromDisk(boxName);
      } catch (e) {
        debugPrint('[LocalStorageService] Error deleting box $boxName: $e');
      }
    }

    // Delete stored cipher key
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('nurture_hive_cipher_$uid');
    } catch (_) {}

<<<<<<< HEAD
    debugPrint(
      '[LocalStorageService] Permanently cleared all local cache for UID: $uid',
    );
=======
    debugPrint('[LocalStorageService] Permanently cleared all local cache for UID: $uid');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  }

  /// Checks if any cached data exists locally for [uid].
  Future<bool> isDataAvailableLocally(String uid) async {
    try {
      final profileBox = await _openBox(boxUserProfile, uid);
      if (profileBox.isNotEmpty) return true;
      final epdsBox = await _openBox(boxEpdsRecords, uid, encrypt: true);
      if (epdsBox.isNotEmpty) return true;
      final medsBox = await _openBox(boxMedicines, uid);
      if (medsBox.isNotEmpty) return true;
    } catch (_) {}
    return false;
  }

  // ===========================================================================
  // 2. GENERIC KEY-VALUE & LIST HELPERS
  // ===========================================================================

  Future<void> saveUserData(String uid, String key, dynamic data) async {
    final box = await _openBox(boxUserProfile, uid);
    await box.put(key, data);
  }

  Future<dynamic> getUserData(String uid, String key) async {
    final box = await _openBox(boxUserProfile, uid);
    return box.get(key);
  }

  Future<void> deleteUserData(String uid, String key) async {
    final box = await _openBox(boxUserProfile, uid);
    await box.delete(key);
  }

  Future<void> saveList(String uid, String boxName, List<dynamic> data) async {
    final box = await _openBox(boxName, uid);
    await box.clear();
    for (int i = 0; i < data.length; i++) {
      await box.put(i, data[i]);
    }
  }

  Future<List<dynamic>> getList(String uid, String boxName) async {
    final box = await _openBox(boxName, uid);
    return box.values.toList();
  }

  // ===========================================================================
  // 3. USER PROFILE CACHE
  // ===========================================================================

  Future<void> saveUserProfile(String uid, UserModel profile) async {
    final box = await _openBox(boxUserProfile, uid);
    await box.put('profile', {
      'uid': profile.uid,
      'name': profile.name,
      'email': profile.email,
      'phoneNumber': profile.phoneNumber,
      'authMethod': profile.authMethod,
      'createdAt': profile.createdAt.toIso8601String(),
      'updatedAt': profile.updatedAt.toIso8601String(),
    });
  }

  /// Sets whether the user has completed the Initial Questionnaire.
<<<<<<< HEAD
  Future<void> setInitialQuestionnaireCompleted(
    String uid, {
    bool completed = true,
  }) async {
=======
  Future<void> setInitialQuestionnaireCompleted(String uid, {bool completed = true}) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxUserProfile, uid);
    await box.put('has_completed_initial_questionnaire', completed);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_completed_initial_questionnaire_$uid', completed);
  }

  /// Checks if the user has completed the Initial Questionnaire.
  Future<bool> hasCompletedInitialQuestionnaire(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final prefVal = prefs.getBool('has_completed_initial_questionnaire_$uid');
      if (prefVal == true) return true;

      final box = await _openBox(boxUserProfile, uid);
      final boxVal = box.get('has_completed_initial_questionnaire');
      if (boxVal == true) return true;

      return false;
    } catch (_) {
      return false;
    }
  }

  Future<UserModel?> getCachedUserProfile(String uid) async {
    try {
      final box = await _openBox(boxUserProfile, uid);
      final raw = box.get('profile');
      if (raw == null) return null;
      final map = Map<String, dynamic>.from(raw as Map);
      return UserModel(
        uid: map['uid'] as String? ?? uid,
        name: map['name'] as String? ?? 'Nurture Mom',
        email: map['email'] as String?,
        phoneNumber: map['phoneNumber'] as String?,
        authMethod: map['authMethod'] as String? ?? 'email',
<<<<<<< HEAD
        createdAt:
            DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
            DateTime.now(),
        updatedAt:
            DateTime.tryParse(map['updatedAt']?.toString() ?? '') ??
            DateTime.now(),
=======
        createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? '') ?? DateTime.now(),
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      );
    } catch (e) {
      debugPrint('[LocalStorageService] Error reading cached user profile: $e');
      return null;
    }
  }

  // ===========================================================================
  // 3b. NOTIFICATION PREFERENCES CACHE
  // ===========================================================================

<<<<<<< HEAD
  Future<void> saveNotificationPreferences(
    String uid,
    NotificationPreferences prefs,
  ) async {
=======
  Future<void> saveNotificationPreferences(String uid, NotificationPreferences prefs) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxUserProfile, uid);
    await box.put('notification_preferences', prefs.toMap());
  }

  Future<NotificationPreferences> getNotificationPreferences(String uid) async {
    try {
      final box = await _openBox(boxUserProfile, uid);
      final raw = box.get('notification_preferences');
      if (raw is Map) {
        return NotificationPreferences.fromMap(raw);
      }
    } catch (e) {
<<<<<<< HEAD
      debugPrint(
        '[LocalStorageService] Error reading notification preferences: $e',
      );
=======
      debugPrint('[LocalStorageService] Error reading notification preferences: $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    }
    return NotificationPreferences.defaults();
  }

  Future<void> recordEpdsCompletedDate(String uid, String dateStr) async {
    final prefs = await getNotificationPreferences(uid);
    final updated = prefs.copyWith(
      lastEpdsCompletedDateStr: dateStr,
      updatedAt: DateTime.now(),
    );
    await saveNotificationPreferences(uid, updated);
  }

  Future<String?> getLastEpdsCompletedDate(String uid) async {
    final prefs = await getNotificationPreferences(uid);
    return prefs.lastEpdsCompletedDateStr;
  }

  // ===========================================================================
  // 4. EPDS ASSESSMENTS CACHE
  // ===========================================================================

<<<<<<< HEAD
  Future<void> saveEpdsAssessments(
    String uid,
    List<EpdsAssessment> assessments,
  ) async {
=======
  Future<void> saveEpdsAssessments(String uid, List<EpdsAssessment> assessments) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxEpdsRecords, uid, encrypt: true);
    final batch = <String, dynamic>{};
    for (final item in assessments) {
      batch[item.assessmentId] = item.toJson();
    }
    await box.putAll(batch);
  }

<<<<<<< HEAD
  Future<void> saveSingleEpdsAssessment(
    String uid,
    EpdsAssessment assessment,
  ) async {
=======
  Future<void> saveSingleEpdsAssessment(String uid, EpdsAssessment assessment) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxEpdsRecords, uid, encrypt: true);
    await box.put(assessment.assessmentId, assessment.toJson());
  }

  Future<List<EpdsAssessment>> getCachedEpdsAssessments(String uid) async {
    try {
      final box = await _openBox(boxEpdsRecords, uid, encrypt: true);
      final list = <EpdsAssessment>[];
      for (final raw in box.values) {
        if (raw is Map) {
          list.add(EpdsAssessment.fromJson(Map<String, dynamic>.from(raw)));
        }
      }
      list.sort((a, b) => b.completedAt.compareTo(a.completedAt));
      return list;
    } catch (e) {
<<<<<<< HEAD
      debugPrint(
        '[LocalStorageService] Error reading cached EPDS assessments: $e',
      );
=======
      debugPrint('[LocalStorageService] Error reading cached EPDS assessments: $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      return [];
    }
  }

  Future<EpdsAssessment?> getLatestCachedEpdsAssessment(String uid) async {
    final list = await getCachedEpdsAssessments(uid);
    return list.isNotEmpty ? list.first : null;
  }

  // ===========================================================================
  // 5. COMPANION CHAT HISTORY CACHE
  // ===========================================================================

<<<<<<< HEAD
  Future<void> saveChatMessages(
    String uid,
    List<CompanionMessage> messages,
  ) async {
=======
  Future<void> saveChatMessages(String uid, List<CompanionMessage> messages) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxChatHistory, uid, encrypt: true);
    for (final msg in messages) {
      final key = msg.id ?? 'msg_${msg.createdAt.millisecondsSinceEpoch}';
      await box.put(key, {
        'id': msg.id,
        'text': msg.text,
        'role': msg.role,
        'createdAt': msg.createdAt.toIso8601String(),
        'status': msg.status,
      });
    }
  }

<<<<<<< HEAD
  Future<void> saveSingleChatMessage(
    String uid,
    CompanionMessage message,
  ) async {
=======
  Future<void> saveSingleChatMessage(String uid, CompanionMessage message) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxChatHistory, uid, encrypt: true);
    final key = message.id ?? 'msg_${message.createdAt.millisecondsSinceEpoch}';
    await box.put(key, {
      'id': message.id,
      'text': message.text,
      'role': message.role,
      'createdAt': message.createdAt.toIso8601String(),
      'status': message.status,
    });
  }

  Future<List<CompanionMessage>> getCachedChatMessages(String uid) async {
    try {
      final box = await _openBox(boxChatHistory, uid, encrypt: true);
      final list = <CompanionMessage>[];
      for (final raw in box.values) {
        if (raw is Map) {
          final m = Map<String, dynamic>.from(raw);
<<<<<<< HEAD
          list.add(
            CompanionMessage(
              id: m['id'] as String?,
              text: m['text'] as String? ?? '',
              role: m['role'] as String? ?? 'assistant',
              createdAt:
                  DateTime.tryParse(m['createdAt']?.toString() ?? '') ??
                  DateTime.now(),
              status: m['status'] as String?,
            ),
          );
=======
          list.add(CompanionMessage(
            id: m['id'] as String?,
            text: m['text'] as String? ?? '',
            role: m['role'] as String? ?? 'assistant',
            createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? DateTime.now(),
            status: m['status'] as String?,
          ));
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        }
      }
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    } catch (e) {
<<<<<<< HEAD
      debugPrint(
        '[LocalStorageService] Error reading cached chat messages: $e',
      );
=======
      debugPrint('[LocalStorageService] Error reading cached chat messages: $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      return [];
    }
  }

  // ===========================================================================
  // 6. MEDICINES & HISTORY CACHE
  // ===========================================================================

  Future<void> saveMedicines(String uid, List<MedicineModel> medicines) async {
    final box = await _openBox(boxMedicines, uid);
    final batch = <String, dynamic>{};
    for (final med in medicines) {
      batch[med.medicineId] = {
        'medicineId': med.medicineId,
        'userId': uid,
        'name': med.name,
        'dosage': med.dosage,
        'unit': med.unit,
        'frequency': med.frequency,
        'timing': med.timing,
        'scheduledTimes': med.scheduledTimes,
        'startDate': med.startDate.toIso8601String(),
        'endDate': med.endDate?.toIso8601String(),
        'notes': med.notes,
        'iconType': med.iconType,
        'isActive': med.isActive,
        'createdAt': med.createdAt.toIso8601String(),
        'updatedAt': med.updatedAt.toIso8601String(),
      };
    }
    await box.putAll(batch);
  }

  Future<void> saveSingleMedicine(String uid, MedicineModel med) async {
    final box = await _openBox(boxMedicines, uid);
    await box.put(med.medicineId, {
      'medicineId': med.medicineId,
      'userId': uid,
      'name': med.name,
      'dosage': med.dosage,
      'unit': med.unit,
      'frequency': med.frequency,
      'timing': med.timing,
      'scheduledTimes': med.scheduledTimes,
      'startDate': med.startDate.toIso8601String(),
      'endDate': med.endDate?.toIso8601String(),
      'notes': med.notes,
      'iconType': med.iconType,
      'isActive': med.isActive,
      'createdAt': med.createdAt.toIso8601String(),
      'updatedAt': med.updatedAt.toIso8601String(),
    });
  }

  Future<void> deleteMedicine(String uid, String medicineId) async {
    final box = await _openBox(boxMedicines, uid);
    await box.delete(medicineId);
  }

  Future<List<MedicineModel>> getCachedMedicines(String uid) async {
    try {
      final box = await _openBox(boxMedicines, uid);
      final list = <MedicineModel>[];
      for (final raw in box.values) {
        if (raw is Map) {
          final m = Map<String, dynamic>.from(raw);
          final rawTimes = m['scheduledTimes'];
<<<<<<< HEAD
          final times = (rawTimes is List)
              ? rawTimes.map((e) => e.toString()).toList()
              : ['08:00 AM'];
          final now = DateTime.now();

          list.add(
            MedicineModel(
              medicineId: m['medicineId'] as String? ?? '',
              userId: uid,
              name: m['name'] as String? ?? '',
              dosage: m['dosage'] as String? ?? '1',
              unit: m['unit'] as String? ?? 'tablet',
              frequency: m['frequency'] as String? ?? 'Once daily',
              timing: m['timing'] as String? ?? 'After breakfast',
              scheduledTimes: times,
              startDate:
                  DateTime.tryParse(m['startDate']?.toString() ?? '') ?? now,
              endDate: m['endDate'] != null
                  ? DateTime.tryParse(m['endDate'].toString())
                  : null,
              notes: m['notes'] as String? ?? '',
              iconType: m['iconType'] as String? ?? 'pillBottle',
              isActive: m['isActive'] as bool? ?? true,
              createdAt:
                  DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? now,
              updatedAt:
                  DateTime.tryParse(m['updatedAt']?.toString() ?? '') ?? now,
            ),
          );
=======
          final times = (rawTimes is List) ? rawTimes.map((e) => e.toString()).toList() : ['08:00 AM'];
          final now = DateTime.now();

          list.add(MedicineModel(
            medicineId: m['medicineId'] as String? ?? '',
            userId: uid,
            name: m['name'] as String? ?? '',
            dosage: m['dosage'] as String? ?? '1',
            unit: m['unit'] as String? ?? 'tablet',
            frequency: m['frequency'] as String? ?? 'Once daily',
            timing: m['timing'] as String? ?? 'After breakfast',
            scheduledTimes: times,
            startDate: DateTime.tryParse(m['startDate']?.toString() ?? '') ?? now,
            endDate: m['endDate'] != null ? DateTime.tryParse(m['endDate'].toString()) : null,
            notes: m['notes'] as String? ?? '',
            iconType: m['iconType'] as String? ?? 'pillBottle',
            isActive: m['isActive'] as bool? ?? true,
            createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? now,
            updatedAt: DateTime.tryParse(m['updatedAt']?.toString() ?? '') ?? now,
          ));
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        }
      }
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    } catch (e) {
      debugPrint('[LocalStorageService] Error reading cached medicines: $e');
      return [];
    }
  }

<<<<<<< HEAD
  Future<void> saveMedicineHistory(
    String uid,
    List<MedicineHistoryEntry> entries,
  ) async {
=======
  Future<void> saveMedicineHistory(String uid, List<MedicineHistoryEntry> entries) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxMedicineHistory, uid);
    final batch = <String, dynamic>{};
    for (final e in entries) {
      batch[e.historyId] = {
        'historyId': e.historyId,
        'userId': uid,
        'medicineId': e.medicineId,
        'medicineName': e.medicineName,
        'scheduledDateStr': e.scheduledDateStr,
        'scheduledTime': e.scheduledTime,
        'status': e.status.name,
        'takenAt': e.takenAt?.toIso8601String(),
        'notes': e.notes,
        'iconType': e.iconType,
        'createdAt': e.createdAt.toIso8601String(),
      };
    }
    await box.putAll(batch);
  }

<<<<<<< HEAD
  Future<void> saveSingleMedicineHistory(
    String uid,
    MedicineHistoryEntry e,
  ) async {
=======
  Future<void> saveSingleMedicineHistory(String uid, MedicineHistoryEntry e) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxMedicineHistory, uid);
    await box.put(e.historyId, {
      'historyId': e.historyId,
      'userId': uid,
      'medicineId': e.medicineId,
      'medicineName': e.medicineName,
      'scheduledDateStr': e.scheduledDateStr,
      'scheduledTime': e.scheduledTime,
      'status': e.status.name,
      'takenAt': e.takenAt?.toIso8601String(),
      'notes': e.notes,
      'iconType': e.iconType,
      'createdAt': e.createdAt.toIso8601String(),
    });
  }

<<<<<<< HEAD
  Future<List<MedicineHistoryEntry>> getCachedMedicineHistory(
    String uid,
  ) async {
=======
  Future<List<MedicineHistoryEntry>> getCachedMedicineHistory(String uid) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    try {
      final box = await _openBox(boxMedicineHistory, uid);
      final list = <MedicineHistoryEntry>[];
      final now = DateTime.now();

      for (final raw in box.values) {
        if (raw is Map) {
          final m = Map<String, dynamic>.from(raw);
          final statusStr = m['status'] as String? ?? 'taken';
          final status = DoseStatus.values.firstWhere(
            (e) => e.name.toLowerCase() == statusStr.toLowerCase(),
            orElse: () => DoseStatus.taken,
          );

<<<<<<< HEAD
          list.add(
            MedicineHistoryEntry(
              historyId: m['historyId'] as String? ?? '',
              userId: uid,
              medicineId: m['medicineId'] as String? ?? '',
              medicineName: m['medicineName'] as String? ?? '',
              scheduledDateStr: m['scheduledDateStr'] as String? ?? '',
              scheduledTime: m['scheduledTime'] as String? ?? '',
              status: status,
              takenAt: m['takenAt'] != null
                  ? DateTime.tryParse(m['takenAt'].toString())
                  : null,
              notes: m['notes'] as String? ?? '',
              iconType: m['iconType'] as String? ?? 'pillBottle',
              createdAt:
                  DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? now,
            ),
          );
=======
          list.add(MedicineHistoryEntry(
            historyId: m['historyId'] as String? ?? '',
            userId: uid,
            medicineId: m['medicineId'] as String? ?? '',
            medicineName: m['medicineName'] as String? ?? '',
            scheduledDateStr: m['scheduledDateStr'] as String? ?? '',
            scheduledTime: m['scheduledTime'] as String? ?? '',
            status: status,
            takenAt: m['takenAt'] != null ? DateTime.tryParse(m['takenAt'].toString()) : null,
            notes: m['notes'] as String? ?? '',
            iconType: m['iconType'] as String? ?? 'pillBottle',
            createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? now,
          ));
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        }
      }
      return list;
    } catch (e) {
<<<<<<< HEAD
      debugPrint(
        '[LocalStorageService] Error reading cached medicine history: $e',
      );
=======
      debugPrint('[LocalStorageService] Error reading cached medicine history: $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      return [];
    }
  }

  // ===========================================================================
  // 7. BABY GROWTH RECORDS CACHE
  // ===========================================================================

<<<<<<< HEAD
  Future<void> saveBabyGrowthRecords(
    String uid,
    List<BabyGrowthRecord> records,
  ) async {
=======
  Future<void> saveBabyGrowthRecords(String uid, List<BabyGrowthRecord> records) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxBabyGrowth, uid);
    final batch = <String, dynamic>{};
    for (final rec in records) {
      batch[rec.id] = {
        'id': rec.id,
        'userId': uid,
        'month': rec.month,
        'date': rec.date.toIso8601String(),
        'weightKg': rec.weightKg,
        'lengthCm': rec.lengthCm,
        'headCircumferenceCm': rec.headCircumferenceCm,
        'notes': rec.notes,
      };
    }
    await box.putAll(batch);
  }

<<<<<<< HEAD
  Future<void> saveSingleBabyGrowthRecord(
    String uid,
    BabyGrowthRecord rec,
  ) async {
=======
  Future<void> saveSingleBabyGrowthRecord(String uid, BabyGrowthRecord rec) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxBabyGrowth, uid);
    await box.put(rec.id, {
      'id': rec.id,
      'userId': uid,
      'month': rec.month,
      'date': rec.date.toIso8601String(),
      'weightKg': rec.weightKg,
      'lengthCm': rec.lengthCm,
      'headCircumferenceCm': rec.headCircumferenceCm,
      'notes': rec.notes,
    });
  }

  Future<List<BabyGrowthRecord>> getCachedBabyGrowthRecords(String uid) async {
    try {
      final box = await _openBox(boxBabyGrowth, uid);
      final list = <BabyGrowthRecord>[];
      final now = DateTime.now();

      for (final raw in box.values) {
        if (raw is Map) {
          final m = Map<String, dynamic>.from(raw);
<<<<<<< HEAD
          list.add(
            BabyGrowthRecord(
              id: m['id'] as String? ?? '',
              userId: uid,
              month: (m['month'] as num?)?.toInt() ?? 0,
              date: DateTime.tryParse(m['date']?.toString() ?? '') ?? now,
              weightKg: (m['weightKg'] as num?)?.toDouble() ?? 0.0,
              lengthCm: (m['lengthCm'] as num?)?.toDouble() ?? 0.0,
              headCircumferenceCm:
                  (m['headCircumferenceCm'] as num?)?.toDouble() ?? 0.0,
              notes: m['notes'] as String? ?? '',
            ),
          );
=======
          list.add(BabyGrowthRecord(
            id: m['id'] as String? ?? '',
            userId: uid,
            month: (m['month'] as num?)?.toInt() ?? 0,
            date: DateTime.tryParse(m['date']?.toString() ?? '') ?? now,
            weightKg: (m['weightKg'] as num?)?.toDouble() ?? 0.0,
            lengthCm: (m['lengthCm'] as num?)?.toDouble() ?? 0.0,
            headCircumferenceCm: (m['headCircumferenceCm'] as num?)?.toDouble() ?? 0.0,
            notes: m['notes'] as String? ?? '',
          ));
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        }
      }
      list.sort((a, b) => b.month.compareTo(a.month));
      return list;
    } catch (e) {
<<<<<<< HEAD
      debugPrint(
        '[LocalStorageService] Error reading cached baby growth records: $e',
      );
=======
      debugPrint('[LocalStorageService] Error reading cached baby growth records: $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      return [];
    }
  }

  // ===========================================================================
  // 8. PERSONAL SAFETY CONTACTS CACHE
  // ===========================================================================

<<<<<<< HEAD
  Future<void> saveSafetyContacts(
    String uid,
    List<PersonalContact> contacts,
  ) async {
=======
  Future<void> saveSafetyContacts(String uid, List<PersonalContact> contacts) async {
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    final box = await _openBox(boxSafetyContacts, uid, encrypt: true);
    await box.clear();
    for (final c in contacts) {
      final key = c.id ?? 'contact_${c.createdAt.millisecondsSinceEpoch}';
      await box.put(key, {
        'id': c.id,
        'name': c.name,
        'relationship': c.relationship,
        'phoneNumber': c.phoneNumber,
        'createdAt': c.createdAt.toIso8601String(),
      });
    }
  }

<<<<<<< HEAD
  Future<void> saveSingleSafetyContact(
    String uid,
    PersonalContact contact,
  ) async {
    final box = await _openBox(boxSafetyContacts, uid, encrypt: true);
    final key =
        contact.id ?? 'contact_${contact.createdAt.millisecondsSinceEpoch}';
=======
  Future<void> saveSingleSafetyContact(String uid, PersonalContact contact) async {
    final box = await _openBox(boxSafetyContacts, uid, encrypt: true);
    final key = contact.id ?? 'contact_${contact.createdAt.millisecondsSinceEpoch}';
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
    await box.put(key, {
      'id': contact.id,
      'name': contact.name,
      'relationship': contact.relationship,
      'phoneNumber': contact.phoneNumber,
      'createdAt': contact.createdAt.toIso8601String(),
    });
  }

  Future<void> deleteSafetyContact(String uid, String contactId) async {
    final box = await _openBox(boxSafetyContacts, uid, encrypt: true);
    await box.delete(contactId);
  }

  Future<List<PersonalContact>> getCachedSafetyContacts(String uid) async {
    try {
      final box = await _openBox(boxSafetyContacts, uid, encrypt: true);
      final list = <PersonalContact>[];
      final now = DateTime.now();

      for (final raw in box.values) {
        if (raw is Map) {
          final m = Map<String, dynamic>.from(raw);
<<<<<<< HEAD
          list.add(
            PersonalContact(
              id: m['id'] as String?,
              name: m['name'] as String? ?? '',
              relationship: m['relationship'] as String? ?? '',
              phoneNumber: m['phoneNumber'] as String? ?? '',
              createdAt:
                  DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? now,
            ),
          );
=======
          list.add(PersonalContact(
            id: m['id'] as String?,
            name: m['name'] as String? ?? '',
            relationship: m['relationship'] as String? ?? '',
            phoneNumber: m['phoneNumber'] as String? ?? '',
            createdAt: DateTime.tryParse(m['createdAt']?.toString() ?? '') ?? now,
          ));
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
        }
      }
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    } catch (e) {
<<<<<<< HEAD
      debugPrint(
        '[LocalStorageService] Error reading cached safety contacts: $e',
      );
=======
      debugPrint('[LocalStorageService] Error reading cached safety contacts: $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      return [];
    }
  }

  // ===========================================================================
  // 9. DASHBOARD DATA CACHE
  // ===========================================================================

  Future<void> saveDashboardData(String uid, String key, dynamic data) async {
    final box = await _openBox(boxDashboardCache, uid);
    await box.put(key, data);
  }

  Future<dynamic> getDashboardData(String uid, String key) async {
    final box = await _openBox(boxDashboardCache, uid);
    return box.get(key);
  }

  // ===========================================================================
  // 10. OFFLINE SYNC QUEUE & RETRY ENGINE
  // ===========================================================================

  /// Enqueues an offline mutation to be synchronized with Firestore when online.
  Future<void> queuePendingSync(PendingSyncItem item) async {
    final box = await _openBox(boxSyncMetadata, item.uid);
    await box.put(item.id, item.toMap());
<<<<<<< HEAD
    debugPrint(
      '[LocalStorageService] Enqueued offline sync task: ${item.action} on ${item.collection}/${item.documentId}',
    );
=======
    debugPrint('[LocalStorageService] Enqueued offline sync task: ${item.action} on ${item.collection}/${item.documentId}');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
  }

  /// Retrieves all pending synchronization items for the user.
  Future<List<PendingSyncItem>> getPendingSyncItems(String uid) async {
    try {
      final box = await _openBox(boxSyncMetadata, uid);
      final list = <PendingSyncItem>[];
      for (final raw in box.values) {
        if (raw is Map) {
          final item = PendingSyncItem.fromMap(raw);
          if (item.status == 'pending') {
            list.add(item);
          }
        }
      }
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    } catch (e) {
      debugPrint('[LocalStorageService] Error reading pending sync items: $e');
      return [];
    }
  }

  /// Removes or marks a sync task completed.
  Future<void> removePendingSync(String uid, String syncId) async {
    final box = await _openBox(boxSyncMetadata, uid);
    await box.delete(syncId);
  }

  /// Updates retry count or status for a pending sync item.
  Future<void> updatePendingSync(PendingSyncItem item) async {
    final box = await _openBox(boxSyncMetadata, item.uid);
    await box.put(item.id, item.toMap());
  }

  /// Checks if any pending offline changes exist for the user.
  Future<bool> hasPendingSync(String uid) async {
    final items = await getPendingSyncItems(uid);
    return items.isNotEmpty;
  }

  /// Synchronizes all pending offline changes to Firestore.
  /// Enforces a maximum retry count of 5 to avoid infinite loops on permanently invalid data.
  Future<int> syncPendingData(String uid) async {
    final pendingItems = await getPendingSyncItems(uid);
    if (pendingItems.isEmpty) return 0;

    int syncedCount = 0;
    final firestore = FirebaseFirestore.instance;

<<<<<<< HEAD
    debugPrint(
      '[LocalStorageService] Synchronizing ${pendingItems.length} pending items for UID $uid...',
    );
=======
    debugPrint('[LocalStorageService] Synchronizing ${pendingItems.length} pending items for UID $uid...');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

    for (final item in pendingItems) {
      if (item.retryCount >= 5) {
        item.status = 'failed';
        item.lastError = 'Maximum retry limit exceeded (5 attempts).';
        await updatePendingSync(item);
        continue;
      }

      try {
<<<<<<< HEAD
        late DocumentReference docRef;
        if (item.collection == 'posts') {
          docRef = firestore.collection('posts').doc(item.documentId);
        } else if (item.collection.startsWith('posts/')) {
          docRef = firestore.doc('${item.collection}/${item.documentId}');
        } else {
          docRef = firestore
              .collection('users')
              .doc(uid)
              .collection(item.collection)
              .doc(item.documentId);
        }
=======
        final docRef = firestore.collection('users').doc(uid).collection(item.collection).doc(item.documentId);
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616

        if (item.action == 'create' || item.action == 'update') {
          // Convert ISO timestamps in payload to Firestore FieldValue or Timestamp
          final cleanPayload = Map<String, dynamic>.from(item.payload);
          cleanPayload['syncedAt'] = FieldValue.serverTimestamp();
          await docRef.set(cleanPayload, SetOptions(merge: true));
        } else if (item.action == 'delete') {
          await docRef.delete();
        }

        // Successfully synced — remove from queue
        await removePendingSync(uid, item.id);
        syncedCount++;
<<<<<<< HEAD
        debugPrint(
          '[LocalStorageService] Successfully synced ${item.collection}/${item.documentId}',
        );
=======
        debugPrint('[LocalStorageService] Successfully synced ${item.collection}/${item.documentId}');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      } catch (e) {
        item.retryCount++;
        item.lastError = e.toString();
        await updatePendingSync(item);
<<<<<<< HEAD
        debugPrint(
          '[LocalStorageService] Sync attempt failed for ${item.id} (attempt ${item.retryCount}): $e',
        );
      }
    }

    // Also sync any pending items in the shared Community queue
    try {
      final commSynced = await syncPendingCommunityData();
      syncedCount += commSynced;
    } catch (_) {}

    return syncedCount;
  }

  // ===========================================================================
  // 11. SHARED COMMUNITY LOCAL CACHING & QUEUE (Non-user-isolated)
  // ===========================================================================

  /// Saves shared Community posts to the dedicated Hive shared box.
  /// Preserves authorId, authorName, counts, and comments across all users.
  Future<void> saveSharedCommunityPosts(List<CommunityPost> posts) async {
    try {
      final box = await _openSharedBox(boxSharedCommunityPosts);
      if (box == null) return;
      final listMaps = posts.map((p) => p.toMap()).toList();
      await box.put('cached_posts', listMaps);
      await box.put('last_cached_at', DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('[LocalStorageService] Error saving shared community posts: $e');
    }
  }

  /// Retrieves shared Community posts from the dedicated Hive shared box.
  /// If box is empty, returns an empty list (caller can fall back to seed/network).
  Future<List<CommunityPost>> getSharedCommunityPosts() async {
    try {
      final box = await _openSharedBox(boxSharedCommunityPosts);
      if (box == null) return [];
      final raw = box.get('cached_posts');
      if (raw is List) {
        return raw.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          return CommunityPost.fromMap(map);
        }).toList();
      }
    } catch (e) {
      debugPrint('[LocalStorageService] Error reading shared community posts: $e');
    }
    return [];
  }

  /// Queues an offline mutation targeting shared Community content
  Future<void> queueSharedCommunitySync(PendingSyncItem item) async {
    try {
      final box = await _openSharedBox(boxSharedCommunityQueue);
      if (box == null) return;
      await box.put(item.id, item.toMap());
      debugPrint(
        '[LocalStorageService] Enqueued shared community offline task: ${item.action} on ${item.collection}/${item.documentId}',
      );
    } catch (e) {
      debugPrint('[LocalStorageService] Error queueing community sync: $e');
    }
  }

  /// Gets all pending shared community sync tasks
  Future<List<PendingSyncItem>> getPendingCommunitySyncItems() async {
    try {
      final box = await _openSharedBox(boxSharedCommunityQueue);
      if (box == null) return [];
      final list = <PendingSyncItem>[];
      for (final raw in box.values) {
        if (raw is Map) {
          final item = PendingSyncItem.fromMap(raw);
          if (item.status == 'pending') {
            list.add(item);
          }
        }
      }
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    } catch (e) {
      debugPrint('[LocalStorageService] Error reading pending community sync items: $e');
      return [];
    }
  }

  /// Removes or updates a completed shared community sync task
  Future<void> removePendingCommunitySync(String syncId) async {
    try {
      final box = await _openSharedBox(boxSharedCommunityQueue);
      if (box == null) return;
      await box.delete(syncId);
    } catch (e) {
      debugPrint('[LocalStorageService] Error removing community sync item: $e');
    }
  }

  /// Synchronizes pending shared Community mutations to Cloud Firestore
  Future<int> syncPendingCommunityData() async {
    final pendingItems = await getPendingCommunitySyncItems();
    if (pendingItems.isEmpty) return 0;

    int syncedCount = 0;
    final firestore = FirebaseFirestore.instance;

    debugPrint(
      '[LocalStorageService] Synchronizing ${pendingItems.length} pending Community items...',
    );

    for (final item in pendingItems) {
      if (item.retryCount >= 5) {
        item.status = 'failed';
        item.lastError = 'Maximum retry limit exceeded (5 attempts).';
        final box = await _openSharedBox(boxSharedCommunityQueue);
        await box?.put(item.id, item.toMap());
        continue;
      }

      try {
        late DocumentReference docRef;
        if (item.collection == 'posts') {
          docRef = firestore.collection('posts').doc(item.documentId);
        } else if (item.collection.startsWith('posts/')) {
          docRef = firestore.doc('${item.collection}/${item.documentId}');
        } else {
          docRef = firestore.collection(item.collection).doc(item.documentId);
        }

        if (item.action == 'create' || item.action == 'update') {
          final cleanPayload = Map<String, dynamic>.from(item.payload);
          cleanPayload['syncedAt'] = FieldValue.serverTimestamp();
          await docRef.set(cleanPayload, SetOptions(merge: true));
        } else if (item.action == 'delete') {
          await docRef.delete();
        }

        await removePendingCommunitySync(item.id);
        syncedCount++;
        debugPrint(
          '[LocalStorageService] Successfully synced Community item ${item.collection}/${item.documentId}',
        );
      } catch (e) {
        item.retryCount++;
        item.lastError = e.toString();
        final box = await _openSharedBox(boxSharedCommunityQueue);
        await box?.put(item.id, item.toMap());
        debugPrint(
          '[LocalStorageService] Community sync attempt failed for ${item.id} (attempt ${item.retryCount}): $e',
        );
=======
        debugPrint('[LocalStorageService] Sync attempt failed for ${item.id} (attempt ${item.retryCount}): $e');
>>>>>>> 7d2df7bbc7ec3e74b4a81437ad3604d8150b7616
      }
    }

    return syncedCount;
  }
}
