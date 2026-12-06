import 'package:flutter/material.dart';
import 'package:cse_pathfinder/data/models/document_model.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/app_notification.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';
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
    'txt': 'text/plain',
  };

  List<DocumentModel> get documents => _documents;
  bool get isLoading => _isLoading;

  DocumentProvider() {
    _load();
  }

  Future<void> _load() async {
    _documents = await StorageService.loadDocuments();
    _isLoading = false;
    notifyListeners();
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
      notifyListeners();
    }
  }

  // Delete Document
  Future<void> deleteDocument(String documentId) async {
    _documents.removeWhere((d) => d.id == documentId);
    await StorageService.saveDocuments(_documents);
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
