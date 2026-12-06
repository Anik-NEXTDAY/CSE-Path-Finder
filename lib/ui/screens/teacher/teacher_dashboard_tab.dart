import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'package:cse_pathfinder/providers/app_state_provider.dart';
import 'package:cse_pathfinder/ui/widgets/app_logo.dart';
import 'package:cse_pathfinder/ui/widgets/language_switcher_button.dart';
import 'package:cse_pathfinder/ui/widgets/user_avatar.dart';
import 'package:cse_pathfinder/ui/widgets/user_role_badge.dart';
import 'package:cse_pathfinder/ui/widgets/verified_faculty_badge.dart';
import 'package:cse_pathfinder/ui/screens/notifications_screen.dart';
import 'package:cse_pathfinder/ui/screens/admin/admin_verification_screen.dart';
import 'teacher_review_screen.dart';

class TeacherDashboardTab extends StatelessWidget {
  const TeacherDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final assignmentProvider = Provider.of<AssignmentProvider>(context);
    final appState = Provider.of<AppStateProvider>(context);
    final teacher = accountProvider.activeAccount;

    final teacherId = teacher.teacherId;
    final incomingAssignments = assignmentProvider.getAssignmentsForTeacher(teacherId);
    final pendingReviews = incomingAssignments
        .where((a) => a.status == AssignmentStatus.submitted || a.status == AssignmentStatus.underReview)
        .toList();
    final completedReviews = incomingAssignments
        .where((a) => a.status == AssignmentStatus.reviewed || a.status == AssignmentStatus.completed)
        .toList();
    final connectedStudents = accountProvider.getConnectedStudentsForTeacher(teacherId);
    final pendingStudentRequests = accountProvider.getPendingRequestsForTeacher(teacherId);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const AppLogo(size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.tr('teacher_dashboard_title'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          const LanguageSwitcherButton(),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                  );
                },
              ),
              if (accountProvider.unreadNotificationCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Text(
                      '${accountProvider.unreadNotificationCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: Icon(appState.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => appState.toggleTheme(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (accountProvider.isAdmin)
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AdminVerificationScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.accentAmber.withOpacity(0.22),
                        AppColors.primaryDark.withOpacity(0.85),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.accentAmber.withOpacity(0.6)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.admin_panel_settings, color: AppColors.accentAmber, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.isBangla
                                  ? 'অ্যাডমিন প্যানেল / ইউজার ব্যবস্থাপনা'
                                  : 'Admin Panel / Manage Users',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.isBangla
                                  ? 'শিক্ষক অনুমোদন ও অ্যাডমিন রোল নিয়ন্ত্রণ করুন'
                                  : 'Verify teachers & promote to Administrator',
                              style: const TextStyle(fontSize: 12, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.accentAmber),
                    ],
                  ),
                ),
              ),
            // Teacher Profile & ID Card
            Container(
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserAvatar(
                        avatarUrl: teacher.avatarUrl,
                        displayName: AccountProvider.safeDisplayName(
                          teacher.name,
                          email: teacher.email,
                          officialEmail: teacher.officialEmail,
                          fallback: teacher.name.trim().isNotEmpty
                              ? teacher.name.trim()
                              : 'Unnamed User',
                        ),
                        radius: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    AccountProvider.safeDisplayName(
                                      teacher.name,
                                      email: teacher.email,
                                      officialEmail: teacher.officialEmail,
                                      fallback: teacher.name.trim().isNotEmpty
                                          ? teacher.name.trim()
                                          : 'Unnamed User',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: teacher.isVerifiedTeacher
                                      ? VerifiedFacultyBadge(institution: teacher.institution)
                                      : Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.amber.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            teacher.verificationStatus == VerificationStatus.pending
                                                ? context.tr('verif_pending')
                                                : context.tr('verif_not_verified'),
                                            style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold),
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            UserRoleBadge(
                              role: teacher.activeRole,
                              authorizedRoles: teacher.authorizedRoles,
                              fontSize: 9,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${teacher.designation} • ${teacher.institution}',
                              style: const TextStyle(fontSize: 12, color: Colors.white70),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Teacher ID Share Banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (accountProvider.isAdmin) ...[
                                const Text(
                                  'Role',
                                  style: TextStyle(fontSize: 10, color: Colors.white60),
                                ),
                                Row(
                                  children: [
                                    const Icon(Icons.shield_outlined, size: 15, color: AppColors.accentAmber),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        teacher.teacherId.isNotEmpty
                                            ? 'Administrator • ${teacher.teacherId}'
                                            : 'Administrator',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.accentAmber,
                                          letterSpacing: 0.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                Text(
                                  context.tr('teacher_id'),
                                  style: const TextStyle(fontSize: 10, color: Colors.white60),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  teacher.teacherId,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.accentCyan,
                                    letterSpacing: 0.8,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (teacher.teacherId.isNotEmpty || teacher.adminId.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.copy, size: 14),
                            label: Text(context.tr('btn_copy_id')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryLight,
                              foregroundColor: Colors.white,
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () {
                              final copyValue = teacher.teacherId.isNotEmpty ? teacher.teacherId : teacher.adminId;
                              Clipboard.setData(ClipboardData(text: copyValue));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('$copyValue copied!'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stat Cards Row
            Row(
              children: [
                Expanded(
                  child: _statMetric(
                    context,
                    title: context.isBangla ? 'পর্যালোচনাধীন' : 'Pending Reviews',
                    value: '${pendingReviews.length}',
                    icon: Icons.pending_actions,
                    color: AppColors.accentAmber,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statMetric(
                    context,
                    title: context.isBangla ? 'সংযুক্ত শিক্ষার্থী' : 'Connected Students',
                    value: '${connectedStudents.length}',
                    icon: Icons.people_outline,
                    color: AppColors.accentCyan,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statMetric(
                    context,
                    title: context.isBangla ? 'সম্পন্ন মূল্যায়ন' : 'Completed Reviews',
                    value: '${completedReviews.length}',
                    icon: Icons.check_circle_outline,
                    color: Colors.greenAccent.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Pending Student Connection Requests Alert
            if (pendingStudentRequests.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.accentAmber.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accentAmber.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person_add, color: AppColors.accentAmber),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.isBangla
                                ? '${pendingStudentRequests.length}টি শিক্ষার্থী কানেকশন রিকোয়েস্ট অপেক্ষমান'
                                : '${pendingStudentRequests.length} Pending Student Connection Requests',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Text(
                            context.isBangla ? 'অনুমোদন করতে স্টুডেন্টস ট্যাবে যান।' : 'Visit Students tab to review and approve.',
                            style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Recent Incoming Assignments
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    context.tr('teacher_incoming_title'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => appState.setTabIndex(1), // Go to Assignments Tab
                  child: Text(context.isBangla ? 'সবগুলো দেখুন' : 'View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (incomingAssignments.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.inbox_outlined, size: 48, color: Theme.of(context).disabledColor),
                      const SizedBox(height: 10),
                      Text(
                        context.isBangla
                            ? 'এখনও কোনো শিক্ষার্থী অ্যাসাইনমেন্ট জমা দেয়নি।'
                            : 'No student assignments received yet.',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...incomingAssignments.take(3).map((asn) {
                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TeacherReviewScreen(assignmentId: asn.id),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                asn.studentName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                asn.status.name.toUpperCase(),
                                style: const TextStyle(fontSize: 10, color: AppColors.primaryLight, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          asn.title,
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).textTheme.titleSmall?.color,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${asn.selectedField} • ${asn.selectedCareerRole}',
                          style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _statMetric(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: Theme.of(context).textTheme.bodySmall?.color),
          ),
        ],
      ),
    );
  }
}
