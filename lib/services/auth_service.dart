import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../utils/logger.dart';

/// Authentication service wrapping Firebase Auth
class AuthService {
  final firebase_auth.FirebaseAuth _firebaseAuth;

  AuthService({firebase_auth.FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance;

  /// Stream of auth state changes
  Stream<firebase_auth.User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();

  /// Wait until Firebase has restored any persisted login session.
  Future<firebase_auth.User?> waitForAuthReady() async {
    await authStateChanges.first;
    return currentUser;
  }

  /// Currently logged in Firebase user
  firebase_auth.User? get currentUser => _firebaseAuth.currentUser;

  bool get isLoggedIn => currentUser != null;

  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  // ─── Sign up ──────────────────────────────────────────────────

  Future<firebase_auth.UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Set display name
      await credential.user?.updateDisplayName(displayName.trim());
      // Send email verification immediately
      await credential.user?.sendEmailVerification();
      Logger.info('User created & verification email sent: $email', tag: 'Auth');
      return credential;
    } on firebase_auth.FirebaseAuthException catch (e) {
      Logger.error('Sign up error: ${e.code}', tag: 'Auth');
      throw _mapFirebaseError(e);
    }
  }

  // ─── Sign in ──────────────────────────────────────────────────

  Future<firebase_auth.UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      Logger.info('User signed in: $email', tag: 'Auth');
      return credential;
    } on firebase_auth.FirebaseAuthException catch (e) {
      Logger.error('Sign in error: ${e.code}', tag: 'Auth');
      throw _mapFirebaseError(e);
    }
  }

  // ─── Email verification ───────────────────────────────────────

  /// Send (or resend) a verification email to the current user
  Future<void> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        Logger.info('Verification email sent to ${user.email}', tag: 'Auth');
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  /// Reload user from Firebase (refreshes emailVerified flag)
  Future<void> reloadUser() async {
    try {
      await _firebaseAuth.currentUser?.reload();
    } catch (e) {
      Logger.error('Reload user error', tag: 'Auth', error: e);
    }
  }

  // ─── Password reset ───────────────────────────────────────────

  Future<void> sendPasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // ─── Sign out ─────────────────────────────────────────────────

  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
      Logger.info('User signed out', tag: 'Auth');
    } catch (e) {
      Logger.error('Sign out error', tag: 'Auth', error: e);
    }
  }

  // ─── Token ───────────────────────────────────────────────────

  Future<String?> getIdToken({bool forceRefresh = false}) async {
    return await currentUser?.getIdToken(forceRefresh);
  }

  // ─── Error mapping ────────────────────────────────────────────

  Exception _mapFirebaseError(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return Exception('No account found with this email.');
      case 'wrong-password':
      case 'invalid-credential':
        return Exception('Incorrect email or password.');
      case 'email-already-in-use':
        return Exception('An account already exists with this email.');
      case 'weak-password':
        return Exception('Password is too weak. Use at least 6 characters.');
      case 'invalid-email':
        return Exception('Please enter a valid email address.');
      case 'too-many-requests':
        return Exception('Too many attempts. Please try again later.');
      case 'user-disabled':
        return Exception('This account has been disabled.');
      case 'network-request-failed':
        return Exception('Network error. Please check your connection.');
      default:
        return Exception(e.message ?? 'Authentication failed.');
    }
  }
}
