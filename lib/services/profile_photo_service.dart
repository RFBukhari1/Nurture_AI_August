import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_photo_picker.dart';

/// Manages the user's custom profile picture with offline-first persistence
/// (SharedPreferences + Firestore sync) and live UI notifications.
class ProfilePhotoService {
  ProfilePhotoService._();
  static final ProfilePhotoService instance = ProfilePhotoService._();

  final ValueNotifier<Uint8List?> photoNotifier = ValueNotifier<Uint8List?>(null);
  bool _loaded = false;
  String? _loadedForUid;

  void resetForAccountSwitch() {
    photoNotifier.value = null;
    _loaded = false;
    _loadedForUid = null;
  }

  String _prefsKeyForUid(String? uid) =>
      'nurture_profile_photo_${uid ?? 'guest'}';

  String? get _currentUid {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance.currentUser?.uid;
      }
    } catch (_) {}
    return null;
  }

  FirebaseFirestore? get _firestore {
    try {
      if (Firebase.apps.isNotEmpty) return FirebaseFirestore.instance;
    } catch (_) {}
    return null;
  }

  Future<void> loadPhoto({bool force = false}) async {
    final uid = _currentUid;
    if (_loaded && !force && _loadedForUid == uid) return;
    _loadedForUid = uid;
    final key = _prefsKeyForUid(uid);

    try {
      final prefs = await SharedPreferences.getInstance();
      final localB64 = prefs.getString(key);
      if (localB64 != null && localB64.isNotEmpty) {
        photoNotifier.value = base64Decode(localB64);
      } else {
        photoNotifier.value = null;
      }
      _loaded = true;
    } catch (e) {
      debugPrint('[ProfilePhotoService] Local load error: $e');
    }

    // Background sync from Firestore if logged in
    if (uid != null && _firestore != null) {
      try {
        final doc = await _firestore!.collection('users').doc(uid).get();
        final cloudB64 = doc.data()?['photoBase64'] as String?;
        if (cloudB64 != null && cloudB64.isNotEmpty) {
          photoNotifier.value = base64Decode(cloudB64);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(key, cloudB64);
        }
      } catch (e) {
        debugPrint('[ProfilePhotoService] Cloud sync load error: $e');
      }
    }
  }

  /// Opens the image picker, saves the selected photo locally & in Firestore,
  /// and returns true if a photo was set.
  Future<bool> pickAndSavePhoto() async {
    final base64Str = await pickProfilePhotoBase64();
    if (base64Str == null || base64Str.isEmpty) return false;

    try {
      final bytes = base64Decode(base64Str);
      photoNotifier.value = bytes;
      _loaded = true;

      final uid = _currentUid;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKeyForUid(uid), base64Str);

      if (uid != null && _firestore != null) {
        await _firestore!.collection('users').doc(uid).set(
          {'photoBase64': base64Str},
          SetOptions(merge: true),
        );
      }
      return true;
    } catch (e) {
      debugPrint('[ProfilePhotoService] Save error: $e');
      return false;
    }
  }

  /// Removes the custom profile photo locally and in Firestore.
  Future<void> removePhoto() async {
    photoNotifier.value = null;
    _loaded = true;
    final uid = _currentUid;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKeyForUid(uid));
      await prefs.remove(_prefsKeyForUid(null));
    } catch (e) {
      debugPrint('[ProfilePhotoService] Local remove error: $e');
    }

    if (uid != null && _firestore != null) {
      try {
        await _firestore!.collection('users').doc(uid).set(
          {'photoBase64': FieldValue.delete()},
          SetOptions(merge: true),
        );
      } catch (e) {
        debugPrint('[ProfilePhotoService] Cloud remove error: $e');
      }
    }
  }
}
