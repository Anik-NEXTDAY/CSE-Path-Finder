enum UserRole { student, teacher, admin }

enum VerificationStatus { notVerified, pending, verified, rejected, expired }

class UserAccount {
  final String id;
  UserRole role;
  String name;
  String email;
  String? avatarUrl;
  String passwordHash;

  // Multi-Role Support & Permissions
  List<UserRole> authorizedRoles;
  UserRole activeRole;
  bool isActive;

  // Email Verification
  bool isEmailVerified;
  DateTime? emailVerifiedAt;
  String? verificationOtp;
  DateTime? otpExpiresAt;
  DateTime? otpSentAt;

  // Student specific
  String studentId; // e.g. CSE-STU-10001
  String academicLevel; // 1st Year CSE, Undergrad, etc.
  int semester; // 1 to 8+
  String department; // Department of CSE
  String academicYear; // e.g. 2025-2026
  String targetCareerRole;
  int weeklyStudyHours;
  String studentInstitution;

  // Teacher specific
  String teacherId; // e.g. CSE-TEA-10025
  String designation; // e.g. Associate Professor, Lead Architect
  String institution; // e.g. Dept of CSE, BUET
  String officialEmail;
  List<String> expertise; // AI, Machine Learning, Systems, etc.
  String qualifications; // Ph.D in Computer Science, etc.
  String bio;
  VerificationStatus verificationStatus;
  DateTime? verifiedAt;
  String? rejectionReason;
  String? verificationNotes;

  // Administrator specific
  String adminId; // e.g. CSE-ADM-10001
  String adminDesignation; // e.g. Senior Academic Administrator
  List<String> adminPermissions;

  UserAccount({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.passwordHash = '',
    List<UserRole>? authorizedRoles,
    UserRole? activeRole,
    this.isActive = true,
    this.isEmailVerified = true,
    this.emailVerifiedAt,
    this.verificationOtp,
    this.otpExpiresAt,
    this.otpSentAt,
    required this.studentId,
    this.academicLevel = '1st Year CSE',
    this.semester = 1,
    this.department = 'Department of Computer Science & Engineering',
    this.academicYear = '2025-2026',
    this.targetCareerRole = 'Software Engineer',
    this.weeklyStudyHours = 15,
    this.studentInstitution = 'Department of CSE',
    required this.teacherId,
    this.designation = 'Faculty Member',
    this.institution = 'CSE Department',
    this.officialEmail = '',
    List<String>? expertise,
    this.qualifications = 'M.Sc / B.Sc in CSE',
    this.bio = 'Passionate computer science educator and career mentor.',
    this.verificationStatus = VerificationStatus.notVerified,
    this.verifiedAt,
    this.rejectionReason,
    this.verificationNotes,
    this.adminId = '',
    this.adminDesignation = 'Academic Administrator',
    List<String>? adminPermissions,
  })  : authorizedRoles = authorizedRoles ?? [role],
        activeRole = activeRole ?? role,
        expertise = expertise ?? ['Software Engineering', 'Algorithms'],
        adminPermissions = adminPermissions ?? [
          'users.manage',
          'teachers.verify',
          'assignments.oversight',
          'documents.oversight',
          'roles.grant',
        ];

  bool get isStudent => activeRole == UserRole.student;
  bool get isTeacher => activeRole == UserRole.teacher;
  bool get isAdmin => activeRole == UserRole.admin;
  bool get isVerifiedTeacher => isTeacher && verificationStatus == VerificationStatus.verified;

  // Role Switching & Authorization Helpers
  bool get isDualRole => authorizedRoles.length > 1;
  bool get canAccessAdmin => authorizedRoles.contains(UserRole.admin);
  bool get canAccessTeacher => authorizedRoles.contains(UserRole.teacher);
  bool get canAccessStudent => authorizedRoles.contains(UserRole.student);

