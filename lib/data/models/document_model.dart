import 'package:flutter/material.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';

enum DocumentCategory {
  studyMaterial,
  assignmentAttachment,
  studentSubmission,
  teacherFeedback,
  generalDocument,
}

class DocumentModel {
  final String id;
  final String title;
  final String fileName;
  final String fileType; // PDF, DOCX, PPTX, XLSX, IMAGE, TXT, CODE
  final String mimeType;
  final int fileSizeBytes;
  final String senderId;
  final String senderName;
  final UserRole senderRole;
  final String recipientId; // Student ID, Teacher ID, or 'ALL'
  final String recipientName;
  final UserRole recipientRole;
  final DocumentCategory category;
  final int semester;
  final String institution;
  final String department;
  final String message;
  final DateTime uploadedAt;
  int downloadCount;
  bool isArchived;
  final String storagePath;

  DocumentModel({
    required this.id,
    required this.title,
    required this.fileName,
    required this.fileType,
    this.mimeType = 'application/pdf',
    required this.fileSizeBytes,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.recipientId,
    required this.recipientName,
    required this.recipientRole,
    this.category = DocumentCategory.generalDocument,
    this.semester = 1,
    this.institution = 'Department of CSE',
    this.department = 'Computer Science & Engineering',
    this.message = '',
    required this.uploadedAt,
    this.downloadCount = 0,
    this.isArchived = false,
    this.storagePath = '',
  });

  String get formattedFileSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  IconData get fileIcon {
    final type = fileType.toUpperCase();
    if (type.contains('PDF')) return Icons.picture_as_pdf;
    if (type.contains('DOC')) return Icons.description;
    if (type.contains('PPT')) return Icons.slideshow;
    if (type.contains('XLS')) return Icons.table_chart;
    if (type.contains('PNG') || type.contains('JPG') || type.contains('JPEG') || type.contains('IMAGE')) {
      return Icons.image;
    }
    if (type.contains('ZIP') || type.contains('RAR')) return Icons.folder_zip;
    if (type.contains('CODE') || type.contains('DART') || type.contains('PY') || type.contains('JAVA')) {
      return Icons.code;
    }
    return Icons.insert_drive_file;
  }

  Color get fileColor {
    final type = fileType.toUpperCase();
    if (type.contains('PDF')) return Colors.redAccent;
    if (type.contains('DOC')) return Colors.blueAccent;
    if (type.contains('PPT')) return Colors.orangeAccent;
    if (type.contains('XLS')) return Colors.greenAccent;
    if (type.contains('PNG') || type.contains('JPG') || type.contains('IMAGE')) return Colors.purpleAccent;
    return Colors.tealAccent;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'fileName': fileName,
        'fileType': fileType,
        'mimeType': mimeType,
        'fileSizeBytes': fileSizeBytes,
        'senderId': senderId,
        'senderName': senderName,
        'senderRole': senderRole.name,
        'recipientId': recipientId,
        'recipientName': recipientName,
        'recipientRole': recipientRole.name,
        'category': category.name,
        'semester': semester,
        'institution': institution,
        'department': department,
        'message': message,
        'uploadedAt': uploadedAt.toIso8601String(),
        'downloadCount': downloadCount,
        'isArchived': isArchived,
        'storagePath': storagePath,
      };

  factory DocumentModel.fromJson(Map<String, dynamic> json) => DocumentModel(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        fileName: json['fileName'] ?? '',
        fileType: json['fileType'] ?? 'PDF',
        mimeType: json['mimeType'] ?? 'application/pdf',
        fileSizeBytes: json['fileSizeBytes'] ?? 0,
        senderId: json['senderId'] ?? '',
        senderName: json['senderName'] ?? '',
        senderRole: UserRole.values.firstWhere(
          (r) => r.name == json['senderRole'],
          orElse: () => UserRole.student,
        ),
        recipientId: json['recipientId'] ?? '',
        recipientName: json['recipientName'] ?? '',
        recipientRole: UserRole.values.firstWhere(
          (r) => r.name == json['recipientRole'],
          orElse: () => UserRole.teacher,
        ),
        category: DocumentCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => DocumentCategory.generalDocument,
        ),
        semester: json['semester'] ?? 1,
        institution: json['institution'] ?? 'Department of CSE',
        department: json['department'] ?? 'Computer Science & Engineering',
        message: json['message'] ?? '',
        uploadedAt: json['uploadedAt'] != null
            ? DateTime.parse(json['uploadedAt'])
            : DateTime.now(),
        downloadCount: json['downloadCount'] ?? 0,
        isArchived: json['isArchived'] ?? false,
        storagePath: json['storagePath'] ?? '',
      );
}
