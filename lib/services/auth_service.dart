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

  /// Registers a new user with Email and Password.
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.code);
    } catch (_) {
      throw const AuthException('verification-failed');
    }
  }

  /// Logs in an existing user with Email and Password.
  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.code);
    } catch (_) {
      throw const AuthException('verification-failed');
    }
  }

  /// Sends a password reset email.
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.code);
    } catch (_) {
      throw const AuthException('verification-failed');
    }
  }

  /// Saves the user's profile in Firestore.
  ///
  /// The document ID is the Firebase Authentication UID.
  ///
  /// Firestore schema:
  ///   users/{uid}
  ///     ├── uid
  ///     ├── name
  ///     ├── phoneNumber (nullable)
  ///     ├── email (nullable)
  ///     ├── authMethod ('phone' or 'email')
  ///     ├── createdAt
  ///     └── updatedAt
  Future<void> saveUserProfile({
    required String name,
    String? phoneNumber,
    String? email,
    required String authMethod,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw const AuthException(
        'user-not-authenticated',
      );
    }

    String? normalizedNumber;
    if (authMethod == 'phone' && phoneNumber != null) {
      normalizedNumber = normalizePakistaniPhoneNumber(phoneNumber);
      if (normalizedNumber == null) {
        throw const AuthException('invalid-phone-number');
      }
    }

    if (name.trim().isEmpty) {
      throw const AuthException(
        'name-required',
      );
    }

    final docRef = _firestore
        .collection('users')
        .doc(user.uid);

    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      // Update existing profile — preserve createdAt.
      final updateData = <String, dynamic>{
        'uid': user.uid,
        'name': name.trim(),
        'authMethod': authMethod,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (normalizedNumber != null) updateData['phoneNumber'] = normalizedNumber;
      if (email != null) updateData['email'] = email;

      await docRef.set(
        updateData,
        SetOptions(merge: true),
      );
    } else {
      // Create new profile.
      final createData = <String, dynamic>{
        'uid': user.uid,
        'name': name.trim(),
        'authMethod': authMethod,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (normalizedNumber != null) createData['phoneNumber'] = normalizedNumber;
      if (email != null) createData['email'] = email;

      await docRef.set(createData);
    }
  }

  /// Checks whether the currently authenticated Firebase user
  /// has a corresponding profile document in Firestore.
  ///
  /// Returns `true` if the document `users/{uid}` exists.
  /// Returns `false` if there is no current user or no document.
  Future<bool> isRegisteredUser() async {
    final user = _auth.currentUser;

    if (user == null) {
      return false;
    }

    try {
      final document = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      return document.exists;
    } on FirebaseException catch (e) {
      throw AuthException(e.code);
    }
  }

  /// Retrieves the current user's profile from Firestore.
  ///
  /// Returns the profile data as a Map, or `null` if the user
  /// is not signed in or has no profile document.
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final user = _auth.currentUser;

    if (user == null) {
      return null;
    }

    final document = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    if (!document.exists) {
      return null;
    }

    return document.data();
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
///
/// Use [userFriendlyMessage] to get a display-ready error string.
class AuthException implements Exception {
  final String code;

  const AuthException(this.code);

  /// Returns a user-friendly error message for the given [code].
  ///
  /// This centralizes all error-to-message mapping so that
  /// screens do not need to duplicate switch statements.
  String get userFriendlyMessage {
    switch (code) {
      case 'invalid-phone-number':
        return 'Please enter a valid Pakistani phone number.';

      case 'invalid-verification-code':
        return 'The OTP is incorrect. Please check the code and try again.';

      case 'session-expired':
        return 'This OTP has expired. Please request a new OTP.';

      case 'too-many-requests':
        return 'Too many attempts. Please wait a while and try again.';

      case 'quota-exceeded':
        return 'SMS limit reached. Please try again later.';

      case 'network-request-failed':
        return 'Please check your internet connection and try again.';

      case 'operation-not-allowed':
        return 'Phone authentication is not enabled in Firebase.';

      case 'verification-id-missing':
        return 'Your verification session has expired. Please request a new OTP.';

      case 'verification-failed':
        return 'Verification failed. Please try again.';

      case 'user-not-authenticated':
        return 'Your session could not be verified. Please log in again.';

      case 'name-required':
        return 'Please enter your name.';

      case 'otp-send-failed':
        return 'We couldn\u2019t send the OTP. Please try again.';

      // Email auth specific errors
      case 'email-already-in-use':
        return 'An account already exists with this email.';

      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'weak-password':
        return 'Please choose a stronger password.';

      case 'user-not-found':
        return 'No account was found with this email.';

      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';

      // Firestore-specific errors.
      case 'permission-denied':
        return 'You don\u2019t have permission to access your profile.';

      case 'unavailable':
        return 'Unable to connect to the server. Please check your internet connection.';

      default:
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  String toString() {
    return 'AuthException: $code';
  }
}