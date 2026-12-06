class UserProjectRecord {
  final String id;
  final String projectTitle;
  final String track;
  final String repoUrl;
  final String liveDemoUrl;
  final String notes;
  final DateTime completionDate;

  UserProjectRecord({
    required this.id,
    required this.projectTitle,
    required this.track,
    required this.repoUrl,
    required this.liveDemoUrl,
    required this.notes,
    required this.completionDate,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectTitle': projectTitle,
    'track': track,
    'repoUrl': repoUrl,
    'liveDemoUrl': liveDemoUrl,
    'notes': notes,
    'completionDate': completionDate.toIso8601String(),
  };

  factory UserProjectRecord.fromJson(Map<String, dynamic> json) => UserProjectRecord(
    id: json['id'] ?? '',
    projectTitle: json['projectTitle'] ?? '',
    track: json['track'] ?? '',
    repoUrl: json['repoUrl'] ?? '',
    liveDemoUrl: json['liveDemoUrl'] ?? '',
    notes: json['notes'] ?? '',
    completionDate: json['completionDate'] != null 
        ? DateTime.parse(json['completionDate']) 
        : DateTime.now(),
  );
}

class UserProfile {
  String name;
  String email;
  String academicLevel; // High School, 1st Year CSE, Undergrad Year 2-3, Graduating, Self-Learner
  int semester; // 1 to 8
  String targetCareerRole;
  int weeklyStudyHours;
  Set<String> bookmarkedRoleIds;
  Set<String> bookmarkedScholarshipIds;
  Set<String> bookmarkedGovFacilityIds;
  Set<String> completedChallengeIds;
  List<UserProjectRecord> loggedProjects;
  Map<String, String> skillProficiencies; // skillName -> enum string

  UserProfile({
    required this.name,
    required this.email,
    required this.academicLevel,
    required this.semester,
    required this.targetCareerRole,
    required this.weeklyStudyHours,
    Set<String>? bookmarkedRoleIds,
    Set<String>? bookmarkedScholarshipIds,
    Set<String>? bookmarkedGovFacilityIds,
    Set<String>? completedChallengeIds,
    List<UserProjectRecord>? loggedProjects,
    Map<String, String>? skillProficiencies,
  })  : bookmarkedRoleIds = bookmarkedRoleIds ?? {},
        bookmarkedScholarshipIds = bookmarkedScholarshipIds ?? {},
        bookmarkedGovFacilityIds = bookmarkedGovFacilityIds ?? {},
        completedChallengeIds = completedChallengeIds ?? {},
        loggedProjects = loggedProjects ?? [],
        skillProficiencies = skillProficiencies ?? {};

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'academicLevel': academicLevel,
    'semester': semester,
    'targetCareerRole': targetCareerRole,
    'weeklyStudyHours': weeklyStudyHours,
    'bookmarkedRoleIds': bookmarkedRoleIds.toList(),
    'bookmarkedScholarshipIds': bookmarkedScholarshipIds.toList(),
    'bookmarkedGovFacilityIds': bookmarkedGovFacilityIds.toList(),
    'completedChallengeIds': completedChallengeIds.toList(),
    'loggedProjects': loggedProjects.map((p) => p.toJson()).toList(),
    'skillProficiencies': skillProficiencies,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] ?? 'Explorer',
    email: json['email'] ?? 'student@csepathfinder.org',
    academicLevel: json['academicLevel'] ?? '1st Year CSE',
    semester: json['semester'] ?? 1,
    targetCareerRole: json['targetCareerRole'] ?? 'Software Engineer',
    weeklyStudyHours: json['weeklyStudyHours'] ?? 15,
    bookmarkedRoleIds: Set<String>.from(json['bookmarkedRoleIds'] ?? []),
    bookmarkedScholarshipIds: Set<String>.from(json['bookmarkedScholarshipIds'] ?? []),
    bookmarkedGovFacilityIds: Set<String>.from(json['bookmarkedGovFacilityIds'] ?? []),
    completedChallengeIds: Set<String>.from(json['completedChallengeIds'] ?? []),
    loggedProjects: (json['loggedProjects'] as List<dynamic>?)
        ?.map((p) => UserProjectRecord.fromJson(p as Map<String, dynamic>))
        .toList() ?? [],
    skillProficiencies: Map<String, String>.from(json['skillProficiencies'] ?? {}),
  );

  static UserProfile defaultProfile() => UserProfile(
    name: '',
    email: '',
    academicLevel: '1st Year CSE',
    semester: 1,
    targetCareerRole: 'Software Engineer',
    weeklyStudyHours: 15,
  );
}
