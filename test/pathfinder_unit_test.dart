import 'package:flutter_test/flutter_test.dart';
import 'package:cse_pathfinder/data/repositories/quiz_data.dart';
import 'package:cse_pathfinder/data/repositories/roadmaps_data.dart';
import 'package:cse_pathfinder/data/services/ai_mentor_service.dart';
import 'package:cse_pathfinder/data/repositories/cs_universe_data.dart';
import 'package:cse_pathfinder/data/repositories/job_roles_data.dart';
import 'package:cse_pathfinder/data/repositories/industries_data.dart';
import 'package:cse_pathfinder/data/repositories/scholarships_data.dart';
import 'package:cse_pathfinder/data/repositories/bd_gov_data.dart';
import 'package:cse_pathfinder/data/repositories/career_stories_data.dart';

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

    test('Every Job Role and CS Sub-Field has Pros, Cons, and valid Market Links', () {
      for (final role in JobRolesData.roles) {
        expect(role.pros.length, greaterThanOrEqualTo(3), reason: '${role.id} missing pros');
        expect(role.cons.length, greaterThanOrEqualTo(3), reason: '${role.id} missing cons');
        expect(role.marketLinks.length, greaterThanOrEqualTo(3), reason: '${role.id} missing marketLinks');
        for (final link in role.marketLinks) {
          expect(link.label.isNotEmpty, true);
          expect(link.source.isNotEmpty, true);
          expect(link.url.startsWith('https://'), true, reason: 'Invalid URL in ${role.id}: ${link.url}');
        }
      }

      for (final field in CSUniverseData.fields) {
        for (final sub in field.subFields) {
          expect(sub.pros.length, greaterThanOrEqualTo(3), reason: '${sub.id} missing pros');
          expect(sub.cons.length, greaterThanOrEqualTo(2), reason: '${sub.id} missing cons');
          expect(sub.marketLinks.length, greaterThanOrEqualTo(2), reason: '${sub.id} missing marketLinks');
          for (final link in sub.marketLinks) {
            expect(link.label.isNotEmpty, true);
            expect(link.source.isNotEmpty, true);
            expect(link.url.startsWith('https://'), true, reason: 'Invalid URL in ${sub.id}: ${link.url}');
          }
        }
      }
    });

    test('Career Stories contain curiosity sparks, awareness lessons, and excitement scoring', () {
      final fieldIds = CSUniverseData.fields.map((f) => f.id).toSet();
      final jobIds = JobRolesData.roles.map((j) => j.id).toSet();

      expect(CareerStoriesData.stories.length, greaterThanOrEqualTo(7));
      for (final story in CareerStoriesData.stories) {
        expect(story.heroHook.isNotEmpty, true);
        expect(story.excitingStory.isNotEmpty, true);
        expect(story.awarenessRealityCheck.isNotEmpty, true);
        expect(story.curiosityQuestions.length, greaterThanOrEqualTo(2));
        expect(story.quizOptions.length, greaterThanOrEqualTo(4));
        expect(fieldIds.contains(story.relatedFieldId), true, reason: 'Unknown fieldId ${story.relatedFieldId}');
        expect(jobIds.contains(story.relatedJobId), true, reason: 'Unknown jobId ${story.relatedJobId}');
      }

      // Simulate a newcomer excited by Cybersecurity & Forensics choices across stories
      final cyberSelections = {
        'wannacry_kill_switch': 'wc_opt_reverse',
        'linus_linux_git_hobby': 'linus_opt_sec',
        'bkash_fintech_scale_bd': 'fin_opt_sec',
        'knight_capital_440m_bug': 'kc_opt_monitor',
      };
      final profile = CareerStoriesData.calculateExcitementProfile(cyberSelections);
      expect(profile.isNotEmpty, true);
      expect(profile.first.domainKey, 'cybersecurity');
      expect(profile.first.percentage, 100);
      expect(profile.first.starterNextSteps.isNotEmpty, true);
      expect(fieldIds.contains(profile.first.recommendedFieldId), true);
      expect(jobIds.contains(profile.first.recommendedJobId), true);
    });
  });
}
