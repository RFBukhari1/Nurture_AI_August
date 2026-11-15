import 'dart:async';
<<<<<<< HEAD
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';
import 'local_storage_service.dart';

/// Centralized Firebase Authentication and Firestore User Profile Service for NurtureAI.
///
/// Authentication methods:
/// - Email + Password: native Firebase Authentication.
/// - Phone + Password: Firebase Custom Token via Cloud Functions backend.
///   The backend hashes passwords with bcrypt, issues Custom Tokens after
///   successful verification, and Flutter calls [signInWithCustomToken()].
///
/// Phone passwords are NEVER stored in Firestore user profiles or in the app.
/// The backend `phone_accounts` collection is locked from Flutter client access.
=======
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

/// Centralized Firebase Authentication and Firestore User Profile Service for NurtureAI.
///
/// Features:
/// - Real Firebase Phone Authentication (SMS OTP via Firebase Auth)
/// - Native Firebase Email/Password Authentication (Sign Up, Login, Forgot Password)
/// - Cloud Firestore user profile management (`users/{uid}`)
/// - Authentication state listeners (`authStateChanges`)
/// - User-friendly error message resolution
>>>>>>> origin/main
class AuthService {
  AuthService._privateConstructor();
  static final AuthService instance = AuthService._privateConstructor();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

<<<<<<< HEAD
  /// Firebase project region for Cloud Functions.
  static const String _functionsRegion = 'us-central1';

  /// Firebase project ID — must match your Firebase project.
  static const String _projectId = 'nurtureai-f44fa';

  /// Base URL for Firebase Cloud Functions HTTPS callable endpoints.
  static String get _functionsBaseUrl =>
      'https://$_functionsRegion-$_projectId.cloudfunctions.net';

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Currently logged-in Firebase User.
=======
  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Currently logged in Firebase User.
>>>>>>> origin/main
  User? get currentUser => _auth.currentUser;

  /// Collection reference for `users`.
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  // ==========================================
  // 1. EMAIL & PASSWORD AUTHENTICATION
  // ==========================================

<<<<<<< HEAD
  /// Signs up a new user with Email and Password via Firebase Authentication.
  /// Automatically creates their profile in `users/{uid}`.
=======
  /// Signs up a new user with Email and Password directly via Firebase Authentication.
  /// Automatically creates their profile in `users/{uid}` in Cloud Firestore.
>>>>>>> origin/main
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
<<<<<<< HEAD
        await user.updateDisplayName(name.trim());
=======
        // Update display name in Firebase Auth
        await user.updateDisplayName(name.trim());

        // Automatically store profile in Cloud Firestore
>>>>>>> origin/main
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

<<<<<<< HEAD
  /// Logs in an existing user with Email and Password via Firebase Authentication.
=======
  /// Logs in an existing user with Email and Password directly via Firebase Authentication.
  /// Updates their profile in `users/{uid}`.
>>>>>>> origin/main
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
<<<<<<< HEAD
=======
          // If profile doc missing, create it
>>>>>>> origin/main
          await createUserProfile(
            uid: user.uid,
            name: user.displayName ?? 'Nurture Mom',
            email: email.trim(),
            phoneNumber: null,
            authMethod: 'email',
          );
        } else {
<<<<<<< HEAD
=======
          // Update last active timestamp
>>>>>>> origin/main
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
<<<<<<< HEAD
  // 2. PHONE + PASSWORD AUTHENTICATION
  //    (via Firebase Cloud Functions + Custom Token)
  // ==========================================

  /// Registers a new account using a phone number and password.
  ///
  /// Flow:
  /// 1. Sends phone number + password to the `registerWithPhoneAndPassword`
  ///    Cloud Function over HTTPS.
  /// 2. The backend normalises the phone number, validates the password,
  ///    checks for duplicates, hashes the password with bcrypt, creates
  ///    a Firebase Auth user, writes the credential to `phone_accounts/{phone}`
  ///    (backend-only), writes the public profile to `users/{uid}`, and
  ///    returns a Firebase Custom Token.
  /// 3. Flutter signs into Firebase using [signInWithCustomToken()].
  ///
  /// No SMS OTP is sent or required.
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
=======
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
>>>>>>> origin/main
      rethrow;
    }
  }

