class ProjectIdea {
  final String id;
  final String title;
  final String track; // Software, AI, Cybersecurity, HealthTech, FinTech, IoT, AgriTech
  final String level; // Beginner, Intermediate, Advanced
  final String overview;
  final List<String> learningObjectives;
  final List<String> requiredSkills;
  final List<String> recommendedTechnologies;
  final String expectedOutcome;
  final List<String> implementationMilestones;
  final List<String> possibleExtensions;
  final String portfolioPresentationGuidance;
  final String industryContext; // Healthcare, Banking, Agriculture, etc.

  const ProjectIdea({
    required this.id,
    required this.title,
    required this.track,
    required this.level,
    required this.overview,
    required this.learningObjectives,
    required this.requiredSkills,
    required this.recommendedTechnologies,
    required this.expectedOutcome,
    required this.implementationMilestones,
    required this.possibleExtensions,
    required this.portfolioPresentationGuidance,
    required this.industryContext,
  });
}
