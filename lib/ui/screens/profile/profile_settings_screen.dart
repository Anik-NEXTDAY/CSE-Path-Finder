import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/app_state_provider.dart';
import 'package:cse_pathfinder/providers/user_profile_provider.dart';
import 'package:cse_pathfinder/ui/widgets/user_avatar.dart';
import 'package:cse_pathfinder/ui/widgets/user_role_badge.dart';
import 'package:cse_pathfinder/ui/widgets/verified_faculty_badge.dart';
import 'package:cse_pathfinder/ui/screens/admin/admin_verification_screen.dart';
import 'package:cse_pathfinder/ui/screens/splash_onboarding_screen.dart';
import 'package:cse_pathfinder/ui/screens/documents/documents_screen.dart';
import 'package:cse_pathfinder/data/services/storage_service.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  void _showRoleSwitchDialog(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final user = accountProvider.activeAccount;
    final isBangla = context.isBangla;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.swap_horiz, color: AppColors.accentCyan, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isBangla ? 'অ্যাকাউন্ট রোল বা ওয়ার্কস্পেস পরিবর্তন' : 'Switch Workspace / Role',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                isBangla
                    ? 'শুধুমাত্র অনুমোদিত রোলগুলোর মধ্যে স্যুইচ করুন। কোনো তথ্য বা পূর্বের কার্যক্রম মুছে যাবে না।'
                    : 'Switch active workspace between your authorized roles. Your data and previous activities are 100% preserved.',
                style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color),
              ),
              const SizedBox(height: 16),

              // Student Role Tile (Only if authorized on this account)
              if (user.hasRole(UserRole.student))
                ListTile(
                  leading: const Icon(Icons.school, color: AppColors.primaryLight),
                  title: Text(ctx.tr('role_student')),
                  subtitle: Text(user.isStudent ? '${AccountProvider.safeDisplayName(user.name, fallback: 'Student')} (${user.studentId})' : 'Student Workspace'),
                  trailing: user.isStudent ? const Icon(Icons.check_circle, color: AppColors.primaryLight) : null,
                  onTap: () async {
                    await accountProvider.switchActiveRole(UserRole.student);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),

              // Teacher Role Tile (Only if authorized on this account)
              if (user.hasRole(UserRole.teacher))
                ListTile(
                  leading: const Icon(Icons.psychology, color: AppColors.accentCyan),
                  title: Text(ctx.tr('role_teacher')),
                  subtitle: Text(user.isTeacher ? '${AccountProvider.safeDisplayName(user.name, fallback: 'Faculty Member')} (${user.teacherId})' : 'Teacher Workspace'),
                  trailing: user.isTeacher ? const Icon(Icons.check_circle, color: AppColors.accentCyan) : null,
                  onTap: () async {
                    await accountProvider.switchActiveRole(UserRole.teacher);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),

              // Admin Role Tile (Only accessible if authorized on this account)
              if (user.hasRole(UserRole.admin))
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings, color: AppColors.accentAmber),
                  title: Text(ctx.tr('role_admin')),
                  subtitle: Text(user.isAdmin ? '${AccountProvider.safeDisplayName(user.name, fallback: 'Administrator')} (${user.adminId})' : 'Academic Council Oversight'),
                  trailing: user.isAdmin ? const Icon(Icons.check_circle, color: AppColors.accentAmber) : null,
                  onTap: () async {
                    await accountProvider.switchActiveRole(UserRole.admin);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.logout, color: Colors.redAccent),
            const SizedBox(width: 8),
            Text(isBangla ? 'লগআউট নিশ্চিতকরণ' : 'Confirm Logout'),
          ],
        ),
        content: Text(
          isBangla
              ? 'আপনি কি নিশ্চিত যে সিএসই পাথ অ্যাপ থেকে লগআউট করতে চান? আপনার সক্রিয় সেশন সমাপ্ত হবে।'
              : 'Are you sure you want to log out of CSE Path? Your active session will be securely terminated.',
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isBangla ? 'বাতিল' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await accountProvider.logout();
              await StorageService.clearAccountCache();

              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => const SplashOnboardingScreen(
                      initialPage: 3,
                      initialLoginMode: true,
                    ),
                  ),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: Text(isBangla ? 'লগআউট করুন' : 'Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final appState = Provider.of<AppStateProvider>(context);
    final user = accountProvider.activeAccount;
    final isBangla = context.isBangla;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('profile')),
        actions: [
          if (user.isDualRole)
            IconButton(
              icon: const Icon(Icons.swap_horiz),
              tooltip: isBangla ? 'রোল স্যুইচ করুন' : 'Switch Role',
              onPressed: () => _showRoleSwitchDialog(context),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User ID Card
            _buildUserCard(context, user),
            const SizedBox(height: 16),

            // Role Switcher Card (Requirement 4)
            _buildRoleSwitchCard(context, user),
            const SizedBox(height: 16),

            // Academic / Professional Profile Details (Requirement 3)
            _buildProfileDetails(context, user, accountProvider),
            const SizedBox(height: 16),

            // Quick Access Tiles (Documents, Settings, Language, Theme)
            Text(
              context.tr('settings'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Documents Quick Access
            Material(
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.folder_shared_outlined, color: AppColors.accentCyan),
                title: Text(isBangla ? 'একাডেমিক ডকুমেন্টস ও ফাইল' : 'Academic Documents & Files'),
                subtitle: Text(
                  isBangla ? 'স্টাডি মেটেরিয়ালস, সাবমিশন ও ফিডব্যাক' : 'Study materials, submissions & feedback files',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DocumentsScreen()),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Language Switcher Tile
            Material(
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.language, color: AppColors.primaryLight),
                title: Text(context.tr('language')),
                subtitle: Text(appState.isBangla ? 'বাংলা (Bangla)' : 'English'),
                trailing: DropdownButton<String>(
                  value: appState.languageCode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'bn', child: Text('বাংলা')),
                  ],
                  onChanged: (val) {
                    if (val != null) appState.setLanguage(val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Theme Switcher Tile
            Material(
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                secondary: Icon(
                  appState.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                  color: AppColors.accentAmber,
                ),
                title: Text(appState.isDarkMode ? context.tr('theme_dark') : context.tr('theme_light')),
                value: appState.isDarkMode,
                onChanged: (val) => appState.toggleTheme(),
              ),
            ),
            const SizedBox(height: 10),

            // Admin Portal Access Tile (Only for Admins or Teachers with Admin privilege)
            if (user.canAccessAdmin) ...[
              Material(
                color: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: AppColors.accentAmber.withOpacity(0.3)),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(Icons.admin_panel_settings, color: AppColors.accentAmber),
                  title: Text(isBangla ? 'অ্যাডমিনিস্ট্রেটর পোর্টাল' : 'Administrator Control Panel'),
                  subtitle: Text(
                    isBangla ? 'শিক্ষক ভেরিফিকেশন, ইউজার ও রোল ম্যানেজমেন্ট' : 'Teacher verification, user management & logs',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminVerificationScreen()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],

              const SizedBox(height: 14),

            // Change Login Password via Gmail OTP (For every user: Student, Teacher, Admin)
            Material(
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.primaryLight.withOpacity(0.3)),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.lock_reset_rounded, color: AppColors.primaryLight),
                title: Text(
                  isBangla ? 'লগইন পাসওয়ার্ড পরিবর্তন করুন' : 'Change Login Password',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  isBangla
                      ? '৬-ডিজিট জিমেইল ওটিপি যাচাই করে নতুন পাসওয়ার্ড সেট করুন'
                      : 'Verify with 6-digit Gmail OTP to set a new password',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () => _showChangePasswordDialog(context, user),
              ),
            ),
            const SizedBox(height: 10),

            // Logout Option (Requirement 3)
            Material(
              color: Colors.red.withOpacity(0.06),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.redAccent.withOpacity(0.3)),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: Text(
                  isBangla ? 'লগআউট' : 'Log Out',
                  style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  isBangla ? 'সেশন সমাপ্ত করুন ও লগইন স্ক্রিনে ফিরে যান' : 'Terminate session and exit account',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.redAccent),
                onTap: () => _showLogoutDialog(context),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, UserAccount user) {
    final isBangla = context.isBangla;
    final currentId = user.isStudent
        ? user.studentId
        : user.isTeacher
            ? user.teacherId
            : user.adminId;
    final displayName = AccountProvider.safeDisplayName(
      user.name,
      email: user.email,
      officialEmail: user.officialEmail,
      fallback: (!AccountProvider.looksLikeEmail(user.name) &&
              !AccountProvider.looksLikeRoleId(user.name) &&
              !AccountProvider.isPlaceholderRoleName(user.name) &&
              user.name.trim().isNotEmpty)
          ? user.name.trim()
          : (isBangla ? 'নাম নির্ধারিত নয়' : 'Set Your Full Name'),
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark, AppColors.darkSurface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                avatarUrl: user.avatarUrl,
                displayName: displayName,
                radius: 26,
                showEditBadge: true,
                accentColor: user.isAdmin
                    ? AppColors.accentAmber
                    : (user.isTeacher ? AppColors.accentCyan : AppColors.primaryLight),
                onTap: () => _showAvatarOptions(context, user),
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
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (user.isVerifiedTeacher)
                          VerifiedFacultyBadge(showLabel: false, institution: user.institution),
                      ],
                    ),
                    const SizedBox(height: 4),
                    UserRoleBadge(
                      role: user.activeRole,
                      authorizedRoles: user.authorizedRoles,
                    ),
                    const SizedBox(height: 4),

                    // Verified Gmail Badge
                    Row(
                      children: [
                        const Icon(Icons.verified, size: 13, color: Colors.greenAccent),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            user.email,
                            style: const TextStyle(fontSize: 12, color: Colors.white70),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 6),

          // ID Display with Copy
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.isStudent
                          ? context.tr('student_id')
                          : user.isTeacher
                              ? context.tr('teacher_id')
                              : (isBangla ? 'অ্যাডমিন আইডি' : 'Admin ID'),
                      style: const TextStyle(fontSize: 10, color: Colors.white60),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      currentId.isNotEmpty ? currentId : 'N/A',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accentCyan,
                        letterSpacing: 0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (user.isStudent)
                    IconButton(
                      icon: const Icon(Icons.edit_note_rounded, size: 20, color: AppColors.accentCyan),
                      tooltip: isBangla
                          ? 'স্টুডেন্ট আইডি ও প্রোফাইল পরিবর্তন (জিমেইল ওটিপি)'
                          : 'Modify Student ID & Profile (Gmail OTP)',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _showEditProfileDialog(context, user),
                    ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.copy, size: 14),
                    label: Text(context.tr('btn_copy_id')),
                    style: ElevatedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: currentId));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('ID $currentId copied to clipboard!')),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSwitchCard(BuildContext context, UserAccount user) {
    final isBangla = context.isBangla;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: user.isDualRole ? AppColors.accentCyan.withOpacity(0.4) : Theme.of(context).dividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.swap_horiz, color: AppColors.accentCyan, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isBangla ? 'রোল ও পারমিশন কন্ট্রোল' : 'Role & Workspace Permissions',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (user.isDualRole) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accentCyan.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isBangla ? 'দ্বৈত ভূমিকা সক্রিয়' : 'Dual-Role Active',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.accentCyan),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),

          Text(
            isBangla
                ? 'সক্রিয় ওয়ার্কস্পেস: ${user.activeRole.name.toUpperCase()} | অনুমোদিত রোল: ${user.authorizedRoles.map((r) => r.name.toUpperCase()).join(", ")}'
                : 'Active Workspace: ${user.activeRole.name.toUpperCase()} | Authorized Roles: ${user.authorizedRoles.map((r) => r.name.toUpperCase()).join(", ")}',
            style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
          ),
          const SizedBox(height: 10),

          if (user.isDualRole) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.sync_alt, size: 18),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    user.isTeacher
                        ? (isBangla ? 'অ্যাডমিনিস্ট্রেটর মোডে স্যুইচ করুন' : 'Switch to Administrator Mode')
                        : (isBangla ? 'শিক্ষক মোডে স্যুইচ করুন' : 'Switch to Teacher Mode'),
                    maxLines: 1,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: user.isTeacher ? AppColors.accentAmber : AppColors.accentCyan,
                  foregroundColor: Colors.black87,
                ),
                onPressed: () => _showRoleSwitchDialog(context),
              ),
            ),
          ] else ...[
            Text(
              isBangla
                  ? 'আপনার অ্যাকাউন্টে বর্তমানে একটি একক ভূমিকা রয়েছে। অতিরিক্ত অ্যাডমিনিস্ট্রেটিভ অনুমতির জন্য অনুমোদিত অ্যাডমিন কর্তৃপক্ষের সাথে যোগাযোগ করুন।'
                  : 'Your account is authorized for a single persona. Contact an administrator to receive elevated privileges.',
              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProfileDetails(
    BuildContext context,
    UserAccount user,
    AccountProvider accountProvider,
  ) {
    final isBangla = context.isBangla;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                user.isStudent ? Icons.school : user.isTeacher ? Icons.psychology : Icons.admin_panel_settings,
                color: AppColors.primaryLight,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  user.isStudent
                      ? (isBangla ? 'অ্যাকাডেমিক প্রোফাইল' : 'Academic Profile')
                      : user.isTeacher
                          ? (isBangla ? 'পেশাদার প্রোফাইল' : 'Professional Profile')
                          : (isBangla ? 'প্রশাসনিক প্রোফাইল' : 'Administrative Profile'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primaryLight),
                tooltip: isBangla ? 'নাম ও প্রোফাইল এডিট' : 'Edit Name & Profile',
                visualDensity: VisualDensity.compact,
                onPressed: () => _showEditProfileDialog(context, user),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (user.isStudent) ...[
            _infoRow(isBangla ? 'বিশ্ববিদ্যালয়:' : 'University:', user.studentInstitution),
            _infoRow(isBangla ? 'বিভাগ:' : 'Department:', user.department),
            _infoRow(isBangla ? 'চলমান সেমিস্টার:' : 'Current Semester:', '${user.semester}th Semester'),
            _infoRow(isBangla ? 'শিক্ষাবর্ষ:' : 'Academic Year:', user.academicYear),
            _infoRow(isBangla ? 'টার্গেট ক্যারিয়ার:' : 'Target Career:', user.targetCareerRole),
            _infoRow(isBangla ? 'সাপ্তাহিক অধ্যয়ন:' : 'Weekly Study:', '${user.weeklyStudyHours} hours/week'),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.arrow_upward, size: 16),
              label: Text(isBangla ? 'পরবর্তী সেমিস্টারে উত্তীর্ণ হোন' : 'Advance to Next Semester'),
              onPressed: () async {
                await accountProvider.advanceStudentSemester();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isBangla
                            ? 'অভিনন্দন! আপনি ${user.semester}ম সেমিস্টারে উন্নীত হয়েছেন।'
                            : 'Advanced to Semester ${user.semester} successfully!',
                      ),
                      backgroundColor: AppColors.accentCyan,
                    ),
                  );
                }
              },
            ),
          ] else if (user.isTeacher) ...[
            _infoRow(isBangla ? 'পদবী:' : 'Designation:', user.designation),
            _infoRow(isBangla ? 'প্রতিষ্ঠান:' : 'Institution:', user.institution),
            _infoRow(isBangla ? 'অফিসিয়াল ইমেইল:' : 'Official Email:', user.officialEmail.isNotEmpty ? user.officialEmail : user.email),
            _infoRow(isBangla ? 'যোগ্যতা:' : 'Qualifications:', user.qualifications),
            _infoRow(isBangla ? 'বিশেষজ্ঞতা:' : 'Expertise:', user.expertise.join(', ')),
            _infoRow(isBangla ? 'ভেরিফিকেশন স্ট্যাটাস:' : 'Verification Status:', user.verificationStatus.name.toUpperCase()),
          ] else ...[
            _infoRow(isBangla ? 'প্রশাসনিক পদবী:' : 'Designation:', user.adminDesignation),
            _infoRow(isBangla ? 'অ্যাডমিন আইডি:' : 'Admin ID:', user.adminId),
            _infoRow(isBangla ? 'প্রতিষ্ঠান:' : 'Authority:', user.institution),
            _infoRow(isBangla ? 'অনুমোদিত পারমিশন:' : 'Permissions:', user.adminPermissions.join(', ')),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showAvatarOptions(BuildContext context, UserAccount user) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final hasAvatar = (user.avatarUrl ?? '').trim().isNotEmpty;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBangla ? 'প্রোফাইল ছবি আপডেট করুন' : 'Update Profile Picture',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.primaryLight),
                title: Text(isBangla ? 'গ্যালারি থেকে ছবি বাছুন' : 'Choose Image from Device'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final picked = await FilePicker.pickFile(type: FileType.image);
                  if (picked != null && picked.path != null) {
                    final oldUrl = user.avatarUrl;
                    await accountProvider.updateUserAvatar(filePath: picked.path);
                    UserAvatar.clearCacheFor(oldUrl);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isBangla
                                ? 'প্রোফাইল ছবি সফলভাবে আপডেট হয়েছে!'
                                : 'Profile picture updated successfully!',
                          ),
                          backgroundColor: AppColors.accentEmerald,
                        ),
                      );
                    }
                  }
                },
              ),
              if (hasAvatar)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  title: Text(
                    isBangla ? 'প্রোফাইল ছবি মুছুন' : 'Remove Current Photo',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final oldUrl = user.avatarUrl;
                    await accountProvider.updateUserAvatar(remove: true);
                    UserAvatar.clearCacheFor(oldUrl);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isBangla
                                ? 'প্রোফাইল ছবি মুছে ফেলা হয়েছে।'
                                : 'Profile picture removed.',
                          ),
                        ),
                      );
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, UserAccount user) {
    if (user.isStudent) {
      _showStudentOtpEditProfileDialog(context, user);
      return;
    }

    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);

    final initialCleanName = AccountProvider.safeDisplayName(
      user.name,
      email: user.email,
      officialEmail: user.officialEmail,
      fallback: '',
    );
    final nameCtrl = TextEditingController(text: initialCleanName);
    final instCtrl = TextEditingController(text: user.institution);
    final deptOrDesigCtrl = TextEditingController(
      text: user.isAdmin
          ? (user.adminDesignation.isNotEmpty ? user.adminDesignation : user.designation)
          : user.designation,
    );
    final extraCtrl = TextEditingController(text: user.bio);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isBangla ? 'প্রোফাইল সম্পাদনা' : 'Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: isBangla ? 'পূর্ণ নাম' : 'Full Name',
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: instCtrl,
                decoration: InputDecoration(
                  labelText: isBangla ? 'প্রতিষ্ঠান / বিশ্ববিদ্যালয়' : 'Institution / University',
                  prefixIcon: const Icon(Icons.account_balance_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: deptOrDesigCtrl,
                decoration: InputDecoration(
                  labelText: isBangla ? 'পদবী' : 'Designation',
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
              ),
              if (!user.isAdmin) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: extraCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: isBangla ? 'পরিচিতি (Bio)' : 'Short Bio',
                    prefixIcon: const Icon(Icons.info_outline),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isBangla ? 'বাতিল' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final cleanName = nameCtrl.text.trim();
              if (cleanName.isEmpty ||
                  AccountProvider.looksLikeEmail(cleanName) ||
                  AccountProvider.looksLikeRoleId(cleanName) ||
                  AccountProvider.isPlaceholderRoleName(cleanName)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isBangla
                          ? 'দয়া করে আপনার সঠিক নাম লিখুন (ইমেইল বা আইডি নয়)।'
                          : 'Please enter a valid full name (not an email or ID).',
                    ),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }
              Navigator.pop(ctx);

              try {
                if (user.isTeacher) {
                  await accountProvider.updateTeacherProfile(
                    name: cleanName,
                    institution: instCtrl.text.trim(),
                    designation: deptOrDesigCtrl.text.trim(),
                    bio: extraCtrl.text.trim(),
                  );
                } else {
                  await accountProvider.updateAdminProfile(
                    name: cleanName,
                    institution: instCtrl.text.trim(),
                    designation: deptOrDesigCtrl.text.trim(),
                  );
                }

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isBangla ? 'প্রোফাইল আপডেট হয়েছে!' : 'Profile updated successfully!',
                      ),
                      backgroundColor: AppColors.accentEmerald,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              }
            },
            child: Text(isBangla ? 'সংরক্ষণ' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _showStudentOtpEditProfileDialog(BuildContext context, UserAccount user) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final profileProvider = Provider.of<UserProfileProvider>(context, listen: false);

    final initialCleanName = AccountProvider.safeDisplayName(
      user.name,
      email: user.email,
      officialEmail: user.officialEmail,
      fallback: '',
    );
    final nameCtrl = TextEditingController(text: initialCleanName);
    final studentIdCtrl = TextEditingController(text: user.studentId);
    final instCtrl = TextEditingController(text: user.studentInstitution);
    final deptCtrl = TextEditingController(text: user.department);
    final careerCtrl = TextEditingController(text: user.targetCareerRole);
    final otpCtrl = TextEditingController();

    bool otpSent = false;
    bool isSendingOtp = false;
    bool isVerifyingSave = false;
    String? errorMsg;
    String? statusMsg;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> handleSendOtp({bool isResend = false}) async {
            if (isSendingOtp) return;

            final cleanName = nameCtrl.text.trim();
            if (cleanName.isEmpty ||
                AccountProvider.looksLikeEmail(cleanName) ||
                AccountProvider.looksLikeRoleId(cleanName) ||
                AccountProvider.isPlaceholderRoleName(cleanName)) {
              setDialogState(() {
                errorMsg = isBangla
                    ? 'দয়া করে আপনার সঠিক নাম লিখুন (ইমেইল বা আইডি নয়)।'
                    : 'Please enter a valid full name (not an email or ID).';
              });
              return;
            }

            final normalizedInputId =
                AccountProvider.normalizeCustomStudentId(studentIdCtrl.text);
            final isIdChanged =
                normalizedInputId != user.studentId.trim().toUpperCase();
            if (isIdChanged || normalizedInputId.isEmpty) {
              final idErr = AccountProvider.validateCustomStudentId(
                studentIdCtrl.text,
                isBangla: isBangla,
              );
              if (idErr != null) {
                setDialogState(() => errorMsg = idErr);
                return;
              }
            }

            setDialogState(() {
              isSendingOtp = true;
              errorMsg = null;
            });

            try {
              final normalizedId =
                  AccountProvider.normalizeCustomStudentId(studentIdCtrl.text);
              if (normalizedId != user.studentId.trim().toUpperCase()) {
                final available = await accountProvider.isStudentIdAvailableAsync(
                  normalizedId,
                  excludeUserId: user.id,
                );
                if (!available) {
                  if (!ctx.mounted) return;
                  setDialogState(() {
                    isSendingOtp = false;
                    errorMsg = isBangla
                        ? 'এই স্টুডেন্ট আইডি ($normalizedId) ইতিমধ্যেই ব্যবহৃত হয়েছে।'
                        : 'Student ID "$normalizedId" is already in use.';
                  });
                  return;
                }
              }

              final testOtp = await accountProvider.sendProfileUpdateOtp(
                isResend: isResend,
              );
              if (!ctx.mounted) return;
              setDialogState(() {
                isSendingOtp = false;
                otpSent = true;
                statusMsg = testOtp.isNotEmpty
                    ? (isBangla
                        ? '${user.email}-এ ৬-ডিজিট ওটিপি পাঠানো হয়েছে। (টেস্ট কোড: $testOtp)'
                        : '6-digit OTP sent to ${user.email}. (Test code: $testOtp)')
                    : (isBangla
                        ? '${user.email}-এ ৬-ডিজিট ওটিপি পাঠানো হয়েছে। ইনবক্স বা স্প্যাম দেখুন।'
                        : '6-digit verification OTP sent to ${user.email}. Check your Gmail inbox or Spam.');
              });
            } on AuthException catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isSendingOtp = false;
                errorMsg = e.message;
              });
            } catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isSendingOtp = false;
                errorMsg = e.toString().replaceAll('Exception: ', '');
              });
            }
          }

          Future<void> handleVerifyAndSave() async {
            if (isVerifyingSave) return;
            final otp = otpCtrl.text.trim();
            if (otp.length != 6 || int.tryParse(otp) == null) {
              setDialogState(() {
                errorMsg = isBangla
                    ? 'অনুগ্রহ করে ৬-ডিজিটের সঠিক জিমেইল ওটিপি কোড দিন।'
                    : 'Please enter the exact 6-digit Gmail OTP code.';
              });
              return;
            }

            setDialogState(() {
              isVerifyingSave = true;
              errorMsg = null;
            });

            try {
              final cleanName = nameCtrl.text.trim();
              await accountProvider.updateStudentProfileWithOtp(
                otp: otp,
                name: cleanName,
                studentId: studentIdCtrl.text.trim(),
                institution: instCtrl.text.trim(),
                department: deptCtrl.text.trim(),
                targetCareerRole: careerCtrl.text.trim(),
              );
              await profileProvider.updateProfile(
                name: cleanName,
                targetCareerRole: careerCtrl.text.trim(),
              );

              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isBangla
                          ? 'জিমেইল ওটিপি যাচাইয়ের পর প্রোফাইল ও স্টুডেন্ট আইডি আপডেট হয়েছে!'
                          : 'Student profile & ID verified and updated!',
                    ),
                    backgroundColor: AppColors.accentEmerald,
                  ),
                );
              }
            } on AuthException catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isVerifyingSave = false;
                errorMsg = e.message;
              });
            } catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isVerifyingSave = false;
                errorMsg = e.toString().replaceAll('Exception: ', '');
              });
            }
          }

          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.verified_user_outlined, color: AppColors.primaryLight),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isBangla ? 'শিক্ষার্থী প্রোফাইল ও আইডি এডিট' : 'Edit Student Profile & ID',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!otpSent) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isBangla
                            ? 'নিরাপত্তার জন্য প্রোফাইল তথ্য বা স্টুডেন্ট আইডি পরিবর্তন করতে আপনার জিমেইলে পাঠানো ৬-ডিজিট ওটিপি যাচাই করতে হবে।'
                            : 'For security, changing your profile info or Student ID requires verifying a 6-digit OTP sent to ${user.email}.',
                        style: const TextStyle(fontSize: 11, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: isBangla ? 'পূর্ণ নাম' : 'Full Name',
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: studentIdCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        labelText: isBangla
                            ? 'স্টুডেন্ট আইডি (কমপক্ষে ৬টি সংখ্যা)'
                            : 'Student ID (min 6 digits)',
                        hintText: 'e.g. 2201045 or CSE-STU-2201045',
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: instCtrl,
                      decoration: InputDecoration(
                        labelText: isBangla
                            ? 'প্রতিষ্ঠান / বিশ্ববিদ্যালয়'
                            : 'Institution / University',
                        prefixIcon: const Icon(Icons.account_balance_outlined),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: deptCtrl,
                      decoration: InputDecoration(
                        labelText: isBangla ? 'বিভাগ' : 'Department',
                        prefixIcon: const Icon(Icons.school_outlined),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: careerCtrl,
                      decoration: InputDecoration(
                        labelText: isBangla ? 'টার্গেট ক্যারিয়ার' : 'Target Career Role',
                        prefixIcon: const Icon(Icons.flag_outlined),
                      ),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${isBangla ? "নাম" : "Name"}: ${nameCtrl.text.trim()}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${isBangla ? "নতুন আইডি" : "Student ID"}: ${AccountProvider.normalizeCustomStudentId(studentIdCtrl.text)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.accentCyan,
                              fontFamily: 'monospace',
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (statusMsg != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accentCyan.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusMsg!,
                          style: const TextStyle(fontSize: 12, color: AppColors.accentCyan),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: otpCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        labelText: isBangla ? '৬-ডিজিট জিমেইল ওটিপি' : '6-Digit Gmail OTP',
                        prefixIcon: const Icon(Icons.pin_outlined),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 4,
                        children: [
                          TextButton(
                            onPressed: isVerifyingSave
                                ? null
                                : () => setDialogState(() {
                                      otpSent = false;
                                      errorMsg = null;
                                    }),
                            child: Text(
                              isBangla ? 'তথ্য এডিটে ফিরুন' : 'Edit Fields',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          TextButton(
                            onPressed: isSendingOtp ? null : () => handleSendOtp(isResend: true),
                            child: Text(
                              isBangla ? 'আবার ওটিপি পাঠান' : 'Resend OTP',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMsg!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: (isSendingOtp || isVerifyingSave) ? null : () => Navigator.pop(ctx),
                child: Text(isBangla ? 'বাতিল' : 'Cancel'),
              ),
              if (!otpSent)
                ElevatedButton(
                  onPressed: isSendingOtp ? null : () => handleSendOtp(),
                  child: isSendingOtp
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            isBangla ? 'ওটিপি পাঠান ও যাচাই করুন' : 'Send Gmail OTP',
                            maxLines: 1,
                          ),
                        ),
                )
              else
                ElevatedButton(
                  onPressed: isVerifyingSave ? null : handleVerifyAndSave,
                  child: isVerifyingSave
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            isBangla ? 'ওটিপি যাচাই ও সেভ' : 'Verify OTP & Save',
                            maxLines: 1,
                          ),
                        ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, UserAccount user) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final otpCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();

    bool otpSent = false;
    bool isSending = false;
    bool isSubmitting = false;
    bool obscureNew = true;
    bool obscureConfirm = true;
    String? errorMsg;
    String? statusMsg;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> handleSendOtp() async {
            if (isSending) return;
            setDialogState(() {
              isSending = true;
              errorMsg = null;
            });
            try {
              final testCode = await accountProvider.requestPasswordReset(
                email: user.email,
              );
              if (!ctx.mounted) return;
              setDialogState(() {
                isSending = false;
                otpSent = true;
                statusMsg = testCode.isNotEmpty
                    ? (isBangla
                        ? '${user.email}-এ ৬-ডিজিট ওটিপি পাঠানো হয়েছে। (টেস্ট কোড: $testCode)'
                        : '6-digit OTP sent to ${user.email}. (Test code: $testCode)')
                    : (isBangla
                        ? '${user.email}-এ ৬-ডিজিট ওটিপি পাঠানো হয়েছে। ইনবক্স বা স্প্যাম ফোল্ডার দেখুন।'
                        : '6-digit OTP sent to ${user.email}. Check your Gmail inbox or Spam folder.');
              });
            } on AuthException catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isSending = false;
                errorMsg = e.message;
              });
            } catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isSending = false;
                errorMsg = e.toString().replaceAll('Exception: ', '');
              });
            }
          }

          Future<void> handleVerifyAndChange() async {
            if (isSubmitting) return;
            final otp = otpCtrl.text.trim();
            final newPass = newPassCtrl.text;
            final confirmPass = confirmPassCtrl.text;

            if (otp.length != 6 || int.tryParse(otp) == null) {
              setDialogState(() {
                errorMsg = isBangla
                    ? 'অনুগ্রহ করে ৬-ডিজিটের সঠিক ওটিপি কোড লিখুন'
                    : 'Please enter the exact 6-digit OTP code';
              });
              return;
            }
            if (newPass.length < 6) {
              setDialogState(() {
                errorMsg = isBangla
                    ? 'নতুন পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে'
                    : 'New password must be at least 6 characters long';
              });
              return;
            }
            if (newPass != confirmPass) {
              setDialogState(() {
                errorMsg = isBangla
                    ? 'পাসওয়ার্ড দুটি মেলেনি'
                    : 'Passwords do not match';
              });
              return;
            }

            setDialogState(() {
              isSubmitting = true;
              errorMsg = null;
            });

            try {
              await accountProvider.resetPasswordWithOtp(
                email: user.email,
                otp: otp,
                newPassword: newPass,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isBangla
                          ? 'পাসওয়ার্ড সফলভাবে পরিবর্তন হয়েছে!'
                          : 'Login password updated successfully!',
                    ),
                    backgroundColor: AppColors.accentEmerald,
                  ),
                );
              }
            } on AuthException catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isSubmitting = false;
                errorMsg = e.message;
              });
            } catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isSubmitting = false;
                errorMsg = e.toString().replaceAll('Exception: ', '');
              });
            }
          }

          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.lock_reset_rounded, color: AppColors.primaryLight),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isBangla ? 'পাসওয়ার্ড পরিবর্তন' : 'Change Login Password',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.email_outlined, size: 16, color: AppColors.primaryLight),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isBangla ? 'ভেরিফায়েড জিমেইল' : 'Verified Gmail',
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                              Text(
                                user.email,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (statusMsg != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusMsg!,
                        style: const TextStyle(fontSize: 12, color: AppColors.accentCyan),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (!otpSent) ...[
                    Text(
                      isBangla
                          ? 'পাসওয়ার্ড পরিবর্তন করতে আপনার জিমেইলে পাঠানো ৬-ডিজিটের ওটিপি কোড যাচাই করতে হবে।'
                          : 'To change your login password, we will send a 6-digit verification OTP to your Gmail address.',
                      style: const TextStyle(fontSize: 12, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isSending ? null : handleSendOtp,
                        icon: isSending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.send_outlined, size: 18),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            isBangla ? 'জিমেইলে ওটিপি পাঠান' : 'Send 6-Digit OTP to Gmail',
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    TextField(
                      controller: otpCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        labelText: isBangla ? '৬-ডিজিট জিমেইল ওটিপি' : '6-Digit Gmail OTP',
                        prefixIcon: const Icon(Icons.pin_outlined),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: newPassCtrl,
                      obscureText: obscureNew,
                      decoration: InputDecoration(
                        labelText: isBangla ? 'নতুন পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর)' : 'New Password (min 6 chars)',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(obscureNew ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setDialogState(() => obscureNew = !obscureNew),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: confirmPassCtrl,
                      obscureText: obscureConfirm,
                      decoration: InputDecoration(
                        labelText: isBangla ? 'নতুন পাসওয়ার্ড নিশ্চিত করুন' : 'Confirm New Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setDialogState(() => obscureConfirm = !obscureConfirm),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: isSending ? null : handleSendOtp,
                        child: Text(
                          isBangla ? 'আবার ওটিপি পাঠান' : 'Resend OTP',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMsg!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                child: Text(isBangla ? 'বাতিল' : 'Cancel'),
              ),
              if (otpSent)
                ElevatedButton(
                  onPressed: isSubmitting ? null : handleVerifyAndChange,
                  child: isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isBangla ? 'যাচাই ও আপডেট' : 'Verify & Update'),
                ),
            ],
          );
        },
      ),
    );
  }
}