<<<<<<< HEAD
  /// Logs in using a phone number and password.
  ///
  /// Flow:
  /// 1. Sends phone number + password to the `loginWithPhoneAndPassword`
  ///    Cloud Function over HTTPS.
  /// 2. The backend normalises the phone number, looks up the credential
  ///    in `phone_accounts`, verifies the bcrypt hash, enforces rate limiting,
  ///    and returns a Firebase Custom Token.
  /// 3. Flutter signs into Firebase using [signInWithCustomToken()].
  ///
  /// No SMS OTP is sent or required.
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
=======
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
>>>>>>> origin/main
      rethrow;
    }
  }

  // ==========================================
  // 3. FIRESTORE USER PROFILE OPERATIONS
  // ==========================================

<<<<<<< HEAD
  /// Creates a user profile document in `users/{uid}`.
  /// Never stores passwords or sensitive secrets.
  /// Synchronizes to both Hive (local offline-first) and Cloud Firestore.
=======
  /// Automatically creates a user profile document in `users/{uid}`.
  /// Never stores passwords or sensitive secrets.
  /// Enforces that user is authenticated as [uid] to prevent permission-denied errors.
>>>>>>> origin/main
  Future<void> createUserProfile({
    required String uid,
    required String name,
    String? email,
    String? phoneNumber,
    required String authMethod,
  }) async {
<<<<<<< HEAD
    final currentFirebaseUser = _auth.currentUser;
    if (currentFirebaseUser == null || currentFirebaseUser.uid != uid) {
=======
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != uid) {
>>>>>>> origin/main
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

<<<<<<< HEAD
    // 1. Immediately cache in Hive for offline-first availability
    await LocalStorageService.instance.saveUserProfile(uid, profile);

    // 2. Persist to Cloud Firestore (or queue if offline)
    try {
      await _usersCollection
          .doc(uid)
          .set(profile.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('[AuthService] Firestore profile write failed, queuing offline sync: $e');
      await LocalStorageService.instance.queuePendingSync(PendingSyncItem(
        id: 'sync_profile_${DateTime.now().millisecondsSinceEpoch}',
        uid: uid,
        collection: 'user_profile',
        documentId: uid,
        action: 'create',
        payload: {
          'name': profile.name,
          'email': profile.email,
          'phoneNumber': profile.phoneNumber,
          'authMethod': profile.authMethod,
          'createdAt': profile.createdAt.toIso8601String(),
          'updatedAt': profile.updatedAt.toIso8601String(),
        },
        createdAt: DateTime.now(),
      ));
    }
  }

  /// Retrieves the user profile from `users/{uid}`.
  /// Reads Hive local storage first for offline performance, then refreshes from Firestore.
  Future<UserModel?> getUserProfile(String uid) async {
    final currentFirebaseUser = _auth.currentUser;
    if (currentFirebaseUser == null || currentFirebaseUser.uid != uid) {
      debugPrint(
        '[AuthService] getUserProfile aborted: unauthenticated or UID mismatch.',
      );
      return null;
    }

    // 1. Check local Hive cache first for instant offline rendering
    final cachedProfile = await LocalStorageService.instance.getCachedUserProfile(uid);

    try {
      final doc = await _usersCollection.doc(uid).get();
      if (!doc.exists || doc.data() == null) {
        return cachedProfile;
      }
      final cloudProfile = UserModel.fromMap(doc.data()!, uid);
      // Synchronize back to Hive cache
      await LocalStorageService.instance.saveUserProfile(uid, cloudProfile);
      return cloudProfile;
    } catch (e) {
      debugPrint('[AuthService] getUserProfile cloud error, using Hive cache: $e');
      if (cachedProfile != null) {
        return cachedProfile;
      }
=======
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
>>>>>>> origin/main
      rethrow;
    }
  }

<<<<<<< HEAD
  /// Checks if a user profile exists in Firestore.
  Future<bool> userProfileExists(String uid) async {
    final currentFirebaseUser = _auth.currentUser;
    if (currentFirebaseUser == null || currentFirebaseUser.uid != uid) {
      return false;
    }

    final cached = await LocalStorageService.instance.getCachedUserProfile(uid);
    if (cached != null) return true;

=======
  /// Checks if a user profile exists in Firestore for an authenticated user.
  Future<bool> userProfileExists(String uid) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null || currentUser.uid != uid) {
      return false;
    }

>>>>>>> origin/main
    try {
      final doc = await _usersCollection.doc(uid).get();
      return doc.exists;
    } catch (e) {
      debugPrint('[AuthService] userProfileExists error: $e');
<<<<<<< HEAD
      return cached != null;
    }
  }

  /// Signs out of Firebase Authentication and safely closes user Hive boxes.
  Future<void> signOut() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await LocalStorageService.instance.onUserSignOut(uid);
    }
