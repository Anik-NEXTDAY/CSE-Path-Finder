import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cse_pathfinder/data/models/document_model.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/app_notification.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';
import 'package:cse_pathfinder/data/services/supabase_auth_service.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';

class DocumentProvider extends ChangeNotifier {
  List<DocumentModel> _documents = [];
  bool _isLoading = true;

  // Maximum allowed file size: 25 MB
  static const int maxFileSizeBytes = 25 * 1024 * 1024;

  // Supported Extensions and MIME types
  static const Map<String, String> supportedMimeTypes = {
    'pdf': 'application/pdf',
    'doc': 'application/msword',
    'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'ppt': 'application/vnd.ms-powerpoint',
    'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'xls': 'application/vnd.ms-excel',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'webp': 'image/webp',
    'txt': 'text/plain',
    'md': 'text/markdown',
    'csv': 'text/csv',
    'json': 'application/json',
    'html': 'text/html',
    'css': 'text/css',
    'js': 'application/javascript',
    'dart': 'text/plain',
    'py': 'text/plain',
    'java': 'text/plain',
    'c': 'text/plain',
    'cpp': 'text/plain',
    'zip': 'application/zip',
    'rar': 'application/vnd.rar',
    '7z': 'application/x-7z-compressed',
    'tar': 'application/x-tar',
    'gz': 'application/gzip',
  };

  List<DocumentModel> get documents => _documents;
  bool get isLoading => _isLoading;

  DocumentProvider() {
    _load();
    if (SupabaseAuthService.isInitialized) {
      SupabaseAuthService.authStateChanges.listen((data) {
        if (data.session != null) {
          syncFromSupabase();
        }
      });
    }
  }

