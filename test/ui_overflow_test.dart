import 'dart:convert';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cse_pathfinder/core/theme/app_theme.dart';
import 'package:cse_pathfinder/data/models/app_notification.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/data/models/audit_log.dart';
import 'package:cse_pathfinder/data/models/document_model.dart';
import 'package:cse_pathfinder/data/models/teacher_connection.dart';
import 'package:cse_pathfinder/data/models/teacher_verification.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/user_profile.dart';
import 'package:cse_pathfinder/data/repositories/bd_gov_data.dart';
import 'package:cse_pathfinder/data/repositories/cs_universe_data.dart';
import 'package:cse_pathfinder/data/repositories/industries_data.dart';
import 'package:cse_pathfinder/data/repositories/job_roles_data.dart';
import 'package:cse_pathfinder/data/repositories/practical_challenges_data.dart';
import 'package:cse_pathfinder/data/repositories/quiz_data.dart';
import 'package:cse_pathfinder/data/repositories/scholarships_data.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/app_state_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'package:cse_pathfinder/providers/document_provider.dart';
import 'package:cse_pathfinder/providers/quiz_provider.dart';
import 'package:cse_pathfinder/providers/roadmap_provider.dart';
import 'package:cse_pathfinder/providers/user_profile_provider.dart';
import 'package:cse_pathfinder/ui/screens/admin/admin_verification_screen.dart';
import 'package:cse_pathfinder/ui/screens/assignments/assignment_detail_screen.dart';
import 'package:cse_pathfinder/ui/screens/assignments/create_assignment_screen.dart';
import 'package:cse_pathfinder/ui/screens/assignments/student_assignments_screen.dart';
import 'package:cse_pathfinder/ui/screens/auth/email_verification_screen.dart';
import 'package:cse_pathfinder/ui/screens/discover/career_quiz_screen.dart';
import 'package:cse_pathfinder/ui/screens/discover/career_stories_screen.dart';
import 'package:cse_pathfinder/ui/screens/discover/challenge_runner_screen.dart';
import 'package:cse_pathfinder/ui/screens/documents/document_viewer_screen.dart';
import 'package:cse_pathfinder/ui/screens/discover/discover_tab.dart';
import 'package:cse_pathfinder/ui/screens/discover/quiz_result_screen.dart';
import 'package:cse_pathfinder/ui/screens/discover/skill_gap_analyzer_screen.dart';
import 'package:cse_pathfinder/ui/screens/documents/documents_screen.dart';
import 'package:cse_pathfinder/ui/screens/explore/explore_tab.dart';
import 'package:cse_pathfinder/ui/screens/explore/field_detail_screen.dart';
import 'package:cse_pathfinder/ui/screens/explore/industry_detail_screen.dart';
import 'package:cse_pathfinder/ui/screens/explore/job_role_detail_screen.dart';
import 'package:cse_pathfinder/ui/screens/explore/skill_dependency_screen.dart';
import 'package:cse_pathfinder/ui/screens/global_bd/global_bd_tab.dart';
import 'package:cse_pathfinder/ui/screens/global_bd/gov_facility_detail_screen.dart';
import 'package:cse_pathfinder/ui/screens/global_bd/scholarship_detail_screen.dart';
import 'package:cse_pathfinder/ui/screens/home/home_dashboard_tab.dart';
import 'package:cse_pathfinder/ui/screens/journey/ai_mentor_screen.dart';
import 'package:cse_pathfinder/ui/screens/journey/journey_tab.dart';
import 'package:cse_pathfinder/ui/screens/journey/personalized_roadmap_screen.dart';
import 'package:cse_pathfinder/ui/screens/journey/portfolio_builder_screen.dart';
import 'package:cse_pathfinder/ui/screens/main_navigation_screen.dart';
import 'package:cse_pathfinder/ui/screens/notifications_screen.dart';
import 'package:cse_pathfinder/ui/screens/profile/profile_settings_screen.dart';
import 'package:cse_pathfinder/ui/screens/splash_onboarding_screen.dart';
import 'package:cse_pathfinder/ui/screens/teacher/teacher_assignments_tab.dart';
import 'package:cse_pathfinder/ui/screens/teacher/teacher_connections_tab.dart';
import 'package:cse_pathfinder/ui/screens/teacher/teacher_dashboard_tab.dart';
import 'package:cse_pathfinder/ui/screens/teacher/teacher_history_tab.dart';
import 'package:cse_pathfinder/ui/screens/teacher/teacher_review_screen.dart';
import 'package:cse_pathfinder/ui/screens/teacher/teacher_verification_tab.dart';
import 'package:cse_pathfinder/ui/screens/teachers/student_teachers_screen.dart';
import 'package:cse_pathfinder/ui/widgets/user_profile_viewer_sheet.dart';

