class BangladeshGovFacility {
  final String id;
  final String programName;
  final String governmentOrganization;
  final String category; // Education & Training, Scholarships & Research, Entrepreneurship & Innovation, Public Employment, Overseas Employment Prep
  final String purposeAndBenefits;
  final String eligibleApplicants;
  final String educationRequirements;
  final String ageRequirements;
  final String financialBenefits;
  final String trainingOrFundingCoverage;
  final List<String> applicationDocuments;
  final String applicationProcedures;
  final String applicationDeadline;
  final String currentStatus; // Active, Upcoming, Closed, Archived
  final String officialWebsite;
  final String contactInformation;
  final String lastVerificationDate;

  const BangladeshGovFacility({
    required this.id,
    required this.programName,
    required this.governmentOrganization,
    required this.category,
    required this.purposeAndBenefits,
    required this.eligibleApplicants,
    required this.educationRequirements,
    required this.ageRequirements,
    required this.financialBenefits,
    required this.trainingOrFundingCoverage,
    required this.applicationDocuments,
    required this.applicationProcedures,
    required this.applicationDeadline,
    required this.currentStatus,
    required this.officialWebsite,
    required this.contactInformation,
    required this.lastVerificationDate,
  });
}
