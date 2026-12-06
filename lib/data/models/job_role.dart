import 'market_link.dart';
export 'market_link.dart';

class JobRole {
  final String id;
  final String title;
  final String category;
  final String experienceLevel; // Entry, Mid, Senior, All
  final String overview;
  final List<String> dailyResponsibilities;
  final List<String> realWorldProblemsSolved;
  final List<String> technicalSkills;
  final List<String> nonTechnicalSkills;
  final List<String> relevantAcademicSubjects;
  final String programmingRequirements;
  final List<String> commonToolsAndPlatforms;
  final List<String> recommendedCertifications;
  final List<String> beginnerProjects;
  final String portfolioRequirements;
  final String internshipAndEntryPrep;
  final List<String> employmentSectors;
  final String bangladeshOpportunities;
  final String internationalOpportunities;
  final String remoteAndFreelancing;
  final String careerGrowth;
  final List<String> pros;
  final List<String> cons;
  final List<MarketLink> marketLinks;

  const JobRole({
    required this.id,
    required this.title,
    required this.category,
    required this.experienceLevel,
    required this.overview,
    required this.dailyResponsibilities,
    required this.realWorldProblemsSolved,
    required this.technicalSkills,
    required this.nonTechnicalSkills,
    required this.relevantAcademicSubjects,
    required this.programmingRequirements,
    required this.commonToolsAndPlatforms,
    required this.recommendedCertifications,
    required this.beginnerProjects,
    required this.portfolioRequirements,
    required this.internshipAndEntryPrep,
    required this.employmentSectors,
    required this.bangladeshOpportunities,
    required this.internationalOpportunities,
    required this.remoteAndFreelancing,
    required this.careerGrowth,
    this.pros = const [],
    this.cons = const [],
    this.marketLinks = const [],
  });
}
