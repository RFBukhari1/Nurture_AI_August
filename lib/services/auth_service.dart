import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

/// Centralized Firebase Authentication and Firestore User Profile Service for NurtureAI.
///
/// Features:
/// - Cross-platform Real Firebase Phone Authentication (Web via `signInWithPhoneNumber`, Android/iOS via `verifyPhoneNumber`)
/// - Automatic E.164 phone normalization with Pakistani country-code (+92) intelligence
/// - Native Firebase Email/Password Authentication (Sign Up, Login, Forgot Password)
/// - Cloud Firestore user profile management (`users/{uid}`) with strict UID isolation
/// - Authentication state listeners (`authStateChanges`)
/// - User-friendly error message resolution with comprehensive Firebase error code mapping
class AuthService {
  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;

  AuthService._privateConstructor({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _customAuth = auth,
        _customFirestore = firestore;

  static final AuthService instance = AuthService._privateConstructor();

  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore => _customFirestore ?? FirebaseFirestore.instance;

  /// Holds the Web phone verification ConfirmationResult for OTP confirmation on Flutter Web.
  ConfirmationResult? _webConfirmationResult;
  ConfirmationResult? get webConfirmationResult => _webConfirmationResult;

  void setWebConfirmationResult(ConfirmationResult? result) {
    _webConfirmationResult = result;
  }

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Currently logged in Firebase User.
  User? get currentUser => _auth.currentUser;

  /// Collection reference for `users`.
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  // ==========================================
  // 1. PHONE NUMBER NORMALIZATION & VALIDATION
  // ==========================================

  /// Normalizes user-entered phone number into standard international E.164 format (`+<country_code><number>`).
  ///
  /// Specially formatted for Pakistan (`+92`) while cleanly handling any international format:
  /// - `03001234567` (11 digits with leading 0) -> `+923001234567`
  /// - `3001234567` (10 digits without leading 0) -> `+923001234567`
  /// - `00923001234567` (double zero prefix) -> `+923001234567`
  /// - `923001234567` (missing plus) -> `+923001234567`
  /// - `+9203001234567` (accidental zero after country code) -> `+923001234567`
  /// - `+92 300 1234567` or `0300-1234567` (spaces/dashes) -> `+923001234567`
  static String normalizePhoneNumber(String rawNumber, {String defaultCountryCode = '+92'}) {
    String cleaned = rawNumber.replaceAll(RegExp(r'[\s\-\(\)\.]'), '');
    if (cleaned.isEmpty) return '';

    // Replace international double zero prefix with +
    if (cleaned.startsWith('00')) {
      cleaned = '+${cleaned.substring(2)}';
    }

    // Handle existing plus prefix
    if (cleaned.startsWith('+')) {
      // Fix accidental leading zero after Pakistan country code (+9203... -> +923...)
      if (cleaned.startsWith('+920')) {
        cleaned = '+92${cleaned.substring(4)}';
      }
      return cleaned;
    }

    // Handle numbers starting with 92 without plus
    if (cleaned.startsWith('92') && cleaned.length >= 11) {
      if (cleaned.startsWith('920')) {
        return '+92${cleaned.substring(3)}';
      }
      return '+$cleaned';
    }

    // Handle local numbers starting with 0 (e.g., 03001234567)
    if (cleaned.startsWith('0')) {
      return '$defaultCountryCode${cleaned.substring(1)}';
    }

    // Handle 10-digit local mobile numbers (e.g., 3001234567)
    if (cleaned.startsWith('3') && cleaned.length == 10) {
      return '$defaultCountryCode$cleaned';
    }

    // Default fallback: attach default country code
    return '$defaultCountryCode$cleaned';
  }

  /// Validates whether the normalized phone number conforms to the E.164 international standard.
  static bool isValidE164(String phone) {
    return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone);
  }

  // ==========================================
  // 2. EMAIL & PASSWORD AUTHENTICATION
  // ==========================================

  /// Signs up a new user with Email and Password directly via Firebase Authentication.
  /// Automatically creates their profile in `users/{uid}` in Cloud Firestore.
  Future<UserCredential> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = userCredential.user;
      if (user != null) {
        await user.updateDisplayName(name.trim());
        await createUserProfile(
          uid: user.uid,
          name: name.trim(),
          email: email.trim(),
          phoneNumber: null,
          authMethod: 'email',
        );
      }

      return userCredential;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      debugPrint('[AuthService] signUpWithEmailAndPassword error: $e');
      rethrow;
    }
  }

  /// Logs in an existing user with Email and Password directly via Firebase Authentication.
  /// Updates their profile in `users/{uid}`.
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = userCredential.user;
      if (user != null) {
        final doc = await _usersCollection.doc(user.uid).get();
        if (!doc.exists) {
          await createUserProfile(
            uid: user.uid,
            name: user.displayName ?? 'Nurture Mom',
            email: email.trim(),
            phoneNumber: null,
            authMethod: 'email',
          );
        } else {
          await _usersCollection.doc(user.uid).update({
            'updatedAt': Timestamp.now(),
          });
        }
      }

      return userCredential;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      debugPrint('[AuthService] signInWithEmailAndPassword error: $e');
      rethrow;
    }
  }

  /// Sends a native Firebase password reset email.
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      debugPrint('[AuthService] sendPasswordResetEmail error: $e');
      rethrow;
    }
  }

  // ==========================================
  // 3. PHONE AUTHENTICATION (SMS OTP)
  // ==========================================

  /// Sends a real Firebase SMS OTP to [phoneNumber].
  ///
  /// Platform adaptation:
  /// - **Flutter Web**: Uses `_auth.signInWithPhoneNumber(...)`, initiates reCAPTCHA verification,
  ///   preserves the returned `ConfirmationResult`, and passes `confirmationResult.verificationId` to [onCodeSent].
  /// - **Android/iOS**: Uses `_auth.verifyPhoneNumber(...)` with native callbacks.
  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(PhoneAuthCredential credential) onVerificationCompleted,
    required void Function(FirebaseAuthException e) onVerificationFailed,
    required void Function(String verificationId) onCodeAutoRetrievalTimeout,
    int? forceResendingToken,
  }) async {
    final formattedPhone = normalizePhoneNumber(phoneNumber);
    if (!isValidE164(formattedPhone)) {
      final ex = FirebaseAuthException(
        code: 'invalid-phone-number',
        message: 'The phone number "$phoneNumber" could not be formatted into valid international E.164 format.',
      );
      onVerificationFailed(ex);
      return;
    }

    debugPrint('[AuthService] Initiating Phone OTP on ${kIsWeb ? "Web" : "Native"} for: $formattedPhone');

    if (kIsWeb) {
      try {
        final confirmationResult = await _auth.signInWithPhoneNumber(formattedPhone);
        _webConfirmationResult = confirmationResult;
        debugPrint('[AuthService] Web ConfirmationResult generated with verificationId: ${confirmationResult.verificationId}');
        onCodeSent(confirmationResult.verificationId, null);
      } on FirebaseAuthException catch (e) {
        debugPrint('[AuthService] Web Phone Auth FirebaseAuthException: [${e.code}] ${e.message}');
        onVerificationFailed(e);
      } catch (e) {
        debugPrint('[AuthService] Web Phone Auth unexpected error: $e');
        onVerificationFailed(FirebaseAuthException(
          code: 'captcha-check-failed',
          message: 'Web reCAPTCHA or phone verification failed: $e',
        ));
      }
    } else {
      try {
        await _auth.verifyPhoneNumber(
          phoneNumber: formattedPhone,
          forceResendingToken: forceResendingToken,
          verificationCompleted: onVerificationCompleted,
          verificationFailed: onVerificationFailed,
          codeSent: onCodeSent,
          codeAutoRetrievalTimeout: onCodeAutoRetrievalTimeout,
          timeout: const Duration(seconds: 60),
        );
      } on FirebaseAuthException catch (e) {
        debugPrint('[AuthService] Native Phone Auth FirebaseAuthException: [${e.code}] ${e.message}');
        onVerificationFailed(e);
      } catch (e) {
        debugPrint('[AuthService] Native Phone Auth unexpected error: $e');
        onVerificationFailed(FirebaseAuthException(
          code: 'unknown',
          message: e.toString(),
        ));
      }
    }
  }

  /// Verifies a phone SMS OTP using [verificationId] and [smsCode].
  ///
  /// Platform adaptation:
  /// - **Flutter Web**: Uses preserved [ConfirmationResult.confirm] if available, with credential fallback.
  /// - **Android/iOS**: Uses `PhoneAuthProvider.credential` + `signInWithCredential`.
  /// On successful verification, synchronizes user profile in `users/{uid}`.
  Future<UserCredential> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
    String? name,
    bool isSignUp = false,
    ConfirmationResult? webConfirmation,
  }) async {
    final code = smsCode.trim();
    if (code.isEmpty || code.length < 6) {
      throw FirebaseAuthException(
        code: 'invalid-verification-code',
        message: 'Please enter the complete 6-digit verification code.',
      );
    }

    UserCredential userCredential;

    try {
      if (kIsWeb) {
        final confirmation = webConfirmation ?? _webConfirmationResult;
        if (confirmation != null) {
          debugPrint('[AuthService] Confirming Web OTP with ConfirmationResult');
          userCredential = await confirmation.confirm(code);
        } else {
          debugPrint('[AuthService] Web ConfirmationResult null, attempting PhoneAuthProvider.credential');
          final credential = PhoneAuthProvider.credential(
            verificationId: verificationId,
            smsCode: code,
          );
          userCredential = await _auth.signInWithCredential(credential);
        }
      } else {
        // Android / Native
        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: code,
        );
        userCredential = await _auth.signInWithCredential(credential);
      }

      final user = userCredential.user;
      if (user != null) {
        await _syncUserProfileAfterAuth(
          user: user,
          name: name,
          isSignUp: isSignUp,
        );
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthService] verifyPhoneOtp FirebaseAuthException: [${e.code}] ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('[AuthService] verifyPhoneOtp unexpected error: $e');
      rethrow;
    }
  }

  /// Signs in directly with a [PhoneAuthCredential] (e.g. from Android instant verification).
  /// Synchronizes user profile in `users/{uid}` only AFTER successful authentication.
  Future<UserCredential> signInWithPhoneCredential(
    PhoneAuthCredential credential, {
    String? name,
    bool isSignUp = false,
  }) async {
    try {
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        await _syncUserProfileAfterAuth(
          user: user,
          name: name,
          isSignUp: isSignUp,
        );
      }

      return userCredential;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      debugPrint('[AuthService] signInWithPhoneCredential error: $e');
      rethrow;
    }
  }

  /// Internal helper to sync user profile in Cloud Firestore without overwriting existing data.
  Future<void> _syncUserProfileAfterAuth({
    required User user,
    String? name,
    required bool isSignUp,
  }) async {
    try {
      final doc = await _usersCollection.doc(user.uid).get();
      if (isSignUp || !doc.exists) {
        final effectiveName = (name != null && name.trim().isNotEmpty)
            ? name.trim()
            : (user.displayName ?? 'Nurture Mom');

        await createUserProfile(
          uid: user.uid,
          name: effectiveName,
          phoneNumber: user.phoneNumber ?? '',
          email: user.email,
          authMethod: 'phone',
        );
      } else {
        // Existing user login: update last active timestamp without touching personal logs
        await _usersCollection.doc(user.uid).update({
          'updatedAt': Timestamp.now(),
        });
      }
    } catch (e) {
      debugPrint('[AuthService] Failed to sync user profile in Firestore: $e');
    }
  }

  // ==========================================
  // 4. FIRESTORE USER PROFILE OPERATIONS
  // ==========================================

  /// Automatically creates a user profile document in `users/{uid}`.
  /// Never stores passwords or sensitive secrets.
  /// Enforces that user is authenticated as [uid] to prevent permission-denied errors.
  Future<void> createUserProfile({
    required String uid,
    required String name,
    String? email,
    String? phoneNumber,
    required String authMethod,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != uid) {
      throw FirebaseAuthException(
        code: 'unauthenticated',
        message: 'Cannot create profile: user is not authenticated as $uid',
      );
    }

    final now = DateTime.now();
    final profile = UserModel(
      uid: uid,
      name: name,
      email: (email != null && email.isNotEmpty) ? email : null,
      phoneNumber: (phoneNumber != null && phoneNumber.isNotEmpty)
          ? phoneNumber
          : null,
      authMethod: authMethod,
      createdAt: now,
      updatedAt: now,
    );

    await _usersCollection.doc(uid).set(profile.toMap(), SetOptions(merge: true));
  }

  /// Retrieves user profile document from `users/{uid}`.
  /// Enforces that the user is authenticated as [uid] before querying Firestore.
  Future<UserModel?> getUserProfile(String uid) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != uid) {
      debugPrint('[AuthService] getUserProfile aborted: unauthenticated or UID mismatch.');
      return null;
    }

    try {
      final doc = await _usersCollection.doc(uid).get();
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return UserModel.fromMap(doc.data()!, uid);
    } catch (e) {
      debugPrint('[AuthService] getUserProfile error: $e');
      rethrow;
    }
  }

  /// Checks if a user profile exists in Firestore for an authenticated user.
  Future<bool> userProfileExists(String uid) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != uid) {
      return false;
    }

    try {
      final doc = await _usersCollection.doc(uid).get();
      return doc.exists;
    } catch (e) {
      debugPrint('[AuthService] userProfileExists error: $e');
      rethrow;
    }
  }

  /// Signs out of Firebase Authentication.
  Future<void> signOut() async {
    _webConfirmationResult = null;
    await _auth.signOut();
  }

  // ==========================================
  // 5. USER-FRIENDLY ERROR RESOLUTION
  // ==========================================

  /// Translates raw Firebase exceptions into friendly human-readable messages.
  static String getFriendlyErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No registered account found with this email. Please sign up first.';
        case 'wrong-password':
          return 'Incorrect password. Please try again or tap "Forgot Password?".';
        case 'invalid-credential':
          return 'Invalid credentials. Please verify your email/phone and password.';
        case 'email-already-in-use':
          return 'An account already exists with this email address. Please log in.';
        case 'invalid-email':
          return 'The email address format is invalid. Please enter a valid email.';
        case 'weak-password':
          return 'Password is too weak. Please use at least 6 characters.';
        case 'invalid-phone-number':
          return 'The phone number entered is invalid. Please check the country code and digits (e.g. +92 300 1234567).';
        case 'invalid-verification-code':
          return 'The 6-digit verification code entered is incorrect. Please check the SMS and try again.';
        case 'session-expired':
        case 'code-expired':
          return 'The verification session or code has expired. Please tap "Resend Code".';
        case 'quota-exceeded':
          return 'SMS quota exceeded for this Firebase project. Please try again later or configure test phone numbers in Firebase Console.';
        case 'too-many-requests':
          return 'We have blocked all requests from this device due to unusual activity. Try again later or use another network.';
        case 'user-disabled':
          return 'This account has been disabled. Please contact support.';
        case 'operation-not-allowed':
          return 'Phone Authentication is disabled in Firebase Console. Please enable it under Authentication → Sign-in method.';
        case 'network-request-failed':
          return 'Network error encountered. Please check your internet connection.';
        case 'captcha-check-failed':
        case 'app-not-authorized':
        case 'web-context-cancelled':
          return 'reCAPTCHA verification failed or was cancelled. Please ensure your browser domain (e.g. localhost) is authorized in Firebase Console.';
        case 'unauthorized-domain':
          return 'This domain is not authorized in Firebase Console for OAuth/phone operations. Please add localhost to Authorized Domains.';
        case 'invalid-app-credential':
          return 'reCAPTCHA verification was rejected [invalid-app-credential]. Please confirm "localhost" is listed in Firebase Console → Authentication → Settings → Authorized domains.';
        case 'internal-error':
          return 'Firebase internal error [internal-error]. Please ensure Phone Authentication is enabled in Firebase Console and your internet connection is active.';
        case 'billing-not-enabled':
          return 'Free Plan Notice: Real carrier SMS requires a billing account. To test 100% free with no payment, add your number under "Phone numbers for testing" in Firebase Console (e.g. code: 123456)!';
        case 'configuration-not-found':
          return 'Authentication configuration not found [configuration-not-found]. Please enable Phone Auth in Firebase Console.';
        case 'missing-verification-id':
          return 'Verification session lost. Please tap "Resend Code" to request a new SMS.';
        case 'missing-verification-code':
          return 'Please enter the complete 6-digit verification code.';
        case 'unknown':
          return 'Verification failed [unknown]. Please ensure Phone provider is enabled in Firebase Console and localhost is authorized.';
        default:
          final msg = error.message;
          final codeStr = (error.code.isNotEmpty && error.code != 'unknown') ? ' [${error.code}]' : '';
          if (msg != null && msg.isNotEmpty && msg.trim() != 'Error') {
            return '$msg$codeStr';
          }
          return 'Authentication request rejected$codeStr. Please verify Phone Auth is enabled and localhost is in Authorized Domains in Firebase Console.';
      }
    }

    final str = error.toString();
    if (str == 'Error' || str.trim().isEmpty) {
      return 'Verification request failed. Please ensure Phone Auth is enabled in Firebase Console and localhost is an authorized domain.';
    }
    return str;
  }
}
