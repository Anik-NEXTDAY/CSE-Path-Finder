class Scholarship {
  final String id;
  final String name;
  final String fundingCountry;
  final String scholarshipProvider;
  final String degreeLevel; // Masters, PhD, Joint Degree, Undergraduate
  final bool isEligibleDuringUndergrad; // Can undergraduate apply now for next intake
  final List<String> eligibleNationalities;
  final String academicRequirements; // Min CGPA etc
  final String workExperienceRequirements;
  final String englishRequirements; // IELTS score etc
  final String fundingCoverage; // Fully Funded, Tuition + Stipend, etc.
  final List<String> applicationDocuments;
  final String applicationPeriod;
  final String currentStatus; // Active, Upcoming, Closed
  final String officialWebsite;
  final String lastVerificationDate;
  final String applicationTips;

  const Scholarship({
    required this.id,
    required this.name,
    required this.fundingCountry,
    required this.scholarshipProvider,
    required this.degreeLevel,
    required this.isEligibleDuringUndergrad,
    required this.eligibleNationalities,
    required this.academicRequirements,
    required this.workExperienceRequirements,
    required this.englishRequirements,
    required this.fundingCoverage,
    required this.applicationDocuments,
    required this.applicationPeriod,
    required this.currentStatus,
    required this.officialWebsite,
    required this.lastVerificationDate,
    required this.applicationTips,
  });
}
