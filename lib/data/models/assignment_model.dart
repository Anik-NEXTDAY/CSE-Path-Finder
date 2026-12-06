enum AssignmentStatus {
  draft,
  submitted,
  underReview,
  revisionRequested,
  reviewed,
  completed,
}

class AssignmentFeedback {
  final String id;
  final String teacherId;
  final String teacherName;
  final String feedbackText;
  final List<String> recommendedResources;
  final List<String> suggestedSkills;
  final List<String> suggestedProjects;
  final String careerGuidance;
  final String? revisionNotes;
  final String? grade; // Optional e.g. 95/100, A+, Excellent
  final DateTime createdAt;

  AssignmentFeedback({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.feedbackText,
    List<String>? recommendedResources,
    List<String>? suggestedSkills,
    List<String>? suggestedProjects,
    this.careerGuidance = '',
    this.revisionNotes,
    this.grade,
    required this.createdAt,
  })  : recommendedResources = recommendedResources ?? [],
        suggestedSkills = suggestedSkills ?? [],
        suggestedProjects = suggestedProjects ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'feedbackText': feedbackText,
        'recommendedResources': recommendedResources,
        'suggestedSkills': suggestedSkills,
        'suggestedProjects': suggestedProjects,
        'careerGuidance': careerGuidance,
        'revisionNotes': revisionNotes,
        'grade': grade,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AssignmentFeedback.fromJson(Map<String, dynamic> json) => AssignmentFeedback(
        id: json['id'] ?? '',
        teacherId: json['teacherId'] ?? '',
        teacherName: json['teacherName'] ?? '',
        feedbackText: json['feedbackText'] ?? '',
        recommendedResources: List<String>.from(json['recommendedResources'] ?? []),
        suggestedSkills: List<String>.from(json['suggestedSkills'] ?? []),
        suggestedProjects: List<String>.from(json['suggestedProjects'] ?? []),
        careerGuidance: json['careerGuidance'] ?? '',
        revisionNotes: json['revisionNotes'],
        grade: json['grade'],
        createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      );
}

class AssignmentModel {
  final String id;
  final String studentId;
  final String studentName;
  final String studentAcademicLevel;
  int semester; // Semester (1 to 8+)
  String institution; // Student's institution
  String department; // Student's department
  String academicYear; // Current academic year
  String assignmentCategory; // e.g. Software Engineering, AI, Systems
  String? teacherId;
  String? teacherName;
  String title;
  String templateType;
  String selectedField;
  String selectedCareerRole;
  String whySelected;
  String learnedSoFar;
  String personalInterests;
  String questionsDifficulties;
  String description;
  List<String> attachments; // simulated filenames/paths e.g. 'project_report.pdf'
  List<String> links; // GitHub / Portfolio links
  AssignmentStatus status;
  String? grade;
  DateTime createdAt;
  DateTime? submittedAt;
  DateTime updatedAt;
  List<AssignmentFeedback> feedbackHistory;

  AssignmentModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.studentAcademicLevel = '1st Year CSE',
    this.semester = 1,
    this.institution = 'Department of CSE',
    this.department = 'Computer Science & Engineering',
    this.academicYear = '2025-2026',
    String? assignmentCategory,
    this.teacherId,
    this.teacherName,
    required this.title,
    this.templateType = 'Custom Assignment',
    this.selectedField = 'Software Engineering',
    this.selectedCareerRole = 'Software Engineer',
    this.whySelected = '',
    this.learnedSoFar = '',
    this.personalInterests = '',
    this.questionsDifficulties = '',
    this.description = '',
    List<String>? attachments,
    List<String>? links,
    this.status = AssignmentStatus.draft,
    this.grade,
    required this.createdAt,
    this.submittedAt,
    required this.updatedAt,
    List<AssignmentFeedback>? feedbackHistory,
  })  : assignmentCategory = assignmentCategory ?? selectedField,
        attachments = attachments ?? [],
        links = links ?? [],
        feedbackHistory = feedbackHistory ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'studentAcademicLevel': studentAcademicLevel,
        'semester': semester,
        'institution': institution,
        'department': department,
        'academicYear': academicYear,
        'assignmentCategory': assignmentCategory,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'title': title,
        'templateType': templateType,
        'selectedField': selectedField,
        'selectedCareerRole': selectedCareerRole,
        'whySelected': whySelected,
        'learnedSoFar': learnedSoFar,
        'personalInterests': personalInterests,
        'questionsDifficulties': questionsDifficulties,
        'description': description,
        'attachments': attachments,
        'links': links,
        'status': status.name,
        'grade': grade,
        'createdAt': createdAt.toIso8601String(),
        'submittedAt': submittedAt?.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'feedbackHistory': feedbackHistory.map((f) => f.toJson()).toList(),
      };

  factory AssignmentModel.fromJson(Map<String, dynamic> json) => AssignmentModel(
        id: json['id'] ?? '',
        studentId: json['studentId'] ?? '',
        studentName: json['studentName'] ?? '',
        studentAcademicLevel: json['studentAcademicLevel'] ?? '1st Year CSE',
        semester: json['semester'] ?? 1,
        institution: json['institution'] ?? 'Department of CSE',
        department: json['department'] ?? 'Computer Science & Engineering',
        academicYear: json['academicYear'] ?? '2025-2026',
        assignmentCategory: json['assignmentCategory'] ?? json['selectedField'] ?? 'Software Engineering',
        teacherId: json['teacherId'],
        teacherName: json['teacherName'],
        title: json['title'] ?? '',
        templateType: json['templateType'] ?? 'Custom Assignment',
        selectedField: json['selectedField'] ?? 'Software Engineering',
        selectedCareerRole: json['selectedCareerRole'] ?? 'Software Engineer',
        whySelected: json['whySelected'] ?? '',
        learnedSoFar: json['learnedSoFar'] ?? '',
        personalInterests: json['personalInterests'] ?? '',
        questionsDifficulties: json['questionsDifficulties'] ?? '',
        description: json['description'] ?? '',
        attachments: List<String>.from(json['attachments'] ?? []),
        links: List<String>.from(json['links'] ?? []),
        status: AssignmentStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => AssignmentStatus.draft,
        ),
        grade: json['grade'],
        createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
        submittedAt: json['submittedAt'] != null ? DateTime.tryParse(json['submittedAt']) : null,
        updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : DateTime.now(),
        feedbackHistory: (json['feedbackHistory'] as List<dynamic>?)
                ?.map((e) => AssignmentFeedback.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
