class HigherStudyProgram {
  final String id;
  final String universityName;
  final String country;
  final String city;
  final String degreeType; // MS, MSc, MEng, PhD
  final String programTitle;
  final List<String> specializations;
  final List<String> researchAreas;
  final String academicPrerequisites;
  final String englishRequirements; // IELTS / TOEFL
  final String greRequirement;
  final String tuitionFees;
  final String fundingPossibilities; // TA, RA, Waivers
  final String applicationDeadline;
  final String officialUrl;
  final String verificationDate;

  const HigherStudyProgram({
    required this.id,
    required this.universityName,
    required this.country,
    required this.city,
    required this.degreeType,
    required this.programTitle,
    required this.specializations,
    required this.researchAreas,
    required this.academicPrerequisites,
    required this.englishRequirements,
    required this.greRequirement,
    required this.tuitionFees,
    required this.fundingPossibilities,
    required this.applicationDeadline,
    required this.officialUrl,
    required this.verificationDate,
  });
}