Future<void> _seedFixtures({required UserAccount? activeUser, required String lang}) async {
  SharedPreferences.setMockInitialValues({});
  await StorageService.init();
  await StorageService.saveLanguage(lang);

  final student = UserAccount(
    id: 'stu_1',
    role: UserRole.student,
    name: 'Abdullah Al Mahmud Chowdhury',
    email: 'abdullah.mahmud.cse@gmail.com',
    studentId: 'CSE-STU-90123',
    teacherId: '',
    academicLevel: 'Self-Learner / Career Switcher',
    semester: 4,
    department: 'Department of Computer Science & Engineering',
    studentInstitution: 'Bangladesh University of Engineering and Technology',
    targetCareerRole: 'Machine Learning / AI Engineer',
  );

  final teacher = UserAccount(
    id: 'tea_1',
    role: UserRole.teacher,
    authorizedRoles: [UserRole.teacher, UserRole.admin],
    activeRole: UserRole.teacher,
    name: 'Prof. Dr. Md. Kamruzzaman Bhuiyan',
    email: 'kamruzzaman.bhuiyan@cse.buet.ac.bd',
    studentId: '',
    teacherId: 'CSE-TEA-90456',
    adminId: 'CSE-ADM-90456',
    designation: 'Professor & Head of Department',
    institution: 'Bangladesh University of Engineering and Technology',
    officialEmail: 'kamruzzaman.bhuiyan@cse.buet.ac.bd',
    verificationStatus: VerificationStatus.verified,
  );

  final admin = UserAccount(
    id: 'adm_1',
    role: UserRole.admin,
    authorizedRoles: [UserRole.admin, UserRole.teacher],
    activeRole: UserRole.admin,
    name: 'Dr. Farhana Yasmin Administrator',
    email: 'farhana.admin@csepath.org',
    studentId: '',
    teacherId: 'CSE-TEA-99001',
    adminId: 'CSE-ADM-99001',
    adminDesignation: 'Senior Academic Council Administrator',
    institution: 'CSE Path Accreditation Board',
  );

  await StorageService.saveUserAccounts([student, teacher, admin]);
  await StorageService.saveActiveAccount(activeUser);
  await StorageService.saveUserProfile(UserProfile(
    name: activeUser?.name ?? '',
    email: activeUser?.email ?? '',
    academicLevel: 'Undergrad Year 2-3',
    semester: 4,
    targetCareerRole: 'Machine Learning / AI Engineer',
    weeklyStudyHours: 18,
  ));

  await StorageService.saveTeacherConnections([
    TeacherConnection(
      id: 'conn_1',
      studentId: student.studentId,
      studentName: student.name,
      studentEmail: student.email,
      studentAcademicLevel: 'Undergrad Year 2-3 (Sem 4)',
      teacherId: teacher.teacherId,
      teacherName: teacher.name,
      teacherDesignation: teacher.designation,
      teacherInstitution: teacher.institution,
      teacherIsVerified: true,
      status: ConnectionStatus.accepted,
      introNote: 'Interested in distributed systems research.',
      createdAt: DateTime(2026, 1, 10),
    ),
    TeacherConnection(
      id: 'conn_2',
      studentId: 'CSE-STU-90124',
      studentName: 'Nusrat Jahan Tabassum',
      studentEmail: 'nusrat@gmail.com',
      studentAcademicLevel: '1st Year CSE (Sem 2)',
      teacherId: teacher.teacherId,
      teacherName: teacher.name,
      teacherDesignation: teacher.designation,
      teacherInstitution: teacher.institution,
      teacherIsVerified: true,
      status: ConnectionStatus.pending,
      introNote: 'Please accept my connection request for career guidance.',
      createdAt: DateTime(2026, 2, 1),
    ),
  ]);

  await StorageService.saveAssignments([
    AssignmentModel(
      id: 'ASN-2026-0001',
      studentId: student.studentId,
      studentName: student.name,
      studentAcademicLevel: 'Undergrad Year 2-3',
      semester: 4,
      institution: student.studentInstitution,
      department: student.department,
      academicYear: '2025-2026',
      teacherId: teacher.teacherId,
      teacherName: teacher.name,
      title: 'Distributed Consensus Algorithms and Fault Tolerance Analysis',
      templateType: 'Research Interest Proposal',
      selectedField: 'Systems & Distributed Computing',
      selectedCareerRole: 'Distributed Systems Architect',
      whySelected: 'High scalability requirement in cloud platforms.',
      learnedSoFar: 'Raft leader election and log replication.',
      personalInterests: 'Consensus protocols and storage engines.',
      questionsDifficulties: 'Network partitions and split-brain mitigation.',
      description: 'Detailed comparative analysis of Raft and Paxos.',
      attachments: ['raft_analysis_report_final_v2.pdf'],
      links: ['https://github.com/example/raft-benchmark-implementation'],
      status: AssignmentStatus.revisionRequested,
      grade: 'A- (Pending Revision)',
      createdAt: DateTime(2026, 2, 1),
      submittedAt: DateTime(2026, 2, 2),
      updatedAt: DateTime(2026, 2, 3),
      feedbackHistory: [
        AssignmentFeedback(
          id: 'fb_1',
          teacherId: teacher.teacherId,
          teacherName: teacher.name,
          feedbackText: 'Please add latency comparison charts for 5-node clusters.',
          recommendedResources: ['Designing Data-Intensive Applications'],
          suggestedSkills: ['Go Concurrency', 'gRPC'],
          suggestedProjects: ['Simulated Raft Cluster'],
          careerGuidance: 'Great trajectory for backend infrastructure roles.',
          revisionNotes: 'Expand section 3 with Byzantine fault tolerance notes.',
          grade: 'A-',
          createdAt: DateTime(2026, 2, 3),
        ),
      ],
    ),
    AssignmentModel(
      id: 'ASN-2026-0002',
      studentId: student.studentId,
      studentName: student.name,
      semester: 4,
      teacherId: teacher.teacherId,
      teacherName: teacher.name,
      title: 'Completed Compiler Optimization Lab Report',
      status: AssignmentStatus.completed,
      grade: '96/100 (A+)',
      createdAt: DateTime(2026, 1, 15),
      submittedAt: DateTime(2026, 1, 16),
      updatedAt: DateTime(2026, 1, 20),
    ),
  ]);

  await StorageService.saveDocuments([
    DocumentModel(
      id: 'DOC-2026-0001',
      title: 'Advanced Algorithms Lecture Notes & Problem Set Week 04',
      fileName: 'advanced_algorithms_week04_complete_slides.pdf',
      fileType: 'PDF',
      fileSizeBytes: 3 * 1024 * 1024,
      senderId: teacher.teacherId,
      senderName: teacher.name,
      senderRole: UserRole.teacher,
      recipientId: 'ALL',
      recipientName: 'All Students',
      recipientRole: UserRole.student,
      category: DocumentCategory.studyMaterial,
      semester: 4,
      message: 'Review before midterm examination.',
      uploadedAt: DateTime(2026, 2, 5),
      downloadCount: 12,
    ),
  ]);

  await StorageService.saveVerificationApplications([
    TeacherVerificationApplication(
      id: 'app_1',
      teacherId: teacher.teacherId,
      teacherName: teacher.name,
      institution: teacher.institution,
      officialEmail: teacher.officialEmail,
      designation: teacher.designation,
      qualifications: 'Ph.D. in Computer Science & Engineering',
      documentTitles: ['University_Faculty_ID_Card.pdf', 'Department_Appointment_Letter.pdf'],
      proofDescription: 'Listed in official BUET CSE faculty directory.',
      status: VerificationStatus.pending,
      submittedAt: DateTime(2026, 2, 1),
    ),
  ]);

  await StorageService.saveNotifications([
    AppNotification(
      id: 'notif_1',
      recipientId: student.studentId,
      title: 'Teacher Feedback Available on Assignment',
      message: '${teacher.name} provided detailed feedback on your distributed systems assignment.',
      type: NotificationType.feedbackReceived,
      createdAt: DateTime(2026, 2, 3),
    ),
  ]);

  await StorageService.saveAuditLogs([
    AuditLogEntry(
      id: 'log_1',
      action: 'TEACHER_PROMOTED_TO_ADMIN',
      actorId: admin.id,
      actorName: admin.name,
      targetId: teacher.id,
      targetName: teacher.name,
      timestamp: DateTime(2026, 2, 4, 14, 30),
      details: 'Promoted faculty account to Administrator role.',
    ),
  ]);
}

