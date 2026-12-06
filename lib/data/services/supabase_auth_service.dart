import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps Supabase Auth: sign-up / login via email OTP (passwordless),
/// verify OTP, resend, sign-out, and stream auth-state changes.
class SupabaseAuthService {
  static bool get isInitialized {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  static SupabaseClient get _client => Supabase.instance.client;

  // ── Current session helpers ─────────────────────────────────────────────

  /// Returns the currently authenticated Supabase user, or null.
  static User? get currentUser {
    if (!isInitialized) return null;
    try {
      return _client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// True when there is an active Supabase session.
  static bool get isAuthenticated => currentUser != null;

  /// Stream of auth-state changes (sign-in / sign-out / token refresh).
  static Stream<AuthState> get authStateChanges {
    if (!isInitialized) return const Stream.empty();
    return _client.auth.onAuthStateChange;
  }

  // ── Password + OTP Auth ─────────────────────────────────────────────────

  /// Creates a new Supabase Auth user with [email] and [password].
  /// When email confirmation is enabled in Supabase, this automatically sends
  /// a 6-digit signup OTP (`{{ .Token }}`) to [email].
  static Future<AuthResponse?> signUpWithPassword({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    if (!isInitialized) return null;
    return await _client.auth.signUp(
      email: email.trim().toLowerCase(),
      password: password,
      data: data,
    );
  }

  /// Signs in an existing user directly with [email] and [password] (no OTP).
  /// Throws [AuthException] if the password is wrong or the email is unconfirmed.
  static Future<AuthResponse?> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (!isInitialized) return null;
    return await _client.auth.signInWithPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  /// Resends the 6-digit signup confirmation OTP to [email].
  static Future<void> resendSignupOtp(String email) async {
    if (!isInitialized) return;
    await _client.auth.resend(
      type: OtpType.signup,
      email: email.trim().toLowerCase(),
    );
  }

  /// Sends a 6-digit password recovery OTP to [email].
  static Future<void> sendPasswordResetOtp(String email) async {
    if (!isInitialized) return;
    await _client.auth.resetPasswordForEmail(email.trim().toLowerCase());
  }

  /// Verifies the 6-digit recovery OTP and updates the user's password in Supabase.
  static Future<void> completePasswordReset({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    if (!isInitialized) return;
    await _client.auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: otp.trim(),
      type: OtpType.recovery,
    );
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  /// Triggers a 6-digit OTP email to [email].
  static Future<void> sendOtp(String email,
      {bool shouldCreateUser = true}) async {
    if (!isInitialized) return;
    await _client.auth.signInWithOtp(
      email: email.trim().toLowerCase(),
      shouldCreateUser: shouldCreateUser,
    );
  }

  /// Verifies the 6-digit [token] the user typed.
  ///
  /// Returns the authenticated [AuthResponse] on success.
  /// Throws [AuthException] on failure (wrong code, expired, etc.).
  static Future<AuthResponse?> verifyOtp(
    String email,
    String token, {
    OtpType type = OtpType.email,
  }) async {
    if (!isInitialized) return null;
    return await _client.auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: token.trim(),
      type: type,
    );
  }

  /// Signs the current user out of Supabase.
  static Future<void> signOut() async {
    if (!isInitialized) return;
    try {
      await _client.auth.signOut();
    } catch (_) {}
  }

  // ── Profile sync ─────────────────────────────────────────────────────────

  /// Upserts the user's public profile row in `profiles` table.
  /// Call this after a successful OTP verify (registration / login).
  static Future<void> upsertProfile(Map<String, dynamic> data) async {
    if (!isInitialized) return;
    final uid = currentUser?.id;
    if (uid == null) return;
    final payload = {
      'id': uid,
      ...data,
      'updated_at': DateTime.now().toIso8601String(),
    };
    try {
      await _client.from('profiles').upsert(payload);
    } on PostgrestException catch (e) {
      debugPrint('upsertProfile PostgrestException: ${e.message} (code: ${e.code})');
      // Fallback if optional columns (e.g. is_verified) are absent in table schema
      final fallback = Map<String, dynamic>.from(payload)..remove('is_verified');
      try {
        await _client.from('profiles').upsert(fallback);
      } catch (e2) {
        debugPrint('upsertProfile fallback error: $e2');
      }
    } catch (e) {
      debugPrint('upsertProfile error: $e');
    }
  }

  /// Fetches the user's profile row from `profiles`. Returns null if none.
  static Future<Map<String, dynamic>?> fetchProfile() async {
    if (!isInitialized) return null;
    final uid = currentUser?.id;
    if (uid == null) return null;
    try {
      final res =
          await _client.from('profiles').select().eq('id', uid).maybeSingle();
      return res;
    } catch (_) {
      return null;
    }
  }
}
