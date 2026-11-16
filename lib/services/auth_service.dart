import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';

/// Centralized Firebase Authentication and Firestore User Profile Service for NurtureAI.
///
/// Features:
/// - Real Firebase Phone Authentication (SMS OTP via Firebase Auth)
/// - Native Firebase Email/Password Authentication (Sign Up, Login, Forgot Password)
/// - Cloud Firestore user profile management (`users/{uid}`)
/// - Authentication state listeners (`authStateChanges`)
/// - User-friendly error message resolution
class AuthService {
  AuthService._privateConstructor();
  static final AuthService instance = AuthService._privateConstructor();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Firebase project region for Cloud Functions.
  static const String _functionsRegion = 'us-central1';

  /// Firebase project ID — must match your Firebase project.
  static const String _projectId = 'nurtureai-f44fa';

  /// Base URL for Firebase Cloud Functions HTTPS callable endpoints.
  static String get _functionsBaseUrl =>
      'https://$_functionsRegion-$_projectId.cloudfunctions.net';

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Currently logged in Firebase User.
  User? get currentUser => _auth.currentUser;

  /// Collection reference for `users`.
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  // ==========================================
  // 1. EMAIL & PASSWORD AUTHENTICATION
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
        // Update display name in Firebase Auth
        await user.updateDisplayName(name.trim());

