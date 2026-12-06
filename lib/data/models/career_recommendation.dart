class CareerRecommendation {
  final String roleTitle;
  final String category;
  final int matchPercentage;
  final String matchReason;
  final List<String> relatedFields;
  final List<String> skillsToExplore;
  final List<String> suggestedPracticalChallenges;
  final List<String> academicSubjectsToStrengthen;
  final List<String> potentialIndustries;
  final String localOpportunitiesSummary;
  final String internationalOpportunitiesSummary;

  const CareerRecommendation({
    required this.roleTitle,
    required this.category,
    required this.matchPercentage,
    required this.matchReason,
    required this.relatedFields,
    required this.skillsToExplore,
    required this.suggestedPracticalChallenges,
    required this.academicSubjectsToStrengthen,
    required this.potentialIndustries,
    required this.localOpportunitiesSummary,
    required this.internationalOpportunitiesSummary,
  });
}
