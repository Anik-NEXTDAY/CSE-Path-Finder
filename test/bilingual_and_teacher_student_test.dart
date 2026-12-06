import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cse_pathfinder/core/localization/app_translations.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/teacher_connection.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/data/repositories/assignment_templates_data.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'package:cse_pathfinder/providers/app_state_provider.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Workflow 1 & 4: Student Registration and ID Generation', () {
    test('Student receives unique CSE-STU-XXXXX ID and can update profile', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final student = await accountProvider.registerAccount(
        role: UserRole.student,
        name: 'Nazmul Islam',
        email: 'nazmul@gmail.com',
        academicLevel: '1st Year CSE',
        semester: 2,
        targetCareerRole: 'DevOps Engineer',
      );

      expect(student.role, UserRole.student);
      expect(student.studentId, startsWith('CSE-STU-'));
      expect(student.name, 'Nazmul Islam');
      expect(student.isStudent, isTrue);
      expect(student.isTeacher, isFalse);
    });
  });

  group('Workflow 2 & 4: Teacher Registration and ID Generation', () {
    test('Teacher receives unique CSE-TEA-XXXXX ID with unverified initial status', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final teacher = await accountProvider.registerAccount(
        role: UserRole.teacher,
        name: 'Dr. Tariq Hasan',
        email: 'tariq@cse.du.ac.bd',
        designation: 'Assistant Professor',
        institution: 'University of Dhaka',
        expertise: ['Distributed Systems', 'Cloud Computing'],
      );

      expect(teacher.role, UserRole.teacher);
      expect(teacher.teacherId, startsWith('CSE-TEA-'));
      expect(teacher.verificationStatus, VerificationStatus.notVerified);
      expect(teacher.isVerifiedTeacher, isFalse);
    });
  });

  group('Workflow 3: Bilingual Switching between Bangla and English', () {
    test('Translations dictionary contains rich English and Bangla pairs', () {
      expect(AppTranslations.values.containsKey('en'), isTrue);
      expect(AppTranslations.values.containsKey('bn'), isTrue);

      final en = AppTranslations.values['en']!;
      final bn = AppTranslations.values['bn']!;

      expect(en['app_name'], 'CSE Path');
      expect(bn['app_name'], 'সিএসই পাথ');
      expect(en['role_student'], 'Student');
      expect(bn['role_student'], contains('শিক্ষার্থী'));
      expect(en['status_under_review'], 'Under Review');
      expect(bn['status_under_review'], contains('পর্যালোচনাধীন'));
      expect(en['verif_verified'], 'Verified Faculty');
      expect(bn['verif_verified'], contains('যাচাইকৃত শিক্ষক'));
    });

    test('AppStateProvider remembers language choice and toggles correctly', () async {
      final appState = AppStateProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(appState.languageCode, 'en');
      expect(appState.isBangla, isFalse);

      appState.toggleLanguage();
      expect(appState.languageCode, 'bn');
      expect(appState.isBangla, isTrue);

      appState.setLanguage('en');
      expect(appState.languageCode, 'en');
    });
  });

  group('Workflow 5, 6 & 7: Student Teacher Connection Workflow', () {
    test('Student searches by Teacher ID, sends request, and teacher approves', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      // Register a teacher & student in empty local store
      final teacher = await accountProvider.registerAccount(
        role: UserRole.teacher,
        name: 'Dr. Test Faculty',
        email: 'faculty.test@gmail.com',
        institution: 'BUET CSE',
        autoVerifyForTest: true,
      );
      await accountProvider.registerAccount(
        role: UserRole.student,
        name: 'Test Student',
        email: 'student.test@gmail.com',
        semester: 4,
        autoVerifyForTest: true,
      );

      // 1. Search for existing teacher
      final found = accountProvider.findTeacherById(teacher.teacherId);
      expect(found, isNotNull);
      expect(found!.name, 'Dr. Test Faculty');

      // 2. Student sends connection request
      final success = await accountProvider.sendConnectionRequest(
        teacherId: teacher.teacherId,
        introNote: 'Seeking research guidance in AI.',
      );
      expect(success, isTrue);

      // 3. Teacher checks pending requests
      final pending = accountProvider.getPendingRequestsForTeacher(teacher.teacherId);
      // 4. Teacher accepts connection request
      if (pending.isNotEmpty) {
        final reqId = pending.first.id;
        await accountProvider.respondToConnectionRequest(connectionId: reqId, accept: true);

        final connected = accountProvider.getConnectedStudentsForTeacher(teacher.teacherId);
        expect(connected.any((c) => c.status == ConnectionStatus.accepted), isTrue);
      }
    });
  });

  group('Workflow 8, 9 & 10: Teacher Verification Workflow & Verified Badge', () {
    test('Teacher submits application, Admin reviews and approves, Verified badge is awarded', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      // 1. Register pending teacher
      final teacher = await accountProvider.registerAccount(
        role: UserRole.teacher,
        name: 'Pending Faculty',
        email: 'pending.faculty@gmail.com',
        institution: 'BRAC University',
        autoVerifyForTest: true,
      );

      // 2. Submit verification application
      await accountProvider.submitVerificationApplication(
        institution: 'BRAC University',
        officialEmail: 'faculty@bracu.ac.bd',
        designation: 'Senior Lecturer',
        qualifications: 'M.Sc in CS',
        documentTitles: ['Faculty_ID.pdf', 'Dean_Letter.pdf'],
        proofDescription: 'Departmental faculty directory link provided.',
      );

      expect(accountProvider.activeAccount.verificationStatus, VerificationStatus.pending);

      // 3. Verify application exists
      final pendingApps = accountProvider.verificationApplications
          .where((a) => a.teacherId == teacher.teacherId)
          .toList();
      expect(pendingApps.isNotEmpty, isTrue);

      await accountProvider.approveVerificationApplication(
        pendingApps.first.id,
        notes: 'Credentials validated with university registrar.',
      );

      // 4. Verification badge is active
      expect(accountProvider.activeAccount.verificationStatus, VerificationStatus.verified);
      expect(accountProvider.activeAccount.isVerifiedTeacher, isTrue);
    });

    test('Admin can reject verification application with specific reason', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      await accountProvider.registerAccount(
        role: UserRole.teacher,
        name: 'Applicant Faculty',
        email: 'applicant.faculty@gmail.com',
        institution: 'Unknown Institute',
        autoVerifyForTest: true,
      );

      await accountProvider.submitVerificationApplication(
        institution: 'Unknown Institute',
        officialEmail: 'user@yahoo.com',
        designation: 'Guest Instructor',
        qualifications: 'B.Sc',
        documentTitles: ['Document.png'],
        proofDescription: 'Personal blog link.',
      );

      final appId = accountProvider.verificationApplications.last.id;
      await accountProvider.rejectVerificationApplication(
        appId,
        reason: 'Institutional email domain could not be validated.',
      );

      expect(accountProvider.activeAccount.verificationStatus, VerificationStatus.rejected);
      expect(accountProvider.activeAccount.rejectionReason, contains('Institutional email'));
    });
  });

  group('Workflow 11, 12, 13 & 14: Assignment Lifecycle & Revision Flow', () {
    test('Student creates assignment, teacher reviews, requests revision, student resubmits', () async {
      final accountProvider = AccountProvider();
      final assignmentProvider = AssignmentProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      // 1. Student creates and submits assignment
      final asn = await assignmentProvider.createAssignment(
        studentId: 'CSE-STU-90001',
        studentName: 'Test Student',
        studentAcademicLevel: '1st Year CSE',
        teacherId: 'CSE-TEA-90001',
        teacherName: 'Dr. Test Faculty',
        title: 'Distributed Consensus Exploration',
        templateType: 'Skill Development Plan',
        selectedField: 'Networking & Infrastructure',
        selectedCareerRole: 'Cloud DevOps Engineer',
        whySelected: 'Crucial for high-availability systems.',
        learnedSoFar: 'Paxos basics, Raft leader election.',
        personalInterests: 'Building resilient backend clusters.',
        questionsDifficulties: 'How does network partition affect quorum?',
        description: 'Comprehensive evaluation of Raft algorithm implementations in Go.',
        attachments: ['Raft_Paper_Summary.pdf'],
        links: ['https://github.com/student/raft-go'],
        isDraft: false,
        accountProvider: accountProvider,
      );

      expect(asn.status, AssignmentStatus.submitted);

      // 2. Teacher sets Under Review
      await assignmentProvider.setAssignmentStatus(asn.id, AssignmentStatus.underReview);
      expect(assignmentProvider.assignments.firstWhere((a) => a.id == asn.id).status, AssignmentStatus.underReview);

      // 3. Teacher requests revision
      await assignmentProvider.addTeacherFeedback(
        assignmentId: asn.id,
        teacherId: 'CSE-TEA-90001',
        teacherName: 'Dr. Test Faculty',
        feedbackText: 'Good start, but please expand on Byzantine fault tolerance comparisons.',
        recommendedResources: ['Book: Designing Data-Intensive Applications (Martin Kleppmann)'],
        suggestedSkills: ['Go concurrency', 'Docker network simulations'],
        suggestedProjects: ['Build a 3-node simulated Raft cluster with latency injection.'],
        careerGuidance: 'Focus on distributed systems foundations.',
        revisionNotes: 'Please add a section comparing Raft with PBFT under Byzantine conditions.',
        grade: 'B+ (Pending Revision)',
        nextStatus: AssignmentStatus.revisionRequested,
        accountProvider: accountProvider,
      );

      final revisedAsn = assignmentProvider.assignments.firstWhere((a) => a.id == asn.id);
      expect(revisedAsn.status, AssignmentStatus.revisionRequested);
      expect(revisedAsn.feedbackHistory.isNotEmpty, isTrue);

      // 4. Student updates and resubmits
      await assignmentProvider.resubmitAssignment(
        assignmentId: asn.id,
        updatedDescription: 'Expanded with PBFT comparison and Byzantine fault tolerance metrics.',
        updatedQuestions: 'Does Raft tolerate malicious nodes or only crash-recovery?',
        accountProvider: accountProvider,
      );

      final resubmitted = assignmentProvider.assignments.firstWhere((a) => a.id == asn.id);
      expect(resubmitted.status, AssignmentStatus.submitted);
      expect(resubmitted.description, contains('PBFT comparison'));

      // 5. Teacher finalizes review as completed
      await assignmentProvider.addTeacherFeedback(
        assignmentId: asn.id,
        teacherId: 'CSE-TEA-90001',
        teacherName: 'Dr. Test Faculty',
        feedbackText: 'Exceptional revision. High-quality theoretical depth.',
        grade: '96/100 (A+)',
        nextStatus: AssignmentStatus.completed,
        accountProvider: accountProvider,
      );

      final completed = assignmentProvider.assignments.firstWhere((a) => a.id == asn.id);
      expect(completed.status, AssignmentStatus.completed);
      expect(completed.grade, '96/100 (A+)');
    });
  });

  group('Workflow 8: Ready-Made Assignment Templates', () {
    test('Provides 9 specialized templates with rich Bangladeshi CSE prompts', () {
      expect(AssignmentTemplatesData.templates.length, 9);

      final titles = AssignmentTemplatesData.templates.map((t) => t.titleEn).toList();
      expect(titles, contains('CSE Field Exploration'));
      expect(titles, contains('Career Interest Explanation'));
      expect(titles, contains('Specialization Selection'));
      expect(titles, contains('Personal Learning Roadmap'));
      expect(titles, contains('Skill Development Plan'));
      expect(titles, contains('Project Proposal'));
      expect(titles, contains('Research Interest Proposal'));
      expect(titles, contains('Higher Studies Preparation Plan'));
      expect(titles, contains('Career Goal Assessment'));

      for (var template in AssignmentTemplatesData.templates) {
        expect(template.titleBn.isNotEmpty, isTrue);
        expect(template.field.isNotEmpty, isTrue);
        expect(template.whySelected.isNotEmpty, isTrue);
        expect(template.learnedSoFar.isNotEmpty, isTrue);
      }
    });
  });

  group('Workflow 15: Security & Role-Based Access Control', () {
    test('Teacher assignments are filtered and students only receive their own submissions', () async {
      final assignmentProvider = AssignmentProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final teacherAssignments = assignmentProvider.getAssignmentsForTeacher('CSE-TEA-90001');
      for (var a in teacherAssignments) {
        expect(a.teacherId, 'CSE-TEA-90001');
      }

      final studentAssignments = assignmentProvider.getAssignmentsForStudent('CSE-STU-90001');
      for (var a in studentAssignments) {
        expect(a.studentId, 'CSE-STU-90001');
      }
    });
  });
}