        // Automatically store profile in Cloud Firestore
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
          // If profile doc missing, create it
          await createUserProfile(
            uid: user.uid,
            name: user.displayName ?? 'Nurture Mom',
            email: email.trim(),
            phoneNumber: null,
            authMethod: 'email',
          );
        } else {
          // Update last active timestamp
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
  // 2. PHONE AUTHENTICATION (SMS OTP)
  // ==========================================

  /// Sends a real Firebase SMS OTP to [phoneNumber] (e.g. `+923001234567`).
  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(PhoneAuthCredential credential) onVerificationCompleted,
    required void Function(FirebaseAuthException e) onVerificationFailed,
    required void Function(String verificationId) onCodeAutoRetrievalTimeout,
    int? forceResendingToken,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber.trim(),
        forceResendingToken: forceResendingToken,
        verificationCompleted: onVerificationCompleted,
        verificationFailed: onVerificationFailed,
        codeSent: onCodeSent,
        codeAutoRetrievalTimeout: onCodeAutoRetrievalTimeout,
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      debugPrint('[AuthService] verifyPhoneNumber error: $e');
      rethrow;
    }
  }

  /// Verifies a phone SMS OTP using [verificationId] and [smsCode].
  /// On successful verification, updates or creates user profile in `users/{uid}`.
  Future<UserCredential> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
    String? name,
    bool isSignUp = false,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        final doc = await _usersCollection.doc(user.uid).get();
        if (isSignUp || !doc.exists) {
          await createUserProfile(
            uid: user.uid,
            name: (name != null && name.trim().isNotEmpty)
                ? name.trim()
                : (user.displayName ?? 'Nurture Mom'),
            phoneNumber: user.phoneNumber ?? '',
            email: null,
            authMethod: 'phone',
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
      debugPrint('[AuthService] verifyPhoneOtp error: $e');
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
        final doc = await _usersCollection.doc(user.uid).get();
        if (isSignUp || !doc.exists) {
          await createUserProfile(
            uid: user.uid,
            name: (name != null && name.trim().isNotEmpty)
                ? name.trim()
                : (user.displayName ?? 'Nurture Mom'),
            phoneNumber: user.phoneNumber ?? '',
            email: null,
            authMethod: 'phone',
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
      debugPrint('[AuthService] signInWithPhoneCredential error: $e');
      rethrow;
    }
  }

  /// Registers a new account using a phone number and password via Cloud Function.
  Future<UserCredential> registerWithPhoneAndPassword({
    required String phoneNumber,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _callCloudFunction(
        functionName: 'registerWithPhoneAndPassword',
        body: {
          'phoneNumber': phoneNumber.trim(),
          'password': password,
          'name': name.trim(),
        },
      );

      final customToken = response['customToken'] as String?;
      if (customToken == null || customToken.isEmpty) {
        throw FirebaseAuthException(
          code: 'internal-error',
          message:
              'Registration succeeded but no authentication token was returned.',
        );
      }

      return await _auth.signInWithCustomToken(customToken);
    } on FirebaseAuthException {
      rethrow;
    } on _CloudFunctionException catch (e) {
      throw FirebaseAuthException(code: e.code, message: e.message);
    } catch (e) {
      debugPrint('[AuthService] registerWithPhoneAndPassword error: $e');
      rethrow;
    }
  }

  /// Logs in using a phone number and password via Cloud Function.
  Future<UserCredential> loginWithPhoneAndPassword({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await _callCloudFunction(
        functionName: 'loginWithPhoneAndPassword',
        body: {'phoneNumber': phoneNumber.trim(), 'password': password},
      );

      final customToken = response['customToken'] as String?;
      if (customToken == null || customToken.isEmpty) {
        throw FirebaseAuthException(
          code: 'internal-error',
          message: 'Login succeeded but no authentication token was returned.',
        );
      }

      return await _auth.signInWithCustomToken(customToken);
    } on FirebaseAuthException {
      rethrow;
    } on _CloudFunctionException catch (e) {
      throw FirebaseAuthException(code: e.code, message: e.message);
    } catch (e) {
      debugPrint('[AuthService] loginWithPhoneAndPassword error: $e');
      rethrow;
    }
  }

  // ==========================================
  // 3. FIRESTORE USER PROFILE OPERATIONS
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
    await _auth.signOut();
  }

  // ==========================================
  // 4. USER-FRIENDLY ERROR RESOLUTION
  // ==========================================

  /// Calls a Firebase HTTPS Callable Cloud Function and returns the parsed result.
  /// Throws [_CloudFunctionException] on backend errors.
  Future<Map<String, dynamic>> _callCloudFunction({
    required String functionName,
    required Map<String, dynamic> body,
  }) async {
    final url = Uri.parse('$_functionsBaseUrl/$functionName');

    late http.Response response;
    try {
      response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'data': body}),
          )
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw FirebaseAuthException(
        code: 'network-request-failed',
        message: 'Request timed out. Please check your internet connection.',
      );
    } catch (e) {
      throw FirebaseAuthException(
        code: 'network-request-failed',
        message: 'Network error: ${e.toString()}',
      );
    }

    late Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const _CloudFunctionException(
        code: 'internal',
        message: 'Invalid response from server.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final result = json['result'] as Map<String, dynamic>?;
      if (result == null) {
        throw const _CloudFunctionException(
          code: 'internal',
          message: 'Missing result from server.',
        );
      }
      return result;
    }

    final error = json['error'] as Map<String, dynamic>?;
    final status = error?['status'] as String? ?? 'INTERNAL';
    final message =
        error?['message'] as String? ?? 'An unexpected error occurred.';

    final code = _mapFunctionsStatus(status);
    throw _CloudFunctionException(code: code, message: message);
  }

  String _mapFunctionsStatus(String status) {
    switch (status.toUpperCase()) {
      case 'ALREADY_EXISTS':
        return 'already-exists';
      case 'INVALID_ARGUMENT':
        return 'invalid-argument';
      case 'UNAUTHENTICATED':
        return 'wrong-password';
      case 'RESOURCE_EXHAUSTED':
        return 'too-many-requests';
      case 'NOT_FOUND':
        return 'user-not-found';
      case 'PERMISSION_DENIED':
        return 'operation-not-allowed';
      case 'UNAVAILABLE':
        return 'network-request-failed';
      default:
        return 'internal-error';
    }
  }

  /// Translates raw Firebase exceptions into friendly human-readable messages.
  static String getFriendlyErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No registered account found with this email. Please sign up first.';
        case 'wrong-password':
        case 'unauthenticated':
          return 'Incorrect credentials. Please try again or tap "Forgot Password?".';
        case 'invalid-credential':
          return 'Invalid credentials. Please verify and try again.';
        case 'email-already-in-use':
          return 'An account already exists with this email address. Please log in.';
        case 'already-exists':
          return 'An account already exists with this phone number. Please log in.';
        case 'invalid-email':
          return 'The email address format is invalid. Please enter a valid email.';
        case 'weak-password':
          return 'Password is too weak. Please use at least 8 characters.';
        case 'invalid-phone-number':
          return 'The phone number entered is invalid. Please check the country code and digits.';
        case 'invalid-verification-code':
          return 'The verification code entered is incorrect. Please check the code and try again.';
        case 'session-expired':
        case 'code-expired':
          return 'The verification code has expired. Please tap "Resend Code".';
        case 'quota-exceeded':
        case 'too-many-requests':
        case 'resource-exhausted':
          return 'Too many attempts have been made. Please wait a few moments before trying again.';
        case 'user-disabled':
          return 'This account has been disabled. Please contact support.';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled. Please contact support.';
        case 'network-request-failed':
          return 'Network error encountered. Please check your internet connection.';
        default:
          return error.message ?? 'An authentication error occurred. Please try again.';
      }
    }
    return error.toString();
  }
}

/// Internal exception for Cloud Function HTTP errors.
class _CloudFunctionException implements Exception {
  final String code;
  final String message;
  const _CloudFunctionException({required this.code, required this.message});
  @override
  String toString() => '_CloudFunctionException($code): $message';
}
