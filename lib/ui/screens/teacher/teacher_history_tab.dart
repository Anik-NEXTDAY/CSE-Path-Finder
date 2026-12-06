import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'package:cse_pathfinder/ui/widgets/user_profile_viewer_sheet.dart';
import 'package:cse_pathfinder/ui/widgets/user_role_badge.dart';
import 'teacher_review_screen.dart';

class TeacherHistoryTab extends StatelessWidget {
  const TeacherHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final assignmentProvider = Provider.of<AssignmentProvider>(context);
    final teacherId = accountProvider.activeAccount.teacherId;
    final allAssignments = assignmentProvider.getAssignmentsForTeacher(teacherId);

    final historyList = allAssignments.where((a) {
      return a.feedbackHistory.isNotEmpty ||
          a.status == AssignmentStatus.reviewed ||
          a.status == AssignmentStatus.completed;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('teacher_history_title')),
      ),
      body: historyList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_outlined,
                    size: 64,
                    color: Theme.of(context).disabledColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.isBangla
                        ? 'এখনও কোনো অ্যাসাইনমেন্ট মূল্যায়ন সম্পন্ন হয়নি।'
                        : 'No completed assignment reviews yet.',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: historyList.length,
              separatorBuilder: (_, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = historyList[index];
                final lastFeedback = item.feedbackHistory.isNotEmpty ? item.feedbackHistory.last : null;

                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TeacherReviewScreen(assignmentId: item.id),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.grade != null && item.grade!.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.grade!,
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () => showUserProfileSheet(
                            context,
                            roleId: item.studentId,
                            fallbackName: accountProvider.resolveStudentDisplayName(
                              item.studentId,
                              candidateName: item.studentName,
                            ),
                            fallbackAcademicLevel: item.studentAcademicLevel,
                            fallbackInstitution: item.institution,
                            fallbackDepartment: item.department,
                            fallbackRole: UserRole.student,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Icon(Icons.person_outline, size: 14, color: AppColors.accentCyan),
                                Text(
                                  accountProvider.resolveStudentDisplayName(item.studentId, candidateName: item.studentName),
                                  style: const TextStyle(fontSize: 12, color: AppColors.accentCyan, fontWeight: FontWeight.w500),
                                ),
                                const UserRoleBadge(role: UserRole.student, fontSize: 9),
                                Text(
                                  '(${item.studentId})',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (lastFeedback != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Theme.of(context).dividerColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '"${lastFeedback.feedbackText}"',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Reviewed on: ${item.updatedAt.day}/${item.updatedAt.month}/${item.updatedAt.year}',
                                style: TextStyle(fontSize: 10, color: Theme.of(context).disabledColor),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  context.tr('btn_view_details'),
                                  style: const TextStyle(fontSize: 11, color: AppColors.primaryLight, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_forward_ios, size: 10, color: AppColors.primaryLight),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
