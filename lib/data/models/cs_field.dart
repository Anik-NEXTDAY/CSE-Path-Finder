import 'market_link.dart';
export 'market_link.dart';

class CSField {
  final String id;
  final String name;
  final String category;
  final String icon;
  final String shortSummary;
  final String whatProfessionalsDo;
  final List<String> realWorldApplications;
  final List<String> foundationalKnowledge;
  final List<String> programmingLanguages;
  final List<String> frameworksAndTools;
  final String mathRequirements;
  final List<String> universitySubjects;
  final List<String> beginnerSkills;
  final List<String> intermediateSkills;
  final List<String> advancedSkills;
  final List<String> learningResources;
  final List<String> beginnerProjects;
  final List<String> advancedProjects;
  final List<String> researchPossibilities;
  final List<String> careerProgression;
  final List<String> relatedFields;
  final List<CSSubField> subFields;

  const CSField({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.shortSummary,
    required this.whatProfessionalsDo,
    required this.realWorldApplications,
    required this.foundationalKnowledge,
    required this.programmingLanguages,
    required this.frameworksAndTools,
    required this.mathRequirements,
    required this.universitySubjects,
    required this.beginnerSkills,
    required this.intermediateSkills,
    required this.advancedSkills,
    required this.learningResources,
    required this.beginnerProjects,
    required this.advancedProjects,
    required this.researchPossibilities,
    required this.careerProgression,
    required this.relatedFields,
    this.subFields = const [],
  });
}

class CSSubField {
  final String id;
  final String name;
  final String description;
  final List<String> keyTechnologies;
  final List<String> targetRoles;
  final List<String> pros;
  final List<String> cons;
  final List<MarketLink> marketLinks;

  const CSSubField({
    required this.id,
    required this.name,
    required this.description,
    required this.keyTechnologies,
    required this.targetRoles,
    this.pros = const [],
    this.cons = const [],
    this.marketLinks = const [],
  });
}
