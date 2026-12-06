enum SkillProficiency {
  notStarted,
  learning,
  practiced,
  projectExperience,
  confident,
}

extension SkillProficiencyExtension on SkillProficiency {
  String get label {
    switch (this) {
      case SkillProficiency.notStarted:
        return 'Not Started';
      case SkillProficiency.learning:
        return 'Currently Learning';
      case SkillProficiency.practiced:
        return 'Practiced';
      case SkillProficiency.projectExperience:
        return 'Project Experience';
      case SkillProficiency.confident:
        return 'Confident';
    }
  }

  double get scoreWeight {
    switch (this) {
      case SkillProficiency.notStarted:
        return 0.0;
      case SkillProficiency.learning:
        return 0.25;
      case SkillProficiency.practiced:
        return 0.55;
      case SkillProficiency.projectExperience:
        return 0.85;
      case SkillProficiency.confident:
        return 1.0;
    }
  }
}

class SkillRequirement {
  final String skillName;
  final String category;
  final bool isCore;
  final String practicalImportance;
  SkillProficiency currentProficiency;

  SkillRequirement({
    required this.skillName,
    required this.category,
    required this.isCore,
    required this.practicalImportance,
    this.currentProficiency = SkillProficiency.notStarted,
  });
}
