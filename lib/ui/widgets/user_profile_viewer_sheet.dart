import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/ui/widgets/user_avatar.dart';
import 'package:cse_pathfinder/ui/widgets/verified_faculty_badge.dart';

/// Opens the unified modal profile viewer sheet showing Name, Role ID,
/// Gmail/Email (only revealed here and on own Profile Settings), and basic info.
Future<void> showUserProfileSheet(
  BuildContext context, {
  UserAccount? account,
  Map<String, dynamic>? profileMap,
  String? userId,
  String? roleId,
  String? fallbackName,
  UserRole? fallbackRole,
  String? fallbackEmail,
  String? fallbackInstitution,
  String? fallbackDepartment,
  String? fallbackAcademicLevel,
  String? fallbackDesignation,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      expand: false,
      builder: (ctx, scrollController) => UserProfileViewerSheet(
        scrollController: scrollController,
        account: account,
        profileMap: profileMap,
        userId: userId,
        roleId: roleId,
        fallbackName: fallbackName,
        fallbackRole: fallbackRole,
        fallbackEmail: fallbackEmail,
        fallbackInstitution: fallbackInstitution,
        fallbackDepartment: fallbackDepartment,
        fallbackAcademicLevel: fallbackAcademicLevel,
        fallbackDesignation: fallbackDesignation,
      ),
    ),
  );
}

/// Unified profile viewer for Student, Teacher, and Admin profiles.
class UserProfileViewerSheet extends StatefulWidget {
  final ScrollController? scrollController;
  final UserAccount? account;
  final Map<String, dynamic>? profileMap;
  final String? userId;
  final String? roleId;
  final String? fallbackName;
  final UserRole? fallbackRole;
  final String? fallbackEmail;
  final String? fallbackInstitution;
  final String? fallbackDepartment;
  final String? fallbackAcademicLevel;
  final String? fallbackDesignation;

  const UserProfileViewerSheet({
    super.key,
    this.scrollController,
    this.account,
    this.profileMap,
    this.userId,
    this.roleId,
    this.fallbackName,
    this.fallbackRole,
    this.fallbackEmail,
    this.fallbackInstitution,
    this.fallbackDepartment,
    this.fallbackAcademicLevel,
    this.fallbackDesignation,
  });

  @override
  State<UserProfileViewerSheet> createState() => _UserProfileViewerSheetState();
}

