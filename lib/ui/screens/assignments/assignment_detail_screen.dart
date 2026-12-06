import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/core/utils/url_helper.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/data/services/supabase_storage_service.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'package:cse_pathfinder/ui/screens/documents/document_viewer_screen.dart';
import 'package:cse_pathfinder/ui/widgets/user_profile_viewer_sheet.dart';

class AssignmentDetailScreen extends StatefulWidget {
  final String assignmentId;

  const AssignmentDetailScreen({super.key, required this.assignmentId});

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  Color _statusColor(AssignmentStatus status) {
    switch (status) {
      case AssignmentStatus.draft:
        return Colors.grey;
      case AssignmentStatus.submitted:
        return AppColors.primaryLight;
      case AssignmentStatus.underReview:
        return AppColors.accentAmber;
      case AssignmentStatus.revisionRequested:
        return Colors.deepOrangeAccent;
      case AssignmentStatus.reviewed:
        return AppColors.accentCyan;
      case AssignmentStatus.completed:
        return Colors.greenAccent.shade700;
    }
  }

  void _openAttachment(BuildContext context, String path) {
    final cleanName = SupabaseStorageService.displayFileName(path);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DocumentViewerScreen(
          filePathOrUrl: path,
          fileName: cleanName,
          title: cleanName,
        ),
      ),
    );
  }

  void _showRevisionModal(BuildContext context, AssignmentModel assignment) {
    final descController = TextEditingController(text: assignment.description);
    final questionsController = TextEditingController(text: assignment.questionsDifficulties);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ctx.tr('btn_resubmit'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  ctx.isBangla
                      ? 'শিক্ষকের পরামর্শ অনুযায়ী আপনার অ্যাসাইনমেন্ট পরিমার্জন করুন।'
                      : 'Update your assignment based on the teacher\'s revision guidance.',
                  style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: descController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: ctx.tr('asn_description'),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: questionsController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: ctx.tr('asn_questions_difficulties'),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final assignmentProvider = Provider.of<AssignmentProvider>(context, listen: false);
                      final accountProvider = Provider.of<AccountProvider>(context, listen: false);

                      await assignmentProvider.resubmitAssignment(
                        assignmentId: assignment.id,
                        updatedDescription: descController.text,
                        updatedQuestions: questionsController.text,
                        accountProvider: accountProvider,
                      );

                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(context.isBangla ? 'সংশোধিত অ্যাসাইনমেন্ট জমা দেওয়া হয়েছে।' : 'Revised assignment submitted successfully!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    child: Text(ctx.tr('btn_confirm')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final assignmentProvider = Provider.of<AssignmentProvider>(context);
    final assignment = assignmentProvider.assignments.firstWhere(
      (a) => a.id == widget.assignmentId,
      orElse: () => AssignmentModel(
        id: 'NOT_FOUND',
        studentId: '',
        studentName: '',
        title: 'Not Found',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    if (assignment.id == 'NOT_FOUND') {
      return Scaffold(
        appBar: AppBar(title: const Text('Assignment')),
        body: const Center(child: Text('Assignment not found')),
      );
    }

    final color = _statusColor(assignment.status);

    return Scaffold(
      appBar: AppBar(
        title: Text(assignment.id),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Status: ${assignment.status.name.toUpperCase()}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: color,
                            fontSize: 13,
                          ),
                        ),
                        if (assignment.teacherName != null &&
                            assignment.teacherId != null &&
                            assignment.teacherId!.isNotEmpty)
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => showUserProfileSheet(
                              context,
                              roleId: assignment.teacherId,
                              fallbackName: Provider.of<AccountProvider>(context, listen: false)
                                  .resolveTeacherDisplayName(
                                assignment.teacherId!,
                                candidateName: assignment.teacherName,
                              ),
                              fallbackRole: UserRole.teacher,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.person_outline, size: 13, color: AppColors.accentCyan),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Assigned to: ${Provider.of<AccountProvider>(context, listen: false).resolveTeacherDisplayName(assignment.teacherId!, candidateName: assignment.teacherName)}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.accentCyan,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Text(
                            assignment.teacherName != null
                                ? 'Assigned to: ${AccountProvider.safeDisplayName(assignment.teacherName, fallback: 'Faculty Member')}'
                                : 'Draft (Not submitted)',
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (assignment.grade != null && assignment.grade!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          assignment.grade!,
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Revision Requested Action Banner
            if (assignment.status == AssignmentStatus.revisionRequested) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.deepOrangeAccent.withOpacity(0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.replay, color: Colors.deepOrangeAccent, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Revision Requested by Faculty',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrangeAccent,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      assignment.feedbackHistory.isNotEmpty && assignment.feedbackHistory.last.revisionNotes != null
                          ? assignment.feedbackHistory.last.revisionNotes!
                          : 'Please review and enhance your submission according to the teacher\'s comments.',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.edit_note),
                      label: Text(context.tr('btn_resubmit')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrangeAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _showRevisionModal(context, assignment),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Assignment Content Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assignment.title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${assignment.selectedField} • ${assignment.selectedCareerRole}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.primaryLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Divider(height: 24),
                  _sectionView(context.tr('asn_why_selected'), assignment.whySelected),
                  _sectionView(context.tr('asn_learned_so_far'), assignment.learnedSoFar),
                  _sectionView(context.tr('asn_personal_interests'), assignment.personalInterests),
                  _sectionView(context.tr('asn_questions_difficulties'), assignment.questionsDifficulties),
                  _sectionView(context.tr('asn_description'), assignment.description),

                  if (assignment.attachments.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      context.tr('asn_attachments'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryLight),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: assignment.attachments.map((att) {
                        final displayName =
                            SupabaseStorageService.displayFileName(att);
                        final kind =
                            SupabaseStorageService.classifyExtension(displayName);
                        final isArchive = kind == 'ZIP' || kind == 'ARCHIVE';
                        return ActionChip(
                          avatar: Icon(
                            isArchive
                                ? Icons.folder_zip_rounded
                                : Icons.visibility_rounded,
                            size: 14,
                            color: isArchive
                                ? AppColors.accentAmber
                                : AppColors.accentCyan,
                          ),
                          label: Text(displayName, style: const TextStyle(fontSize: 11)),
                          tooltip: isArchive
                              ? (context.isBangla ? 'প্রজেক্ট দেখুন / ডাউনলোড' : 'Inspect / Download Project')
                              : (context.isBangla ? 'অ্যাপের ভেতরে দেখুন' : 'View / Download in App'),
                          onPressed: () => _openAttachment(context, att),
                        );
                      }).toList(),
                    ),
                  ],

                  if (assignment.links.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      context.tr('asn_links'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryLight),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: assignment.links.map((link) {
                        return ActionChip(
                          avatar: const Icon(Icons.open_in_new, size: 14, color: AppColors.accentCyan),
                          label: Text(link, style: const TextStyle(fontSize: 11)),
                          onPressed: () => UrlHelper.launchURL(context, link),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Teacher Feedback History Section
            if (assignment.feedbackHistory.isNotEmpty) ...[
              Text(
                context.isBangla ? 'শিক্ষকের ফিডব্যাক ও মূল্যায়ন' : 'Faculty Feedback & Mentorship',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...assignment.feedbackHistory.map((fb) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accentCyan.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.accentCyan.withOpacity(0.3)),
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
                                const Icon(Icons.verified, color: AppColors.accentCyan, size: 18),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    fb.teacherName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (fb.grade != null && fb.grade!.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                fb.grade!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        fb.feedbackText,
                        style: const TextStyle(fontSize: 13, height: 1.5),
                      ),
                      if (fb.recommendedResources.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          context.tr('feedback_resources'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                        ),
                        const SizedBox(height: 4),
                        ...fb.recommendedResources.map((res) => Text('• $res', style: const TextStyle(fontSize: 12, height: 1.4))),
                      ],
                      if (fb.suggestedSkills.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          context.tr('feedback_skills'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accentCyan),
                        ),
                        const SizedBox(height: 4),
                        ...fb.suggestedSkills.map((sk) => Text('• $sk', style: const TextStyle(fontSize: 12, height: 1.4))),
                      ],
                      if (fb.careerGuidance.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          context.tr('feedback_career'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accentAmber),
                        ),
                        const SizedBox(height: 4),
                        Text(fb.careerGuidance, style: const TextStyle(fontSize: 12, height: 1.4)),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionView(String title, String content) {
    if (content.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
          ),
          const SizedBox(height: 3),
          Text(content, style: const TextStyle(fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}