=======
      rethrow;
    }
  }

  /// Signs out of Firebase Authentication.
  Future<void> signOut() async {
>>>>>>> origin/main
    await _auth.signOut();
  }

  // ==========================================
<<<<<<< HEAD
  // 4. INTERNAL: CLOUD FUNCTION HTTP CALLER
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
      throw _CloudFunctionException(
        code: 'internal',
        message: 'Invalid response from server.',
      );
    }

    // HTTP 200 → success
    if (response.statusCode == 200) {
      final result = json['result'] as Map<String, dynamic>?;
      if (result == null) {
        throw _CloudFunctionException(
          code: 'internal',
          message: 'Missing result from server.',
        );
      }
      return result;
    }

    // HTTP error → extract Firebase error code and message
    final error = json['error'] as Map<String, dynamic>?;
    final status = error?['status'] as String? ?? 'INTERNAL';
    final message =
        error?['message'] as String? ?? 'An unexpected error occurred.';

    // Map Firebase Functions error status to friendly codes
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

  // ==========================================
  // 5. USER-FRIENDLY ERROR RESOLUTION
  // ==========================================

  /// Translates raw Firebase/backend exceptions into friendly human-readable messages.
=======
  // 4. USER-FRIENDLY ERROR RESOLUTION
  // ==========================================

  /// Translates raw Firebase exceptions into friendly human-readable messages.
>>>>>>> origin/main
  static String getFriendlyErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
<<<<<<< HEAD
          return 'No account found. Please check your credentials or sign up.';
        case 'wrong-password':
        case 'unauthenticated':
          return 'Incorrect credentials. Please check your phone number and password.';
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
        case 'invalid-argument':
          return error.message ??
              'Invalid input. Please check your details and try again.';
        case 'too-many-requests':
        case 'resource-exhausted':
          return error.message ??
              'Too many attempts. Please wait before trying again.';
        case 'user-disabled':
          return 'This account has been disabled. Please contact support.';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled. Please contact support.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection and try again.';
        default:
          return error.message ??
              'An authentication error occurred. Please try again.';
=======
          return 'No registered account found with this email. Please sign up first.';
        case 'wrong-password':
          return 'Incorrect password. Please try again or tap "Forgot Password?".';
        case 'invalid-credential':
          return 'Invalid email or password. Please verify your credentials.';
        case 'email-already-in-use':
          return 'An account already exists with this email address. Please log in.';
        case 'invalid-email':
          return 'The email address format is invalid. Please enter a valid email.';
        case 'weak-password':
          return 'Password is too weak. Please use at least 6 characters.';
        case 'invalid-phone-number':
          return 'The phone number entered is invalid. Please check the country code and digits.';
        case 'invalid-verification-code':
          return 'The verification code entered is incorrect. Please check the code and try again.';
        case 'session-expired':
        case 'code-expired':
          return 'The verification code has expired. Please tap "Resend Code".';
        case 'quota-exceeded':
        case 'too-many-requests':
          return 'Too many attempts have been made. Please wait a few moments before trying again.';
        case 'user-disabled':
          return 'This account has been disabled. Please contact support.';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled in Firebase Console.';
        case 'network-request-failed':
          return 'Network error encountered. Please check your internet connection.';
        default:
          return error.message ?? 'An authentication error occurred. Please try again.';
>>>>>>> origin/main
      }
    }
    return error.toString();
  }
}
<<<<<<< HEAD

/// Internal exception for Cloud Function HTTP errors.
class _CloudFunctionException implements Exception {
  final String code;
  final String message;
  const _CloudFunctionException({required this.code, required this.message});
  @override
  String toString() => '_CloudFunctionException($code): $message';
}
=======
>>>>>>> origin/main
