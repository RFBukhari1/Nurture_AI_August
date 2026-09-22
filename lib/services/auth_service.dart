import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream to listen to auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;



  /// ---------------------------------------------------------
  /// PHONE AUTHENTICATION (SMS OTP)
  /// ---------------------------------------------------------

  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required Function(String verificationId) codeSent,
    required Function(FirebaseAuthException) verificationFailed,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Auto-resolution (often works on Android)
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: verificationFailed,
      codeSent: (String verificationId, int? resendToken) {
        codeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  Future<UserCredential> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
    required String name,
    required String phoneNumber,
  }) async {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    UserCredential userCredential = await _auth.signInWithCredential(credential);
    
    await _createUserProfileInFirestore(
      uid: userCredential.user!.uid,
      name: name,
      phoneNumber: phoneNumber,
      email: null,
      authMethod: 'phone',
    );

    return userCredential;
  }

  /// ---------------------------------------------------------
  /// EMAIL AUTHENTICATION (NATIVE FIREBASE)
  /// ---------------------------------------------------------

  Future<UserCredential> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _createUserProfileInFirestore(
        uid: userCredential.user!.uid,
        name: name,
        email: email,
        phoneNumber: null,
        authMethod: 'email',
      );

      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }

  /// ---------------------------------------------------------
  /// FIRESTORE PROFILE MANAGEMENT
  /// ---------------------------------------------------------

  Future<void> _createUserProfileInFirestore({
    required String uid,
    required String name,
    required String? email,
    required String? phoneNumber,
    required String authMethod,
  }) async {
    final userDoc = _firestore.collection('users').doc(uid);
    final docSnapshot = await userDoc.get();

    // Only create if it doesn't exist (e.g. signup vs login)
    if (!docSnapshot.exists) {
      await userDoc.set({
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'authMethod': authMethod,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      return doc.data();
    }
    return null;
  }

  /// ---------------------------------------------------------
  /// SIGN OUT
  /// ---------------------------------------------------------

  Future<void> signOut() async {
    await _auth.signOut();
  }
}

