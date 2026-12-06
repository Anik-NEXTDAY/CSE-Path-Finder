import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/teacher_connection.dart';
import 'package:cse_pathfinder/data/models/teacher_verification.dart';
import 'package:cse_pathfinder/data/models/app_notification.dart';
import 'package:cse_pathfinder/data/models/audit_log.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';
import 'package:cse_pathfinder/data/services/supabase_auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class AccountProvider extends ChangeNotifier {
  UserAccount? _currentUser;
  List<UserAccount> _allAccounts = [];
  List<TeacherConnection> _connections = [];
  List<TeacherVerificationApplication> _verificationApplications = [];
  List<AppNotification> _notifications = [];
  List<AuditLogEntry> _auditLogs = [];
  bool _isLoading = true;
  bool _isLoggedIn = false;

  UserAccount? get currentUser => _currentUser;
  UserAccount get activeAccount => _currentUser ?? UserAccount.empty();
  UserAccount get _activeAccount => _currentUser ?? UserAccount.empty();
  set _activeAccount(UserAccount? val) => _currentUser = val;

  List<UserAccount> get allAccounts => _allAccounts;
  List<TeacherConnection> get connections => _connections;
  List<TeacherVerificationApplication> get verificationApplications => _verificationApplications;
  List<AppNotification> get notifications => _notifications;
  List<AuditLogEntry> get auditLogs => _auditLogs;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;

  bool get isStudent => _currentUser?.isStudent ?? false;
  bool get isTeacher => _currentUser?.isTeacher ?? false;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  AccountProvider() {
    _load();
    if (SupabaseAuthService.isInitialized) {
      SupabaseAuthService.authStateChanges.listen((data) {
        if (data.session != null) {
          syncRoleFromSupabase();
          syncConnectionsFromSupabase();
        } else {
          _currentUser = null;
          _allAccounts = [];
          _connections = [];
          _isLoggedIn = false;
          if (data.event == AuthChangeEvent.signedOut) {
            StorageService.clearAccountCache();
          } else {
            StorageService.saveActiveAccount(null);
          }
          notifyListeners();
        }
      });
    }
  }

  Future<void> _load() async {
    _connections = await StorageService.loadTeacherConnections();
    _verificationApplications = await StorageService.loadVerificationApplications();
    _notifications = await StorageService.loadNotifications();
    _auditLogs = await StorageService.loadAuditLogs();

    if (SupabaseAuthService.isInitialized) {
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) {
        // No active Supabase session -> strictly unauthenticated, no demo fallback
        _currentUser = null;
        _allAccounts = [];
        _connections = [];
        _isLoggedIn = false;
        await StorageService.saveActiveAccount(null);
      } else {
        _allAccounts = await StorageService.loadUserAccounts();
        _currentUser = await StorageService.loadActiveAccount();
        await syncRoleFromSupabase();
        await syncConnectionsFromSupabase();
      }
    } else {
      _allAccounts = await StorageService.loadUserAccounts();
      _currentUser = await StorageService.loadActiveAccount();
      _isLoggedIn = _currentUser != null;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Generate unique Teacher / Student / Admin IDs
  static String generateTeacherId() {
    final rand = 10000 + Random().nextInt(89999);
    return 'CSE-TEA-$rand';
  }

  static String generateStudentId() {
    final rand = 10000 + Random().nextInt(89999);
    return 'CSE-STU-$rand';
  }

  static String generateAdminId() {
    final rand = 10000 + Random().nextInt(89999);
    return 'CSE-ADM-$rand';
  }

  // Validate Gmail / Academic Email format
  static bool validateEmail(String email) {
    final trimmed = email.trim().toLowerCase();
    if (trimmed.isEmpty) return false;
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(trimmed);
  }

  static bool isGmailOrAcademic(String email) {
    final trimmed = email.trim().toLowerCase();
    return trimmed.endsWith('@gmail.com') ||
        trimmed.contains('.edu') ||
        trimmed.contains('.ac.bd') ||
        trimmed.endsWith('@csepath.org') ||
        trimmed.endsWith('@csepathfinder.org');
  }

  // Register New Account with real Supabase Gmail OTP
  Future<UserAccount> registerAccount({
    required UserRole role,
    required String name,
    required String email,
    String password = '',
    String? academicLevel,
    int? semester,
    String? department,
    String? academicYear,
    String? targetCareerRole,
    String? designation,
    String? institution,
    List<String>? expertise,
    String? bio,
    bool autoVerifyForTest = false,
    bool sendSupabaseOtp = true,
  }) async {
    // Security requirement: Administrator accounts cannot be created via public registration
    if (role == UserRole.admin) {
      throw Exception('Administrator accounts cannot be created via public registration. Contact an authorized administrator.');
    }

    final cleanEmail = email.trim().toLowerCase();

    // Check for duplicate registration in local store
    final isDuplicate = _allAccounts.any((a) => a.email.trim().toLowerCase() == cleanEmail);
    if (isDuplicate) {
      throw Exception('An account with email "$email" already exists. Please login instead.');
    }

    final newId = 'acc_${role.name}_${DateTime.now().millisecondsSinceEpoch}';
    final generatedOtp = (100000 + Random().nextInt(900000)).toString();
    final now = DateTime.now();

    final user = UserAccount(
      id: newId,
      role: role,
      authorizedRoles: [role],
      activeRole: role,
      name: name.trim(),
      email: cleanEmail,
      passwordHash: password.isNotEmpty ? password.hashCode.toString() : '',
      isEmailVerified: autoVerifyForTest,
      emailVerifiedAt: autoVerifyForTest ? now : null,
      verificationOtp: generatedOtp,
      otpSentAt: now,
      otpExpiresAt: now.add(const Duration(minutes: 10)),
      studentId: role == UserRole.student ? generateStudentId() : '',
      academicLevel: academicLevel ?? '1st Year CSE',
      semester: semester ?? 1,
      department: department ?? 'Department of Computer Science & Engineering',
      academicYear: academicYear ?? '2025-2026',
      targetCareerRole: targetCareerRole ?? 'Software Engineer',
      teacherId: role == UserRole.teacher ? generateTeacherId() : '',
      designation: designation ?? (role == UserRole.teacher ? 'Lecturer in CSE' : ''),
      institution: institution ?? (role == UserRole.teacher ? 'Department of CSE' : 'Department of CSE'),
      officialEmail: role == UserRole.teacher ? cleanEmail : '',
      expertise: expertise ?? ['Software Engineering', 'Algorithms'],
      bio: bio ?? 'Computer Science enthusiast.',
      verificationStatus: VerificationStatus.notVerified,
    );

    _allAccounts.add(user);
    _activeAccount = user;
    _isLoggedIn = true;

    await StorageService.saveUserAccounts(_allAccounts);
    await StorageService.saveActiveAccount(_activeAccount);

    // Send real OTP via Supabase (shouldCreateUser=true for new registrations)
    if (sendSupabaseOtp && !autoVerifyForTest && SupabaseAuthService.isInitialized) {
      await Supabase.instance.client.auth.signInWithOtp(
        email: cleanEmail,
        shouldCreateUser: true,
      );
    }

    await addAuditLog(
      action: 'USER_REGISTERED',
      details: 'Registered new ${role.name} account ($cleanEmail). Real OTP sent via Supabase.',
      targetId: user.id,
      targetName: user.name,
    );

    notifyListeners();
    return user;
  }

  // Mark Email as Verified & Sync Role from Supabase profiles
  Future<void> markEmailVerified(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    int userIdx = _allAccounts.indexWhere((a) => a.email.trim().toLowerCase() == cleanEmail);
    UserAccount? localUser = userIdx != -1 ? _allAccounts[userIdx] : null;

    if (localUser != null) {
      localUser.isEmailVerified = true;
      localUser.emailVerifiedAt = DateTime.now();
      localUser.verificationOtp = null;
      localUser.otpExpiresAt = null;
      await StorageService.saveUserAccounts(_allAccounts);
      if (_currentUser?.id == localUser.id ||
          (_currentUser?.email.trim().toLowerCase() == cleanEmail)) {
        _currentUser = localUser;
        await StorageService.saveActiveAccount(_currentUser);
      }
    }

    if (SupabaseAuthService.isInitialized) {
      try {
        final supaUser = Supabase.instance.client.auth.currentUser;
        if (supaUser != null) {
          final existing = await Supabase.instance.client
              .from('profiles')
              .select()
              .eq('id', supaUser.id)
              .maybeSingle();

          final existingName = existing?['name']?.toString().trim() ?? '';
          final shouldUpsert = existing == null || (localUser != null && existingName.isEmpty);

          if (shouldUpsert) {
            final fallbackName = _resolveDisplayName(
              profileName: localUser?.name,
              metadataName: supaUser.userMetadata?['name']?.toString(),
              email: supaUser.email ?? cleanEmail,
            );
            final roleToPersist = existing?['role']?.toString().trim().isNotEmpty == true
                ? existing!['role'].toString()
                : (localUser?.role.name ?? UserRole.student.name);
            final isVerifiedFlag = existing?['is_verified'] == true ||
                existing?['verification_status']?.toString() == 'verified' ||
                (localUser?.verificationStatus == VerificationStatus.verified);
            final verifStatus = existing?['verification_status']?.toString() ??
                localUser?.verificationStatus.name ??
                VerificationStatus.notVerified.name;

            final payload = <String, dynamic>{
              'role': roleToPersist,
              'name': fallbackName,
              'student_id': (localUser != null && localUser.studentId.isNotEmpty)
                  ? localUser.studentId
                  : (existing?['student_id'] ?? (roleToPersist == 'student' ? generateStudentId() : null)),
              'teacher_id': (localUser != null && localUser.teacherId.isNotEmpty)
                  ? localUser.teacherId
                  : existing?['teacher_id'],
              'admin_id': (localUser != null && localUser.adminId.isNotEmpty)
                  ? localUser.adminId
                  : existing?['admin_id'],
              'academic_level': localUser?.academicLevel ?? existing?['academic_level'] ?? '1st Year CSE',
              'semester': localUser?.semester ?? existing?['semester'] ?? 1,
              'department': localUser?.department ?? existing?['department'] ?? 'Department of Computer Science & Engineering',
              'academic_year': localUser?.academicYear ?? existing?['academic_year'] ?? '2025-2026',
              'target_career_role': localUser?.targetCareerRole ?? existing?['target_career_role'] ?? 'Software Engineer',
              'institution': localUser?.institution ?? existing?['institution'] ?? 'Department of CSE',
              'designation': (localUser != null && localUser.designation.isNotEmpty)
                  ? localUser.designation
                  : existing?['designation'],
              'official_email': (localUser != null && localUser.officialEmail.isNotEmpty)
                  ? localUser.officialEmail
                  : (supaUser.email ?? cleanEmail),
              'expertise': localUser?.expertise ?? existing?['expertise'] ?? ['Software Engineering', 'Algorithms'],
              'bio': localUser?.bio ?? existing?['bio'] ?? '',
              'verification_status': verifStatus,
              'is_verified': isVerifiedFlag,
              'is_active': true,
              'created_at': existing?['created_at'] ?? DateTime.now().toIso8601String(),
            };

            await SupabaseAuthService.upsertProfile(payload);
          }
        }
      } catch (e) {
        debugPrint('Profile sync after verify error: $e');
      }

      // Hydrate _currentUser strictly from Supabase auth.currentUser + public.profiles
      await syncRoleFromSupabase();
    }

    final actor = _currentUser ?? localUser;
    await addAuditLog(
      action: 'EMAIL_VERIFIED',
      details: 'Gmail verification completed for $cleanEmail',
      targetId: actor?.id ?? cleanEmail,
      targetName: actor?.name ?? cleanEmail,
    );

    notifyListeners();
  }

  static String _resolveDisplayName({
    String? profileName,
    String? metadataName,
    required String email,
  }) {
    final p = (profileName ?? '').trim();
    if (p.isNotEmpty) return p;
    final m = (metadataName ?? '').trim();
    if (m.isNotEmpty) return m;
    final clean = email.trim();
    if (clean.contains('@') && clean.split('@').first.trim().isNotEmpty) {
      return clean.split('@').first.trim();
    }
    if (clean.isNotEmpty) return clean;
    return 'CSE User';
  }

  // ── Supabase Admin & Role Sync (Requirement 1) ───────────────────────────────

  /// Syncs `currentUser` strictly from Supabase `auth.currentUser` and `public.profiles`.
  /// When profile['role'] == 'admin', overrides any stale cached role in
  /// AccountProvider and SharedPreferences so `isAdmin` is `true`.
  Future<void> syncRoleFromSupabase() async {
    if (!SupabaseAuthService.isInitialized) return;
    try {
      final supaUser = Supabase.instance.client.auth.currentUser;
      if (supaUser == null) {
        _currentUser = null;
        _isLoggedIn = false;
        notifyListeners();
        return;
      }

      final profile = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', supaUser.id)
          .maybeSingle();

      final cleanEmail = (supaUser.email ??
              profile?['email']?.toString() ??
              profile?['official_email']?.toString() ??
              '')
          .trim()
          .toLowerCase();

      final resolvedName = _resolveDisplayName(
        profileName: profile?['name']?.toString(),
        metadataName: supaUser.userMetadata?['name']?.toString(),
        email: cleanEmail,
      );

      if (profile != null) {
        final roleStr = profile['role']?.toString().trim().toLowerCase() ?? 'student';
        final parsedRole = UserRole.values.firstWhere(
          (r) => r.name == roleStr,
          orElse: () => UserRole.student,
        );

        final isVerified = profile['is_verified'] == true ||
            profile['verification_status']?.toString().toLowerCase() == 'verified';
        final verificationStatus = isVerified
            ? VerificationStatus.verified
            : VerificationStatus.values.firstWhere(
                (v) => v.name == profile['verification_status']?.toString(),
                orElse: () => VerificationStatus.notVerified,
              );

        final List<UserRole> authorized = [parsedRole];
        if (parsedRole == UserRole.admin && !authorized.contains(UserRole.teacher)) {
          authorized.add(UserRole.teacher);
        }

        final rawAdminId = profile['admin_id']?.toString().trim() ?? '';
        final fallbackAdminId = supaUser.id.replaceAll('-', '').length >= 5
            ? 'CSE-ADM-${supaUser.id.replaceAll('-', '').substring(0, 5).toUpperCase()}'
            : 'CSE-ADM-9901';

        final builtUser = UserAccount(
          id: supaUser.id,
          role: parsedRole,
          authorizedRoles: authorized,
          activeRole: parsedRole,
          name: resolvedName,
          email: cleanEmail,
          isEmailVerified: true,
          emailVerifiedAt: DateTime.now(),
          studentId: profile['student_id']?.toString() ?? '',
          teacherId: profile['teacher_id']?.toString() ?? '',
          adminId: rawAdminId.isNotEmpty
              ? rawAdminId
              : (parsedRole == UserRole.admin ? fallbackAdminId : ''),
          academicLevel: profile['academic_level']?.toString() ?? '1st Year CSE',
          semester: (profile['semester'] is int) ? profile['semester'] as int : 1,
          department: profile['department']?.toString() ?? 'Department of Computer Science & Engineering',
          academicYear: profile['academic_year']?.toString() ?? '2025-2026',
          targetCareerRole: profile['target_career_role']?.toString() ?? 'Software Engineer',
          weeklyStudyHours: (profile['weekly_study_hours'] is int) ? profile['weekly_study_hours'] as int : 15,
          institution: profile['institution']?.toString() ?? 'Department of CSE',
          designation: profile['designation']?.toString() ?? '',
          officialEmail: (profile['official_email']?.toString().trim().isNotEmpty ?? false)
              ? profile['official_email'].toString().trim()
              : cleanEmail,
          expertise: profile['expertise'] is List ? List<String>.from(profile['expertise']) : ['Computer Science'],
          qualifications: profile['qualifications']?.toString() ?? 'M.Sc / B.Sc in CSE',
          bio: profile['bio']?.toString() ?? '',
          verificationStatus: verificationStatus,
          isActive: profile['is_active'] != false,
        );

        _currentUser = builtUser;
        _isLoggedIn = true;

        final existingIdx = _allAccounts.indexWhere(
          (a) => a.id == supaUser.id || (cleanEmail.isNotEmpty && a.email.trim().toLowerCase() == cleanEmail),
        );
        if (existingIdx != -1) {
          _allAccounts[existingIdx] = builtUser;
        } else {
          _allAccounts.add(builtUser);
        }

        await StorageService.saveActiveAccount(_currentUser);
        await StorageService.saveUserAccounts(_allAccounts);
        notifyListeners();
      } else {
        final existing = (_currentUser != null &&
                (_currentUser!.id == supaUser.id ||
                    (cleanEmail.isNotEmpty && _currentUser!.email.trim().toLowerCase() == cleanEmail)))
            ? _currentUser
            : null;
        final builtUser = UserAccount(
          id: supaUser.id,
          role: existing?.role ?? UserRole.student,
          authorizedRoles: existing?.authorizedRoles ?? [UserRole.student],
          activeRole: existing?.activeRole ?? UserRole.student,
          name: (existing != null && existing.name.trim().isNotEmpty) ? existing.name : resolvedName,
          email: cleanEmail,
          isEmailVerified: true,
          emailVerifiedAt: DateTime.now(),
          studentId: existing?.studentId ?? '',
          teacherId: existing?.teacherId ?? '',
          adminId: existing?.adminId ?? '',
          academicLevel: existing?.academicLevel ?? '1st Year CSE',
          semester: existing?.semester ?? 1,
          department: existing?.department ?? 'Department of Computer Science & Engineering',
          institution: existing?.institution ?? 'Department of CSE',
        );
        _currentUser = builtUser;
        _isLoggedIn = true;

        final existingIdx = _allAccounts.indexWhere(
          (a) => a.id == supaUser.id || (cleanEmail.isNotEmpty && a.email.trim().toLowerCase() == cleanEmail),
        );
        if (existingIdx != -1) {
          _allAccounts[existingIdx] = builtUser;
        } else {
          _allAccounts.add(builtUser);
        }

        await StorageService.saveActiveAccount(_currentUser);
        await StorageService.saveUserAccounts(_allAccounts);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Sync role from Supabase error: $e');
    }
  }

  // ── Admin Actions on Supabase Profiles (Requirement 2) ──────────────────────

  /// Fetch all profiles live from Supabase `profiles` table.
  Future<List<Map<String, dynamic>>> fetchAllProfilesFromSupabase() async {
    if (!SupabaseAuthService.isInitialized) return [];
    try {
      final res = await Supabase.instance.client
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      debugPrint('fetchAllProfilesFromSupabase error: $e');
      return [];
    }
  }

  /// Promote a Teacher to Administrator in Supabase `profiles` and local cache.
  Future<void> promoteTeacherToAdmin(String userId, {String? targetEmail}) async {
    if (!isAdmin) {
      throw Exception('Unauthorized: Only administrators can promote users to Administrator.');
    }

    if (SupabaseAuthService.isInitialized) {
      await Supabase.instance.client
          .from('profiles')
          .update({'role': 'admin'})
          .eq('id', userId);
    }

    // Update local accounts
    final cleanEmail = targetEmail?.trim().toLowerCase();
    final idx = _allAccounts.indexWhere((a) =>
        a.id == userId ||
        (cleanEmail != null && cleanEmail.isNotEmpty && a.email.trim().toLowerCase() == cleanEmail));

    if (idx != -1) {
      final u = _allAccounts[idx];
      u.role = UserRole.admin;
      u.activeRole = UserRole.admin;
      if (!u.authorizedRoles.contains(UserRole.admin)) {
        u.authorizedRoles.add(UserRole.admin);
      }
      if (u.adminId.isEmpty) {
        u.adminId = generateAdminId();
      }
      await StorageService.saveUserAccounts(_allAccounts);
    }

    await addAuditLog(
      action: 'TEACHER_PROMOTED_TO_ADMIN',
      details: 'User ($userId ${targetEmail ?? ""}) promoted to Administrator.',
      targetId: userId,
      targetName: targetEmail ?? userId,
    );

    notifyListeners();
  }

  /// Verify or Reject a Teacher in Supabase `profiles` and local cache.
  Future<void> updateTeacherVerificationInSupabase({
    required String userId,
    required bool isVerified,
    String? reason,
    String? targetEmail,
  }) async {
    if (!isAdmin) {
      throw Exception('Unauthorized: Only administrators can manage teacher verifications.');
    }

    if (SupabaseAuthService.isInitialized) {
      try {
        await Supabase.instance.client
            .from('profiles')
            .update({
              'is_verified': isVerified,
              'verification_status': isVerified ? 'verified' : 'rejected',
            })
            .eq('id', userId);
      } on PostgrestException catch (_) {
        await Supabase.instance.client
            .from('profiles')
            .update({
              'verification_status': isVerified ? 'verified' : 'rejected',
            })
            .eq('id', userId);
      }
    }

    // Update local accounts
    final cleanEmail = targetEmail?.trim().toLowerCase();
    final idx = _allAccounts.indexWhere((a) =>
        a.id == userId ||
        (cleanEmail != null && cleanEmail.isNotEmpty && a.email.trim().toLowerCase() == cleanEmail));

    if (idx != -1) {
      final u = _allAccounts[idx];
      u.verificationStatus = isVerified ? VerificationStatus.verified : VerificationStatus.rejected;
      await StorageService.saveUserAccounts(_allAccounts);
    }

    await addAuditLog(
      action: isVerified ? 'TEACHER_VERIFIED' : 'TEACHER_REJECTED',
      details: isVerified
          ? 'Teacher ($userId) verified by administrator'
          : 'Teacher ($userId) rejected/revoked: ${reason ?? "Revoked by administrator"}',
      targetId: userId,
      targetName: targetEmail ?? userId,
    );

    notifyListeners();
  }

  // Verify Email OTP via real Supabase verifyOTP
  Future<bool> verifyEmailOtp({required String email, required String otp}) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanOtp = otp.trim();

    if (SupabaseAuthService.isInitialized) {
      // Direct Supabase verifyOTP call (Point 4)
      await Supabase.instance.client.auth.verifyOTP(
        email: cleanEmail,
        token: cleanOtp,
        type: OtpType.email,
      );
    } else {
      final userIdx = _allAccounts.indexWhere((a) => a.email.trim().toLowerCase() == cleanEmail);
      if (userIdx == -1) {
        throw Exception('User account not found for $email');
      }
      final user = _allAccounts[userIdx];
      if (user.otpExpiresAt != null && DateTime.now().isAfter(user.otpExpiresAt!)) {
        throw Exception('Verification code has expired. Please request a new code.');
      }
      if (cleanOtp != user.verificationOtp) {
        throw Exception('Invalid verification code entered.');
      }
    }

    await markEmailVerified(cleanEmail);
    return true;
  }

  // Resend Verification OTP via Supabase
  Future<String> resendVerificationOtp({required String email}) async {
    final cleanEmail = email.trim().toLowerCase();
    final userIdx = _allAccounts.indexWhere((a) => a.email.trim().toLowerCase() == cleanEmail);
    if (userIdx == -1) {
      throw Exception('Account not found for $email');
    }

    final user = _allAccounts[userIdx];

    // Rate limiting check: 30 seconds cooldown (local guard before Supabase call)
    if (user.otpSentAt != null) {
      final secondsSince = DateTime.now().difference(user.otpSentAt!).inSeconds;
      if (secondsSince < 30) {
        final waitSec = 30 - secondsSince;
        throw Exception('Please wait $waitSec seconds before requesting another code.');
      }
    }

    final newOtp = (100000 + Random().nextInt(900000)).toString();
    user.verificationOtp = newOtp;
    user.otpSentAt = DateTime.now();
    user.otpExpiresAt = DateTime.now().add(const Duration(minutes: 10));

    // Trigger real OTP resend via Supabase if initialized
    if (SupabaseAuthService.isInitialized) {
      try {
        await SupabaseAuthService.sendOtp(cleanEmail, shouldCreateUser: false);
      } catch (_) {}
    }

    if (_activeAccount.id == user.id) {
      _activeAccount.verificationOtp = newOtp;
      _activeAccount.otpSentAt = user.otpSentAt;
      _activeAccount.otpExpiresAt = user.otpExpiresAt;
      await StorageService.saveActiveAccount(_activeAccount);
    }

    await StorageService.saveUserAccounts(_allAccounts);

    await addAuditLog(
      action: 'OTP_RESENT',
      details: 'Verification code resent to $cleanEmail via Supabase',
      targetId: user.id,
      targetName: user.name,
    );

    notifyListeners();
    return newOtp;
  }

  // Request Password Reset
  Future<String> requestPasswordReset({required String email}) async {
    final cleanEmail = email.trim().toLowerCase();
    if (!validateEmail(cleanEmail)) {
      throw Exception('Please enter a valid email address.');
    }

    if (SupabaseAuthService.isInitialized) {
      await SupabaseAuthService.sendPasswordResetOtp(cleanEmail);
      await addAuditLog(
        action: 'PASSWORD_RESET_REQUESTED',
        details: 'Password reset OTP sent via Supabase to $cleanEmail',
        targetId: cleanEmail,
        targetName: cleanEmail,
      );
      return '';
    }

    final userIdx = _allAccounts.indexWhere((a) => a.email.trim().toLowerCase() == cleanEmail);
    if (userIdx == -1) {
      throw Exception('No account found with $email');
    }

    final user = _allAccounts[userIdx];
    final resetOtp = (100000 + Random().nextInt(900000)).toString();
    user.verificationOtp = resetOtp;
    user.otpSentAt = DateTime.now();
    user.otpExpiresAt = DateTime.now().add(const Duration(minutes: 15));

    await StorageService.saveUserAccounts(_allAccounts);

    await addAuditLog(
      action: 'PASSWORD_RESET_REQUESTED',
      details: 'Password reset code generated for $cleanEmail',
      targetId: user.id,
      targetName: user.name,
    );

    notifyListeners();
    return resetOtp;
  }

  // Reset Password with OTP
  Future<bool> resetPasswordWithOtp({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (newPassword.length < 6) {
      throw Exception('Password must be at least 6 characters long.');
    }

    if (SupabaseAuthService.isInitialized) {
      await SupabaseAuthService.completePasswordReset(
        email: cleanEmail,
        otp: otp.trim(),
        newPassword: newPassword,
      );
      await syncRoleFromSupabase();
      await addAuditLog(
        action: 'PASSWORD_RESET_SUCCESS',
        details: 'Password successfully updated via Supabase for $cleanEmail',
        targetId: _currentUser?.id ?? cleanEmail,
        targetName: _currentUser?.name ?? cleanEmail,
      );
      notifyListeners();
      return true;
    }

    final userIdx = _allAccounts.indexWhere((a) => a.email.trim().toLowerCase() == cleanEmail);
    if (userIdx == -1) {
      throw Exception('Account not found');
    }

    final user = _allAccounts[userIdx];
    if (user.otpExpiresAt != null && DateTime.now().isAfter(user.otpExpiresAt!)) {
      throw Exception('Reset code has expired.');
    }

    if (user.verificationOtp != otp.trim()) {
      throw Exception('Invalid reset code entered.');
    }

    user.passwordHash = newPassword.hashCode.toString();
    user.verificationOtp = null;
    user.otpExpiresAt = null;

    if (_activeAccount.id == user.id) {
      _activeAccount.passwordHash = user.passwordHash;
      await StorageService.saveActiveAccount(_activeAccount);
    }

    await StorageService.saveUserAccounts(_allAccounts);

    await addAuditLog(
      action: 'PASSWORD_RESET_SUCCESS',
      details: 'Password successfully updated for $cleanEmail',
      targetId: user.id,
      targetName: user.name,
    );

    notifyListeners();
    return true;
  }

  // Login — authenticates directly with email + password (no OTP required).
  // Rejects any wrong/random password via Supabase Auth (or local hash in unit tests).
  Future<UserAccount> login({
    required String email,
    required String password,
    bool sendSupabaseOtp = false,
    bool authenticateWithSupabase = true,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (password.isEmpty) {
      throw Exception('Please enter your password.');
    }

    if (SupabaseAuthService.isInitialized) {
      if (authenticateWithSupabase) {
        await SupabaseAuthService.signInWithPassword(
          email: cleanEmail,
          password: password,
        );
      }

      if (Supabase.instance.client.auth.currentUser == null) {
        throw Exception('Invalid email or password.');
      }

      await syncRoleFromSupabase();
      await syncConnectionsFromSupabase();

      if (_currentUser == null) {
        throw Exception('Failed to load user profile after login.');
      }
      if (!_currentUser!.isActive) {
        await logout();
        throw Exception('This account has been deactivated by the administrator.');
      }

      await addAuditLog(
        action: 'USER_LOGIN_PASSWORD',
        details: 'Password login completed for $cleanEmail',
        targetId: _currentUser!.id,
        targetName: _currentUser!.name,
      );

      notifyListeners();
      return _currentUser!;
    }

    // Local/unit-test path (Supabase not initialized)
    UserAccount? matching;
    try {
      matching = _allAccounts.firstWhere(
        (a) => a.email.trim().toLowerCase() == cleanEmail,
      );
    } catch (_) {
      matching = null;
    }

    if (matching == null) {
      throw Exception('No account found with email $email');
    }

    if (!matching.isActive) {
      throw Exception('This account has been deactivated by the administrator.');
    }

    // Enforce password verification — random/wrong passwords are rejected
    if (matching.passwordHash.isNotEmpty &&
        matching.passwordHash != password.hashCode.toString()) {
      throw Exception('Invalid email or password.');
    }

    _activeAccount = matching;
    _isLoggedIn = true;
    await StorageService.saveActiveAccount(_activeAccount);

    await addAuditLog(
      action: 'USER_LOGIN_PASSWORD',
      details: 'Password login completed for $cleanEmail',
      targetId: matching.id,
      targetName: matching.name,
    );

    notifyListeners();
    return matching;
  }

  // Logout — clears local cached account data and signs out of Supabase
  Future<void> logout() async {
    if (_currentUser != null) {
      await addAuditLog(
        action: 'USER_LOGOUT',
        details: '${_activeAccount.name} logged out',
        targetId: _activeAccount.id,
        targetName: _activeAccount.name,
      );
    }

    try {
      await SupabaseAuthService.signOut();
    } catch (_) {}

    await StorageService.clearAccountCache();
    _currentUser = null;
    _allAccounts = [];
    _isLoggedIn = false;
    notifyListeners();
  }

  // Switch Active Role for Dual-Role Users (Teacher <-> Admin)
  Future<bool> switchActiveRole(UserRole targetRole) async {
    if (!_activeAccount.authorizedRoles.contains(targetRole)) {
      throw Exception(
        'Unauthorized: Your account has not been granted the ${targetRole.name.toUpperCase()} role.',
      );
    }

    if (_activeAccount.activeRole == targetRole) {
      return true;
    }

    final previousRole = _activeAccount.activeRole;
    _activeAccount.activeRole = targetRole;

    _updateAccountInList(_activeAccount);
    await StorageService.saveActiveAccount(_activeAccount);
    await StorageService.saveUserAccounts(_allAccounts);

    await addAuditLog(
      action: 'ROLE_SWITCHED',
      details: '${_activeAccount.name} switched active role from ${previousRole.name} to ${targetRole.name}',
      targetId: _activeAccount.id,
      targetName: _activeAccount.name,
    );

    notifyListeners();
    return true;
  }

  // Update Student Profile
  Future<void> updateStudentProfile({
    String? name,
    String? email,
    String? academicLevel,
    int? semester,
    String? department,
    String? academicYear,
    String? targetCareerRole,
    int? weeklyStudyHours,
    String? institution,
  }) async {
    if (name != null) _activeAccount.name = name.trim();
    if (email != null) _activeAccount.email = email.trim();
    if (academicLevel != null) _activeAccount.academicLevel = academicLevel;
    if (semester != null) _activeAccount.semester = semester;
    if (department != null) _activeAccount.department = department.trim();
    if (academicYear != null) _activeAccount.academicYear = academicYear.trim();
    if (targetCareerRole != null) _activeAccount.targetCareerRole = targetCareerRole;
    if (weeklyStudyHours != null) _activeAccount.weeklyStudyHours = weeklyStudyHours;
    if (institution != null) _activeAccount.studentInstitution = institution.trim();

    _updateAccountInList(_activeAccount);
    await StorageService.saveActiveAccount(_activeAccount);
    await StorageService.saveUserAccounts(_allAccounts);
    notifyListeners();
  }

  // Advance Student Semester (Progression)
  Future<void> advanceStudentSemester() async {
    if (_activeAccount.isStudent) {
      _activeAccount.semester += 1;
      _updateAccountInList(_activeAccount);
      await StorageService.saveActiveAccount(_activeAccount);
      await StorageService.saveUserAccounts(_allAccounts);

      await addAuditLog(
        action: 'SEMESTER_ADVANCED',
        details: '${_activeAccount.name} advanced to Semester ${_activeAccount.semester}',
        targetId: _activeAccount.studentId,
        targetName: _activeAccount.name,
      );

      notifyListeners();
    }
  }

  // Update Teacher Profile
  Future<void> updateTeacherProfile({
    String? name,
    String? designation,
    String? institution,
    String? officialEmail,
    List<String>? expertise,
    String? qualifications,
    String? bio,
  }) async {
    if (name != null) _activeAccount.name = name.trim();
    if (designation != null) _activeAccount.designation = designation.trim();
    if (institution != null) _activeAccount.institution = institution.trim();
    if (officialEmail != null) _activeAccount.officialEmail = officialEmail.trim();
    if (expertise != null) _activeAccount.expertise = expertise;
    if (qualifications != null) _activeAccount.qualifications = qualifications.trim();
    if (bio != null) _activeAccount.bio = bio.trim();

    _updateAccountInList(_activeAccount);
    await StorageService.saveActiveAccount(_activeAccount);
    await StorageService.saveUserAccounts(_allAccounts);
    notifyListeners();
  }

  void _updateAccountInList(UserAccount account) {
    final idx = _allAccounts.indexWhere((a) => a.id == account.id);
    if (idx != -1) {
      _allAccounts[idx] = account;
    }
  }

  // Administrator Management Features
  Future<UserAccount> createAdminAccount({
    required String name,
    required String email,
    required String designation,
    required String institution,
    String password = '',
  }) async {
    if (!isAdmin) {
      throw Exception('Unauthorized: Only active administrators can create administrator accounts.');
    }

    final cleanEmail = email.trim().toLowerCase();
    if (_allAccounts.any((a) => a.email.trim().toLowerCase() == cleanEmail)) {
      throw Exception('An account with email $cleanEmail already exists.');
    }

    final adminId = generateAdminId();
    final newAdmin = UserAccount(
      id: 'acc_admin_${DateTime.now().millisecondsSinceEpoch}',
      role: UserRole.admin,
      authorizedRoles: [UserRole.admin],
      activeRole: UserRole.admin,
      name: name.trim(),
      email: cleanEmail,
      adminId: adminId,
      teacherId: 'TEA-$adminId',
      studentId: 'STU-$adminId',
      adminDesignation: designation.trim(),
      institution: institution.trim(),
      designation: designation.trim(),
      isEmailVerified: true,
      emailVerifiedAt: DateTime.now(),
      passwordHash: password.isNotEmpty ? password.hashCode.toString() : '',
    );

    _allAccounts.add(newAdmin);
    await StorageService.saveUserAccounts(_allAccounts);

    await addAuditLog(
      action: 'ADMIN_PROVISIONED',
      details: 'Administrator account $adminId ($name) provisioned by ${_activeAccount.name}',
      targetId: newAdmin.id,
      targetName: newAdmin.name,
    );

    notifyListeners();
    return newAdmin;
  }

  // Grant an additional Role to an Existing User (e.g. Grant Admin to Teacher)
  Future<void> grantRoleToUser({required String userId, required UserRole role}) async {
    if (!isAdmin) {
      throw Exception('Unauthorized: Only administrators can grant additional roles.');
    }

    final idx = _allAccounts.indexWhere((a) => a.id == userId);
    if (idx == -1) return;

    final targetUser = _allAccounts[idx];
    if (!targetUser.authorizedRoles.contains(role)) {
      targetUser.authorizedRoles.add(role);
      if (role == UserRole.admin && targetUser.adminId.isEmpty) {
        targetUser.adminId = generateAdminId();
      }
      if (role == UserRole.teacher && targetUser.teacherId.isEmpty) {
        targetUser.teacherId = generateTeacherId();
      }

      await StorageService.saveUserAccounts(_allAccounts);

      await addAuditLog(
        action: 'ROLE_GRANTED',
        details: 'Granted ${role.name.toUpperCase()} role to ${targetUser.name} (${targetUser.email})',
        targetId: targetUser.id,
        targetName: targetUser.name,
      );

      notifyListeners();
    }
  }

  // Revoke a Role from a User
  Future<void> revokeRoleFromUser({required String userId, required UserRole role}) async {
    if (!isAdmin) {
      throw Exception('Unauthorized: Only administrators can revoke roles.');
    }

    final idx = _allAccounts.indexWhere((a) => a.id == userId);
    if (idx == -1) return;

    final targetUser = _allAccounts[idx];
    if (targetUser.authorizedRoles.contains(role)) {
      // Cannot revoke if it's the only role
      if (targetUser.authorizedRoles.length <= 1) {
        throw Exception('Cannot revoke the only remaining authorized role for this user.');
      }

      targetUser.authorizedRoles.remove(role);
      if (targetUser.activeRole == role) {
        targetUser.activeRole = targetUser.authorizedRoles.first;
      }

      await StorageService.saveUserAccounts(_allAccounts);

      await addAuditLog(
        action: 'ROLE_REVOKED',
        details: 'Revoked ${role.name.toUpperCase()} role from ${targetUser.name}',
        targetId: targetUser.id,
        targetName: targetUser.name,
      );

      notifyListeners();
    }
  }

  // Toggle User Active Status (Admin control)
  Future<void> toggleUserActiveStatus(String userId) async {
    if (!isAdmin) {
      throw Exception('Unauthorized: Only administrators can manage account status.');
    }

    final idx = _allAccounts.indexWhere((a) => a.id == userId);
    if (idx == -1) return;

    final user = _allAccounts[idx];
    user.isActive = !user.isActive;

    await StorageService.saveUserAccounts(_allAccounts);

    await addAuditLog(
      action: user.isActive ? 'ACCOUNT_ACTIVATED' : 'ACCOUNT_SUSPENDED',
      details: '${user.name} account ${user.isActive ? "activated" : "suspended"} by ${_activeAccount.name}',
      targetId: user.id,
      targetName: user.name,
    );

    notifyListeners();
  }

  // Teacher Lookup by ID (local cache)
  UserAccount? findTeacherById(String teacherId) {
    final cleanId = teacherId.trim().toUpperCase();
    try {
      return _allAccounts.firstWhere(
        (a) => (a.isTeacher || a.canAccessTeacher) && a.teacherId.toUpperCase() == cleanId,
      );
    } catch (_) {
      return null;
    }
  }

  // Teacher Lookup by ID (checks local cache, then live Supabase `profiles`)
  Future<UserAccount?> findTeacherByIdAsync(String teacherId) async {
    final cleanId = teacherId.trim().toUpperCase();
    final local = findTeacherById(cleanId);
    if (local != null) return local;
    if (!SupabaseAuthService.isInitialized) return null;

    try {
      final row = await Supabase.instance.client
          .from('profiles')
          .select()
          .ilike('teacher_id', cleanId)
          .maybeSingle();
      if (row == null) return null;

      final roleStr = row['role']?.toString().toLowerCase() ?? 'teacher';
      final parsedRole = UserRole.values.firstWhere(
        (r) => r.name == roleStr,
        orElse: () => UserRole.teacher,
      );
      final isVerified = row['is_verified'] == true ||
          row['verification_status']?.toString().toLowerCase() == 'verified';
      final teacher = UserAccount(
        id: row['id']?.toString() ?? '',
        role: parsedRole,
        authorizedRoles: parsedRole == UserRole.admin
            ? [UserRole.admin, UserRole.teacher]
            : [UserRole.teacher],
        activeRole: UserRole.teacher,
        name: row['name']?.toString() ?? 'Faculty Member',
        email: (row['official_email']?.toString().trim().isNotEmpty ?? false)
            ? row['official_email'].toString().trim()
            : (row['email']?.toString().trim() ?? ''),
        studentId: row['student_id']?.toString() ?? '',
        teacherId: row['teacher_id']?.toString() ?? cleanId,
        designation: row['designation']?.toString() ?? 'Faculty Member',
        institution: row['institution']?.toString() ?? 'Department of CSE',
        officialEmail: row['official_email']?.toString() ?? '',
        expertise: row['expertise'] is List
            ? List<String>.from(row['expertise'])
            : ['Computer Science'],
        bio: row['bio']?.toString() ?? '',
        verificationStatus: isVerified
            ? VerificationStatus.verified
            : VerificationStatus.notVerified,
      );

      final idx = _allAccounts.indexWhere((a) => a.id == teacher.id);
      if (idx == -1) {
        _allAccounts.add(teacher);
      } else {
        _allAccounts[idx] = teacher;
      }
      await StorageService.saveUserAccounts(_allAccounts);
      notifyListeners();
      return teacher;
    } catch (e) {
      debugPrint('findTeacherByIdAsync error: $e');
      return null;
    }
  }

  /// Syncs teacher-student connections from Supabase `public.teacher_connections`.
  Future<void> syncConnectionsFromSupabase() async {
    if (!SupabaseAuthService.isInitialized) return;
    final supaUser = Supabase.instance.client.auth.currentUser;
    if (supaUser == null) return;

    try {
      final rows = await Supabase.instance.client
          .from('teacher_connections')
          .select()
          .order('created_at', ascending: false);

      final synced = <TeacherConnection>[];
      for (final r in List<Map<String, dynamic>>.from(rows)) {
        final rawStatus = (r['status']?.toString().toLowerCase() ?? 'pending');
        final status = rawStatus == 'connected' || rawStatus == 'accepted'
            ? ConnectionStatus.accepted
            : rawStatus == 'rejected'
                ? ConnectionStatus.rejected
                : ConnectionStatus.pending;

        synced.add(
          TeacherConnection(
            id: r['id']?.toString() ?? '',
            studentId: r['student_id']?.toString() ?? '',
            studentName: r['student_name']?.toString() ?? '',
            studentEmail: '',
            studentAcademicLevel: '',
            teacherId: r['teacher_id']?.toString() ?? '',
            teacherName: r['teacher_name']?.toString() ?? '',
            teacherDesignation: 'Faculty Member',
            teacherInstitution: 'Department of CSE',
            teacherIsVerified: false,
            status: status,
            introNote: r['intro_note']?.toString() ?? '',
            createdAt: r['created_at'] != null
                ? DateTime.tryParse(r['created_at'].toString()) ?? DateTime.now()
                : DateTime.now(),
            respondedAt: r['responded_at'] != null
                ? DateTime.tryParse(r['responded_at'].toString())
                : null,
          ),
        );
      }

      _connections = synced;
      await StorageService.saveTeacherConnections(_connections);
      notifyListeners();
    } catch (e) {
      debugPrint('syncConnectionsFromSupabase error: $e');
    }
  }

  // Student-Teacher Connection Requests
  Future<bool> sendConnectionRequest({
    required String teacherId,
    String introNote = '',
  }) async {
    final teacher = await findTeacherByIdAsync(teacherId);
    if (teacher == null) return false;

    // Check if already requested or connected
    final existing = _connections.any(
      (c) =>
          c.studentId == _activeAccount.studentId &&
          c.teacherId.toUpperCase() == teacher.teacherId.toUpperCase() &&
          c.status != ConnectionStatus.rejected,
    );
    if (existing) return true;

    final newConn = TeacherConnection(
      id: 'conn_${DateTime.now().millisecondsSinceEpoch}',
      studentId: _activeAccount.studentId,
      studentName: _activeAccount.name,
      studentEmail: _activeAccount.email,
      studentAcademicLevel: '${_activeAccount.academicLevel} (Sem ${_activeAccount.semester})',
      teacherId: teacher.teacherId,
      teacherName: teacher.name,
      teacherDesignation: teacher.designation,
      teacherInstitution: teacher.institution,
      teacherIsVerified: teacher.isVerifiedTeacher,
      status: ConnectionStatus.pending,
      introNote: introNote,
      createdAt: DateTime.now(),
    );

    _connections.add(newConn);
    await StorageService.saveTeacherConnections(_connections);

    if (SupabaseAuthService.isInitialized) {
      final supaUser = Supabase.instance.client.auth.currentUser;
      if (supaUser != null) {
        try {
          await Supabase.instance.client.from('teacher_connections').upsert({
            'id': newConn.id,
            'student_user_id': supaUser.id,
            'teacher_user_id': teacher.id.contains('-') ? teacher.id : null,
            'student_id': newConn.studentId,
            'student_name': newConn.studentName,
            'teacher_id': newConn.teacherId,
            'teacher_name': newConn.teacherName,
            'status': 'pending',
            'intro_note': newConn.introNote,
            'created_at': newConn.createdAt.toIso8601String(),
          });
        } catch (e) {
          debugPrint('Supabase insert teacher_connections error: $e');
        }
      }
    }

    // Notify Teacher
    await addNotification(
      recipientId: teacher.teacherId,
      title: 'New Student Connection Request',
      message: '${_activeAccount.name} (${_activeAccount.studentId}) sent you a connection request.',
      type: NotificationType.connectionRequest,
      targetId: newConn.id,
    );

    notifyListeners();
    return true;
  }

  Future<void> respondToConnectionRequest({
    required String connectionId,
    required bool accept,
  }) async {
    final idx = _connections.indexWhere((c) => c.id == connectionId);
    if (idx == -1) return;

    final conn = _connections[idx];
    conn.status = accept ? ConnectionStatus.accepted : ConnectionStatus.rejected;
    conn.respondedAt = DateTime.now();

    await StorageService.saveTeacherConnections(_connections);

    if (SupabaseAuthService.isInitialized &&
        Supabase.instance.client.auth.currentUser != null) {
      try {
        await Supabase.instance.client
            .from('teacher_connections')
            .update({
              'status': accept ? 'connected' : 'rejected',
              'responded_at': conn.respondedAt?.toIso8601String(),
            })
            .eq('id', connectionId);
      } catch (e) {
        debugPrint('Supabase update teacher_connections error: $e');
      }
    }

    // Notify Student
    await addNotification(
      recipientId: conn.studentId,
      title: accept ? 'Connection Accepted' : 'Connection Request Declined',
      message: accept
          ? '${conn.teacherName} accepted your mentorship connection request.'
          : '${conn.teacherName} was unable to accept your connection request.',
      type: accept ? NotificationType.connectionAccepted : NotificationType.connectionRequest,
      targetId: conn.id,
    );

    notifyListeners();
  }

  List<TeacherConnection> getConnectedTeachersForStudent(String studentId) {
    return _connections
        .where((c) => c.studentId == studentId && c.status == ConnectionStatus.accepted)
        .toList();
  }

  List<TeacherConnection> getPendingRequestsForStudent(String studentId) {
    return _connections
        .where((c) => c.studentId == studentId && c.status == ConnectionStatus.pending)
        .toList();
  }

  List<TeacherConnection> getConnectedStudentsForTeacher(String teacherId) {
    return _connections
        .where((c) => c.teacherId == teacherId && c.status == ConnectionStatus.accepted)
        .toList();
  }

  List<TeacherConnection> getPendingRequestsForTeacher(String teacherId) {
    return _connections
        .where((c) => c.teacherId == teacherId && c.status == ConnectionStatus.pending)
        .toList();
  }

  // Teacher Verification Workflow
  Future<void> submitVerificationApplication({
    required String institution,
    required String officialEmail,
    required String designation,
    required String qualifications,
    required List<String> documentTitles,
    required String proofDescription,
  }) async {
    final app = TeacherVerificationApplication(
      id: 'app_${DateTime.now().millisecondsSinceEpoch}',
      teacherId: _activeAccount.teacherId,
      teacherName: _activeAccount.name,
      institution: institution,
      officialEmail: officialEmail,
      designation: designation,
      qualifications: qualifications,
      documentTitles: documentTitles,
      proofDescription: proofDescription,
      status: VerificationStatus.pending,
      submittedAt: DateTime.now(),
    );

    _verificationApplications.add(app);
    _activeAccount.verificationStatus = VerificationStatus.pending;
    _activeAccount.institution = institution;
    _activeAccount.officialEmail = officialEmail;
    _activeAccount.designation = designation;
    _activeAccount.qualifications = qualifications;

    _updateAccountInList(_activeAccount);
    await StorageService.saveActiveAccount(_activeAccount);
    await StorageService.saveUserAccounts(_allAccounts);
    await StorageService.saveVerificationApplications(_verificationApplications);

    // Notify Admins
    await addNotification(
      recipientId: 'admin',
      title: 'New Faculty Verification Application',
      message: '${_activeAccount.name} from $institution applied for faculty verification.',
      type: NotificationType.verificationApproved,
      targetId: app.id,
    );

    notifyListeners();
  }

  Future<void> approveVerificationApplication(String applicationId, {String? notes}) async {
    final idx = _verificationApplications.indexWhere((a) => a.id == applicationId);
    if (idx == -1) return;

    final app = _verificationApplications[idx];
    app.status = VerificationStatus.verified;
    app.reviewedAt = DateTime.now();
    app.adminNotes = notes ?? 'Identity and faculty credentials confirmed by Academic Council.';

    // Update teacher account in accounts list
    final teacherIdx = _allAccounts.indexWhere((a) => a.teacherId == app.teacherId);
    if (teacherIdx != -1) {
      _allAccounts[teacherIdx].verificationStatus = VerificationStatus.verified;
      _allAccounts[teacherIdx].verifiedAt = DateTime.now();
      _allAccounts[teacherIdx].institution = app.institution;
      _allAccounts[teacherIdx].designation = app.designation;
      if (_activeAccount.teacherId == app.teacherId) {
        _activeAccount.verificationStatus = VerificationStatus.verified;
        _activeAccount.verifiedAt = DateTime.now();
        await StorageService.saveActiveAccount(_activeAccount);
      }
    }

    await StorageService.saveVerificationApplications(_verificationApplications);
    await StorageService.saveUserAccounts(_allAccounts);

    await addNotification(
      recipientId: app.teacherId,
      title: 'Verification Approved! 🎉',
      message: 'Congratulations! Your faculty profile has been officially verified by the Academic Board.',
      type: NotificationType.verificationApproved,
      targetId: app.id,
    );

    notifyListeners();
  }

  Future<void> rejectVerificationApplication(String applicationId, {required String reason}) async {
    final idx = _verificationApplications.indexWhere((a) => a.id == applicationId);
    if (idx == -1) return;

    final app = _verificationApplications[idx];
    app.status = VerificationStatus.rejected;
    app.reviewedAt = DateTime.now();
    app.rejectionReason = reason;

    final teacherIdx = _allAccounts.indexWhere((a) => a.teacherId == app.teacherId);
    if (teacherIdx != -1) {
      _allAccounts[teacherIdx].verificationStatus = VerificationStatus.rejected;
      _allAccounts[teacherIdx].rejectionReason = reason;
      if (_activeAccount.teacherId == app.teacherId) {
        _activeAccount.verificationStatus = VerificationStatus.rejected;
        _activeAccount.rejectionReason = reason;
        await StorageService.saveActiveAccount(_activeAccount);
      }
    }

    await StorageService.saveVerificationApplications(_verificationApplications);
    await StorageService.saveUserAccounts(_allAccounts);

    await addNotification(
      recipientId: app.teacherId,
      title: 'Verification Application Update',
      message: 'Your verification application was not approved. Reason: $reason',
      type: NotificationType.verificationRejected,
      targetId: app.id,
    );

    notifyListeners();
  }

  Future<void> revokeTeacherVerification(String teacherId, {String? reason}) async {
    final teacherIdx = _allAccounts.indexWhere((a) => a.teacherId == teacherId);
    if (teacherIdx != -1) {
      _allAccounts[teacherIdx].verificationStatus = VerificationStatus.notVerified;
      _allAccounts[teacherIdx].rejectionReason = reason;
      if (_activeAccount.teacherId == teacherId) {
        _activeAccount.verificationStatus = VerificationStatus.notVerified;
        await StorageService.saveActiveAccount(_activeAccount);
      }
      await StorageService.saveUserAccounts(_allAccounts);
      notifyListeners();
    }
  }

  // Audit Logs Management
  Future<void> addAuditLog({
    required String action,
    required String details,
    String? targetId,
    String? targetName,
  }) async {
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().millisecondsSinceEpoch}',
      action: action,
      actorId: _activeAccount.id,
      actorName: _activeAccount.name,
      targetId: targetId,
      targetName: targetName,
      timestamp: DateTime.now(),
      details: details,
    );
    _auditLogs.insert(0, log);
    await StorageService.saveAuditLogs(_auditLogs);
    notifyListeners();
  }

  // Notifications Management
  Future<void> addNotification({
    required String recipientId,
    required String title,
    required String message,
    required NotificationType type,
    String? targetId,
  }) async {
    final notif = AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      recipientId: recipientId,
      title: title,
      message: message,
      type: type,
      targetId: targetId,
      createdAt: DateTime.now(),
    );
    _notifications.insert(0, notif);
    await StorageService.saveNotifications(_notifications);
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      await StorageService.saveNotifications(_notifications);
      notifyListeners();
    }
  }

  List<AppNotification> getNotificationsForActiveUser() {
    final currentId = isStudent
        ? _activeAccount.studentId
        : isTeacher
            ? _activeAccount.teacherId
            : 'admin';
    return _notifications
        .where((n) => n.recipientId == currentId || (isAdmin && n.recipientId == 'admin'))
        .toList();
  }

  int get unreadNotificationCount {
    return getNotificationsForActiveUser().where((n) => !n.isRead).length;
  }
}
