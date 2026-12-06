enum ConnectionStatus { pending, accepted, rejected }

class TeacherConnection {
  final String id;
  final String studentId;
  final String studentName;
  final String studentEmail;
  final String studentAcademicLevel;
  final String? studentAvatarUrl;
  final String teacherId;
  final String teacherName;
  final String teacherDesignation;
  final String teacherInstitution;
  final bool teacherIsVerified;
  final String? teacherAvatarUrl;
  ConnectionStatus status;
  final String introNote;
  final DateTime createdAt;
  DateTime? respondedAt;

  TeacherConnection({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.studentAcademicLevel,
    this.studentAvatarUrl,
    required this.teacherId,
    required this.teacherName,
    required this.teacherDesignation,
    required this.teacherInstitution,
    this.teacherIsVerified = false,
    this.teacherAvatarUrl,
    required this.status,
    this.introNote = '',
    required this.createdAt,
    this.respondedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'studentEmail': studentEmail,
        'studentAcademicLevel': studentAcademicLevel,
        'studentAvatarUrl': studentAvatarUrl,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'teacherDesignation': teacherDesignation,
        'teacherInstitution': teacherInstitution,
        'teacherIsVerified': teacherIsVerified,
        'teacherAvatarUrl': teacherAvatarUrl,
        'status': status.name,
        'introNote': introNote,
        'createdAt': createdAt.toIso8601String(),
        'respondedAt': respondedAt?.toIso8601String(),
      };

  factory TeacherConnection.fromJson(Map<String, dynamic> json) => TeacherConnection(
        id: json['id'] ?? '',
        studentId: json['studentId'] ?? '',
        studentName: json['studentName'] ?? '',
        studentEmail: json['studentEmail'] ?? '',
        studentAcademicLevel: json['studentAcademicLevel'] ?? '',
        studentAvatarUrl: json['studentAvatarUrl'],
        teacherId: json['teacherId'] ?? '',
        teacherName: json['teacherName'] ?? '',
        teacherDesignation: json['teacherDesignation'] ?? '',
        teacherInstitution: json['teacherInstitution'] ?? '',
        teacherIsVerified: json['teacherIsVerified'] ?? false,
        teacherAvatarUrl: json['teacherAvatarUrl'],
        status: ConnectionStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => ConnectionStatus.pending,
        ),
        introNote: json['introNote'] ?? '',
        createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
        respondedAt: json['respondedAt'] != null ? DateTime.tryParse(json['respondedAt']) : null,
      );
}
