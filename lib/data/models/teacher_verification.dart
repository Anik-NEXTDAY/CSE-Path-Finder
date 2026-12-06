import 'user_account.dart';

class TeacherVerificationApplication {
  final String id;
  final String teacherId;
  final String teacherName;
  final String institution;
  final String officialEmail;
  final String designation;
  final String qualifications;
  final List<String> documentTitles;
  final String proofDescription;
  VerificationStatus status;
  final DateTime submittedAt;
  DateTime? reviewedAt;
  String? rejectionReason;
  String? adminNotes;
  String? reviewerId;

  TeacherVerificationApplication({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.institution,
    required this.officialEmail,
    required this.designation,
    required this.qualifications,
    required this.documentTitles,
    required this.proofDescription,
    required this.status,
    required this.submittedAt,
    this.reviewedAt,
    this.rejectionReason,
    this.adminNotes,
    this.reviewerId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'institution': institution,
        'officialEmail': officialEmail,
        'designation': designation,
        'qualifications': qualifications,
        'documentTitles': documentTitles,
        'proofDescription': proofDescription,
        'status': status.name,
        'submittedAt': submittedAt.toIso8601String(),
        'reviewedAt': reviewedAt?.toIso8601String(),
        'rejectionReason': rejectionReason,
        'adminNotes': adminNotes,
        'reviewerId': reviewerId,
      };

  factory TeacherVerificationApplication.fromJson(Map<String, dynamic> json) =>
      TeacherVerificationApplication(
        id: json['id'] ?? '',
        teacherId: json['teacherId'] ?? '',
        teacherName: json['teacherName'] ?? '',
        institution: json['institution'] ?? '',
        officialEmail: json['officialEmail'] ?? '',
        designation: json['designation'] ?? '',
        qualifications: json['qualifications'] ?? '',
        documentTitles: List<String>.from(json['documentTitles'] ?? []),
        proofDescription: json['proofDescription'] ?? '',
        status: VerificationStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => VerificationStatus.pending,
        ),
        submittedAt: json['submittedAt'] != null
            ? DateTime.parse(json['submittedAt'])
            : DateTime.now(),
        reviewedAt: json['reviewedAt'] != null
            ? DateTime.tryParse(json['reviewedAt'])
            : null,
        rejectionReason: json['rejectionReason'],
        adminNotes: json['adminNotes'],
        reviewerId: json['reviewerId'],
      );
}
