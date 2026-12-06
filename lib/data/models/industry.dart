class Industry {
  final String id;
  final String name;
  final String icon;
  final String tagline;
  final String howTechIsUsed;
  final String whyITProsAreNeeded;
  final List<String> existingRoles;
  final List<String> whatProfessionalsDo;
  final List<String> technologiesUsed;
  final List<String> requiredTechnicalSkills;
  final List<String> requiredNonTechnicalSkills;
  final List<String> industrySpecificKnowledge;
  final String qualificationsAndExperience;
  final String careerProgression;

  const Industry({
    required this.id,
    required this.name,
    required this.icon,
    required this.tagline,
    required this.howTechIsUsed,
    required this.whyITProsAreNeeded,
    required this.existingRoles,
    required this.whatProfessionalsDo,
    required this.technologiesUsed,
    required this.requiredTechnicalSkills,
    required this.requiredNonTechnicalSkills,
    required this.industrySpecificKnowledge,
    required this.qualificationsAndExperience,
    required this.careerProgression,
  });
}
