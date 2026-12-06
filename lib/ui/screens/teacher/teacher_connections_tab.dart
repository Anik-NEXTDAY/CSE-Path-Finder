import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/ui/widgets/user_avatar.dart';
import 'package:cse_pathfinder/ui/widgets/user_profile_viewer_sheet.dart';
import 'package:cse_pathfinder/ui/widgets/user_role_badge.dart';

class TeacherConnectionsTab extends StatelessWidget {
  const TeacherConnectionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final teacherId = accountProvider.activeAccount.teacherId;
    final pendingRequests = accountProvider.getPendingRequestsForTeacher(teacherId);
    final connectedStudents = accountProvider.getConnectedStudentsForTeacher(teacherId);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('nav_student_connections')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pending Requests Section
            if (pendingRequests.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.person_add, color: AppColors.accentAmber, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${context.tr('tab_pending')} (${pendingRequests.length})',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...pendingRequests.map((req) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accentAmber.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.accentAmber.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => showUserProfileSheet(
                          context,
                          roleId: req.studentId,
                          fallbackName: accountProvider.resolveStudentDisplayName(
                            req.studentId,
                            candidateName: req.studentName,
                          ),
                          fallbackEmail: req.studentEmail,
                          fallbackAcademicLevel: req.studentAcademicLevel,
                          fallbackRole: UserRole.student,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            UserAvatar(
                              avatarUrl: req.studentAvatarUrl,
                              roleId: req.studentId,
                              displayName: accountProvider.resolveStudentDisplayName(
                                req.studentId,
                                candidateName: req.studentName,
                              ),
                              radius: 18,
                              accentColor: AppColors.accentAmber,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    accountProvider.resolveStudentDisplayName(
                                      req.studentId,
                                      candidateName: req.studentName,
                                    ),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      const UserRoleBadge(role: UserRole.student, fontSize: 9),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentAmber.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          context.tr('btn_pending'),
                                          style: const TextStyle(fontSize: 10, color: AppColors.accentAmber, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Student ID: ${req.studentId} • ${req.studentAcademicLevel}',
                                    style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                          ],
                        ),
                      ),
                      if (req.introNote.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          '"${req.introNote}"',
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => accountProvider.respondToConnectionRequest(
                                connectionId: req.id,
                                accept: false,
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(context.tr('btn_reject'), maxLines: 1),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => accountProvider.respondToConnectionRequest(
                                connectionId: req.id,
                                accept: true,
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(context.tr('btn_accept'), maxLines: 1),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
              const SizedBox(height: 16),
            ],

            // Connected Students Directory
            Row(
              children: [
                const Icon(Icons.people, color: AppColors.accentCyan, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${context.isBangla ? 'সংযুক্ত শিক্ষার্থী তালিকা' : 'Mentored Student Directory'} (${connectedStudents.length})',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (connectedStudents.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.school_outlined, size: 48, color: Theme.of(context).disabledColor),
                      const SizedBox(height: 12),
                      Text(
                        context.isBangla
                            ? 'এখনও কোনো শিক্ষার্থী যুক্ত হয়নি। শিক্ষার্থীদের আপনার টিচার আইডি শেয়ার করুন।'
                            : 'No students connected yet. Share your Teacher ID with your students.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Teacher ID: $teacherId',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryLight, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...connectedStudents.map((s) {
                final displayStudentName = accountProvider.resolveStudentDisplayName(
                  s.studentId,
                  candidateName: s.studentName,
                );
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => showUserProfileSheet(
                    context,
                    roleId: s.studentId,
                    fallbackName: displayStudentName,
                    fallbackEmail: s.studentEmail,
                    fallbackAcademicLevel: s.studentAcademicLevel,
                    fallbackRole: UserRole.student,
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Row(
                      children: [
                        UserAvatar(
                          avatarUrl: s.studentAvatarUrl,
                          roleId: s.studentId,
                          displayName: displayStudentName,
                          radius: 20,
                          accentColor: AppColors.accentCyan,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayStudentName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 3),
                              const UserRoleBadge(role: UserRole.student, fontSize: 9),
                              const SizedBox(height: 3),
                              Text(
                                'ID: ${s.studentId}',
                                style: const TextStyle(fontSize: 11, color: AppColors.primaryLight, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                s.studentAcademicLevel,
                                style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            context.tr('btn_connected'),
                            style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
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
}
