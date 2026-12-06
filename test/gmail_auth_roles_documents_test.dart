import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/document_model.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';
import 'package:cse_pathfinder/data/services/supabase_storage_service.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'package:cse_pathfinder/providers/document_provider.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('Requirement 1 & 2: Account Types, Gmail Auth & OTP Verification', () {
    test('Student registration requires valid Gmail and generates 6-digit OTP', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final student = await accountProvider.registerAccount(
        role: UserRole.student,
        name: 'Tanvir Ahmed',
        email: 'tanvir.cse@gmail.com',
        academicLevel: '2nd Year CSE',
        semester: 3,
        department: 'Computer Science & Engineering',
        targetCareerRole: 'Full Stack Engineer',
        password: 'securePassword123',
      );

      expect(student.role, UserRole.student);
      expect(student.studentId, startsWith('CSE-STU-'));
      expect(student.isEmailVerified, isFalse);
      expect(student.verificationOtp, isNotNull);
      expect(student.verificationOtp!.length, 6);
      expect(student.otpExpiresAt, isNotNull);
      expect(student.passwordHash, isNotNull);
      expect(student.department, 'Computer Science & Engineering');
    });

    test('Duplicate email registration is rejected', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      await accountProvider.registerAccount(
        role: UserRole.student,
        name: 'Sadia Rahman',
        email: 'sadia.unique@gmail.com',
        semester: 2,
      );

      expect(
        () async => await accountProvider.registerAccount(
          role: UserRole.student,
          name: 'Sadia Duplicate',
          email: 'sadia.unique@gmail.com',
          semester: 2,
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('OTP Verification activates email and handles invalid codes', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final student = await accountProvider.registerAccount(
        role: UserRole.student,
        name: 'Farhan Kabir',
        email: 'farhan.kabir@gmail.com',
        semester: 4,
      );

      final validOtp = student.verificationOtp!;

      // Wrong code throws Exception
      expect(
        () async => await accountProvider.verifyEmailOtp(email: 'farhan.kabir@gmail.com', otp: '000000'),
        throwsA(isA<Exception>()),
      );

      final userBefore = accountProvider.allAccounts.firstWhere((a) => a.email == 'farhan.kabir@gmail.com');
      expect(userBefore.isEmailVerified, isFalse);

      // Correct code verifies successfully
      final rightSuccess = await accountProvider.verifyEmailOtp(email: 'farhan.kabir@gmail.com', otp: validOtp);
      expect(rightSuccess, isTrue);

      final verifiedUser = accountProvider.allAccounts.firstWhere((a) => a.email == 'farhan.kabir@gmail.com');
      expect(verifiedUser.isEmailVerified, isTrue);
      expect(verifiedUser.emailVerifiedAt, isNotNull);
    });

    test('OTP Resend enforces 30-second rate limiting', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      await accountProvider.registerAccount(
        role: UserRole.student,
        name: 'Rafiqul Islam',
        email: 'rafiqul@gmail.com',
        semester: 1,
      );

      // Immediately resending should throw Exception due to cooldown
      expect(
        () async => await accountProvider.resendVerificationOtp(email: 'rafiqul@gmail.com'),
        throwsA(isA<Exception>()),
      );
    });

    test('AccountProvider starts unauthenticated with empty account list when no session exists', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(accountProvider.currentUser, isNull);
      expect(accountProvider.isLoggedIn, isFalse);
      expect(accountProvider.allAccounts, isEmpty);
    });

    test('Password login succeeds with created password without OTP and rejects random passwords', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      await accountProvider.registerAccount(
        role: UserRole.student,
        name: 'Password Test User',
        email: 'pass.user@gmail.com',
        password: 'MyRealPassword@2026',
        semester: 3,
        autoVerifyForTest: true,
      );

      // Random / wrong password MUST be rejected
      await expectLater(
        accountProvider.login(
          email: 'pass.user@gmail.com',
          password: 'randomWrongPassword999',
        ),
        throwsA(isA<Exception>()),
      );

      // Empty password MUST be rejected
      await expectLater(
        accountProvider.login(
          email: 'pass.user@gmail.com',
          password: '',
        ),
        throwsA(isA<Exception>()),
      );

      // Exact password created during registration logs in directly without OTP
      final loggedIn = await accountProvider.login(
        email: 'pass.user@gmail.com',
        password: 'MyRealPassword@2026',
      );
      expect(loggedIn.email, 'pass.user@gmail.com');
      expect(accountProvider.isLoggedIn, isTrue);
      expect(accountProvider.currentUser?.email, 'pass.user@gmail.com');
    });

    test('Public registration rejects creating Admin directly; Admins are provisioned by authorized admins', () async {
      final rootAdmin = UserAccount(
        id: 'test_root_admin',
        role: UserRole.admin,
        authorizedRoles: [UserRole.admin],
        activeRole: UserRole.admin,
        name: 'Root Admin',
        email: 'admin.test@csepath.org',
        studentId: '',
        teacherId: '',
        adminId: 'CSE-ADM-10001',
        isEmailVerified: true,
      );
      await StorageService.saveUserAccounts([rootAdmin]);

      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      // Attempting public registration with admin role throws exception
      expect(
        () async => await accountProvider.registerAccount(
          role: UserRole.admin,
          name: 'Fake Admin',
          email: 'fake.admin@gmail.com',
        ),
        throwsA(isA<Exception>()),
      );

      // Authorized admin provisioning works
      await accountProvider.login(
        email: 'admin.test@csepath.org',
        password: 'AdminRoot@2026',
      );
      expect(accountProvider.isAdmin, isTrue);

      final newAdmin = await accountProvider.createAdminAccount(
        name: 'Prof. Mahmudul Hasan',
        email: 'mahmudul.admin@univ.edu.bd',
        designation: 'Vice Dean & Academic Council Member',
        institution: 'University of Dhaka',
      );

      expect(newAdmin.role, UserRole.admin);
      expect(newAdmin.adminId, startsWith('CSE-ADM-'));
      expect(newAdmin.adminDesignation, 'Vice Dean & Academic Council Member');
      expect(newAdmin.canAccessAdmin, isTrue);
      expect(newAdmin.isEmailVerified, isTrue);

      // Logout clears cached user state
      await accountProvider.logout();
      expect(accountProvider.currentUser, isNull);
      expect(accountProvider.isLoggedIn, isFalse);
      expect(accountProvider.allAccounts, isEmpty);
    });
  });

  group('Requirement 4: Dual-Role Switching (Teacher <-> Admin)', () {
    test('Authorized dual-role user switches seamlessly between Teacher and Admin', () async {
      final dualFixture = UserAccount(
        id: 'test_dual_faculty',
        role: UserRole.teacher,
        authorizedRoles: [UserRole.teacher, UserRole.admin],
        activeRole: UserRole.teacher,
        name: 'Dr. Dual Faculty',
        email: 'dual.faculty@univ.edu.bd',
        studentId: '',
        teacherId: 'CSE-TEA-90001',
        adminId: 'CSE-ADM-90001',
        institution: 'BUET',
        isEmailVerified: true,
      );
      await StorageService.saveUserAccounts([dualFixture]);

      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final dualUser = accountProvider.allAccounts.firstWhere(
        (a) => a.email == 'dual.faculty@univ.edu.bd',
      );
      expect(dualUser.isDualRole, isTrue);
      expect(dualUser.authorizedRoles.contains(UserRole.teacher), isTrue);
      expect(dualUser.authorizedRoles.contains(UserRole.admin), isTrue);

      // Login as this dual-role user
      await accountProvider.login(email: 'dual.faculty@univ.edu.bd', password: 'TeacherBUET@2026');
      expect(accountProvider.activeAccount.activeRole, UserRole.teacher);

      // Switch role to Admin
      final switchedToAdmin = await accountProvider.switchActiveRole(UserRole.admin);
      expect(switchedToAdmin, isTrue);
      expect(accountProvider.activeAccount.activeRole, UserRole.admin);
      expect(accountProvider.activeAccount.canAccessAdmin, isTrue);
      // Teacher details remain intact
      expect(accountProvider.activeAccount.teacherId, isNotNull);
      expect(accountProvider.activeAccount.institution, contains('BUET'));

      // Switch back to Teacher
      final switchedBack = await accountProvider.switchActiveRole(UserRole.teacher);
      expect(switchedBack, isTrue);
      expect(accountProvider.activeAccount.activeRole, UserRole.teacher);
    });

    test('Unauthorized user cannot switch to Admin', () async {
      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final student = await accountProvider.registerAccount(
        role: UserRole.student,
        name: 'Normal Student',
        email: 'normal.student@gmail.com',
        semester: 2,
      );

      expect(student.canSwitchTo(UserRole.admin), isFalse);

      expect(
        () async => await accountProvider.switchActiveRole(UserRole.admin),
        throwsA(isA<Exception>()),
      );
      expect(accountProvider.activeAccount.activeRole, UserRole.student);
    });
  });

  group('Requirement 5 & 6: Academic Document Management & Validation', () {
    test('File size and MIME format validation enforces 25MB limit and academic formats', () {
      expect(15 * 1024 * 1024 <= DocumentProvider.maxFileSizeBytes, isTrue);
      expect(DocumentProvider.maxFileSizeBytes, 25 * 1024 * 1024);

      expect(DocumentProvider.supportedMimeTypes.containsKey('pdf'), isTrue);
      expect(DocumentProvider.supportedMimeTypes.containsKey('docx'), isTrue);
      expect(DocumentProvider.supportedMimeTypes.containsKey('pptx'), isTrue);
      expect(DocumentProvider.supportedMimeTypes.containsKey('xlsx'), isTrue);
      expect(DocumentProvider.supportedMimeTypes.containsKey('png'), isTrue);
      expect(DocumentProvider.supportedMimeTypes.containsKey('exe'), isFalse);
    });

    test('Document upload, semester tagging, filtering, and simulated download', () async {
      final docProvider = DocumentProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final initialCount = docProvider.documents.length;

      final newDoc = await docProvider.uploadDocument(
        title: 'Distributed Systems Lecture 04',
        fileName: 'ds_lecture_04.pdf',
        fileType: 'PDF',
        fileSizeBytes: 2 * 1024 * 1024, // 2 MB
        category: DocumentCategory.studyMaterial,
        senderId: 'CSE-TEA-10025',
        senderName: 'Dr. Mohammad Shafiur Rahman',
        senderRole: UserRole.teacher,
        recipientId: 'ALL',
        recipientName: 'All CSE Students',
        recipientRole: UserRole.student,
        semester: 4,
        message: 'Lecture slides on Paxos and Raft consensus algorithms',
      );

      expect(docProvider.documents.length, initialCount + 1);
      expect(newDoc.semester, 4);

      // Filter study materials by semester 4
      final sem4Docs = docProvider.getStudyMaterials(semester: 4);
      expect(sem4Docs.any((d) => d.id == newDoc.id), isTrue);

      // Download simulation increments count
      expect(newDoc.downloadCount, 0);
      final downloaded = await docProvider.recordDownload(newDoc.id);
      expect(downloaded, isTrue);
      final updatedDoc = docProvider.documents.firstWhere((d) => d.id == newDoc.id);
      expect(updatedDoc.downloadCount, 1);

      // Archive document
      await docProvider.toggleArchive(newDoc.id);
      final archived = docProvider.getArchivedDocuments('CSE-TEA-10025');
      expect(archived.any((d) => d.id == newDoc.id), isTrue);
    });

    test('Uploading document exceeding 25MB throws an exception', () async {
      final docProvider = DocumentProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(
        () async => await docProvider.uploadDocument(
          title: 'Massive Dataset',
          fileName: 'dataset.zip',
          fileType: 'ZIP',
          fileSizeBytes: 26 * 1024 * 1024, // 26 MB > 25 MB
          senderId: 'CSE-STU-10001',
          senderName: 'Student',
          senderRole: UserRole.student,
          recipientId: 'CSE-TEA-10025',
          recipientName: 'Teacher',
          recipientRole: UserRole.teacher,
        ),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('Requirement 7: Semester-Based Assignment Organization', () {
    test('Assignments are permanently tagged with student academic semester', () async {
      final assignmentProvider = AssignmentProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final initialAssignments = assignmentProvider.assignments.length;

      // Create an assignment in Semester 2
      final aSem2 = await assignmentProvider.createAssignment(
        studentId: 'CSE-STU-10001',
        studentName: 'Anik Hasan',
        studentAcademicLevel: '2nd Year CSE',
        teacherId: 'CSE-TEA-10025',
        teacherName: 'Dr. Mohammad Shafiur Rahman',
        title: 'Data Structures and Tree Traversal Algorithms',
        templateType: 'Project Proposal',
        selectedField: 'Software Engineering',
        selectedCareerRole: 'Backend Engineer',
        whySelected: 'Foundational CS concept',
        learnedSoFar: 'Binary Search Trees and AVL Trees',
        personalInterests: 'High performance database indexing',
        questionsDifficulties: 'Balancing edge cases in Red-Black Trees',
        description: 'Implementation of balanced search trees with benchmarks',
        semester: 2,
        institution: 'University of Dhaka',
        department: 'Computer Science & Engineering',
        academicYear: '2025-2026',
        assignmentCategory: 'Coursework Assignment',
      );

      // Create an assignment in Semester 4
      final aSem4 = await assignmentProvider.createAssignment(
        studentId: 'CSE-STU-10001',
        studentName: 'Anik Hasan',
        studentAcademicLevel: '2nd Year CSE',
        teacherId: 'CSE-TEA-10025',
        teacherName: 'Dr. Mohammad Shafiur Rahman',
        title: 'Microservices Communication Protocol Benchmarks',
        templateType: 'Research Interest Proposal',
        selectedField: 'Distributed Systems',
        selectedCareerRole: 'Distributed Systems Architect',
        whySelected: 'Scalable cloud infrastructure interest',
        learnedSoFar: 'gRPC, Protocol Buffers, and REST latency profiling',
        personalInterests: 'Zero-copy serialization',
        questionsDifficulties: 'Managing distributed transactions across services',
        description: 'Comparative latency analysis between gRPC and REST',
        semester: 4,
        institution: 'University of Dhaka',
        department: 'Computer Science & Engineering',
        academicYear: '2026-2027',
        assignmentCategory: 'Project Proposal',
      );

      expect(assignmentProvider.assignments.length, initialAssignments + 2);

      // Check student semester filtering
      final sem2List = assignmentProvider.getAssignmentsForStudent('CSE-STU-10001', semester: 2);
      expect(sem2List.any((a) => a.id == aSem2.id), isTrue);
      expect(sem2List.any((a) => a.id == aSem4.id), isFalse);

      final sem4List = assignmentProvider.getAssignmentsForStudent('CSE-STU-10001', semester: 4);
      expect(sem4List.any((a) => a.id == aSem4.id), isTrue);
      expect(sem4List.any((a) => a.id == aSem2.id), isFalse);

      // Teacher multi-dimensional filtering
      final filteredBySem4 = assignmentProvider.getAssignmentsForTeacher(
        'CSE-TEA-10025',
        semester: 4,
      );
      expect(filteredBySem4.any((a) => a.id == aSem4.id), isTrue);
      expect(filteredBySem4.any((a) => a.id == aSem2.id), isFalse);

      final filteredByDept = assignmentProvider.getAssignmentsForTeacher(
        'CSE-TEA-10025',
        department: 'Computer Science & Engineering',
      );
      expect(filteredByDept.any((a) => a.id == aSem2.id), isTrue);
      expect(filteredByDept.any((a) => a.id == aSem4.id), isTrue);
    });
  });

  group('Requirement 8: In-App Document & Project Archive Support', () {
    test('Storage helpers classify document, image, office, code, and project files', () {
      expect(
        SupabaseStorageService.extractExtension('documents/1712345678901_thesis_final.PDF?token=abc'),
        'pdf',
      );
      expect(
        SupabaseStorageService.displayFileName('user1/documents/1712345678901_project_src.zip?t=1'),
        'project_src.zip',
      );
      expect(SupabaseStorageService.classifyExtension('report.pdf'), 'PDF');
      expect(SupabaseStorageService.classifyExtension('slides.pptx'), 'OFFICE');
      expect(SupabaseStorageService.classifyExtension('diagram.PNG'), 'IMAGE');
      expect(SupabaseStorageService.classifyExtension('main.dart'), 'TEXT');
      expect(SupabaseStorageService.classifyExtension('project.zip'), 'ZIP');
      expect(SupabaseStorageService.classifyExtension('bundle.rar'), 'ARCHIVE');
      expect(SupabaseStorageService.isViewableInApp('paper.docx'), isTrue);
      expect(SupabaseStorageService.isViewableInApp('project.zip'), isTrue);
      expect(SupabaseStorageService.isViewableInApp('installer.exe'), isFalse);
    });

    test('DocumentProvider accepts project ZIP and code uploads within 25MB limit', () async {
      final docProvider = DocumentProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(DocumentProvider.supportedMimeTypes['zip'], 'application/zip');
      expect(DocumentProvider.supportedMimeTypes['rar'], 'application/vnd.rar');

      final uploadedZip = await docProvider.uploadDocument(
        title: 'Final CSE Capstone Project Archive',
        fileName: 'capstone_project_v1.zip',
        fileType: 'ZIP',
        fileSizeBytes: 5 * 1024 * 1024,
        senderId: 'CSE-STU-10001',
        senderName: 'Anik Hasan',
        senderRole: UserRole.student,
        recipientId: 'CSE-TEA-10025',
        recipientName: 'Dr. Shafiur Rahman',
        recipientRole: UserRole.teacher,
        category: DocumentCategory.assignmentAttachment,
        semester: 4,
        message: 'Complete source code zip for review and download.',
      );

      expect(uploadedZip.fileType, 'ZIP');
      expect(uploadedZip.recipientId, 'CSE-TEA-10025');
      expect(
        docProvider.getReceivedDocuments('CSE-TEA-10025').any((d) => d.id == uploadedZip.id),
        isTrue,
      );
      expect(
        docProvider.getSentDocuments('CSE-STU-10001').any((d) => d.id == uploadedZip.id),
        isTrue,
      );
    });
  });

  group('Requirement 9: Real Name Preservation, Email Privacy & Profile Lookup', () {
    test('safeDisplayName never returns email addresses as user names', () {
      expect(
        AccountProvider.safeDisplayName('Md Anik Hasan'),
        'Md Anik Hasan',
      );
      expect(
        AccountProvider.safeDisplayName('anik.cse@gmail.com', fallback: 'Student'),
        'Student',
      );
      expect(
        AccountProvider.safeDisplayName('   ', fallback: 'Faculty Member'),
        'Faculty Member',
      );
      expect(AccountProvider.looksLikeEmail('teacher@buet.ac.bd'), isTrue);
      expect(AccountProvider.looksLikeEmail('Dr. Shafiur Rahman'), isFalse);
    });

    test('userFromProfileMap sanitizes email-like & role names and preserves ID & email', () {
      final accountProvider = AccountProvider();
      final mapped = accountProvider.userFromProfileMap({
        'id': 'uuid-123',
        'role': 'teacher',
        'name': 'faculty@gmail.com',
        'teacher_id': 'CSE-TEA-55001',
        'official_email': 'faculty@gmail.com',
        'institution': 'BUET',
        'designation': 'Associate Professor',
        'is_verified': true,
      });

      expect(mapped.name, 'Unnamed User');
      expect(mapped.teacherId, 'CSE-TEA-55001');
      expect(mapped.email, 'faculty@gmail.com');
      expect(mapped.isVerifiedTeacher, isTrue);

      final dualAdminTeacher = accountProvider.userFromProfileMap({
        'id': 'uuid-456',
        'role': 'admin',
        'name': 'onlinejob00016',
        'teacher_id': 'CSE-TEA-63036',
        'admin_id': 'CSE-ADM-63036',
        'official_email': 'onlinejob00016@gmail.com',
        'institution': 'GSTU',
        'designation': 'CSE',
        'is_verified': true,
      });

      expect(dualAdminTeacher.name, isNot('Administrator'));
      expect(AccountProvider.isPlaceholderRoleName('Administrator'), isTrue);
      expect(AccountProvider.safeDisplayName('Administrator', fallback: 'Unnamed User'), 'Unnamed User');
    });

    test('lookupUserProfileAsync & fetchAdminsAsync resolve Student, Teacher, and Admin by ID', () async {
      final student = UserAccount(
        id: 'stu_1',
        role: UserRole.student,
        authorizedRoles: [UserRole.student],
        activeRole: UserRole.student,
        name: 'Tasnim Tabassum',
        email: 'tasnim.cse@gmail.com',
        studentId: 'CSE-STU-77001',
        teacherId: '',
      );
      final teacher = UserAccount(
        id: 'tea_1',
        role: UserRole.teacher,
        authorizedRoles: [UserRole.teacher],
        activeRole: UserRole.teacher,
        name: 'Dr. Rafiqul Islam',
        email: 'rafiq.faculty@gmail.com',
        officialEmail: 'rafiq.faculty@gmail.com',
        studentId: '',
        teacherId: 'CSE-TEA-77002',
      );
      final admin = UserAccount(
        id: 'adm_1',
        role: UserRole.admin,
        authorizedRoles: [UserRole.admin, UserRole.teacher],
        activeRole: UserRole.admin,
        name: 'Prof. Mahmudul Hoque',
        email: 'mahmud.admin@gmail.com',
        studentId: '',
        adminId: 'CSE-ADM-77003',
        teacherId: 'CSE-TEA-77003',
      );
      await StorageService.saveUserAccounts([student, teacher, admin]);

      final accountProvider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final foundStu = await accountProvider.lookupUserProfileAsync(roleId: 'CSE-STU-77001');
      expect(foundStu?.name, 'Tasnim Tabassum');
      expect(foundStu?.email, 'tasnim.cse@gmail.com');

      final foundTea = await accountProvider.lookupUserProfileAsync(roleId: 'CSE-TEA-77002');
      expect(foundTea?.name, 'Dr. Rafiqul Islam');
      expect(foundTea?.email, 'rafiq.faculty@gmail.com');

      final foundAdm = await accountProvider.lookupUserProfileAsync(roleId: 'CSE-ADM-77003');
      expect(foundAdm?.name, 'Prof. Mahmudul Hoque');
      expect(foundAdm?.email, 'mahmud.admin@gmail.com');

      final admins = await accountProvider.fetchAdminsAsync();
      expect(admins.any((a) => a.adminId == 'CSE-ADM-77003'), isTrue);
    });

    test('Rejects role IDs and email-prefix usernames in display names', () async {
      expect(
        AccountProvider.safeDisplayName('CSE-STU-37128', fallback: 'Student'),
        'Student',
      );
      expect(
        AccountProvider.safeDisplayName(
          'onlinejob00016',
          email: 'onlinejob00016@gmail.com',
          fallback: 'Faculty Member',
        ),
        'Faculty Member',
      );
      expect(AccountProvider.looksLikeRoleId('CSE-TEA-63036'), isTrue);
      expect(
        AccountProvider.isEmailLocalPartMatch(
          'onlinejob00016',
          email: 'onlinejob00016@gmail.com',
        ),
        isTrue,
      );

      final stu = UserAccount(
        id: 'stu_real',
        role: UserRole.student,
        name: 'Mehedi Hasan',
        email: 'mehedi@gmail.com',
        studentId: 'CSE-STU-37128',
        teacherId: '',
      );
      final tea = UserAccount(
        id: 'tea_real',
        role: UserRole.teacher,
        name: 'Dr. Topon Kumar',
        email: 'onlinejob00016@gmail.com',
        officialEmail: 'onlinejob00016@gmail.com',
        studentId: '',
        teacherId: 'CSE-TEA-63036',
        avatarUrl: 'tea_real/avatars/12345_photo.jpg',
      );
      await StorageService.saveUserAccounts([stu, tea]);

      final provider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(
        provider.resolveStudentDisplayName(
          'CSE-STU-37128',
          candidateName: 'CSE-STU-37128',
        ),
        'Mehedi Hasan',
      );
      expect(
        provider.resolveTeacherDisplayName(
          'CSE-TEA-63036',
          candidateName: 'onlinejob00016',
        ),
        'Dr. Topon Kumar',
      );
      expect(
        provider.findAvatarFor(roleId: 'CSE-TEA-63036'),
        'tea_real/avatars/12345_photo.jpg',
      );
    });
  });

  group('Requirement 10: Custom 6-Digit Student ID & Gmail OTP Password Change', () {
    test('Student custom ID validation enforces minimum 6 digits, format, and uniqueness', () async {
      expect(AccountProvider.validateCustomStudentId('12345'), isNotNull);
      expect(AccountProvider.validateCustomStudentId('23CSE'), isNotNull);
      expect(AccountProvider.validateCustomStudentId('ABCDEF'), isNotNull);
      expect(AccountProvider.validateCustomStudentId('CSE-TEA-123456'), isNotNull);
      expect(AccountProvider.validateCustomStudentId('CSE-ADM-123456'), isNotNull);
      expect(AccountProvider.validateCustomStudentId('1234 56'), isNotNull);

      expect(AccountProvider.validateCustomStudentId('23CSE008'), isNull);
      expect(AccountProvider.validateCustomStudentId('2201045'), isNull);
      expect(AccountProvider.validateCustomStudentId('221-15-5123'), isNull);
      expect(AccountProvider.validateCustomStudentId('cse-stu-202201'), isNull);
      expect(AccountProvider.normalizeCustomStudentId(' 23cse008 '), '23CSE008');
      expect(AccountProvider.normalizeCustomStudentId(' cse-stu-202201 '), 'CSE-STU-202201');

      final provider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final student1 = await provider.registerAccount(
        role: UserRole.student,
        name: 'Ayman Sadik',
        email: 'ayman.stu@gmail.com',
        password: 'Password1!',
        customStudentId: '2201045',
        autoVerifyForTest: true,
      );
      expect(student1.studentId, '2201045');
      expect(await provider.isStudentIdAvailableAsync('2201045'), isFalse);
      expect(await provider.isStudentIdAvailableAsync('2201099'), isTrue);

      // Duplicate Student ID rejected for another student
      await expectLater(
        () => provider.registerAccount(
          role: UserRole.student,
          name: 'Other Student',
          email: 'other.stu@gmail.com',
          password: 'Password1!',
          customStudentId: '2201045',
          autoVerifyForTest: true,
        ),
        throwsA(isA<Exception>()),
      );

      // Teacher still receives auto-generated CSE-TEA- ID even if customStudentId passed
      final teacher = await provider.registerAccount(
        role: UserRole.teacher,
        name: 'Dr. Ashraful Alam',
        email: 'ashraful@gmail.com',
        password: 'TeacherPass1!',
        customStudentId: '999999',
        autoVerifyForTest: true,
      );
      expect(teacher.teacherId, startsWith('CSE-TEA-'));
      expect(teacher.studentId, isEmpty);
    });

    test('Every user can change login password via Gmail OTP verification', () async {
      final provider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      final student = await provider.registerAccount(
        role: UserRole.student,
        name: 'Sumaiya Akter',
        email: 'sumaiya.cse@gmail.com',
        password: 'OldPass@123',
        customStudentId: '20221045',
        autoVerifyForTest: true,
      );

      // Verify Student can change custom ID cleanly too
      await provider.updateStudentProfile(studentId: '20221099');
      expect(provider.activeAccount.studentId, '20221099');

      // Send recovery OTP to Gmail
      final otp = await provider.requestPasswordReset(email: student.email);
      expect(otp.length, 6);

      // Wrong OTP rejected
      await expectLater(
        () => provider.resetPasswordWithOtp(
          email: student.email,
          otp: '000000',
          newPassword: 'NewPass@456',
        ),
        throwsA(isA<Exception>()),
      );

      // Valid OTP updates login password; old password rejected, new password works
      final updated = await provider.resetPasswordWithOtp(
        email: student.email,
        otp: otp,
        newPassword: 'NewPass@456',
      );
      expect(updated, isTrue);

      await expectLater(
        () => provider.login(email: student.email, password: 'OldPass@123'),
        throwsA(isA<Exception>()),
      );
      final loggedIn = await provider.login(
        email: student.email,
        password: 'NewPass@456',
      );
      expect(loggedIn.studentId, '20221099');
    });

    test('Student profile & Student ID modifications require valid Gmail OTP; non-students cannot change ID', () async {
      final provider = AccountProvider();
      await Future.delayed(const Duration(milliseconds: 50));

      await provider.registerAccount(
        role: UserRole.student,
        name: 'Farhan Tanvir',
        email: 'farhan.stu@gmail.com',
        password: 'Password@1',
        customStudentId: '2201055',
        autoVerifyForTest: true,
      );

      final profileOtp = await provider.sendProfileUpdateOtp();
      expect(profileOtp.length, 6);

      // Wrong OTP is rejected and leaves profile unchanged
      await expectLater(
        () => provider.updateStudentProfileWithOtp(
          otp: '000000',
          name: 'Hacked Name',
          studentId: '9999999',
        ),
        throwsA(isA<Exception>()),
      );
      expect(provider.activeAccount.name, 'Farhan Tanvir');
      expect(provider.activeAccount.studentId, '2201055');

      // Short (< 6 digits) Student ID is rejected
      await expectLater(
        () => provider.updateStudentProfileWithOtp(
          otp: profileOtp,
          studentId: '12345',
        ),
        throwsA(isA<Exception>()),
      );

      // Correct OTP verifies and updates Student ID & profile info
      await provider.updateStudentProfileWithOtp(
        otp: profileOtp,
        name: 'Farhan Tanvir Rahman',
        studentId: '2022331055',
        institution: 'BUET',
        department: 'CSE',
        targetCareerRole: 'Systems Engineer',
      );
      expect(provider.activeAccount.name, 'Farhan Tanvir Rahman');
      expect(provider.activeAccount.studentId, '2022331055');
      expect(provider.activeAccount.studentInstitution, 'BUET');

      // Non-student (Teacher) is blocked from modifying Student ID or using student OTP flow
      await provider.registerAccount(
        role: UserRole.teacher,
        name: 'Dr. Mahmud',
        email: 'mahmud.tea@gmail.com',
        password: 'Password@1',
        autoVerifyForTest: true,
      );
      await expectLater(
        () => provider.updateStudentProfileWithOtp(
          otp: '123456',
          studentId: '888888',
        ),
        throwsA(isA<Exception>()),
      );
    });
  });
}
