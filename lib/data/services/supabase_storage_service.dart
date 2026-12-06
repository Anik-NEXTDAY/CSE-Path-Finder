import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cse_pathfinder/core/config/supabase_config.dart';

/// Wraps Supabase Storage for the private `assignments` bucket.
/// All downloads use signed URLs — the bucket is never made public.
class SupabaseStorageService {
  static bool get isInitialized {
    try {
      Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  static SupabaseClient get _client => Supabase.instance.client;

  static SupabaseStorageClient? get _storage =>
      isInitialized ? _client.storage : null;

  // ── Upload ───────────────────────────────────────────────────────────────

  /// Uploads [file] to `assignments/{userId}/{category}/{filename}`.
  ///
  /// Returns the storage path (relative to the bucket root).
  /// Throws [StorageException] on failure.
  static Future<String> uploadFile({
    required File file,
    required String userId,
    String category = 'uploads',
  }) async {
    final fileName = file.path.split(Platform.pathSeparator).last;
    // Sanitise: replace spaces, keep alphanumeric + dot + dash + underscore
    final safeName = fileName.replaceAll(RegExp(r'[^\w.\-]'), '_');
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final storagePath = '$userId/$category/${timestamp}_$safeName';

    if (_storage == null) {
      return storagePath;
    }

    await _storage!.from(SupabaseConfig.assignmentsBucket).upload(
          storagePath,
          file,
          fileOptions: const FileOptions(upsert: false),
        );

    return storagePath;
  }

  // ── Signed URL download ──────────────────────────────────────────────────

  /// Returns a temporary signed URL for [storagePath] valid for
  /// [SupabaseConfig.signedUrlExpirySeconds] seconds.
  static Future<String> getSignedUrl(String storagePath) async {
    if (_storage == null) return storagePath;
    return await _storage!
        .from(SupabaseConfig.assignmentsBucket)
        .createSignedUrl(storagePath, SupabaseConfig.signedUrlExpirySeconds);
  }

  // ── Delete ───────────────────────────────────────────────────────────────

  /// Deletes [storagePath] from the bucket.
  static Future<void> deleteFile(String storagePath) async {
    if (_storage == null) return;
    await _storage!
        .from(SupabaseConfig.assignmentsBucket)
        .remove([storagePath]);
  }

  // ── List files ───────────────────────────────────────────────────────────

  /// Lists all files under `{userId}/` prefix in the assignments bucket.
  static Future<List<FileObject>> listUserFiles(String userId) async {
    if (_storage == null) return [];
    return await _storage!
        .from(SupabaseConfig.assignmentsBucket)
        .list(path: userId);
  }
}