  bool hasRole(UserRole r) => authorizedRoles.contains(r);
  bool canSwitchTo(UserRole r) => authorizedRoles.contains(r) && activeRole != r;

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.name,
        'name': name,
        'email': email,
        'avatarUrl': avatarUrl,
        'passwordHash': passwordHash,
        'authorizedRoles': authorizedRoles.map((r) => r.name).toList(),
        'activeRole': activeRole.name,
        'isActive': isActive,
        'isEmailVerified': isEmailVerified,
        'emailVerifiedAt': emailVerifiedAt?.toIso8601String(),
        'verificationOtp': verificationOtp,
        'otpExpiresAt': otpExpiresAt?.toIso8601String(),
        'otpSentAt': otpSentAt?.toIso8601String(),
        'studentId': studentId,
        'academicLevel': academicLevel,
        'semester': semester,
        'department': department,
        'academicYear': academicYear,
        'targetCareerRole': targetCareerRole,
        'weeklyStudyHours': weeklyStudyHours,
        'studentInstitution': studentInstitution,
        'teacherId': teacherId,
        'designation': designation,
        'institution': institution,
        'officialEmail': officialEmail,
        'expertise': expertise,
        'qualifications': qualifications,
        'bio': bio,
        'verificationStatus': verificationStatus.name,
        'verifiedAt': verifiedAt?.toIso8601String(),
        'rejectionReason': rejectionReason,
        'verificationNotes': verificationNotes,
        'adminId': adminId,
        'adminDesignation': adminDesignation,
        'adminPermissions': adminPermissions,
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    final parsedRole = UserRole.values.firstWhere(
      (r) => r.name == json['role'],
      orElse: () => UserRole.student,
    );

    List<UserRole> parsedAuthorizedRoles;
    if (json['authorizedRoles'] != null && json['authorizedRoles'] is List) {
      parsedAuthorizedRoles = (json['authorizedRoles'] as List)
          .map((item) => UserRole.values.firstWhere(
                (r) => r.name == item,
                orElse: () => parsedRole,
              ))
          .toSet()
          .toList();
    } else {
      parsedAuthorizedRoles = [parsedRole];
    }

    final parsedActiveRole = UserRole.values.firstWhere(
      (r) => r.name == json['activeRole'],
      orElse: () => parsedRole,
    );

    return UserAccount(
      id: json['id'] ?? '',
      role: parsedRole,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatarUrl: json['avatarUrl'],
      passwordHash: json['passwordHash'] ?? '',
      authorizedRoles: parsedAuthorizedRoles,
      activeRole: parsedActiveRole,
      isActive: json['isActive'] ?? true,
      isEmailVerified: json['isEmailVerified'] ?? false,
      emailVerifiedAt: json['emailVerifiedAt'] != null ? DateTime.tryParse(json['emailVerifiedAt']) : null,
      verificationOtp: json['verificationOtp'],
      otpExpiresAt: json['otpExpiresAt'] != null ? DateTime.tryParse(json['otpExpiresAt']) : null,
      otpSentAt: json['otpSentAt'] != null ? DateTime.tryParse(json['otpSentAt']) : null,
      studentId: json['studentId'] ?? '',
      academicLevel: json['academicLevel'] ?? '1st Year CSE',
      semester: json['semester'] ?? 1,
      department: json['department'] ?? 'Department of Computer Science & Engineering',
      academicYear: json['academicYear'] ?? '2025-2026',
      targetCareerRole: json['targetCareerRole'] ?? 'Software Engineer',
      weeklyStudyHours: json['weeklyStudyHours'] ?? 15,
      studentInstitution: json['studentInstitution'] ?? 'Department of CSE',
      teacherId: json['teacherId'] ?? '',
      designation: json['designation'] ?? 'Faculty Member',
      institution: json['institution'] ?? 'Department of CSE',
      officialEmail: json['officialEmail'] ?? '',
      expertise: List<String>.from(json['expertise'] ?? ['Software Engineering', 'Algorithms']),
      qualifications: json['qualifications'] ?? 'M.Sc / B.Sc in CSE',
      bio: json['bio'] ?? 'Passionate computer science educator and career mentor.',
      verificationStatus: VerificationStatus.values.firstWhere(
        (v) => v.name == json['verificationStatus'],
        orElse: () => VerificationStatus.notVerified,
      ),
      verifiedAt: json['verifiedAt'] != null ? DateTime.tryParse(json['verifiedAt']) : null,
      rejectionReason: json['rejectionReason'],
      verificationNotes: json['verificationNotes'],
      adminId: json['adminId'] ?? '',
      adminDesignation: json['adminDesignation'] ?? 'Academic Administrator',
      adminPermissions: List<String>.from(json['adminPermissions'] ?? [
        'users.manage',
        'teachers.verify',
        'assignments.oversight',
        'documents.oversight',
        'roles.grant',
      ]),
    );
  }

  factory UserAccount.empty() => UserAccount(
        id: '',
        role: UserRole.student,
        name: '',
        email: '',
        studentId: '',
        teacherId: '',
      );
}
