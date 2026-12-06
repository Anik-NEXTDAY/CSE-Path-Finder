import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/teacher_connection.dart';
import 'package:cse_pathfinder/data/models/teacher_verification.dart';
import 'package:cse_pathfinder/data/models/app_notification.dart';
import 'package:cse_pathfinder/data/models/audit_log.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';
import 'package:cse_pathfinder/data/services/supabase_auth_service.dart';
import 'package:cse_pathfinder/data/services/supabase_storage_service.dart';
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
    final rand = 100000 + Random().nextInt(900000);
    return 'CSE-STU-$rand';
  }

  /// Normalizes a student-chosen ID (trims whitespace and uppercases letters).
  static String normalizeCustomStudentId(String raw) {
    return raw.trim().toUpperCase();
  }

  /// Counts ASCII digits `0-9` inside [value].
  static int countDigits(String value) {
    return RegExp(r'[0-9]').allMatches(value).length;
  }

  /// Validates a student's custom preferred ID (must have at least 6 alphanumeric
  /// characters excluding hyphens, at least 1 digit, only letters/digits/hyphens,
  /// max 32 chars, and never mimic Teacher/Admin prefixes).
  /// Accepts formats such as `23CSE008`, `2201045`, `221-15-5123`, `CSE-STU-2201045`.
  static String? validateCustomStudentId(
    String raw, {
    bool isBangla = false,
  }) {
    final normalized = normalizeCustomStudentId(raw);
    if (normalized.isEmpty) {
      return isBangla
          ? 'অনুগ্রহ করে আপনার পছন্দের স্টুডেন্ট আইডি লিখুন'
          : 'Please enter your preferred Student ID';
    }
    if (normalized.length > 32) {
      return isBangla
          ? 'স্টুডেন্ট আইডি সর্বোচ্চ ৩২ অক্ষরের হতে পারবে'
          : 'Student ID must be at most 32 characters long';
    }
    if (!RegExp(r'^[A-Z0-9-]+$').hasMatch(normalized)) {
      return isBangla
          ? 'আইডিতে শুধু ইংরেজি অক্ষর, সংখ্যা (0-9) ও হাইফেন (-) ব্যবহার করুন'
          : 'Student ID may only contain letters, digits (0-9), and hyphens (-)';
    }
    if (normalized.startsWith('CSE-TEA-') || normalized.startsWith('CSE-ADM-')) {
      return isBangla
          ? 'টিচার বা অ্যাডমিন আইডি ফরম্যাট ব্যবহার করা যাবে না'
          : 'Student ID cannot use Teacher or Admin prefixes (CSE-TEA- / CSE-ADM-)';
    }
    final alnumLength = normalized.replaceAll('-', '').length;
    if (alnumLength < 6) {
      return isBangla
          ? 'স্টুডেন্ট আইডি কমপক্ষে ৬ অক্ষরের হতে হবে (যেমন: 23CSE008 বা 2201045)'
          : 'Student ID must be at least 6 characters long (e.g. 23CSE008 or 2201045)';
    }
    if (countDigits(normalized) < 1) {
      return isBangla
          ? 'স্টুডেন্ট আইডিতে কমপক্ষে একটি সংখ্যা (0-9) থাকতে হবে (যেমন: 23CSE008)'
          : 'Student ID must contain at least one digit (e.g. 23CSE008 or 2201045)';
    }
    return null;
  }

  /// Checks whether [rawId] is available (not used by another student locally or in Supabase).
  Future<bool> isStudentIdAvailableAsync(
    String rawId, {
    String? excludeUserId,
  }) async {
    final normalized = normalizeCustomStudentId(rawId);
    if (normalized.isEmpty) return false;

    final takenLocally = _allAccounts.any(
      (a) =>
          (excludeUserId == null || a.id != excludeUserId) &&
          a.studentId.trim().toUpperCase() == normalized,
    );
    if (takenLocally) return false;

    if (SupabaseAuthService.isInitialized) {
      try {
        final existing = await Supabase.instance.client
            .from('profiles')
            .select('id')
            .ilike('student_id', normalized)
            .maybeSingle();
        if (existing != null) {
          final foundId = existing['id']?.toString();
          if (excludeUserId == null || foundId != excludeUserId) {
            return false;
          }
        }
      } catch (_) {}
    }
    return true;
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
    String? customStudentId,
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

    String assignedStudentId = '';
    if (role == UserRole.student) {
      if (customStudentId != null && customStudentId.trim().isNotEmpty) {
        final validationError = validateCustomStudentId(customStudentId);
        if (validationError != null) {
          throw Exception(validationError);
        }
        final normalizedId = normalizeCustomStudentId(customStudentId);
        final idTaken = _allAccounts.any(
          (a) => a.studentId.trim().toUpperCase() == normalizedId,
        );
        if (idTaken) {
          throw Exception(
            'Student ID "$normalizedId" is already in use. Please choose another ID.',
          );
        }
        assignedStudentId = normalizedId;
      } else {
        assignedStudentId = generateStudentId();
      }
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
      studentId: assignedStudentId,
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
      localUser.otpSentAt = null;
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
          final existingEmail = existing?['official_email']?.toString().trim() ?? cleanEmail;
          final localValidName = (localUser != null &&
                  !isPlaceholderRoleName(localUser.name) &&
                  !looksLikeEmail(localUser.name) &&
                  !looksLikeRoleId(localUser.name) &&
                  localUser.name.trim().isNotEmpty)
              ? localUser.name.trim()
              : '';
          final existingInvalid = existingName.isEmpty ||
              looksLikeEmail(existingName) ||
              looksLikeRoleId(existingName) ||
              isPlaceholderRoleName(existingName) ||
              isEmailLocalPartMatch(existingName, email: cleanEmail, officialEmail: existingEmail);
          final shouldSyncProfile = existing == null ||
              existingInvalid ||
              (localValidName.isNotEmpty && existingName != localValidName);

          if (shouldSyncProfile) {
            final roleToPersist = existing?['role']?.toString().trim().isNotEmpty == true
                ? existing!['role'].toString()
                : (localUser?.role.name ?? UserRole.student.name);
            final resolvedName = _resolveDisplayName(
              profileName: localValidName,
              localName: existingName,
              metadataName: supaUser.userMetadata?['name']?.toString() ??
                  supaUser.userMetadata?['full_name']?.toString(),
              email: cleanEmail,
              officialEmail: existingEmail,
              fallback: 'User',
            );

            if (existing == null) {
              final isVerifiedFlag = localUser?.verificationStatus == VerificationStatus.verified;
              final verifStatus = localUser?.verificationStatus.name ??
                  VerificationStatus.notVerified.name;
              final payload = <String, dynamic>{
                'role': roleToPersist,
                'name': resolvedName,
                'student_id': (localUser != null && localUser.studentId.isNotEmpty)
                    ? localUser.studentId
                    : ((supaUser.userMetadata?['student_id']?.toString().trim().isNotEmpty ?? false)
                        ? supaUser.userMetadata!['student_id'].toString().trim()
                        : (roleToPersist == 'student' ? generateStudentId() : null)),
                'teacher_id': (localUser != null && localUser.teacherId.isNotEmpty)
                    ? localUser.teacherId
                    : null,
                'admin_id': (localUser != null && localUser.adminId.isNotEmpty)
                    ? localUser.adminId
                    : null,
                'academic_level': localUser?.academicLevel ?? '1st Year CSE',
                'semester': localUser?.semester ?? 1,
                'department': localUser?.department ?? 'Department of Computer Science & Engineering',
                'academic_year': localUser?.academicYear ?? '2025-2026',
                'target_career_role': localUser?.targetCareerRole ?? 'Software Engineer',
                'institution': localUser?.institution ?? 'Department of CSE',
                'designation': (localUser != null && localUser.designation.isNotEmpty)
                    ? localUser.designation
                    : null,
                'official_email': (localUser != null && localUser.officialEmail.isNotEmpty)
                    ? localUser.officialEmail
                    : (supaUser.email ?? cleanEmail),
                'expertise': localUser?.expertise ?? ['Software Engineering', 'Algorithms'],
                'bio': localUser?.bio ?? '',
                'verification_status': verifStatus,
                'is_verified': isVerifiedFlag,
                'is_active': true,
                'created_at': DateTime.now().toIso8601String(),
              };
              await SupabaseAuthService.upsertProfile(payload);
            } else {
              // Update only non-privileged fields so protect_privileged_profile_fields trigger never rejects
              final metaStudentId = supaUser.userMetadata?['student_id']?.toString().trim() ?? '';
              final preferredStudentId = (localUser != null && localUser.studentId.isNotEmpty)
                  ? localUser.studentId
                  : metaStudentId;
              final existingStuId = existing['student_id']?.toString().trim() ?? '';
              final safeUpdate = <String, dynamic>{
                if (resolvedName != 'User') 'name': resolvedName,
                if (existingStuId.isEmpty && preferredStudentId.isNotEmpty)
                  'student_id': preferredStudentId,
                'official_email': (localUser != null && localUser.officialEmail.isNotEmpty)
                    ? localUser.officialEmail
                    : (supaUser.email ?? cleanEmail),
                'updated_at': DateTime.now().toIso8601String(),
              };
              await Supabase.instance.client
                  .from('profiles')
                  .update(safeUpdate)
                  .eq('id', supaUser.id);
            }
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

  /// Returns `true` when [value] appears to be an email address rather than a name.
  static bool looksLikeEmail(String value) {
    final trimmed = value.trim();
    return trimmed.contains('@');
  }

  /// Returns `true` when [value] looks like a generated Role ID or UUID rather than a name.
  static bool looksLikeRoleId(String value) {
    final trimmed = value.trim();
    if (RegExp(r'^CSE-(STU|TEA|ADM)-[A-Z0-9-]+$', caseSensitive: false)
        .hasMatch(trimmed)) {
      return true;
    }
    if (RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      caseSensitive: false,
    ).hasMatch(trimmed)) {
      return true;
    }
    if (RegExp(r'^\d{6,}$').hasMatch(trimmed)) {
      return true;
    }
    if (RegExp(r'^\d{2,}[A-Z]{2,}\d+$', caseSensitive: false).hasMatch(trimmed)) {
      return true;
    }
    return false;
  }

  /// Returns `true` when [value] is a generic role/placeholder label rather than a real person's name.
  static bool isPlaceholderRoleName(String value) {
    const placeholders = {
      'administrator',
      'admin',
      'faculty member',
      'teacher',
      'student',
      'cse user',
      'unnamed user',
      'user',
    };
    return placeholders.contains(value.trim().toLowerCase());
  }

  /// Returns `true` when [value] merely repeats the local-part prefix before `@`
  /// of [email] or [officialEmail] (e.g. `onlinejob00016` from `onlinejob00016@gmail.com`).
  static bool isEmailLocalPartMatch(
    String value, {
    String? email,
    String? officialEmail,
  }) {
    final clean = value.trim().toLowerCase();
    if (clean.isEmpty) return false;
    for (final e in [email, officialEmail]) {
      final raw = (e ?? '').trim().toLowerCase();
      final at = raw.indexOf('@');
      if (at > 0 && raw.substring(0, at).trim() == clean) {
        return true;
      }
    }
    return false;
  }

  /// Sanitizes a user display name so emails, role IDs, and generic role
  /// labels (like `Administrator` or `Faculty Member`) are never shown as names.
  static String safeDisplayName(
    String? rawName, {
    String fallback = 'Unnamed User',
    String? email,
    String? officialEmail,
  }) {
    final trimmed = (rawName ?? '').trim();
    if (trimmed.isNotEmpty &&
        !looksLikeEmail(trimmed) &&
        !looksLikeRoleId(trimmed) &&
        !isPlaceholderRoleName(trimmed) &&
        !isEmailLocalPartMatch(
          trimmed,
          email: email,
          officialEmail: officialEmail,
        )) {
      return trimmed;
    }
    return fallback;
  }

  static String _resolveDisplayName({
    String? profileName,
    String? localName,
    String? metadataName,
    String? email,
    String? officialEmail,
    String fallback = 'Unnamed User',
  }) {
    // Pass 1: Prefer a genuine human name (excluding emails, IDs, role placeholders, and email prefixes)
    for (final candidate in [profileName, localName, metadataName]) {
      final trimmed = (candidate ?? '').trim();
      if (trimmed.isNotEmpty &&
          !looksLikeEmail(trimmed) &&
          !looksLikeRoleId(trimmed) &&
          !isPlaceholderRoleName(trimmed) &&
          !isEmailLocalPartMatch(
            trimmed,
            email: email,
            officialEmail: officialEmail,
          )) {
        return trimmed;
      }
    }
    // Pass 2: If only an account handle exists (e.g. legacy row without metadata name), keep it rather than printing "Administrator"
    for (final candidate in [metadataName, profileName, localName]) {
      final trimmed = (candidate ?? '').trim();
      if (trimmed.isNotEmpty &&
          !looksLikeEmail(trimmed) &&
          !looksLikeRoleId(trimmed) &&
          !isPlaceholderRoleName(trimmed)) {
        return trimmed;
      }
    }
    return fallback;
  }

  /// True when the active signed-in user still has an unset or email-prefix/placeholder display name.
  bool get needsDisplayNameSetup {
    final user = _currentUser;
    if (user == null) return false;
    final clean = safeDisplayName(
      user.name,
      email: user.email,
      officialEmail: user.officialEmail,
      fallback: '',
    );
    return clean.isEmpty;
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
      final dbOfficialEmail = profile?['official_email']?.toString().trim() ?? '';

      UserAccount? cachedLocal;
      for (final a in _allAccounts) {
        if (a.id == supaUser.id ||
            (cleanEmail.isNotEmpty && a.email.trim().toLowerCase() == cleanEmail)) {
          cachedLocal = a;
          break;
        }
      }
      if (cachedLocal == null &&
          _currentUser != null &&
          (_currentUser!.id == supaUser.id ||
              (cleanEmail.isNotEmpty &&
                  _currentUser!.email.trim().toLowerCase() == cleanEmail))) {
        cachedLocal = _currentUser;
      }

      final metadataName = supaUser.userMetadata?['name']?.toString() ??
          supaUser.userMetadata?['full_name']?.toString();
      final resolvedName = _resolveDisplayName(
        profileName: profile?['name']?.toString(),
        localName: cachedLocal?.name,
        metadataName: metadataName,
        email: cleanEmail,
        officialEmail: dbOfficialEmail,
        fallback: 'Unnamed User',
      );

      final dbAvatar = profile?['avatar_url']?.toString().trim() ?? '';
      final metaAvatar = supaUser.userMetadata?['avatar_url']?.toString().trim() ?? '';
      final resolvedAvatar = dbAvatar.isNotEmpty
          ? dbAvatar
          : (metaAvatar.isNotEmpty ? metaAvatar : cachedLocal?.avatarUrl);

      if (profile != null) {
        final rawDbName = profile['name']?.toString().trim() ?? '';
        final dbNameInvalid = rawDbName.isEmpty ||
            looksLikeEmail(rawDbName) ||
            looksLikeRoleId(rawDbName) ||
            isPlaceholderRoleName(rawDbName) ||
            isEmailLocalPartMatch(
              rawDbName,
              email: cleanEmail,
              officialEmail: dbOfficialEmail,
            );
        final healMap = <String, dynamic>{};
        if (dbNameInvalid &&
            resolvedName != 'Unnamed User' &&
            !isEmailLocalPartMatch(
              resolvedName,
              email: cleanEmail,
              officialEmail: dbOfficialEmail,
            )) {
          healMap['name'] = resolvedName;
        }
        if (dbOfficialEmail.isEmpty && cleanEmail.isNotEmpty) {
          healMap['official_email'] = cleanEmail;
        }
        if (healMap.isNotEmpty) {
          healMap['updated_at'] = DateTime.now().toIso8601String();
          try {
            await Supabase.instance.client
                .from('profiles')
                .update(healMap)
                .eq('id', supaUser.id);
          } catch (_) {}
          if (healMap.containsKey('name')) {
            try {
              final stuId = profile['student_id']?.toString() ?? '';
              final teaId = profile['teacher_id']?.toString() ?? '';
              if (stuId.isNotEmpty) {
                await Supabase.instance.client
                    .from('teacher_connections')
                    .update({'student_name': resolvedName})
                    .eq('student_id', stuId);
              }
              if (teaId.isNotEmpty) {
                await Supabase.instance.client
                    .from('teacher_connections')
                    .update({'teacher_name': resolvedName})
                    .eq('teacher_id', teaId);
              }
            } catch (_) {}
          }
        }
      }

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
          avatarUrl: resolvedAvatar,
          isEmailVerified: true,
          emailVerifiedAt: DateTime.now(),
          studentId: (profile['student_id']?.toString().trim().isNotEmpty ?? false)
              ? profile['student_id'].toString().trim()
              : (supaUser.userMetadata?['student_id']?.toString().trim() ?? ''),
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
          name: (existing != null &&
                  !looksLikeEmail(existing.name) &&
                  !looksLikeRoleId(existing.name) &&
                  existing.name.trim().isNotEmpty)
              ? existing.name
              : resolvedName,
          email: cleanEmail,
          avatarUrl: resolvedAvatar,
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
      final updatedHash = newPassword.hashCode.toString();
      if (_currentUser != null) {
        _currentUser!.passwordHash = updatedHash;
        _updateAccountInList(_currentUser!);
        await StorageService.saveActiveAccount(_currentUser);
        await StorageService.saveUserAccounts(_allAccounts);
      }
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

  /// Sends a 6-digit verification OTP to the active user's Gmail before allowing
  /// Student profile or Student ID modifications.
  Future<String> sendProfileUpdateOtp({bool isResend = false}) async {
    final user = _activeAccount;
    final cleanEmail = user.email.trim().toLowerCase();
    if (!validateEmail(cleanEmail)) {
      throw Exception('A valid verified Gmail address is required.');
    }

    if (isResend && user.otpSentAt != null) {
      final secondsSince = DateTime.now().difference(user.otpSentAt!).inSeconds;
      if (secondsSince < 30) {
        final waitSec = 30 - secondsSince;
        throw Exception(
          'Please wait $waitSec seconds before requesting another OTP.',
        );
      }
    }

    final code = (100000 + Random().nextInt(900000)).toString();
    final now = DateTime.now();
    user.verificationOtp = code;
    user.otpSentAt = now;
    user.otpExpiresAt = now.add(const Duration(minutes: 10));

    _updateAccountInList(user);
    await StorageService.saveActiveAccount(user);
    await StorageService.saveUserAccounts(_allAccounts);

    if (SupabaseAuthService.isInitialized) {
      await SupabaseAuthService.sendOtp(cleanEmail, shouldCreateUser: false);
      await addAuditLog(
        action: 'PROFILE_UPDATE_OTP_SENT',
        details: 'Profile modification OTP sent via Supabase to $cleanEmail',
        targetId: user.id,
        targetName: user.name,
      );
      notifyListeners();
      return '';
    }

    await addAuditLog(
      action: 'PROFILE_UPDATE_OTP_SENT',
      details: 'Profile modification OTP generated for $cleanEmail',
      targetId: user.id,
      targetName: user.name,
    );
    notifyListeners();
    return code;
  }

  /// Verifies the 6-digit Gmail OTP sent for profile modification.
  Future<void> verifyProfileUpdateOtp(String otp) async {
    final user = _activeAccount;
    final cleanEmail = user.email.trim().toLowerCase();
    final cleanOtp = otp.trim();

    if (cleanOtp.length != 6 || int.tryParse(cleanOtp) == null) {
      throw Exception('Please enter the exact 6-digit OTP sent to your Gmail.');
    }

    if (SupabaseAuthService.isInitialized) {
      await SupabaseAuthService.verifyOtp(
        cleanEmail,
        cleanOtp,
        type: OtpType.email,
      );
    } else {
      if (user.otpExpiresAt != null && DateTime.now().isAfter(user.otpExpiresAt!)) {
        throw Exception('Verification code has expired. Please request a new OTP.');
      }
      if (user.verificationOtp == null || cleanOtp != user.verificationOtp) {
        throw Exception('Invalid 6-digit Gmail OTP code entered.');
      }
    }

    user.verificationOtp = null;
    user.otpExpiresAt = null;
    user.otpSentAt = null;
    _updateAccountInList(user);
    await StorageService.saveActiveAccount(user);
    await StorageService.saveUserAccounts(_allAccounts);

    await addAuditLog(
      action: 'PROFILE_UPDATE_OTP_VERIFIED',
      details: 'Gmail OTP verified for profile/ID modification ($cleanEmail)',
      targetId: user.id,
      targetName: user.name,
    );
    notifyListeners();
  }

  /// Verifies [otp] via Gmail OTP before applying any Student profile or
  /// custom Student ID updates. Only Students may modify `studentId`.
  Future<void> updateStudentProfileWithOtp({
    required String otp,
    String? name,
    String? studentId,
    String? academicLevel,
    int? semester,
    String? department,
    String? academicYear,
    String? targetCareerRole,
    int? weeklyStudyHours,
    String? institution,
  }) async {
    if (!_activeAccount.isStudent) {
      throw Exception('Only student accounts can modify Student ID and student profile via this flow.');
    }

    if (studentId != null &&
        studentId.trim().isNotEmpty &&
        normalizeCustomStudentId(studentId) != _activeAccount.studentId.toUpperCase()) {
      final err = validateCustomStudentId(studentId);
      if (err != null) throw Exception(err);
      final normalized = normalizeCustomStudentId(studentId);
      final available = await isStudentIdAvailableAsync(
        normalized,
        excludeUserId: _activeAccount.id,
      );
      if (!available) {
        throw Exception('Student ID "$normalized" is already taken. Please choose another.');
      }
    }

    await verifyProfileUpdateOtp(otp);

    await updateStudentProfile(
      name: name,
      studentId: studentId,
      academicLevel: academicLevel,
      semester: semester,
      department: department,
      academicYear: academicYear,
      targetCareerRole: targetCareerRole,
      weeklyStudyHours: weeklyStudyHours,
      institution: institution,
    );
  }

  // Update Student Profile (Students may also customize their preferred Student ID >= 6 digits)
  Future<void> updateStudentProfile({
    String? name,
    String? email,
    String? studentId,
    String? academicLevel,
    int? semester,
    String? department,
    String? academicYear,
    String? targetCareerRole,
    int? weeklyStudyHours,
    String? institution,
  }) async {
    final oldStudentId = _activeAccount.studentId;
    String? normalizedNewStudentId;

    if (studentId != null &&
        studentId.trim().isNotEmpty &&
        normalizeCustomStudentId(studentId) != oldStudentId.toUpperCase()) {
      if (!_activeAccount.isStudent) {
        throw Exception('Only student accounts can modify their Student ID.');
      }
      final err = validateCustomStudentId(studentId);
      if (err != null) throw Exception(err);
      normalizedNewStudentId = normalizeCustomStudentId(studentId);
      final available = await isStudentIdAvailableAsync(
        normalizedNewStudentId,
        excludeUserId: _activeAccount.id,
      );
      if (!available) {
        throw Exception(
          'Student ID "$normalizedNewStudentId" is already taken. Please choose another.',
        );
      }

      if (SupabaseAuthService.isInitialized &&
          SupabaseAuthService.currentUser != null) {
        final uid = SupabaseAuthService.currentUser!.id;
        try {
          await Supabase.instance.client
              .from('profiles')
              .update({
                'student_id': normalizedNewStudentId,
                'updated_at': DateTime.now().toIso8601String(),
              })
              .eq('id', uid);
        } on PostgrestException catch (e) {
          if (e.code == '23505') {
            throw Exception(
              'Student ID "$normalizedNewStudentId" is already registered to another student.',
            );
          }
          rethrow;
        }
      }
      _activeAccount.studentId = normalizedNewStudentId;
    }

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

    if (SupabaseAuthService.isInitialized &&
        SupabaseAuthService.currentUser != null) {
      final uid = SupabaseAuthService.currentUser!.id;
      final updatePayload = <String, dynamic>{
        'name': _activeAccount.name,
        'student_id': ?normalizedNewStudentId,
        'academic_level': _activeAccount.academicLevel,
        'semester': _activeAccount.semester,
        'department': _activeAccount.department,
        'academic_year': _activeAccount.academicYear,
        'target_career_role': _activeAccount.targetCareerRole,
        'weekly_study_hours': _activeAccount.weeklyStudyHours,
        'institution': _activeAccount.studentInstitution,
        'updated_at': DateTime.now().toIso8601String(),
      };
      try {
        await Supabase.instance.client
            .from('profiles')
            .update(updatePayload)
            .eq('id', uid);
      } catch (_) {}

      final metaUpdates = <String, dynamic>{
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        'student_id': ?normalizedNewStudentId,
      };
      if (metaUpdates.isNotEmpty) {
        try {
          await Supabase.instance.client.auth
              .updateUser(UserAttributes(data: metaUpdates));
        } catch (_) {}
      }

      if (normalizedNewStudentId != null && oldStudentId.isNotEmpty) {
        try {
          await Supabase.instance.client
              .from('teacher_connections')
              .update({'student_id': normalizedNewStudentId})
              .eq('student_user_id', uid);
        } catch (_) {}
        try {
          await Supabase.instance.client
              .from('assignments')
              .update({'student_id': normalizedNewStudentId})
              .eq('student_user_id', uid);
        } catch (_) {}
        try {
          await Supabase.instance.client
              .from('documents')
              .update({'sender_id': normalizedNewStudentId})
              .eq('sender_user_id', uid);
        } catch (_) {}
      }
    }

    if (normalizedNewStudentId != null && oldStudentId.isNotEmpty) {
      for (var i = 0; i < _connections.length; i++) {
        final c = _connections[i];
        if (c.studentId == oldStudentId) {
          _connections[i] = TeacherConnection(
            id: c.id,
            studentId: normalizedNewStudentId,
            studentName: c.studentName,
            studentEmail: c.studentEmail,
            studentAcademicLevel: c.studentAcademicLevel,
            studentAvatarUrl: c.studentAvatarUrl,
            teacherId: c.teacherId,
            teacherName: c.teacherName,
            teacherDesignation: c.teacherDesignation,
            teacherInstitution: c.teacherInstitution,
            teacherIsVerified: c.teacherIsVerified,
            teacherAvatarUrl: c.teacherAvatarUrl,
            status: c.status,
            introNote: c.introNote,
            createdAt: c.createdAt,
            respondedAt: c.respondedAt,
          );
        }
      }
      await StorageService.saveTeacherConnections(_connections);
    }

    if (name != null && name.trim().isNotEmpty) {
      await _propagateNameUpdate(_activeAccount);
    }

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

    if (SupabaseAuthService.isInitialized &&
        SupabaseAuthService.currentUser != null) {
      final uid = SupabaseAuthService.currentUser!.id;
      final updatePayload = <String, dynamic>{
        'name': _activeAccount.name,
        'designation': _activeAccount.designation,
        'institution': _activeAccount.institution,
        'official_email': _activeAccount.officialEmail.isNotEmpty
            ? _activeAccount.officialEmail
            : _activeAccount.email,
        'expertise': _activeAccount.expertise,
        'qualifications': _activeAccount.qualifications,
        'bio': _activeAccount.bio,
        'updated_at': DateTime.now().toIso8601String(),
      };
      try {
        await Supabase.instance.client
            .from('profiles')
            .update(updatePayload)
            .eq('id', uid);
      } catch (_) {}
      if (name != null && name.trim().isNotEmpty) {
        try {
          await Supabase.instance.client.auth
              .updateUser(UserAttributes(data: {'name': name.trim()}));
        } catch (_) {}
      }
    }

    if (name != null && name.trim().isNotEmpty) {
      await _propagateNameUpdate(_activeAccount);
    }

    notifyListeners();
  }

  /// Updates the active user's Administrator profile fields and propagates name changes.
  Future<void> updateAdminProfile({
    String? name,
    String? designation,
    String? institution,
  }) async {
    if (name != null && name.trim().isNotEmpty) {
      _activeAccount.name = name.trim();
    }
    if (designation != null) {
      _activeAccount.adminDesignation = designation.trim();
      _activeAccount.designation = designation.trim();
    }
    if (institution != null) {
      _activeAccount.institution = institution.trim();
    }

    _updateAccountInList(_activeAccount);
    await StorageService.saveActiveAccount(_activeAccount);
    await StorageService.saveUserAccounts(_allAccounts);

    if (SupabaseAuthService.isInitialized &&
        SupabaseAuthService.currentUser != null) {
      final uid = SupabaseAuthService.currentUser!.id;
      try {
        await Supabase.instance.client.from('profiles').update({
          'name': _activeAccount.name,
          'designation': _activeAccount.adminDesignation,
          'institution': _activeAccount.institution,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', uid);
      } catch (_) {}
      if (name != null && name.trim().isNotEmpty) {
        try {
          await Supabase.instance.client.auth
              .updateUser(UserAttributes(data: {'name': name.trim()}));
        } catch (_) {}
      }
    }

    notifyListeners();
  }

  /// Uploads/updates or removes the active user's profile picture across
  /// local storage, Supabase Storage, Auth metadata, and `public.profiles`.
  Future<String?> updateUserAvatar({
    String? filePath,
    bool remove = false,
  }) async {
    String? finalPath;

    if (!remove && filePath != null && filePath.trim().isNotEmpty) {
      final sourceFile = File(filePath);
      if (await sourceFile.exists()) {
        // Always persist a local copy so avatars load offline/in tests cleanly
        try {
          final appDocs = await getApplicationDocumentsDirectory();
          final avatarsDir = Directory('${appDocs.path}/avatars');
          if (!await avatarsDir.exists()) {
            await avatarsDir.create(recursive: true);
          }
          final ext = SupabaseStorageService.extractExtension(filePath);
          final safeExt = ext.isNotEmpty ? ext : 'jpg';
          final localCopy = File(
            '${avatarsDir.path}/${_activeAccount.id}_${DateTime.now().millisecondsSinceEpoch}.$safeExt',
          );
          await sourceFile.copy(localCopy.path);
          finalPath = localCopy.path;
        } catch (_) {
          finalPath = sourceFile.path;
        }

        // Upload to Supabase Storage `assignments` bucket under `<uid>/avatars/...`
        if (SupabaseAuthService.isInitialized &&
            SupabaseAuthService.currentUser != null) {
          try {
            final uid = SupabaseAuthService.currentUser!.id;
            final uploadedStoragePath = await SupabaseStorageService.uploadFile(
              file: sourceFile,
              userId: uid,
              category: 'avatars',
            );
            finalPath = uploadedStoragePath;
          } catch (e) {
            debugPrint('Avatar upload to Supabase Storage error: $e');
          }
        }
      }
    }

    _activeAccount.avatarUrl = remove ? null : finalPath;
    _updateAccountInList(_activeAccount);
    await StorageService.saveActiveAccount(_activeAccount);
    await StorageService.saveUserAccounts(_allAccounts);

    if (SupabaseAuthService.isInitialized &&
        SupabaseAuthService.currentUser != null) {
      final uid = SupabaseAuthService.currentUser!.id;
      try {
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(data: {'avatar_url': finalPath ?? ''}),
        );
      } catch (_) {}
      try {
        await Supabase.instance.client.from('profiles').update({
          'avatar_url': finalPath,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', uid);
      } catch (_) {}
    }

    notifyListeners();
    return finalPath;
  }

  Future<void> _propagateNameUpdate(UserAccount user) async {
    final safeName = safeDisplayName(user.name, fallback: '');
    if (safeName.isEmpty) return;

    bool connUpdated = false;
    for (var i = 0; i < _connections.length; i++) {
      final c = _connections[i];
      final matchStu = user.studentId.isNotEmpty && c.studentId == user.studentId;
      final matchTea = user.teacherId.isNotEmpty && c.teacherId == user.teacherId;
      if (matchStu || matchTea) {
        _connections[i] = TeacherConnection(
          id: c.id,
          studentId: c.studentId,
          studentName: matchStu ? safeName : c.studentName,
          studentEmail: c.studentEmail,
          studentAcademicLevel: c.studentAcademicLevel,
          studentAvatarUrl: matchStu ? user.avatarUrl : c.studentAvatarUrl,
          teacherId: c.teacherId,
          teacherName: matchTea ? safeName : c.teacherName,
          teacherDesignation: c.teacherDesignation,
          teacherInstitution: c.teacherInstitution,
          teacherIsVerified: c.teacherIsVerified,
          teacherAvatarUrl: matchTea ? user.avatarUrl : c.teacherAvatarUrl,
          status: c.status,
          introNote: c.introNote,
          createdAt: c.createdAt,
          respondedAt: c.respondedAt,
        );
        connUpdated = true;
      }
    }
    if (connUpdated) {
      await StorageService.saveTeacherConnections(_connections);
    }

    if (SupabaseAuthService.isInitialized) {
      try {
        if (user.studentId.isNotEmpty) {
          await Supabase.instance.client
              .from('teacher_connections')
              .update({'student_name': safeName})
              .eq('student_id', user.studentId);
        }
        if (user.teacherId.isNotEmpty) {
          await Supabase.instance.client
              .from('teacher_connections')
              .update({'teacher_name': safeName})
              .eq('teacher_id', user.teacherId);
        }
      } catch (_) {}
    }
  }

  /// Resolves an avatar path/URL for [roleId] or [userId] from known accounts/connections.
  String? findAvatarFor({String? roleId, String? userId}) {
    final cleanUid = (userId ?? '').trim();
    final cleanRoleId = (roleId ?? '').trim().toUpperCase();

    if (_currentUser != null) {
      if ((cleanUid.isNotEmpty && _currentUser!.id == cleanUid) ||
          (cleanRoleId.isNotEmpty &&
              (_currentUser!.studentId.toUpperCase() == cleanRoleId ||
                  _currentUser!.teacherId.toUpperCase() == cleanRoleId ||
                  _currentUser!.adminId.toUpperCase() == cleanRoleId))) {
        if ((_currentUser!.avatarUrl ?? '').isNotEmpty) {
          return _currentUser!.avatarUrl;
        }
      }
    }

    for (final a in _allAccounts) {
      if ((cleanUid.isNotEmpty && a.id == cleanUid) ||
          (cleanRoleId.isNotEmpty &&
              (a.studentId.toUpperCase() == cleanRoleId ||
                  a.teacherId.toUpperCase() == cleanRoleId ||
                  a.adminId.toUpperCase() == cleanRoleId))) {
        if ((a.avatarUrl ?? '').isNotEmpty) return a.avatarUrl;
      }
    }

    for (final c in _connections) {
      if (cleanRoleId.isNotEmpty && c.studentId.toUpperCase() == cleanRoleId) {
        if ((c.studentAvatarUrl ?? '').isNotEmpty) return c.studentAvatarUrl;
      }
      if (cleanRoleId.isNotEmpty && c.teacherId.toUpperCase() == cleanRoleId) {
        if ((c.teacherAvatarUrl ?? '').isNotEmpty) return c.teacherAvatarUrl;
      }
    }
    return null;
  }

  /// Resolves a student's real display name from known accounts/connections
  /// so stale IDs or email prefixes never appear in assignments or history.
  String resolveStudentDisplayName(
    String studentId, {
    String? candidateName,
  }) {
    final cleanId = studentId.trim().toUpperCase();
    for (final a in _allAccounts) {
      if (cleanId.isNotEmpty && a.studentId.toUpperCase() == cleanId) {
        final resolved = _resolveDisplayName(
          profileName: a.name,
          fallback: '',
        );
        if (resolved.isNotEmpty) return resolved;
      }
    }
    for (final c in _connections) {
      if (cleanId.isNotEmpty && c.studentId.toUpperCase() == cleanId) {
        final resolved = _resolveDisplayName(
          profileName: c.studentName,
          fallback: '',
        );
        if (resolved.isNotEmpty) return resolved;
      }
    }
    return _resolveDisplayName(profileName: candidateName, fallback: 'Student');
  }

  /// Resolves a teacher's real display name from known accounts/connections.
  String resolveTeacherDisplayName(
    String teacherId, {
    String? candidateName,
  }) {
    final cleanId = teacherId.trim().toUpperCase();
    for (final a in _allAccounts) {
      if (cleanId.isNotEmpty && a.teacherId.toUpperCase() == cleanId) {
        final resolved = _resolveDisplayName(
          profileName: a.name,
          fallback: '',
        );
        if (resolved.isNotEmpty) return resolved;
      }
    }
    for (final c in _connections) {
      if (cleanId.isNotEmpty && c.teacherId.toUpperCase() == cleanId) {
        final resolved = _resolveDisplayName(profileName: c.teacherName, fallback: '');
        if (resolved.isNotEmpty) return resolved;
      }
    }
    return _resolveDisplayName(profileName: candidateName, fallback: 'Faculty Member');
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

        final teacher = userFromProfileMap(row);
        teacher.activeRole = UserRole.teacher;
        if (teacher.teacherId.isEmpty) teacher.teacherId = cleanId;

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

      final rawRows = List<Map<String, dynamic>>.from(rows);
      final Map<String, Map<String, dynamic>> profileByStudentId = {};
      final Map<String, Map<String, dynamic>> profileByTeacherId = {};

      // Enrich connections from live `profiles` so real names, avatars,
      // designations, institutions, and verification badges stay accurate.
      try {
        final profileRows = await Supabase.instance.client
            .from('profiles')
            .select();
        for (final p in List<Map<String, dynamic>>.from(profileRows)) {
          final stuId = p['student_id']?.toString().trim().toUpperCase() ?? '';
          final teaId = p['teacher_id']?.toString().trim().toUpperCase() ?? '';
          if (stuId.isNotEmpty) profileByStudentId[stuId] = p;
          if (teaId.isNotEmpty) profileByTeacherId[teaId] = p;

          final converted = userFromProfileMap(p);
          if (converted.id.isNotEmpty && converted.id != supaUser.id) {
            final idx = _allAccounts.indexWhere((a) => a.id == converted.id);
            if (idx == -1) {
              _allAccounts.add(converted);
            } else {
              _allAccounts[idx] = converted;
            }
          }
        }
      } catch (_) {}

      final synced = <TeacherConnection>[];
      for (final r in rawRows) {
        final rawStatus = (r['status']?.toString().toLowerCase() ?? 'pending');
        final status = rawStatus == 'connected' || rawStatus == 'accepted'
            ? ConnectionStatus.accepted
            : rawStatus == 'rejected'
                ? ConnectionStatus.rejected
                : ConnectionStatus.pending;

        final stuId = r['student_id']?.toString() ?? '';
        final teaId = r['teacher_id']?.toString() ?? '';
        final stuProf = profileByStudentId[stuId.trim().toUpperCase()];
        final teaProf = profileByTeacherId[teaId.trim().toUpperCase()];

        final stuEmail = stuProf?['official_email']?.toString().trim() ?? '';
        final teaEmail = teaProf?['official_email']?.toString().trim() ?? '';

        final resolvedStudentName = _resolveDisplayName(
          profileName: stuProf?['name']?.toString(),
          localName: r['student_name']?.toString(),
          email: stuEmail,
          fallback: 'Student',
        );
        final resolvedTeacherName = _resolveDisplayName(
          profileName: teaProf?['name']?.toString(),
          localName: r['teacher_name']?.toString(),
          email: teaEmail,
          fallback: 'Faculty Member',
        );

        final teaVerified = teaProf?['is_verified'] == true ||
            teaProf?['verification_status']?.toString().toLowerCase() == 'verified';
        final stuLevel = stuProf?['academic_level']?.toString().trim() ?? '';
        final stuSem = stuProf?['semester'];
        final formattedStuLevel = stuLevel.isNotEmpty
            ? (stuSem != null ? '$stuLevel (Sem $stuSem)' : stuLevel)
            : '';

        synced.add(
          TeacherConnection(
            id: r['id']?.toString() ?? '',
            studentId: stuId,
            studentName: resolvedStudentName,
            studentEmail: stuEmail,
            studentAcademicLevel: formattedStuLevel,
            studentAvatarUrl: stuProf?['avatar_url']?.toString(),
            teacherId: teaId,
            teacherName: resolvedTeacherName,
            teacherDesignation: (teaProf?['designation']?.toString().trim().isNotEmpty ?? false)
                ? teaProf!['designation'].toString().trim()
                : 'Faculty Member',
            teacherInstitution: (teaProf?['institution']?.toString().trim().isNotEmpty ?? false)
                ? teaProf!['institution'].toString().trim()
                : 'Department of CSE',
            teacherIsVerified: teaVerified,
            teacherAvatarUrl: teaProf?['avatar_url']?.toString(),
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
      await StorageService.saveUserAccounts(_allAccounts);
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
      studentName: safeDisplayName(_activeAccount.name, fallback: 'Student'),
      studentEmail: _activeAccount.email,
      studentAcademicLevel: '${_activeAccount.academicLevel} (Sem ${_activeAccount.semester})',
      studentAvatarUrl: _activeAccount.avatarUrl,
      teacherId: teacher.teacherId,
      teacherName: safeDisplayName(teacher.name, fallback: 'Faculty Member'),
      teacherDesignation: teacher.designation,
      teacherInstitution: teacher.institution,
      teacherIsVerified: teacher.isVerifiedTeacher,
      teacherAvatarUrl: teacher.avatarUrl,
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

  /// Converts a Supabase `profiles` map into a sanitized [UserAccount].
  UserAccount userFromProfileMap(Map<String, dynamic> row) {
    final roleStr = row['role']?.toString().trim().toLowerCase() ?? 'student';
    final parsedRole = UserRole.values.firstWhere(
      (r) => r.name == roleStr,
      orElse: () => UserRole.student,
    );
    final rawEmail = row['email']?.toString().trim() ?? '';
    final officialEmail = row['official_email']?.toString().trim() ?? '';
    final effectiveEmail = rawEmail.isNotEmpty ? rawEmail : officialEmail;
    final isVerified = row['is_verified'] == true ||
        row['verification_status']?.toString().toLowerCase() == 'verified';
    final verifStatus = isVerified
        ? VerificationStatus.verified
        : VerificationStatus.values.firstWhere(
            (v) => v.name == row['verification_status']?.toString(),
            orElse: () => VerificationStatus.notVerified,
          );
    final authorized = <UserRole>[parsedRole];
    if (parsedRole == UserRole.admin && !authorized.contains(UserRole.teacher)) {
      authorized.add(UserRole.teacher);
    }

    return UserAccount(
      id: row['id']?.toString() ?? '',
      role: parsedRole,
      authorizedRoles: authorized,
      activeRole: parsedRole,
      name: _resolveDisplayName(
        profileName: row['name']?.toString(),
        email: effectiveEmail,
        officialEmail: officialEmail,
        fallback: 'Unnamed User',
      ),
      email: effectiveEmail,
      avatarUrl: row['avatar_url']?.toString(),
      isEmailVerified: true,
      studentId: row['student_id']?.toString() ?? '',
      teacherId: row['teacher_id']?.toString() ?? '',
      adminId: row['admin_id']?.toString() ?? '',
      academicLevel: row['academic_level']?.toString() ?? '1st Year CSE',
      semester: row['semester'] is int
          ? row['semester'] as int
          : int.tryParse(row['semester']?.toString() ?? '') ?? 1,
      department: row['department']?.toString() ??
          'Department of Computer Science & Engineering',
      academicYear: row['academic_year']?.toString() ?? '2025-2026',
      targetCareerRole:
          row['target_career_role']?.toString() ?? 'Software Engineer',
      weeklyStudyHours: row['weekly_study_hours'] is int
          ? row['weekly_study_hours'] as int
          : int.tryParse(row['weekly_study_hours']?.toString() ?? '') ?? 15,
      institution: row['institution']?.toString() ?? 'Department of CSE',
      studentInstitution:
          row['institution']?.toString() ?? 'Department of CSE',
      designation: row['designation']?.toString() ?? '',
      adminDesignation: row['designation']?.toString() ?? '',
      officialEmail:
          officialEmail.isNotEmpty ? officialEmail : effectiveEmail,
      expertise: row['expertise'] is List
          ? List<String>.from(row['expertise'])
          : const ['Computer Science'],
      qualifications:
          row['qualifications']?.toString() ?? 'B.Sc / M.Sc in CSE',
      bio: row['bio']?.toString() ?? '',
      verificationStatus: verifStatus,
      isActive: row['is_active'] != false,
    );
  }

  /// Looks up a Student, Teacher, or Admin profile by [userId], [roleId], or
  /// [email] from local cache first and live Supabase `profiles` when connected.
  Future<UserAccount?> lookupUserProfileAsync({
    String? userId,
    String? roleId,
    String? email,
    UserRole? expectedRole,
  }) async {
    final cleanUid = (userId ?? '').trim();
    final cleanRoleId = (roleId ?? '').trim().toUpperCase();
    final cleanEmail = (email ?? '').trim().toLowerCase();

    UserAccount? localMatch;
    for (final a in _allAccounts) {
      if (cleanUid.isNotEmpty && a.id == cleanUid) {
        localMatch = a;
        break;
      }
      if (cleanRoleId.isNotEmpty &&
          (a.studentId.toUpperCase() == cleanRoleId ||
              a.teacherId.toUpperCase() == cleanRoleId ||
              a.adminId.toUpperCase() == cleanRoleId)) {
        localMatch = a;
        break;
      }
      if (cleanEmail.isNotEmpty &&
          a.email.trim().toLowerCase() == cleanEmail) {
        localMatch = a;
        break;
      }
    }

    if (!SupabaseAuthService.isInitialized) return localMatch;

    try {
      Map<String, dynamic>? row;
      if (cleanUid.contains('-')) {
        row = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', cleanUid)
            .maybeSingle();
      }
      if (row == null && cleanRoleId.isNotEmpty) {
        if (cleanRoleId.startsWith('CSE-TEA') ||
            expectedRole == UserRole.teacher) {
          row = await Supabase.instance.client
              .from('profiles')
              .select()
              .ilike('teacher_id', cleanRoleId)
              .maybeSingle();
        }
        if (row == null &&
            (cleanRoleId.startsWith('CSE-STU') ||
                expectedRole == UserRole.student)) {
          row = await Supabase.instance.client
              .from('profiles')
              .select()
              .ilike('student_id', cleanRoleId)
              .maybeSingle();
        }
        if (row == null &&
            (cleanRoleId.startsWith('CSE-ADM') ||
                expectedRole == UserRole.admin)) {
          row = await Supabase.instance.client
              .from('profiles')
              .select()
              .ilike('admin_id', cleanRoleId)
              .maybeSingle();
        }
        row ??= await Supabase.instance.client
            .from('profiles')
            .select()
            .or('teacher_id.ilike.$cleanRoleId,student_id.ilike.$cleanRoleId,admin_id.ilike.$cleanRoleId')
            .maybeSingle();
      }
      if (row == null && cleanEmail.isNotEmpty) {
        row = await Supabase.instance.client
            .from('profiles')
            .select()
            .ilike('official_email', cleanEmail)
            .maybeSingle();
      }

      if (row != null) {
        final fetched = userFromProfileMap(row);
        final idx = _allAccounts.indexWhere((a) => a.id == fetched.id);
        if (idx == -1) {
          _allAccounts.add(fetched);
        } else {
          _allAccounts[idx] = fetched;
        }
        return fetched;
      }
    } catch (e) {
      debugPrint('lookupUserProfileAsync error: $e');
    }

    return localMatch;
  }

  /// Fetches Administrator profiles so Teachers can inspect Admin profiles.
  Future<List<UserAccount>> fetchAdminsAsync() async {
    final byKey = <String, UserAccount>{};
    for (final u in _allAccounts) {
      if (u.canAccessAdmin) {
        final key = u.id.isNotEmpty ? u.id : u.email.trim().toLowerCase();
        byKey[key] = u;
      }
    }

    if (SupabaseAuthService.isInitialized) {
      try {
        final rows = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('role', 'admin')
            .order('created_at', ascending: false);
        for (final row in List<Map<String, dynamic>>.from(rows)) {
          final admin = userFromProfileMap(row);
          final key =
              admin.id.isNotEmpty ? admin.id : admin.email.trim().toLowerCase();
          byKey[key] = admin;
        }
      } catch (e) {
        debugPrint('fetchAdminsAsync error: $e');
      }
    }

    return byKey.values.toList();
  }

  int get unreadNotificationCount {
    return getNotificationsForActiveUser().where((n) => !n.isRead).length;
  }
}
