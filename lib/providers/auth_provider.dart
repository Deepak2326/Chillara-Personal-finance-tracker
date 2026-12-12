import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

// ─── Service provider ────────────────────────────────────────────
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// ─── Firebase auth stream → who is logged in right now ───────────
final authStateProvider = StreamProvider<fb.User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ─── Derived: current Firebase user (nullable) ───────────────────
final currentUserProvider = Provider<fb.User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return ref.watch(authStateProvider).maybeWhen(
    data: (user) => user,
    // Firebase restores persisted login synchronously; don't treat
    // the stream's initial loading state as "logged out".
    orElse: () => authService.currentUser,
  );
});

// ─── Derived: simple boolean "is logged in" ──────────────────────
final isLoggedInProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null &&
      (user.emailVerified ||
          user.providerData.any((p) => p.providerId == 'phone'));
});

// ─── Auth loading state for signup/login actions ─────────────────
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AsyncValue.data(null));

  /// Create account → sends Firebase email verification
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Sign in with email + password
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _authService.signInWithEmail(email: email, password: password);
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Reload user and check email verified
  Future<bool> checkEmailVerified() async {
    try {
      await _authService.reloadUser();
      return _authService.currentUser?.emailVerified ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Resend verification email
  Future<void> resendVerification() async {
    try {
      await _authService.sendEmailVerification();
    } catch (_) {}
  }

  /// Sign out
  Future<void> signOut() async {
    await _authService.signOut();
    state = const AsyncValue.data(null);
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
