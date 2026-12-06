import 'package:flutter_test/flutter_test.dart';
import 'package:cse_pathfinder/data/repositories/quiz_data.dart';
import 'package:cse_pathfinder/data/repositories/roadmaps_data.dart';
import 'package:cse_pathfinder/data/services/ai_mentor_service.dart';
import 'package:cse_pathfinder/data/repositories/cs_universe_data.dart';
import 'package:cse_pathfinder/data/repositories/job_roles_data.dart';
import 'package:cse_pathfinder/data/repositories/industries_data.dart';
import 'package:cse_pathfinder/data/repositories/scholarships_data.dart';
import 'package:cse_pathfinder/data/repositories/bd_gov_data.dart';

void main() {
  group('CSE Pathfinder Core Unit Tests', () {
    test('CS Universe contains all major computing fields and subfields', () {
      expect(CSUniverseData.fields.length, greaterThanOrEqualTo(5));
      for (var field in CSUniverseData.fields) {
        expect(field.name.isNotEmpty, true);
        expect(field.subFields.isNotEmpty, true);
        expect(field.beginnerProjects.isNotEmpty, true);
        expect(field.careerProgression.isNotEmpty, true);
      }
    });

    test('Job Roles contain comprehensive cross-dimensional properties', () {
      expect(JobRolesData.roles.length, greaterThanOrEqualTo(6));
      for (var role in JobRolesData.roles) {
        expect(role.dailyResponsibilities.isNotEmpty, true);
        expect(role.technicalSkills.isNotEmpty, true);
        expect(role.bangladeshOpportunities.isNotEmpty, true);
        expect(role.internationalOpportunities.isNotEmpty, true);
      }
    });

    test('Industries contain cross-industry tech roles and real-world scenarios', () {
      expect(IndustriesData.industries.length, greaterThanOrEqualTo(8));
      for (var ind in IndustriesData.industries) {
        expect(ind.existingRoles.isNotEmpty, true);
        expect(ind.technologiesUsed.isNotEmpty, true);
        expect(ind.howTechIsUsed.isNotEmpty, true);
      }
    });

    test('Scholarships and BD Gov facilities contain verified dates and sources', () {
      for (var s in ScholarshipsData.scholarships) {
        expect(s.officialWebsite.startsWith('http'), true);
        expect(s.lastVerificationDate.isNotEmpty, true);
      }

      for (var g in BangladeshGovData.facilities) {
        expect(g.officialWebsite.startsWith('http'), true);
        expect(g.lastVerificationDate.isNotEmpty, true);
        expect(g.applicationDocuments.isNotEmpty, true);
      }
    });

    test('Career Assessment Quiz generates Top 5 ranked recommendations', () {
      final mockScores = {
        'software': 12,
        'aiData': 6,
        'cybersecurity': 18,
        'infraDevops': 10,
        'management': 4,
        'research': 6,
        'interdisciplinary': 8,
      };

      final recs = QuizData.calculateRecommendations(mockScores);
      expect(recs.length, 5);
      // Cybersecurity should rank highest
      expect(recs.first.category, 'Cybersecurity');
      expect(recs.first.matchPercentage, greaterThanOrEqualTo(75));
      expect(recs.first.skillsToExplore.isNotEmpty, true);
      expect(recs.first.suggestedPracticalChallenges.isNotEmpty, true);
    });

    test('Roadmap generator builds all 8 semesters with curriculum vs industry split', () {
      final roadmap = RoadmapsData.getRoadmapForTrack(
        track: 'Cybersecurity Analyst',
        academicLevel: '1st Year CSE',
        startingSemester: 1,
        weeklyHours: 18,
      );

      expect(roadmap.semesters.length, 8);
      for (var sem in roadmap.semesters) {
        expect(sem.universityCurriculum.isNotEmpty, true);
        expect(sem.industryPracticalSkills.isNotEmpty, true);
        expect(sem.targetProjects.isNotEmpty, true);
        expect(sem.careerMilestones.isNotEmpty, true);
      }
    });

    test('AI Pathfinder Mentor answers domain-specific queries accurately', () async {
      final mathAnswer = await AIMentorService.askMentor('Can I enter AI without advanced mathematics?');
      expect(mathAnswer.text.contains('Applied AI'), true);
      expect(mathAnswer.text.contains('Linear Algebra'), true);

      final germanyAnswer = await AIMentorService.askMentor('How can I prepare for a master’s in Germany?');
      expect(germanyAnswer.text.contains('tuition-free'), true);
      expect(germanyAnswer.text.contains('EU Blue Card'), true);

      final pharmaAnswer = await AIMentorService.askMentor('What does an IT pro do in a pharmaceutical company?');
      expect(pharmaAnswer.text.contains('LIMS'), true);
      expect(pharmaAnswer.text.contains('Bioinformatics'), true);

      final govAnswer = await AIMentorService.askMentor('Tell me about government facilities like EDGE and iDEA');
      expect(govAnswer.text.contains('EDGE Project'), true);
      expect(govAnswer.text.contains('iDEA Project'), true);
    });
  });
}
