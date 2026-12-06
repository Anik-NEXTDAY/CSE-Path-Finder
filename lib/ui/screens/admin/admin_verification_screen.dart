import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/teacher_verification.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/app_state_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'package:cse_pathfinder/providers/document_provider.dart';
import 'package:cse_pathfinder/ui/screens/profile/profile_settings_screen.dart';
import 'package:cse_pathfinder/ui/widgets/user_avatar.dart';
import 'package:cse_pathfinder/ui/widgets/user_profile_viewer_sheet.dart';
import 'package:cse_pathfinder/ui/widgets/user_role_badge.dart';

class AdminVerificationScreen extends StatefulWidget {
  const AdminVerificationScreen({super.key});

  @override
  State<AdminVerificationScreen> createState() => _AdminVerificationScreenState();
}

class _AdminVerificationScreenState extends State<AdminVerificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _supabaseProfiles = [];
  bool _isLoadingProfiles = false;
  String _roleFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSupabaseProfiles();
    });
  }

  Future<void> _loadSupabaseProfiles() async {
    if (!mounted) return;
    setState(() => _isLoadingProfiles = true);
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final profiles = await accountProvider.fetchAllProfilesFromSupabase();
    if (mounted) {
      setState(() {
        _supabaseProfiles = profiles;
        _isLoadingProfiles = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;

    return Scaffold(
      appBar: AppBar(
        title: Text(isBangla ? 'অ্যাডমিনিস্ট্রেটর কন্ট্রোল প্যানেল' : 'Administrator Control Panel'),
        actions: [
          IconButton(
            icon: _isLoadingProfiles
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.refresh),
            tooltip: isBangla ? 'সুপাবেস থেকে রিফ্রেশ করুন' : 'Refresh from Supabase',
            onPressed: _isLoadingProfiles ? null : _loadSupabaseProfiles,
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: isBangla ? 'প্রোফাইল ও রোল স্যুইচ' : 'Profile & Role Switch',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.accentAmber,
          tabs: [
            Tab(text: isBangla ? 'শিক্ষক ভেরিফিকেশন' : 'Teacher Verification'),
            Tab(text: isBangla ? 'ইউজার ও রোল' : 'Users & Roles'),
            Tab(text: isBangla ? 'অ্যাসাইনমেন্ট নজরদারি' : 'Assignment Oversight'),
            Tab(text: isBangla ? 'ডকুমেন্ট নজরদারি' : 'Document Oversight'),
            Tab(text: isBangla ? 'অডিট লগ ও মনিটরিং' : 'Audit Logs & System'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Teacher Verification Management
          _buildTeacherVerificationTab(context),

          // Tab 2: User & Role Management (Requirement 1C & 4)
          _buildUserRoleManagementTab(context),

          // Tab 3: Assignment Oversight (Requirement 7)
          _buildAssignmentOversightTab(context),

          // Tab 4: Document Oversight (Requirement 6)
          _buildDocumentOversightTab(context),

          // Tab 5: System Audit Logs & Monitoring (Requirement 9)
          _buildAuditLogsTab(context),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 1: TEACHER VERIFICATION
  // -------------------------------------------------------------
  Widget _buildTeacherVerificationTab(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final apps = accountProvider.verificationApplications;
    final supabaseTeachers = _supabaseProfiles
        .where((p) => (p['role']?.toString().toLowerCase() ?? '') == 'teacher')
        .toList();
    final isBangla = context.isBangla;

    if (apps.isEmpty && supabaseTeachers.isEmpty) {
      return Center(
        child: _isLoadingProfiles
            ? const CircularProgressIndicator()
            : Text(
                isBangla ? 'কোনো ভেরিফিকেশন আবেদন পাওয়া যায়নি' : 'No verification applications found.',
              ),
      );
    }

    if (apps.isEmpty && supabaseTeachers.isNotEmpty) {
      return RefreshIndicator(
        onRefresh: _loadSupabaseProfiles,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: supabaseTeachers.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildSupabaseUserCard(context, supabaseTeachers[index], accountProvider, isBangla);
          },
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: apps.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final app = apps[index];
        final isPending = app.status == VerificationStatus.pending;
        final isVerified = app.status == VerificationStatus.verified;

        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => showUserProfileSheet(
                    context,
                    roleId: app.teacherId,
                    fallbackName: app.teacherName,
                    fallbackEmail: app.officialEmail,
                    fallbackDesignation: app.designation,
                    fallbackInstitution: app.institution,
                    fallbackRole: UserRole.teacher,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              AccountProvider.safeDisplayName(
                                app.teacherName,
                                fallback: 'Faculty Member',
                              ),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                          _buildStatusChip(app.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${app.designation} • ${app.institution}',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                      ),
                      Text(
                        'ID: ${app.teacherId}',
                        style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.accentCyan),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Qualifications: ${app.qualifications}',
                  style: const TextStyle(fontSize: 12),
                ),
                if (app.documentTitles.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: app.documentTitles.map((doc) {
                      return Chip(
                        avatar: const Icon(Icons.description, size: 14, color: AppColors.primaryLight),
                        label: Text(doc, style: const TextStyle(fontSize: 10)),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                if (isPending)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showRejectDialog(context, app),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(isBangla ? 'বাতিল করুন' : 'Reject', maxLines: 1),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _showApproveConfirm(context, app),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentCyan,
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(isBangla ? 'অনুমোদন করুন' : 'Approve', maxLines: 1),
                          ),
                        ),
                      ),
                    ],
                  )
                else if (isVerified)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.remove_circle_outline, size: 16, color: Colors.redAccent),
                    label: Text(isBangla ? 'ভেরিফিকেশন প্রত্যাহার' : 'Revoke Verification', style: const TextStyle(color: Colors.redAccent)),
                    onPressed: () {
                      accountProvider.revokeTeacherVerification(app.teacherId, reason: 'Revoked by administrator');
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(VerificationStatus status) {
    Color c = Colors.grey;
    if (status == VerificationStatus.verified) c = Colors.green;
    if (status == VerificationStatus.pending) c = AppColors.accentAmber;
    if (status == VerificationStatus.rejected) c = Colors.redAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.withOpacity(0.4)),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _showRejectDialog(BuildContext context, TeacherVerificationApplication app) {
    final reasonController = TextEditingController();
    final isBangla = context.isBangla;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isBangla ? 'আবেদন বাতিলের কারণ' : 'Reason for Rejection'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: isBangla ? 'বাতিলের কারণ লিখুন...' : 'Enter rejection justification...',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isBangla ? 'বাতিল' : 'Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              final reason = reasonController.text.trim().isNotEmpty
                  ? reasonController.text.trim()
                  : 'Institutional credentials could not be verified by Academic Council.';
              Provider.of<AccountProvider>(context, listen: false)
                  .rejectVerificationApplication(app.id, reason: reason);
              Navigator.pop(ctx);
            },
            child: Text(isBangla ? 'বাতিল নিশ্চিত করুন' : 'Confirm Rejection'),
          ),
        ],
      ),
    );
  }

  void _showApproveConfirm(BuildContext context, TeacherVerificationApplication app) {
    final isBangla = context.isBangla;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isBangla ? 'ভেরিফিকেশন অনুমোদন' : 'Confirm Faculty Verification'),
        content: Text(
          isBangla
              ? '${app.teacherName} (${app.institution}) এর শিক্ষক প্রোফাইল ভেরিফাই করতে চান?'
              : 'Grant official Verified Faculty accreditation to ${app.teacherName} (${app.institution})?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isBangla ? 'বাতিল' : 'Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCyan, foregroundColor: Colors.black87),
            onPressed: () {
              Provider.of<AccountProvider>(context, listen: false)
                  .approveVerificationApplication(app.id);
              Navigator.pop(ctx);
            },
            child: Text(isBangla ? 'অনুমোদন দিন' : 'Approve Faculty'),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 2: USER & ROLE MANAGEMENT (Supabase Live + Local Fallback)
  // -------------------------------------------------------------
  Widget _buildUserRoleManagementTab(BuildContext context) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context);

    // Filter Supabase profiles if loaded
    final filteredSupabase = _supabaseProfiles.where((p) {
      if (_roleFilter == 'all') return true;
      return (p['role']?.toString().toLowerCase() ?? '') == _roleFilter;
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          // Filter bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                _buildFilterChip('all', isBangla ? 'সবাই' : 'All'),
                const SizedBox(width: 8),
                _buildFilterChip('teacher', isBangla ? 'শিক্ষক' : 'Teachers'),
                const SizedBox(width: 8),
                _buildFilterChip('student', isBangla ? 'শিক্ষার্থী' : 'Students'),
                const SizedBox(width: 8),
                _buildFilterChip('admin', isBangla ? 'অ্যাডমিন' : 'Admins'),
              ],
            ),
          ),
          Expanded(
            child: _isLoadingProfiles && _supabaseProfiles.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _supabaseProfiles.isNotEmpty
                    ? RefreshIndicator(
                        onRefresh: _loadSupabaseProfiles,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredSupabase.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _buildSupabaseUserCard(context, filteredSupabase[index], accountProvider, isBangla);
                          },
                        ),
                      )
                    : _buildLocalUsersFallbackList(context, accountProvider, isBangla),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProvisionAdminDialog(context),
        backgroundColor: AppColors.accentAmber,
        icon: const Icon(Icons.admin_panel_settings, color: Colors.black87),
        label: Text(
          isBangla ? 'নতুন অ্যাডমিন নিয়োগ' : 'Provision Admin',
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final selected = _roleFilter == value;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
      selected: selected,
      selectedColor: AppColors.accentAmber.withOpacity(0.25),
      onSelected: (_) => setState(() => _roleFilter = value),
    );
  }

  Widget _buildSupabaseUserCard(
    BuildContext context,
    Map<String, dynamic> profile,
    AccountProvider accountProvider,
    bool isBangla,
  ) {
    final id = profile['id']?.toString() ?? '';
    final role = (profile['role']?.toString().toLowerCase() ?? 'student');
    final parsedAccount = accountProvider.userFromProfileMap(profile);
    final name = parsedAccount.name;
    final rawEmail = profile['email']?.toString().trim() ?? '';
    final officialEmail = profile['official_email']?.toString().trim() ?? '';
    final email = rawEmail.isNotEmpty ? rawEmail : officialEmail;
    final avatarUrl = parsedAccount.avatarUrl;
    final teacherId = profile['teacher_id']?.toString() ?? '';
    final studentId = profile['student_id']?.toString() ?? '';
    final adminId = profile['admin_id']?.toString() ?? '';
    final displayId = role == 'admin'
        ? (adminId.isNotEmpty ? adminId : id)
        : role == 'teacher'
            ? (teacherId.isNotEmpty ? teacherId : id)
            : (studentId.isNotEmpty ? studentId : id);

    final isVerified = profile['is_verified'] == true ||
        profile['verification_status']?.toString().toLowerCase() == 'verified';
    final verificationStatus = profile['verification_status']?.toString().toLowerCase() ?? 'notverified';
    final isTeacherRole = role == 'teacher';
    final isAdminRole = role == 'admin';

    Color roleColor = AppColors.primaryLight;
    if (isAdminRole) roleColor = AppColors.accentAmber;
    if (isTeacherRole) roleColor = AppColors.accentCyan;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => showUserProfileSheet(context, profileMap: profile),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      UserAvatar(
                        avatarUrl: avatarUrl,
                        userId: id,
                        roleId: displayId,
                        displayName: name,
                        radius: 18,
                        accentColor: roleColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            UserRoleBadge(
                              role: parsedAccount.activeRole,
                              authorizedRoles: parsedAccount.authorizedRoles,
                              fontSize: 9,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: $displayId',
                    style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.accentCyan),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isTeacherRole) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    isVerified ? Icons.verified : (verificationStatus == 'rejected' ? Icons.cancel : Icons.pending_outlined),
                    size: 15,
                    color: isVerified ? Colors.greenAccent : (verificationStatus == 'rejected' ? Colors.redAccent : AppColors.accentAmber),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isVerified
                        ? (isBangla ? 'ভেরিফায়েড শিক্ষক' : 'Verified Teacher')
                        : (verificationStatus == 'rejected'
                            ? (isBangla ? 'প্রত্যাখ্যাত' : 'Rejected')
                            : (isBangla ? 'ভেরিফিকেশন অপেক্ষমান' : 'Unverified / Pending')),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isVerified ? Colors.greenAccent : (verificationStatus == 'rejected' ? Colors.redAccent : AppColors.accentAmber),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (isTeacherRole && !isVerified)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.verified_outlined, size: 16),
                    label: Text(isBangla ? 'শিক্ষক ভেরিফাই করুন' : 'Verify Teacher'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onPressed: () => _handleTeacherVerification(
                      context,
                      userId: id,
                      name: name,
                      email: email,
                      approve: true,
                    ),
                  ),
                if (isTeacherRole && (isVerified || verificationStatus != 'rejected'))
                  OutlinedButton.icon(
                    icon: const Icon(Icons.cancel_outlined, size: 16, color: Colors.redAccent),
                    label: Text(
                      isVerified
                          ? (isBangla ? 'ভেরিফিকেশন বাতিল' : 'Revoke Verification')
                          : (isBangla ? 'প্রত্যাখ্যান করুন' : 'Reject Teacher'),
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onPressed: () => _handleTeacherVerification(
                      context,
                      userId: id,
                      name: name,
                      email: email,
                      approve: false,
                    ),
                  ),
                if (!isAdminRole)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.admin_panel_settings, size: 16),
                    label: Text(isBangla ? 'অ্যাডমিন বানান' : 'Make Admin'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentAmber,
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onPressed: () => _confirmMakeAdmin(
                      context,
                      userId: id,
                      name: name,
                      email: email,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleTeacherVerification(
    BuildContext context, {
    required String userId,
    required String name,
    required String email,
    required bool approve,
  }) async {
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final isBangla = Provider.of<AppStateProvider>(context, listen: false).isBangla;
    try {
      await accountProvider.updateTeacherVerificationInSupabase(
        userId: userId,
        isVerified: approve,
        targetEmail: email,
      );
      await _loadSupabaseProfiles();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              approve
                  ? (isBangla ? '$name কে ভেরিফায়েড শিক্ষক হিসেবে অনুমোদন দেওয়া হয়েছে।' : '$name has been verified as a teacher.')
                  : (isBangla ? '$name এর শিক্ষক ভেরিফিকেশন বাতিল করা হয়েছে।' : 'Teacher verification revoked/rejected for $name.'),
            ),
            backgroundColor: approve ? Colors.green : Colors.orangeAccent,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  void _confirmMakeAdmin(
    BuildContext context, {
    required String userId,
    required String name,
    required String email,
  }) {
    final isBangla = Provider.of<AppStateProvider>(context, listen: false).isBangla;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isBangla ? 'অ্যাডমিনিস্ট্রেটর হিসেবে পদোন্নতি' : 'Promote to Administrator'),
        content: Text(
          isBangla
              ? 'আপনি কি নিশ্চিত যে আপনি "$name" কে অ্যাডমিনিস্ট্রেটর বানাতে চান? এর ফলে তিনি সকল ইউজার ও সিস্টেম নিয়ন্ত্রণ করতে পারবেন।'
              : 'Are you sure you want to promote "$name" to Administrator? This updates their role in Supabase to "admin" and grants full administrative access.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isBangla ? 'বাতিল' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentAmber, foregroundColor: Colors.black87),
            onPressed: () async {
              Navigator.pop(ctx);
              final accountProvider = Provider.of<AccountProvider>(context, listen: false);
              try {
                await accountProvider.promoteTeacherToAdmin(userId, targetEmail: email);
                await _loadSupabaseProfiles();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isBangla
                            ? '$name কে অ্যাডমিনিস্ট্রেটর হিসেবে পদোন্নতি দেওয়া হয়েছে!'
                            : 'Promoted $name to Administrator!',
                      ),
                      backgroundColor: AppColors.accentAmber,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.redAccent),
                  );
                }
              }
            },
            child: Text(isBangla ? 'অ্যাডমিন বানান' : 'Make Admin'),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalUsersFallbackList(
    BuildContext context,
    AccountProvider accountProvider,
    bool isBangla,
  ) {
    final users = accountProvider.allAccounts.where((u) {
      if (_roleFilter == 'all') return true;
      return u.activeRole.name == _roleFilter;
    }).toList();

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final u = users[index];
        final isCurrentUser = u.id == accountProvider.activeAccount.id;

        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => showUserProfileSheet(context, account: u),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          UserAvatar(
                            avatarUrl: u.avatarUrl,
                            userId: u.id,
                            displayName: AccountProvider.safeDisplayName(
                              u.name,
                              email: u.email,
                              officialEmail: u.officialEmail,
                              fallback: u.name.trim().isNotEmpty ? u.name.trim() : 'Unnamed User',
                            ),
                            radius: 18,
                            accentColor: u.isAdmin
                                ? AppColors.accentAmber
                                : (u.isTeacher ? AppColors.accentCyan : AppColors.primaryLight),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        AccountProvider.safeDisplayName(
                                          u.name,
                                          email: u.email,
                                          officialEmail: u.officialEmail,
                                          fallback: u.name.trim().isNotEmpty ? u.name.trim() : 'Unnamed User',
                                        ),
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (isCurrentUser) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight.withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(isBangla ? 'আপনি' : 'You', style: const TextStyle(fontSize: 10, color: AppColors.primaryLight, fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                UserRoleBadge(
                                  role: u.activeRole,
                                  authorizedRoles: u.authorizedRoles,
                                  fontSize: 9,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: u.isActive ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              u.isActive ? (isBangla ? 'সক্রিয়' : 'ACTIVE') : (isBangla ? 'স্থগিত' : 'SUSPENDED'),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: u.isActive ? Colors.greenAccent : Colors.redAccent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'ID: ${u.isStudent ? u.studentId : u.isTeacher ? u.teacherId : u.adminId}',
                        style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppColors.accentCyan),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isBangla
                      ? 'অনুমোদিত রোল: ${u.authorizedRoles.map((r) => r.name.toUpperCase()).join(", ")}'
                      : 'Authorized Roles: ${u.authorizedRoles.map((r) => r.name.toUpperCase()).join(", ")}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (!u.hasRole(UserRole.admin))
                      ActionChip(
                        avatar: const Icon(Icons.add_moderator, size: 14, color: AppColors.accentAmber),
                        label: Text(isBangla ? 'অ্যাডমিন বানান' : 'Make Admin'),
                        onPressed: () => _confirmMakeAdmin(context, userId: u.id, name: u.name, email: u.email),
                      ),
                    if (!u.hasRole(UserRole.teacher))
                      ActionChip(
                        avatar: const Icon(Icons.person_add, size: 14, color: AppColors.accentCyan),
                        label: Text(isBangla ? '+ শিক্ষক রোল দিন' : '+ Grant Teacher Role'),
                        onPressed: () => _grantRole(context, u, UserRole.teacher),
                      ),
                    if (u.hasRole(UserRole.admin) && u.authorizedRoles.length > 1)
                      ActionChip(
                        avatar: const Icon(Icons.remove_moderator, size: 14, color: Colors.redAccent),
                        label: Text(isBangla ? '- অ্যাডমিন রোল প্রত্যাহার' : '- Revoke Admin'),
                        onPressed: () => _revokeRole(context, u, UserRole.admin),
                      ),
                    if (!isCurrentUser)
                      ActionChip(
                        avatar: Icon(u.isActive ? Icons.block : Icons.check, size: 14),
                        label: Text(u.isActive ? (isBangla ? 'অ্যাকাউন্ট স্থগিত' : 'Suspend') : (isBangla ? 'পুনরায় সক্রিয়' : 'Reactivate')),
                        onPressed: () {
                          accountProvider.toggleUserActiveStatus(u.id);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _grantRole(BuildContext context, UserAccount u, UserRole role) async {
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    await accountProvider.grantRoleToUser(userId: u.id, role: role);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Granted ${role.name.toUpperCase()} role to ${u.name}!'),
          backgroundColor: AppColors.accentCyan,
        ),
      );
    }
  }

  void _revokeRole(BuildContext context, UserAccount u, UserRole role) async {
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    await accountProvider.revokeRoleFromUser(userId: u.id, role: role);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Revoked ${role.name.toUpperCase()} role from ${u.name}.'),
          backgroundColor: Colors.orangeAccent,
        ),
      );
    }
  }

  void _showProvisionAdminDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final desigCtrl = TextEditingController(text: 'Academic Council Administrator');
    final instCtrl = TextEditingController(text: 'CSE Path Accreditation Board');
    final isBangla = context.isBangla;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isBangla ? 'নতুন অ্যাডমিন অ্যাকাউন্ট তৈরি' : 'Provision Administrator Account'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isBangla
                    ? 'নিরাপত্তা নিয়ম: শুধুমাত্র অনুমোদিত অ্যাডমিন এই ফর্মের মাধ্যমে নতুন অ্যাডমিন অ্যাকাউন্ট অনুমোদন ও তৈরি করতে পারেন।'
                    : 'Security Notice: Administrator accounts can only be provisioned by an authorized administrator through this secure portal.',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: isBangla ? 'পূর্ণ নাম' : 'Full Name',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                decoration: InputDecoration(
                  labelText: isBangla ? 'জিমেইল বা অফিসিয়াল ইমেইল' : 'Gmail or Official Email',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: desigCtrl,
                decoration: InputDecoration(
                  labelText: isBangla ? 'প্রশাসনিক পদবী' : 'Administrative Designation',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: instCtrl,
                decoration: InputDecoration(
                  labelText: isBangla ? 'প্রতিষ্ঠান বা কাউন্সিল' : 'Institution / Authority',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isBangla ? 'বাতিল' : 'Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentAmber, foregroundColor: Colors.black87),
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) return;

              final accountProvider = Provider.of<AccountProvider>(context, listen: false);
              try {
                await accountProvider.createAdminAccount(
                  name: nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  designation: desigCtrl.text.trim(),
                  institution: instCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Admin account created successfully for ${nameCtrl.text}!'),
                      backgroundColor: AppColors.accentCyan,
                    ),
                  );
                }
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
                  );
                }
              }
            },
            child: Text(isBangla ? 'নিয়োগ করুন' : 'Provision Admin'),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // TAB 3: ASSIGNMENT OVERSIGHT (Requirement 7)
  // -------------------------------------------------------------
  Widget _buildAssignmentOversightTab(BuildContext context) {
    final assignmentProvider = Provider.of<AssignmentProvider>(context);
    final allAssignments = assignmentProvider.getAllAssignmentsForAdmin();

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: allAssignments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final a = allAssignments[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primaryLight.withOpacity(0.15),
              child: Text('S${a.semester}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryLight)),
            ),
            title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(
              '${a.studentName} (${a.studentId}) → ${a.teacherName ?? "Unassigned"}\n${a.institution} • ${a.department}',
              style: const TextStyle(fontSize: 11),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accentCyan.withOpacity(0.12),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(a.status.name.toUpperCase(), style: const TextStyle(fontSize: 10, color: AppColors.accentCyan, fontWeight: FontWeight.bold)),
            ),
          ),
        );
      },
    );
  }

  // -------------------------------------------------------------
  // TAB 4: DOCUMENT OVERSIGHT (Requirement 6)
  // -------------------------------------------------------------
  Widget _buildDocumentOversightTab(BuildContext context) {
    final docProvider = Provider.of<DocumentProvider>(context);
    final docs = docProvider.documents;

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: docs.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final d = docs[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(d.fileIcon, color: d.fileColor),
            title: Text(d.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(
              '${d.senderName} (${d.senderRole.name}) → ${d.recipientName}\n${d.fileName} (${d.formattedFileSize}) • Sem ${d.semester}',
              style: const TextStyle(fontSize: 11),
            ),
            trailing: Text(
              '↓ ${d.downloadCount}',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
            ),
          ),
        );
      },
    );
  }

  // -------------------------------------------------------------
  // TAB 5: SYSTEM AUDIT LOGS & MONITORING (Requirement 9)
  // -------------------------------------------------------------
  Widget _buildAuditLogsTab(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final logs = accountProvider.auditLogs;
    final isBangla = context.isBangla;

    if (logs.isEmpty) {
      return Center(
        child: Text(isBangla ? 'কোনো অডিট লগ রেকর্ড নেই' : 'No audit log records.'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: logs.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final l = logs[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accentAmber.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.history_toggle_off, size: 16, color: AppColors.accentAmber),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            l.action,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accentAmber),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${l.timestamp.hour.toString().padLeft(2, '0')}:${l.timestamp.minute.toString().padLeft(2, '0')} • ${l.timestamp.day}/${l.timestamp.month}',
                          style: TextStyle(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(l.details, style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(
                      'Actor: ${l.actorName} (${l.actorId})',
                      style: TextStyle(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
