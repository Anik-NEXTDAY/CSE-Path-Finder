/// Supabase project configuration.
/// Only the anon/publishable key is stored here — never the service_role key.
class SupabaseConfig {
  static const String url = 'https://bcfvkmgatwsqssompswx.supabase.co';
  static const String anonKey = 'sb_publishable_OIk_Lq-uFqp1qGEzfqVe7g_hkMXU89J';

  /// Private storage bucket for assignment files and documents.
  static const String assignmentsBucket = 'assignments';

  /// Signed URL expiry (1 hour).
  static const int signedUrlExpirySeconds = 3600;
}