class _UserProfileViewerSheetState extends State<UserProfileViewerSheet> {
  UserAccount? _resolvedAccount;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initProfile();
  }

  void _initProfile() {
    final accountProvider = context.read<AccountProvider>();
    if (widget.account != null) {
      _resolvedAccount = widget.account;
      return;
    }
    if (widget.profileMap != null) {
      _resolvedAccount = accountProvider.userFromProfileMap(widget.profileMap!);
      return;
    }

    final guessedRole = widget.fallbackRole ?? _guessRoleFromId(widget.roleId);
    final roleFallbackName = guessedRole == UserRole.admin
        ? 'Administrator'
        : (guessedRole == UserRole.teacher ? 'Faculty Member' : 'Student');
    final cleanId = (widget.roleId ?? '').trim();

    _resolvedAccount = UserAccount(
      id: widget.userId ?? '',
      role: guessedRole,
      authorizedRoles: guessedRole == UserRole.admin
          ? [UserRole.admin, UserRole.teacher]
          : [guessedRole],
      activeRole: guessedRole,
      name: AccountProvider.safeDisplayName(
        widget.fallbackName,
        fallback: roleFallbackName,
      ),
      email: (widget.fallbackEmail ?? '').trim(),
      officialEmail: (widget.fallbackEmail ?? '').trim(),
      studentId: guessedRole == UserRole.student ? cleanId : '',
      teacherId: guessedRole == UserRole.teacher ? cleanId : '',
      adminId: guessedRole == UserRole.admin ? cleanId : '',
      institution: widget.fallbackInstitution ?? 'Department of CSE',
      studentInstitution: widget.fallbackInstitution ?? 'Department of CSE',
      department: widget.fallbackDepartment ??
          'Department of Computer Science & Engineering',
      academicLevel: widget.fallbackAcademicLevel ?? 'CSE Undergraduate',
      designation: widget.fallbackDesignation ?? '',
      adminDesignation: widget.fallbackDesignation ?? '',
    );

    _fetchRemoteProfile();
  }

  UserRole _guessRoleFromId(String? roleId) {
    final upper = (roleId ?? '').trim().toUpperCase();
    if (upper.startsWith('CSE-ADM')) return UserRole.admin;
    if (upper.startsWith('CSE-TEA')) return UserRole.teacher;
    return UserRole.student;
  }

  Future<void> _fetchRemoteProfile() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final accountProvider = context.read<AccountProvider>();
      final live = await accountProvider.lookupUserProfileAsync(
        userId: widget.userId,
        roleId: widget.roleId,
        email: widget.fallbackEmail,
        expectedRole: widget.fallbackRole,
      );
      if (!mounted) return;
      if (live != null) {
        setState(() {
          _resolvedAccount = live;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _copyValue(String label, String value, bool isBangla) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isBangla ? '$label কপি করা হয়েছে' : '$label copied to clipboard',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    final theme = Theme.of(context);
    final acc = _resolvedAccount ?? UserAccount.empty();
    final role = acc.role == UserRole.admin || acc.isAdmin
        ? UserRole.admin
        : (acc.role == UserRole.teacher || acc.isTeacher
            ? UserRole.teacher
            : UserRole.student);

    final roleFallback = role == UserRole.admin
        ? 'Administrator'
        : (role == UserRole.teacher ? 'Faculty Member' : 'Student');
    final displayName = AccountProvider.safeDisplayName(
      acc.name,
      email: acc.email,
      officialEmail: acc.officialEmail,
      fallback: roleFallback,
    );

    final roleColor = role == UserRole.admin
        ? AppColors.accentAmber
        : (role == UserRole.teacher
            ? AppColors.accentCyan
            : AppColors.primaryLight);
    final roleLabel = role == UserRole.admin
        ? (isBangla ? 'অ্যাডমিনিস্ট্রেটর' : 'ADMIN')
        : (role == UserRole.teacher
            ? (isBangla ? 'শিক্ষক' : 'TEACHER')
            : (isBangla ? 'শিক্ষার্থী' : 'STUDENT'));

    final gmailAddress = acc.email.trim().isNotEmpty
        ? acc.email.trim()
        : acc.officialEmail.trim();
    final officialEmail = acc.officialEmail.trim();
    final showSeparateOfficialEmail = officialEmail.isNotEmpty &&
        officialEmail.toLowerCase() != gmailAddress.toLowerCase();

    final primaryIdLabel = role == UserRole.admin
        ? (isBangla ? 'অ্যাডমিন আইডি' : 'Admin ID')
        : (role == UserRole.teacher
            ? (isBangla ? 'টিচার আইডি' : 'Teacher ID')
            : (isBangla ? 'স্টুডেন্ট আইডি' : 'Student ID'));
    final primaryIdValue = role == UserRole.admin
        ? (acc.adminId.isNotEmpty ? acc.adminId : acc.id)
        : (role == UserRole.teacher
            ? (acc.teacherId.isNotEmpty ? acc.teacherId : acc.id)
            : (acc.studentId.isNotEmpty ? acc.studentId : acc.id));

    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 42,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: LinearProgressIndicator(minHeight: 2),
            ),

          // Header: Avatar, Sanitized Full Name & Role Badge
          Row(
            children: [
              UserAvatar(
                avatarUrl: acc.avatarUrl,
                roleId: primaryIdValue,
                userId: acc.id,
                displayName: displayName,
                radius: 28,
                accentColor: roleColor,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ),
                        if (role == UserRole.teacher &&
                            acc.isVerifiedTeacher) ...[
                          const SizedBox(width: 6),
                          VerifiedFacultyBadge(
                            showLabel: false,
                            institution: acc.institution,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: roleColor.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: roleColor.withOpacity(0.45),
                            ),
                          ),
                          child: Text(
                            roleLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: roleColor,
                            ),
                          ),
                        ),
                        if (acc.institution.isNotEmpty)
                          Text(
                            acc.institution,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Dedicated Identity & Gmail Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: roleColor.withOpacity(0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBangla ? 'পরিচিতি ও যোগাযোগ' : 'Identity & Contact Details',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: roleColor,
                  ),
                ),
                const SizedBox(height: 10),
                if (primaryIdValue.isNotEmpty)
                  _copyableField(
                    context,
                    icon: Icons.badge_outlined,
                    label: primaryIdLabel,
                    value: primaryIdValue,
                    isBangla: isBangla,
                    mono: true,
                  ),
                if (role == UserRole.admin && acc.teacherId.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _copyableField(
                    context,
                    icon: Icons.school_outlined,
                    label: isBangla ? 'টিচার আইডি' : 'Teacher ID',
                    value: acc.teacherId,
                    isBangla: isBangla,
                    mono: true,
                  ),
                ],
                const SizedBox(height: 8),
                _copyableField(
                  context,
                  icon: Icons.email_outlined,
                  label: isBangla ? 'জিমেইল / ইমেইল' : 'Gmail / Email',
                  value: gmailAddress.isNotEmpty
                      ? gmailAddress
                      : (isBangla ? 'সংযুক্ত নেই' : 'Not available'),
                  isBangla: isBangla,
                  canCopy: gmailAddress.isNotEmpty,
                ),
                if (showSeparateOfficialEmail) ...[
                  const SizedBox(height: 8),
                  _copyableField(
                    context,
                    icon: Icons.alternate_email,
                    label: isBangla ? 'অফিসিয়াল ইমেইল' : 'Official Email',
                    value: officialEmail,
                    isBangla: isBangla,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Basic Academic / Professional Information
          Text(
            isBangla ? 'মৌলিক তথ্য' : 'Basic Information',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (role == UserRole.student) ...[
                  _infoRow(
                    isBangla ? 'প্রতিষ্ঠান:' : 'Institution:',
                    acc.studentInstitution.isNotEmpty
                        ? acc.studentInstitution
                        : acc.institution,
                  ),
                  _infoRow(
                    isBangla ? 'বিভাগ:' : 'Department:',
                    acc.department,
                  ),
                  _infoRow(
                    isBangla ? 'শিক্ষা স্তর:' : 'Academic Level:',
                    acc.academicLevel,
                  ),
                  _infoRow(
                    isBangla ? 'সেমিস্টার:' : 'Semester:',
                    isBangla ? '${acc.semester}ম সেমিস্টার' : 'Semester ${acc.semester}',
                  ),
                  _infoRow(
                    isBangla ? 'শিক্ষাবর্ষ:' : 'Academic Year:',
                    acc.academicYear,
                  ),
                  _infoRow(
                    isBangla ? 'লক্ষ্য ক্যারিয়ার:' : 'Target Career:',
                    acc.targetCareerRole,
                  ),
                ] else if (role == UserRole.teacher) ...[
                  if (acc.designation.isNotEmpty)
                    _infoRow(
                      isBangla ? 'পদবী:' : 'Designation:',
                      acc.designation,
                    ),
                  _infoRow(
                    isBangla ? 'প্রতিষ্ঠান:' : 'Institution:',
                    acc.institution,
                  ),
                  if (acc.qualifications.isNotEmpty)
                    _infoRow(
                      isBangla ? 'যোগ্যতা:' : 'Qualifications:',
                      acc.qualifications,
                    ),
                  _infoRow(
                    isBangla ? 'ভেরিফিকেশন:' : 'Verification:',
                    acc.isVerifiedTeacher
                        ? (isBangla ? 'ভেরিফায়েড শিক্ষক' : 'Verified Faculty')
                        : acc.verificationStatus.name.toUpperCase(),
                  ),
                  if (acc.bio.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      acc.bio,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                  if (acc.expertise.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: acc.expertise
                          .map(
                            (e) => Chip(
                              label: Text(e, style: const TextStyle(fontSize: 11)),
                              visualDensity: VisualDensity.compact,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ] else ...[
                  if ((acc.adminDesignation.isNotEmpty
                          ? acc.adminDesignation
                          : acc.designation)
                      .isNotEmpty)
                    _infoRow(
                      isBangla ? 'পদবী:' : 'Designation:',
                      acc.adminDesignation.isNotEmpty
                          ? acc.adminDesignation
                          : acc.designation,
                    ),
                  _infoRow(
                    isBangla ? 'প্রতিষ্ঠান:' : 'Institution:',
                    acc.institution,
                  ),
                  _infoRow(
                    isBangla ? 'অনুমোদিত রোল:' : 'Authorized Roles:',
                    acc.authorizedRoles
                        .map((r) => r.name.toUpperCase())
                        .join(', '),
                  ),
                  _infoRow(
                    isBangla ? 'অ্যাকাউন্ট অবস্থা:' : 'Status:',
                    acc.isActive
                        ? (isBangla ? 'সক্রিয়' : 'ACTIVE')
                        : (isBangla ? 'স্থগিত' : 'SUSPENDED'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _copyableField(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required bool isBangla,
    bool mono = false,
    bool canCopy = true,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primaryLight),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: mono ? 'monospace' : null,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ],
          ),
        ),
        if (canCopy)
          IconButton(
            icon: const Icon(Icons.copy_rounded, size: 16),
            tooltip: isBangla ? 'কপি করুন' : 'Copy',
            visualDensity: VisualDensity.compact,
            onPressed: () => _copyValue(label, value, isBangla),
          ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