Widget _wrapWithProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AppStateProvider()),
      ChangeNotifierProvider(create: (_) => AccountProvider()),
      ChangeNotifierProvider(create: (_) => UserProfileProvider()),
      ChangeNotifierProvider(create: (_) => QuizProvider()),
      ChangeNotifierProvider(create: (_) => RoadmapProvider()),
      ChangeNotifierProvider(create: (_) => AssignmentProvider()),
      ChangeNotifierProvider(create: (_) => DocumentProvider()),
    ],
    child: Consumer<AppStateProvider>(
      builder: (context, appState, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: child,
      ),
    ),
  );
}

void main() {
  testWidgets('Full app layout overflow audit at 360x740 (EN and BN)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final List<String> allOverflows = [];
    final originalOnError = FlutterError.onError;

    Future<void> checkScreen(
      String label,
      Widget screen, {
      Future<void> Function()? afterPump,
    }) async {
      final List<String> captured = [];
      FlutterError.onError = (FlutterErrorDetails details) {
        final full = details.toString();
        final msg = details.exceptionAsString();
        if (msg.contains('overflowed') || msg.contains('RenderFlex')) {
          final locMatch = RegExp(r'lib[/\\][^\s\)]+\.dart:\d+:\d+').firstMatch(full);
          final loc = locMatch != null ? ' @ ${locMatch.group(0)}' : '';
          captured.add('${msg.split('\n').first}$loc');
        } else if (msg.contains('ListTile background color')) {
          final locMatch = RegExp(r'lib[/\\][^\s\)]+\.dart:\d+:\d+').firstMatch(full);
          final loc = locMatch != null ? ' @ ${locMatch.group(0)}' : '';
          captured.add('ListTileDecoratedBox$loc');
        } else {
          originalOnError?.call(details);
        }
      };

      await tester.pumpWidget(_wrapWithProviders(screen));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      if (afterPump != null) {
        await afterPump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
      }

      // Unmount cleanly so timers (e.g. EmailVerificationScreen) are disposed
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      for (final err in captured.toSet()) {
        allOverflows.add('[$label] $err');
      }
    }

    final studentAccount = UserAccount(
      id: 'stu_1',
      role: UserRole.student,
      name: 'Abdullah Al Mahmud Chowdhury',
      email: 'abdullah.mahmud.cse@gmail.com',
      studentId: 'CSE-STU-90123',
      teacherId: '',
      academicLevel: 'Self-Learner / Career Switcher',
      semester: 4,
      department: 'Department of Computer Science & Engineering',
      studentInstitution: 'Bangladesh University of Engineering and Technology',
      targetCareerRole: 'Machine Learning / AI Engineer',
    );
    final teacherAccount = UserAccount(
      id: 'tea_1',
      role: UserRole.teacher,
      authorizedRoles: [UserRole.teacher, UserRole.admin],
      activeRole: UserRole.teacher,
      name: 'Prof. Dr. Md. Kamruzzaman Bhuiyan',
      email: 'kamruzzaman.bhuiyan@cse.buet.ac.bd',
      studentId: '',
      teacherId: 'CSE-TEA-90456',
      adminId: 'CSE-ADM-90456',
      designation: 'Professor & Head of Department',
      institution: 'Bangladesh University of Engineering and Technology',
      officialEmail: 'kamruzzaman.bhuiyan@cse.buet.ac.bd',
      verificationStatus: VerificationStatus.verified,
    );
    final adminAccount = UserAccount(
      id: 'adm_1',
      role: UserRole.admin,
      authorizedRoles: [UserRole.admin, UserRole.teacher],
      activeRole: UserRole.admin,
      name: 'Dr. Farhana Yasmin Administrator',
      email: 'farhana.admin@csepath.org',
      studentId: '',
      teacherId: 'CSE-TEA-99001',
      adminId: 'CSE-ADM-99001',
      adminDesignation: 'Senior Academic Council Administrator',
      institution: 'CSE Path Accreditation Board',
    );

    final sampleRecs = QuizData.calculateRecommendations({
      'software': 12,
      'aiData': 18,
      'cybersecurity': 10,
      'infraDevops': 8,
      'management': 6,
      'research': 14,
      'interdisciplinary': 8,
    });

    try {
      for (final lang in ['en', 'bn']) {
        // Signed-out screens
        await _seedFixtures(activeUser: null, lang: lang);
        await checkScreen('Splash page 0 ($lang)', const SplashOnboardingScreen(initialPage: 0));
        await checkScreen('Splash page 1 ($lang)', const SplashOnboardingScreen(initialPage: 1));
        await checkScreen('Splash page 2 ($lang)', const SplashOnboardingScreen(initialPage: 2));
        await checkScreen('Splash page 3 Student Signup ($lang)', const SplashOnboardingScreen(initialPage: 3, initialLoginMode: false));
        await checkScreen(
          'Splash page 3 Teacher Signup ($lang)',
          const SplashOnboardingScreen(initialPage: 3, initialLoginMode: false),
          afterPump: () async {
            final teacherIcon = find.byIcon(Icons.psychology_outlined);
            if (teacherIcon.evaluate().isNotEmpty) {
              await tester.tap(teacherIcon.first);
              await tester.pump(const Duration(milliseconds: 200));
            }
          },
        );
        await checkScreen('Splash page 3 Login ($lang)', const SplashOnboardingScreen(initialPage: 3, initialLoginMode: true));
        await checkScreen('EmailVerification ($lang)', EmailVerificationScreen(email: 'student.cse@gmail.com', onVerified: () {}));
        await checkScreen(
          'MainNav SignedOut + Drawer ($lang)',
          const MainNavigationScreen(),
          afterPump: () async {
            final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
            scaffoldState.openDrawer();
            await tester.pump(const Duration(milliseconds: 300));
          },
        );

        // Student screens
        await _seedFixtures(activeUser: studentAccount, lang: lang);
        await checkScreen(
          'MainNav Student + Drawer ($lang)',
          const MainNavigationScreen(),
          afterPump: () async {
            final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
            scaffoldState.openDrawer();
            await tester.pump(const Duration(milliseconds: 300));
          },
        );
        await checkScreen('HomeDashboardTab ($lang)', const HomeDashboardTab());
        await checkScreen(
          'ExploreTab all tabs ($lang)',
          const ExploreTab(),
          afterPump: () async {
            final tabs = find.byType(Tab);
            for (var i = 0; i < tabs.evaluate().length; i++) {
              await tester.tap(tabs.at(i), warnIfMissed: false);
              await tester.pump(const Duration(milliseconds: 300));
            }
          },
        );
        await checkScreen(
          'FieldDetailScreen + SubField Market ($lang)',
          FieldDetailScreen(field: CSUniverseData.fields.first),
          afterPump: () async {
            final marketToggle = find.text('Pros, Cons & Live Market View');
            if (marketToggle.evaluate().isNotEmpty) {
              await tester.ensureVisible(marketToggle.first);
              await tester.tap(marketToggle.first);
              await tester.pumpAndSettle();
            }
          },
        );
        await checkScreen('IndustryDetailScreen ($lang)', IndustryDetailScreen(industry: IndustriesData.industries.first));
        await checkScreen('JobRoleDetailScreen ($lang)', JobRoleDetailScreen(role: JobRolesData.roles.first));
        await checkScreen('SkillDependencyScreen ($lang)', const SkillDependencyScreen());
        await checkScreen('DiscoverTab ($lang)', const DiscoverTab());
        await checkScreen('CareerStoriesScreen Hub ($lang)', const CareerStoriesScreen());
        await checkScreen(
          'CareerStoriesScreen Story + Curiosity + Quiz + Map ($lang)',
          const CareerStoriesScreen(initialStoryIndex: 0),
          afterPump: () async {
            final revealText = find.text('Tap to reveal the CS secret →');
            if (revealText.evaluate().isNotEmpty) {
              await tester.ensureVisible(revealText.first);
              await tester.tap(revealText.first);
              await tester.pumpAndSettle();
            }
            final quizOpt = find.byIcon(Icons.radio_button_unchecked);
            if (quizOpt.evaluate().isNotEmpty) {
              await tester.ensureVisible(quizOpt.first);
              await tester.tap(quizOpt.first);
              await tester.pumpAndSettle();
            }
            final resultsBtn = find.text('Results');
            if (resultsBtn.evaluate().isNotEmpty) {
              await tester.tap(resultsBtn.first);
              await tester.pumpAndSettle();
            }
          },
        );
        await checkScreen('CareerQuizScreen ($lang)', const CareerQuizScreen());
        await checkScreen('QuizResultScreen ($lang)', QuizResultScreen(recommendations: sampleRecs));
        await checkScreen('SkillGapAnalyzerScreen ($lang)', const SkillGapAnalyzerScreen());
        await checkScreen('ChallengeRunnerScreen ($lang)', ChallengeRunnerScreen(challenge: PracticalChallengesData.challenges.first));
        await checkScreen(
          'GlobalBdTab all tabs ($lang)',
          const GlobalBdTab(),
          afterPump: () async {
            final tabs = find.byType(Tab);
            for (var i = 0; i < tabs.evaluate().length; i++) {
              await tester.tap(tabs.at(i), warnIfMissed: false);
              await tester.pump(const Duration(milliseconds: 300));
            }
          },
        );
        await checkScreen('GovFacilityDetailScreen ($lang)', GovFacilityDetailScreen(facility: BangladeshGovData.facilities.first));
        await checkScreen('ScholarshipDetailScreen ($lang)', ScholarshipDetailScreen(scholarship: ScholarshipsData.scholarships.first));
        await checkScreen('JourneyTab ($lang)', const JourneyTab());
        await checkScreen('PersonalizedRoadmapScreen ($lang)', const PersonalizedRoadmapScreen());
        await checkScreen('PortfolioBuilderScreen ($lang)', const PortfolioBuilderScreen());
        await checkScreen('AIMentorScreen ($lang)', const AIMentorScreen());
        await checkScreen('StudentAssignmentsScreen ($lang)', const StudentAssignmentsScreen());
        await checkScreen('CreateAssignmentScreen ($lang)', const CreateAssignmentScreen());
        await checkScreen('AssignmentDetailScreen ($lang)', const AssignmentDetailScreen(assignmentId: 'ASN-2026-0001'));
        final sampleArchive = Archive()
          ..addFile(ArchiveFile('project/README.md', 15, utf8.encode('# Project Doc\n')))
          ..addFile(ArchiveFile('project/main.dart', 27, utf8.encode('void main() { print(42); }\n')));
        final zipBytes = Uint8List.fromList(ZipEncoder().encode(sampleArchive));
        await checkScreen(
          'DocumentViewerScreen ZIP ($lang)',
          DocumentViewerScreen(
            filePathOrUrl: 'capstone_project.zip',
            fileName: 'capstone_project.zip',
            title: 'Capstone Project Archive',
            initialBytes: zipBytes,
          ),
        );
        await checkScreen(
          'DocumentViewerScreen TEXT ($lang)',
          DocumentViewerScreen(
            filePathOrUrl: 'main.dart',
            fileName: 'main.dart',
            initialBytes: Uint8List.fromList(utf8.encode('void main() => print("CSE Pathfinder");')),
          ),
        );
        await checkScreen('StudentTeachersScreen ($lang)', const StudentTeachersScreen());
        await checkScreen(
          'DocumentsScreen + UploadSheet ($lang)',
          const DocumentsScreen(),
          afterPump: () async {
            final fab = find.byType(FloatingActionButton);
            if (fab.evaluate().isNotEmpty) {
              await tester.tap(fab);
              await tester.pump(const Duration(milliseconds: 300));
            }
          },
        );
        await checkScreen('ProfileSettingsScreen Student ($lang)', const ProfileSettingsScreen());
        await checkScreen(
          'UserProfileViewerSheet Student ($lang)',
          Scaffold(body: UserProfileViewerSheet(account: studentAccount)),
        );
        await checkScreen(
          'UserProfileViewerSheet Teacher ($lang)',
          Scaffold(body: UserProfileViewerSheet(account: teacherAccount)),
        );
        await checkScreen(
          'UserProfileViewerSheet Admin ($lang)',
          Scaffold(body: UserProfileViewerSheet(account: adminAccount)),
        );
        await checkScreen('NotificationsScreen ($lang)', const NotificationsScreen());

        // Teacher screens
        await _seedFixtures(activeUser: teacherAccount, lang: lang);
        await checkScreen('TeacherDashboardTab ($lang)', const TeacherDashboardTab());
        await checkScreen('TeacherAssignmentsTab ($lang)', const TeacherAssignmentsTab());
        await checkScreen('TeacherConnectionsTab ($lang)', const TeacherConnectionsTab());
        await checkScreen('TeacherHistoryTab ($lang)', const TeacherHistoryTab());
        await checkScreen('TeacherVerificationTab ($lang)', const TeacherVerificationTab());
        await checkScreen('TeacherReviewScreen ($lang)', const TeacherReviewScreen(assignmentId: 'ASN-2026-0001'));
        await checkScreen('ProfileSettingsScreen Teacher ($lang)', const ProfileSettingsScreen());

        // Admin screens
        await _seedFixtures(activeUser: adminAccount, lang: lang);
        await checkScreen(
          'MainNav Admin + Drawer ($lang)',
          const MainNavigationScreen(),
          afterPump: () async {
            final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
            scaffoldState.openDrawer();
            await tester.pump(const Duration(milliseconds: 300));
          },
        );
        await checkScreen(
          'AdminVerificationScreen all tabs ($lang)',
          const AdminVerificationScreen(),
          afterPump: () async {
            final tabs = find.byType(Tab);
            for (var i = 0; i < tabs.evaluate().length; i++) {
              await tester.ensureVisible(tabs.at(i));
              await tester.tap(tabs.at(i), warnIfMissed: false);
              await tester.pump(const Duration(milliseconds: 300));
            }
          },
        );
      }
    } finally {
      FlutterError.onError = originalOnError;
    }

    expect(
      allOverflows,
      isEmpty,
      reason: 'Found ${allOverflows.length} layout overflow(s):\n${allOverflows.join('\n')}',
    );
  });

  testWidgets('Gmail hidden on drawer & directory cards, shown inside Profile Viewer sheet', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final studentAccount = UserAccount(
      id: 'stu_1',
      role: UserRole.student,
      name: 'Abdullah Al Mahmud Chowdhury',
      email: 'abdullah.mahmud.cse@gmail.com',
      studentId: 'CSE-STU-90123',
      teacherId: '',
      academicLevel: '2nd Year CSE',
      semester: 4,
      department: 'Department of Computer Science & Engineering',
      studentInstitution: 'BUET',
      targetCareerRole: 'ML Engineer',
    );
    final teacherAccount = UserAccount(
      id: 'tea_1',
      role: UserRole.teacher,
      authorizedRoles: [UserRole.teacher],
      activeRole: UserRole.teacher,
      name: 'Prof. Dr. Md. Kamruzzaman Bhuiyan',
      email: 'kamruzzaman.bhuiyan@cse.buet.ac.bd',
      studentId: '',
      teacherId: 'CSE-TEA-90456',
      designation: 'Professor & Head of Department',
      institution: 'BUET',
      officialEmail: 'kamruzzaman.bhuiyan@cse.buet.ac.bd',
      verificationStatus: VerificationStatus.verified,
    );
    final adminAccount = UserAccount(
      id: 'adm_1',
      role: UserRole.admin,
      authorizedRoles: [UserRole.admin, UserRole.teacher],
      activeRole: UserRole.admin,
      name: 'Dr. Farhana Yasmin Administrator',
      email: 'farhana.admin@csepath.org',
      studentId: '',
      teacherId: 'CSE-TEA-99001',
      adminId: 'CSE-ADM-99001',
      adminDesignation: 'Senior Academic Council Administrator',
      institution: 'CSE Path Accreditation Board',
    );

    // 1. Drawer hides Gmail and opens Profile Viewer sheet when tapped
    await _seedFixtures(activeUser: studentAccount, lang: 'en');
    await tester.pumpWidget(_wrapWithProviders(const MainNavigationScreen()));
    await tester.pumpAndSettle();
    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();

    expect(find.text(studentAccount.name), findsWidgets);
    expect(find.text(studentAccount.email), findsNothing);

    await tester.tap(find.text(studentAccount.name).last);
    await tester.pumpAndSettle();
    expect(find.byType(UserProfileViewerSheet), findsOneWidget);
    expect(find.text(studentAccount.email), findsOneWidget);
    expect(find.text(studentAccount.studentId), findsOneWidget);

    // Dismiss the profile sheet and unmount before launching AdminVerificationScreen
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    // 2. Admin Users & Roles tab hides Gmail on cards and reveals it on profile tap
    await _seedFixtures(activeUser: adminAccount, lang: 'en');
    await tester.pumpWidget(_wrapWithProviders(const AdminVerificationScreen()));
    await tester.pumpAndSettle();

    final usersRolesTab = find.widgetWithText(Tab, 'Users & Roles');
    await tester.ensureVisible(usersRolesTab);
    await tester.tap(usersRolesTab);
    await tester.pumpAndSettle();

    expect(find.text('abdullah.mahmud.cse@gmail.com'), findsNothing);
    expect(find.text('kamruzzaman.bhuiyan@cse.buet.ac.bd'), findsNothing);
    expect(find.text('Prof. Dr. Md. Kamruzzaman Bhuiyan'), findsOneWidget);

    await tester.tap(find.text('Prof. Dr. Md. Kamruzzaman Bhuiyan'));
    await tester.pumpAndSettle();
    expect(find.byType(UserProfileViewerSheet), findsOneWidget);
    expect(find.text('kamruzzaman.bhuiyan@cse.buet.ac.bd'), findsOneWidget);
    expect(find.text('CSE-TEA-90456'), findsOneWidget);

    // 3. ProfileSettingsScreen Student OTP Edit Profile, Teacher non-ID edit & Change Password work cleanly
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _seedFixtures(activeUser: studentAccount, lang: 'en');
    await tester.pumpWidget(_wrapWithProviders(const ProfileSettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.edit_note_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Edit Student Profile & ID'), findsOneWidget);
    expect(find.text('Student ID (min 6 chars)'), findsOneWidget);
    expect(find.text('Send Gmail OTP'), findsOneWidget);

    await tester.tap(find.text('Send Gmail OTP'));
    await tester.pumpAndSettle();
    expect(find.text('6-Digit Gmail OTP'), findsOneWidget);
    expect(find.text('Verify OTP & Save'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    final changePassTile = find.text('Change Login Password');
    await tester.ensureVisible(changePassTile);
    await tester.tap(changePassTile);
    await tester.pumpAndSettle();

    expect(find.text('Send 6-Digit OTP to Gmail'), findsOneWidget);
    await tester.tap(find.text('Send 6-Digit OTP to Gmail'));
    await tester.pumpAndSettle();

    expect(find.text('6-Digit Gmail OTP'), findsOneWidget);
    expect(find.text('Verify & Update'), findsOneWidget);

    // Confirm Teacher cannot edit ID in ProfileSettingsScreen
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _seedFixtures(activeUser: teacherAccount, lang: 'en');
    await tester.pumpWidget(_wrapWithProviders(const ProfileSettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.edit_note_rounded), findsNothing);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Student ID (min 6 chars)'), findsNothing);
  });
}
