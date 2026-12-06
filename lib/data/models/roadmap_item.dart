class RoadmapMilestone {
  final String id;
  final String title;
  final String type; // 'curriculum', 'industry', 'project', 'certification', 'research'
  final String description;
  final List<String> keyTopics;
  final String estimatedHours;
  final bool isCompleted;

  const RoadmapMilestone({
    required this.id,
    required this.title,
    required this.type,
    required this.description,
    required this.keyTopics,
    required this.estimatedHours,
    this.isCompleted = false,
  });

  RoadmapMilestone copyWith({bool? isCompleted}) {
    return RoadmapMilestone(
      id: id,
      title: title,
      type: type,
      description: description,
      keyTopics: keyTopics,
      estimatedHours: estimatedHours,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class SemesterBlock {
  final int semesterNumber; // 1 to 8
  final String semesterName; // e.g. "Year 1 - Semester 1 (Foundations)"
  final String coreTheme;
  final List<RoadmapMilestone> universityCurriculum;
  final List<RoadmapMilestone> industryPracticalSkills;
  final List<String> targetProjects;
  final List<String> careerMilestones;

  const SemesterBlock({
    required this.semesterNumber,
    required this.semesterName,
    required this.coreTheme,
    required this.universityCurriculum,
    required this.industryPracticalSkills,
    required this.targetProjects,
    required this.careerMilestones,
  });
}

class PersonalizedRoadmap {
  final String targetCareer;
  final String currentAcademicLevel;
  final int startingSemester;
  final int weeklyHours;
  final List<SemesterBlock> semesters;

  const PersonalizedRoadmap({
    required this.targetCareer,
    required this.currentAcademicLevel,
    required this.startingSemester,
    required this.weeklyHours,
    required this.semesters,
  });
}
