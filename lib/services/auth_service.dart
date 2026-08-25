import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  const AuthService();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static String? _verificationId;
  static int? _resendToken;

  /// Converts Pakistani phone numbers into Firebase format.
  ///
  /// Examples:
  /// 03001234567 -> +923001234567
  /// +923001234567 -> +923001234567
  /// Converts common Pakistani phone number formats
/// into the Firebase-compatible +92XXXXXXXXXX format.
  String? normalizePakistaniPhoneNumber(String value) {
  // Remove spaces, dashes, brackets, etc.
    String cleaned = value.trim().replaceAll(RegExp(r'[^0-9+]'), '');

  // Handle numbers starting with 0092
    if (cleaned.startsWith('0092')) {
      cleaned = '+${cleaned.substring(2)}';
    }

  // Already in international format:
  // +923001234567
    if (RegExp(r'^\+923\d{9}$').hasMatch(cleaned)) {
      return cleaned;
    }

  // Pakistani local format:
  // 03001234567
    if (RegExp(r'^03\d{9}$').hasMatch(cleaned)) {
      return '+92${cleaned.substring(1)}';
    }

  // Sometimes user enters:
  // 923001234567
    if (RegExp(r'^923\d{9}$').hasMatch(cleaned)) {
      return '+$cleaned';
    }

    return null;
  }
  
  /// Sends a real Firebase SMS OTP.
  Future<void> sendOtp(String phoneNumber) async {
    final normalizedNumber =
        normalizePakistaniPhoneNumber(phoneNumber);

    if (normalizedNumber == null) {
      throw const AuthException('invalid-phone-number');
    }

    final completer = Completer<void>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: normalizedNumber,

        // Allows Firebase to use the previous resend token
        // when the user requests another OTP.
        forceResendingToken: _resendToken,

        /// Called when Firebase can automatically verify
        /// the phone number.
        verificationCompleted:
            (PhoneAuthCredential credential) async {
          try {
            await _auth.signInWithCredential(credential);
          } catch (_) {
            // Automatic verification may fail.
            // The user can still enter the SMS OTP manually.
          }
        },

        /// Called when Firebase cannot send the OTP.
        verificationFailed:
            (FirebaseAuthException e) {
          if (!completer.isCompleted) {
            completer.completeError(
              AuthException(e.code),
            );
          }
        },

        /// Called when Firebase successfully sends the OTP.
        codeSent:
            (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;

          if (!completer.isCompleted) {
            completer.complete();
          }
        },

        /// Called when automatic SMS verification times out.
        codeAutoRetrievalTimeout:
            (String verificationId) {
          _verificationId = verificationId;

          if (!completer.isCompleted) {
            completer.complete();
          }
        },
      );

      await completer.future;
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.code);
    } catch (e) {
      if (e is AuthException) {
        rethrow;
      }

      throw const AuthException('otp-send-failed');
    }
  }

  /// Verifies the OTP entered by the user.
  Future<bool> verifyOtp(
    String phoneNumber,
    String otp,
  ) async {
    final normalizedNumber =
        normalizePakistaniPhoneNumber(phoneNumber);

    if (normalizedNumber == null) {
      throw const AuthException('invalid-phone-number');
    }

    if (_verificationId == null) {
      throw const AuthException(
        'verification-id-missing',
      );
    }

    if (otp.length != 6) {
      throw const AuthException(
        'invalid-verification-code',
      );
    }

    try {
      final credential =
          PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      await _auth.signInWithCredential(
        credential,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.code);
    } catch (_) {
      throw const AuthException(
        'verification-failed',
      );
    }
  }

  /// Saves the user's profile in Firestore.
  ///
  /// The document ID is the Firebase Authentication UID.
  Future<void> saveUserProfile({
    required String name,
    required String phoneNumber,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw const AuthException(
        'user-not-authenticated',
      );
    }

    final normalizedNumber =
        normalizePakistaniPhoneNumber(phoneNumber);

    if (normalizedNumber == null) {
      throw const AuthException(
        'invalid-phone-number',
      );
    }

    if (name.trim().isEmpty) {
      throw const AuthException(
        'name-required',
      );
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(
      {
        'name': name.trim(),
        'phoneNumber': normalizedNumber,
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Returns the currently authenticated Firebase user.
  User? get currentUser {
    return _auth.currentUser;
  }

  /// Returns true if a user is currently signed in.
  bool get isSignedIn {
    return _auth.currentUser != null;
  }

  /// Signs the current user out.
  Future<void> signOut() async {
    await _auth.signOut();

    _verificationId = null;
    _resendToken = null;
  }
}

/// Application-level authentication exception.
class AuthException implements Exception {
  final String code;

  const AuthException(this.code);

  @override
  String toString() {
    return 'AuthException: $code';
  }
}