  Future<void> _load() async {
    _documents = await StorageService.loadDocuments();
    if (SupabaseAuthService.isInitialized &&
        Supabase.instance.client.auth.currentUser != null) {
      await syncFromSupabase();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> syncFromSupabase() async {
    if (!SupabaseAuthService.isInitialized) return;
    if (Supabase.instance.client.auth.currentUser == null) return;
    try {
      final rows = await Supabase.instance.client
          .from('documents')
          .select()
          .order('created_at', ascending: false);

      final rawRows = List<Map<String, dynamic>>.from(rows);
      final Map<String, Map<String, dynamic>> profileByRoleId = {};
      try {
        final profileRows = await Supabase.instance.client
            .from('profiles')
            .select('student_id, teacher_id, admin_id, name, official_email');
        for (final p in List<Map<String, dynamic>>.from(profileRows)) {
          for (final key in ['student_id', 'teacher_id', 'admin_id']) {
            final val = p[key]?.toString().trim().toUpperCase() ?? '';
            if (val.isNotEmpty) profileByRoleId[val] = p;
          }
        }
      } catch (_) {}

      final synced = <DocumentModel>[];
      for (final r in rawRows) {
        final senderRole = UserRole.values.firstWhere(
          (role) => role.name == r['sender_role']?.toString(),
          orElse: () => UserRole.student,
        );
        final recipientRole = UserRole.values.firstWhere(
          (role) => role.name == r['recipient_role']?.toString(),
          orElse: () => UserRole.student,
        );
        final senderId = r['sender_id']?.toString() ?? '';
        final recipientId = r['recipient_id']?.toString() ?? 'ALL';
        final senderProf = profileByRoleId[senderId.trim().toUpperCase()];
        final recipProf = recipientId == 'ALL'
            ? null
            : profileByRoleId[recipientId.trim().toUpperCase()];

        final resolvedSenderName = AccountProvider.safeDisplayName(
          senderProf?['name']?.toString(),
          email: senderProf?['official_email']?.toString(),
          fallback: AccountProvider.safeDisplayName(
            r['sender_name']?.toString(),
            fallback: senderRole == UserRole.teacher
                ? 'Faculty Member'
                : (senderRole == UserRole.admin ? 'Administrator' : 'Student'),
          ),
        );
        final resolvedRecipName = recipientId == 'ALL'
            ? (r['recipient_name']?.toString() ?? 'All Students')
            : AccountProvider.safeDisplayName(
                recipProf?['name']?.toString(),
                email: recipProf?['official_email']?.toString(),
                fallback: AccountProvider.safeDisplayName(
                  r['recipient_name']?.toString(),
                  fallback: recipientRole == UserRole.teacher
                      ? 'Faculty Member'
                      : (recipientRole == UserRole.admin ? 'Administrator' : 'Student'),
                ),
              );

        synced.add(
          DocumentModel(
            id: r['id']?.toString() ?? '',
            title: r['title']?.toString() ?? '',
            fileName: r['file_name']?.toString() ?? '',
            fileType: r['file_type']?.toString() ?? 'PDF',
            mimeType: r['mime_type']?.toString() ?? 'application/pdf',
            fileSizeBytes: (r['file_size_bytes'] is int)
                ? r['file_size_bytes'] as int
                : int.tryParse(r['file_size_bytes']?.toString() ?? '0') ?? 0,
            senderId: senderId,
            senderName: resolvedSenderName,
            senderRole: senderRole,
            recipientId: recipientId,
            recipientName: resolvedRecipName,
            recipientRole: recipientRole,
            category: DocumentCategory.values.firstWhere(
              (c) => c.name == r['category']?.toString(),
              orElse: () => DocumentCategory.generalDocument,
            ),
            semester: (r['semester'] is int) ? r['semester'] as int : 1,
            institution: r['institution']?.toString() ?? 'Department of CSE',
            department: r['department']?.toString() ?? 'Computer Science & Engineering',
            message: r['message']?.toString() ?? '',
            uploadedAt: r['created_at'] != null
                ? DateTime.tryParse(r['created_at'].toString()) ?? DateTime.now()
                : DateTime.now(),
            downloadCount: (r['download_count'] is int) ? r['download_count'] as int : 0,
            isArchived: r['is_archived'] == true,
            storagePath: r['storage_path']?.toString() ?? '',
          ),
        );
      }

      _documents = synced;
      await StorageService.saveDocuments(_documents);
      notifyListeners();
    } catch (e) {
      debugPrint('DocumentProvider syncFromSupabase error: $e');
    }
  }

  // Upload and Exchange Academic Document
  Future<DocumentModel> uploadDocument({
    required String title,
    required String fileName,
    required String fileType,
    required int fileSizeBytes,
    required String senderId,
    required String senderName,
    required UserRole senderRole,
    required String recipientId,
    required String recipientName,
    required UserRole recipientRole,
    DocumentCategory category = DocumentCategory.generalDocument,
    int semester = 1,
    String institution = 'Department of CSE',
    String department = 'Computer Science & Engineering',
    String message = '',
    AccountProvider? accountProvider,
    String? storagePath,
  }) async {
    // 1. File Size Validation
    if (fileSizeBytes > maxFileSizeBytes) {
      throw Exception('File size exceeds the 25 MB maximum limit ($fileSizeBytes bytes).');
    }

    // 2. MIME & Extension Validation
    final ext = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : fileType.toLowerCase();
    final mimeType = supportedMimeTypes[ext] ?? 'application/octet-stream';

    final now = DateTime.now();
    final docId = 'DOC-${now.year}-${(now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0')}';

    final document = DocumentModel(
      id: docId,
      title: title.trim(),
      fileName: fileName.trim(),
      fileType: ext.toUpperCase(),
      mimeType: mimeType,
      fileSizeBytes: fileSizeBytes,
      senderId: senderId,
      senderName: senderName,
      senderRole: senderRole,
      recipientId: recipientId,
      recipientName: recipientName,
      recipientRole: recipientRole,
      category: category,
      semester: semester,
      institution: institution,
      department: department,
      message: message.trim(),
      uploadedAt: now,
      downloadCount: 0,
      isArchived: false,
      storagePath: storagePath ?? 'storage/docs/$docId/$fileName',
    );

    _documents.insert(0, document);
    await StorageService.saveDocuments(_documents);

    if (SupabaseAuthService.isInitialized) {
      final supaUser = Supabase.instance.client.auth.currentUser;
      if (supaUser != null) {
        try {
          await Supabase.instance.client.from('documents').upsert({
            'id': document.id,
            'sender_user_id': supaUser.id,
            'sender_id': document.senderId,
            'sender_name': document.senderName,
            'sender_role': document.senderRole.name,
            'recipient_id': document.recipientId,
            'recipient_name': document.recipientName,
            'recipient_role': document.recipientRole.name,
            'title': document.title,
            'file_name': document.fileName,
            'file_type': document.fileType,
            'mime_type': document.mimeType,
            'file_size_bytes': document.fileSizeBytes,
            'storage_path': document.storagePath,
            'category': document.category.name,
            'semester': document.semester,
            'institution': document.institution,
            'department': document.department,
            'message': document.message,
            'download_count': document.downloadCount,
            'is_archived': document.isArchived,
            'created_at': document.uploadedAt.toIso8601String(),
          });
        } catch (e) {
          debugPrint('Supabase insert document error: $e');
        }
      }
    }

    // Notify Recipient if not broadcast
    if (accountProvider != null) {
      if (recipientId != 'ALL') {
        await accountProvider.addNotification(
          recipientId: recipientId,
          title: 'New Document Received',
          message: '$senderName sent you a document: "$title" (${document.formattedFileSize})',
          type: NotificationType.assignmentSubmitted,
          targetId: document.id,
        );
      }

      await accountProvider.addAuditLog(
        action: 'DOCUMENT_EXCHANGED',
        details: '$senderName exchanged "$title" ($fileName) with $recipientName (Sem $semester)',
        targetId: document.id,
        targetName: document.title,
      );
    }

    notifyListeners();
    return document;
  }

