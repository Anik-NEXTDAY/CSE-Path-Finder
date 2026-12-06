import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cse_pathfinder/core/config/supabase_config.dart';

/// Wraps Supabase Storage for the private `assignments` bucket.
/// All downloads use signed URLs or authenticated byte downloads —
/// the bucket is never made public.
class SupabaseStorageService {
  static const Set<String> pdfExtensions = {'pdf'};
  static const Set<String> imageExtensions = {
    'png',
    'jpg',
    'jpeg',
    'webp',
    'gif',
    'bmp',
  };
  static const Set<String> officeExtensions = {
    'doc',
    'docx',
    'ppt',
    'pptx',
    'xls',
    'xlsx',
  };
  static const Set<String> textCodeExtensions = {
    'txt',
    'md',
    'json',
    'csv',
    'dart',
    'py',
    'java',
    'c',
    'cpp',
    'h',
    'js',
    'ts',
    'html',
    'css',
    'xml',
    'yaml',
    'yml',
    'sql',
    'sh',
    'kt',
  };
  static const Set<String> archiveExtensions = {
    'zip',
    'rar',
    '7z',
    'tar',
    'gz',
  };

  /// Extracts lowercase extension without a leading dot.
  static String extractExtension(String pathOrName) {
    var clean = pathOrName.trim();
    final queryIdx = clean.indexOf('?');
    if (queryIdx != -1) clean = clean.substring(0, queryIdx);
    final fragIdx = clean.indexOf('#');
    if (fragIdx != -1) clean = clean.substring(0, fragIdx);
    final slashIdx = clean.lastIndexOf('/');
    final backIdx = clean.lastIndexOf('\\');
    final sepIdx = slashIdx > backIdx ? slashIdx : backIdx;
    final base = sepIdx != -1 ? clean.substring(sepIdx + 1) : clean;
    final dotIdx = base.lastIndexOf('.');
    if (dotIdx == -1 || dotIdx == base.length - 1) return '';
    return base.substring(dotIdx + 1).toLowerCase();
  }

  /// Extracts a clean display filename, stripping URL query strings and
  /// leading upload timestamps (`1712345678901_`).
  static String displayFileName(String pathOrUrl) {
    var clean = pathOrUrl.trim();
    final queryIdx = clean.indexOf('?');
    if (queryIdx != -1) clean = clean.substring(0, queryIdx);
    final fragIdx = clean.indexOf('#');
    if (fragIdx != -1) clean = clean.substring(0, fragIdx);
    final slashIdx = clean.lastIndexOf('/');
    final backIdx = clean.lastIndexOf('\\');
    final sepIdx = slashIdx > backIdx ? slashIdx : backIdx;
    var base = sepIdx != -1 ? clean.substring(sepIdx + 1) : clean;
    base = base.replaceFirst(RegExp(r'^\d{10,}_'), '');
    return base.isEmpty ? pathOrUrl : base;
  }

  /// Classifies a file extension or filename into a normalized viewer category:
  /// `PDF`, `IMAGE`, `OFFICE`, `ZIP`, `ARCHIVE`, `TEXT`, or `OTHER`.
  static String classifyExtension(String pathOrExt) {
    final ext = pathOrExt.contains('.') ||
            pathOrExt.contains('/') ||
            pathOrExt.contains('\\')
        ? extractExtension(pathOrExt)
        : pathOrExt.trim().toLowerCase();
    if (pdfExtensions.contains(ext)) return 'PDF';
    if (imageExtensions.contains(ext)) return 'IMAGE';
    if (officeExtensions.contains(ext)) return 'OFFICE';
    if (ext == 'zip') return 'ZIP';
    if (archiveExtensions.contains(ext)) return 'ARCHIVE';
    if (textCodeExtensions.contains(ext)) return 'TEXT';
    return 'OTHER';
  }

  /// Whether the file type can be previewed or inspected directly inside the app.
  static bool isViewableInApp(String pathOrName) {
    final kind = classifyExtension(pathOrName);
    return kind != 'OTHER';
  }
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
    if (storagePath.startsWith('http://') ||
        storagePath.startsWith('https://')) {
      return storagePath;
    }
    if (_storage == null) return storagePath;
    return await _storage!
        .from(SupabaseConfig.assignmentsBucket)
        .createSignedUrl(storagePath, SupabaseConfig.signedUrlExpirySeconds);
  }

  /// Downloads raw file bytes from a local file path, HTTP(S) URL, or the
  /// private Supabase Storage `assignments` bucket using the active session.
  static Future<Uint8List?> downloadFileBytes(String pathOrUrl) async {
    final target = pathOrUrl.trim();
    if (target.isEmpty) return null;

    // 1. Direct HTTP(S) URL
    if (target.startsWith('http://') || target.startsWith('https://')) {
      try {
        final response = await http
            .get(Uri.parse(target))
            .timeout(const Duration(seconds: 30));
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return response.bodyBytes;
        }
      } catch (_) {}
      return null;
    }

    // 2. Local file path (for newly uploaded / cached local files)
    try {
      final localFile = File(target);
      if (await localFile.exists()) {
        return await localFile.readAsBytes();
      }
    } catch (_) {}

    // 3. Private Supabase Storage object path (authenticated teacher/student)
    if (_storage != null) {
      try {
        return await _storage!
            .from(SupabaseConfig.assignmentsBucket)
            .download(target);
      } catch (_) {}
    }
    return null;
  }

  /// Downloads and saves [pathOrUrl] (or [preloadedBytes]) to device storage
  /// so both teachers and students can save documents and project archives.
  static Future<File?> downloadToDevice({
    required String pathOrUrl,
    String? fileName,
    Uint8List? preloadedBytes,
  }) async {
    final bytes = preloadedBytes ?? await downloadFileBytes(pathOrUrl);
    if (bytes == null) return null;

    var safeName = displayFileName(
      (fileName != null && fileName.trim().isNotEmpty) ? fileName : pathOrUrl,
    ).replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    if (safeName.isEmpty) safeName = 'downloaded_file';

    final candidateDirs = <Directory>[];
    if (Platform.isAndroid) {
      candidateDirs.add(Directory('/storage/emulated/0/Download'));
    }
    try {
      final dlDir = await getDownloadsDirectory();
      if (dlDir != null) candidateDirs.add(dlDir);
    } catch (_) {}
    try {
      final extDir = await getExternalStorageDirectory();
      if (extDir != null) candidateDirs.add(extDir);
    } catch (_) {}
    try {
      final appDocsDir = await getApplicationDocumentsDirectory();
      candidateDirs.add(appDocsDir);
    } catch (_) {}

    for (final baseDir in candidateDirs) {
      try {
        final targetDir = Directory('${baseDir.path}/CSE_Pathfinder');
        if (!await targetDir.exists()) {
          await targetDir.create(recursive: true);
        }
        final outFile = File('${targetDir.path}/$safeName');
        await outFile.writeAsBytes(bytes, flush: true);
        return outFile;
      } catch (_) {
        continue;
      }
    }
    return null;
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