  // Download Simulation
  Future<bool> recordDownload(String documentId) async {
    final idx = _documents.indexWhere((d) => d.id == documentId);
    if (idx != -1) {
      _documents[idx].downloadCount += 1;
      await StorageService.saveDocuments(_documents);
      if (SupabaseAuthService.isInitialized &&
          Supabase.instance.client.auth.currentUser != null) {
        try {
          await Supabase.instance.client
              .from('documents')
              .update({'download_count': _documents[idx].downloadCount})
              .eq('id', documentId);
        } catch (_) {}
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  // Toggle Archive Status
  Future<void> toggleArchive(String documentId) async {
    final idx = _documents.indexWhere((d) => d.id == documentId);
    if (idx != -1) {
      _documents[idx].isArchived = !_documents[idx].isArchived;
      await StorageService.saveDocuments(_documents);
      if (SupabaseAuthService.isInitialized &&
          Supabase.instance.client.auth.currentUser != null) {
        try {
          await Supabase.instance.client
              .from('documents')
              .update({'is_archived': _documents[idx].isArchived})
              .eq('id', documentId);
        } catch (_) {}
      }
      notifyListeners();
    }
  }

  // Delete Document
  Future<void> deleteDocument(String documentId) async {
    _documents.removeWhere((d) => d.id == documentId);
    await StorageService.saveDocuments(_documents);
    if (SupabaseAuthService.isInitialized &&
        Supabase.instance.client.auth.currentUser != null) {
      try {
        await Supabase.instance.client
            .from('documents')
            .delete()
            .eq('id', documentId);
      } catch (_) {}
    }
    notifyListeners();
  }

  // Filter Methods
  List<DocumentModel> getSentDocuments(String senderId, {int? semester, DocumentCategory? category}) {
    return _documents.where((d) {
      if (d.senderId != senderId) return false;
      if (d.isArchived) return false;
      if (semester != null && d.semester != semester) return false;
      if (category != null && d.category != category) return false;
      return true;
    }).toList();
  }

  List<DocumentModel> getReceivedDocuments(String recipientId, {int? semester, DocumentCategory? category}) {
    return _documents.where((d) {
      final matchesRecipient = d.recipientId == recipientId || d.recipientId == 'ALL';
      if (!matchesRecipient) return false;
      if (d.isArchived) return false;
      if (semester != null && d.semester != semester) return false;
      if (category != null && d.category != category) return false;
      return true;
    }).toList();
  }

  List<DocumentModel> getStudyMaterials({int? semester}) {
    return _documents.where((d) {
      if (d.category != DocumentCategory.studyMaterial) return false;
      if (d.isArchived) return false;
      if (semester != null && d.semester != semester) return false;
      return true;
    }).toList();
  }

  List<DocumentModel> getAssignmentAttachments({int? semester}) {
    return _documents.where((d) {
      final isAsn = d.category == DocumentCategory.assignmentAttachment ||
          d.category == DocumentCategory.studentSubmission;
      if (!isAsn) return false;
      if (d.isArchived) return false;
      if (semester != null && d.semester != semester) return false;
      return true;
    }).toList();
  }

  List<DocumentModel> getArchivedDocuments(String userId) {
    return _documents.where((d) {
      final belongs = d.senderId == userId || d.recipientId == userId;
      return belongs && d.isArchived;
    }).toList();
  }

  List<DocumentModel> getAllDocumentsForAdmin({int? semester, String? institution}) {
    return _documents.where((d) {
      if (semester != null && d.semester != semester) return false;
      if (institution != null && institution.isNotEmpty && d.institution != institution) return false;
      return true;
    }).toList();
  }

  List<int> getAvailableSemesters() {
    final sems = _documents.map((d) => d.semester).toSet().toList();
    sems.sort();
    return sems;
  }
}
