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
import 'package:cse_pathfinder/ui/widgets/user_avatar.dart';
import 'package:cse_pathfinder/ui/widgets/user_profile_viewer_sheet.dart';
import 'package:cse_pathfinder/ui/widgets/user_role_badge.dart';

class TeacherReviewScreen extends StatefulWidget {
  final String assignmentId;

  const TeacherReviewScreen({super.key, required this.assignmentId});

  @override
  State<TeacherReviewScreen> createState() => _TeacherReviewScreenState();
}

class _TeacherReviewScreenState extends State<TeacherReviewScreen> {
  final _feedbackController = TextEditingController();
  final _resourcesController = TextEditingController();
  final _skillsController = TextEditingController();
  final _projectsController = TextEditingController();
  final _careerGuidanceController = TextEditingController();
  final _revisionReasonController = TextEditingController();
  final _gradeController = TextEditingController();

  AssignmentStatus _selectedNextStatus = AssignmentStatus.reviewed;

  @override
  void dispose() {
    _feedbackController.dispose();
    _resourcesController.dispose();
    _skillsController.dispose();
    _projectsController.dispose();
    _careerGuidanceController.dispose();
    _revisionReasonController.dispose();
    _gradeController.dispose();
    super.dispose();
  }

  void _submitReview() async {
    if (_feedbackController.text.trim().isEmpty && _selectedNextStatus != AssignmentStatus.revisionRequested) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write personalized feedback for the student.')),
      );
      return;
    }

    if (_selectedNextStatus == AssignmentStatus.revisionRequested && _revisionReasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please specify the revision requirements for the student.')),
      );
      return;
    }

    final assignmentProvider = Provider.of<AssignmentProvider>(context, listen: false);
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final teacher = accountProvider.activeAccount;

    final resources = _resourcesController.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final skills = _skillsController.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final projects = _projectsController.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    await assignmentProvider.addTeacherFeedback(
      assignmentId: widget.assignmentId,
      teacherId: teacher.teacherId,
      teacherName: teacher.name,
      feedbackText: _feedbackController.text.trim().isNotEmpty
          ? _feedbackController.text.trim()
          : 'Revision requested by mentor.',
      recommendedResources: resources,
      suggestedSkills: skills,
      suggestedProjects: projects,
      careerGuidance: _careerGuidanceController.text.trim(),
      revisionNotes: _selectedNextStatus == AssignmentStatus.revisionRequested
          ? _revisionReasonController.text.trim()
          : null,
      grade: _gradeController.text.trim(),
      nextStatus: _selectedNextStatus,
      accountProvider: accountProvider,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.isBangla ? 'মূল্যায়ন এবং ফিডব্যাক সংরক্ষণ করা হয়েছে।' : 'Feedback submitted and student notified!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final assignmentProvider = Provider.of<AssignmentProvider>(context);
    final accountProvider = Provider.of<AccountProvider>(context);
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
        appBar: AppBar(title: const Text('Assignment Review')),
        body: const Center(child: Text('Assignment not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${context.tr('btn_give_feedback')} • ${assignment.id}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Profile Header (tap to inspect Student ID, Gmail & Basic Info)
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => showUserProfileSheet(
                context,
                roleId: assignment.studentId,
                fallbackName: accountProvider.resolveStudentDisplayName(
                  assignment.studentId,
                  candidateName: assignment.studentName,
                ),
                fallbackAcademicLevel: assignment.studentAcademicLevel,
                fallbackInstitution: assignment.institution,
                fallbackDepartment: assignment.department,
                fallbackRole: UserRole.student,
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    UserAvatar(
                      roleId: assignment.studentId,
                      displayName: accountProvider.resolveStudentDisplayName(
                        assignment.studentId,
                        candidateName: assignment.studentName,
                      ),
                      radius: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            accountProvider.resolveStudentDisplayName(
                              assignment.studentId,
                              candidateName: assignment.studentName,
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
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  assignment.status.name.toUpperCase(),
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Student ID: ${assignment.studentId} • ${assignment.studentAcademicLevel}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Assignment Details Card
            Container(
              padding: const EdgeInsets.all(16),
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
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${assignment.selectedField} • ${assignment.selectedCareerRole}',
                    style: TextStyle(fontSize: 12, color: AppColors.primaryLight, fontWeight: FontWeight.w600),
                  ),
                  const Divider(height: 20),
                  _detailField(context.tr('asn_why_selected'), assignment.whySelected),
                  _detailField(context.tr('asn_learned_so_far'), assignment.learnedSoFar),
                  _detailField(context.tr('asn_personal_interests'), assignment.personalInterests),
                  _detailField(context.tr('asn_questions_difficulties'), assignment.questionsDifficulties),
                  _detailField(context.tr('asn_description'), assignment.description),

                  if (assignment.attachments.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      context.tr('asn_attachments'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: assignment.attachments.map((att) {
                        final cleanName = SupabaseStorageService.displayFileName(att);
                        final kind = SupabaseStorageService.classifyExtension(cleanName);
                        final isArchive = kind == 'ZIP' || kind == 'ARCHIVE';
                        return ActionChip(
                          avatar: Icon(
                            isArchive ? Icons.folder_zip_rounded : Icons.visibility_rounded,
                            size: 14,
                            color: isArchive ? AppColors.accentAmber : AppColors.accentCyan,
                          ),
                          label: Text(cleanName, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DocumentViewerScreen(
                                  filePathOrUrl: att,
                                  fileName: cleanName,
                                  title: cleanName,
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ],

                  if (assignment.links.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      context.tr('asn_links'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryLight),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: assignment.links.map((link) => ActionChip(
                        avatar: const Icon(Icons.open_in_new, size: 14, color: AppColors.accentCyan),
                        label: Text(link, style: const TextStyle(fontSize: 11)),
                        onPressed: () => UrlHelper.launchURL(context, link),
                      )).toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Teacher Feedback Form
            Text(
              context.isBangla ? 'শিক্ষকের ফিডব্যাক ও দিকনির্দেশনা ফর্ম' : 'Faculty Review & Mentorship Form',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Select Status Outcome
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Review Outcome:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(context.tr('status_under_review')),
                        selected: _selectedNextStatus == AssignmentStatus.underReview,
                        onSelected: (sel) {
                          if (sel) setState(() => _selectedNextStatus = AssignmentStatus.underReview);
                        },
                      ),
                      ChoiceChip(
                        label: Text(context.tr('status_reviewed')),
                        selected: _selectedNextStatus == AssignmentStatus.reviewed,
                        onSelected: (sel) {
                          if (sel) setState(() => _selectedNextStatus = AssignmentStatus.reviewed);
                        },
                      ),
                      ChoiceChip(
                        label: Text(context.tr('status_revision_requested')),
                        selected: _selectedNextStatus == AssignmentStatus.revisionRequested,
                        selectedColor: Colors.deepOrangeAccent.withOpacity(0.2),
                        onSelected: (sel) {
                          if (sel) setState(() => _selectedNextStatus = AssignmentStatus.revisionRequested);
                        },
                      ),
                      ChoiceChip(
                        label: Text(context.tr('status_completed')),
                        selected: _selectedNextStatus == AssignmentStatus.completed,
                        selectedColor: Colors.green.withOpacity(0.2),
                        onSelected: (sel) {
                          if (sel) setState(() => _selectedNextStatus = AssignmentStatus.completed);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            if (_selectedNextStatus == AssignmentStatus.revisionRequested) ...[
              TextFormField(
                controller: _revisionReasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.tr('feedback_revision_reason'),
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                  focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.deepOrangeAccent)),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Personalized Feedback
            TextFormField(
              controller: _feedbackController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: context.tr('feedback_personal'),
                alignLabelWithHint: true,
                hintText: 'Provide detailed qualitative critique on the student\'s thought process...',
              ),
            ),
            const SizedBox(height: 14),

            // Recommended Resources
            TextFormField(
              controller: _resourcesController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: context.tr('feedback_resources'),
                alignLabelWithHint: true,
                hintText: 'Enter 1 resource per line (e.g. Stanford CS231n, Clean Code Book)',
              ),
            ),
            const SizedBox(height: 14),

            // Suggested Skills & Projects
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _skillsController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Suggested Skills (1 per line)',
                      alignLabelWithHint: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _projectsController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Suggested Projects (1 per line)',
                      alignLabelWithHint: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Career Direction Guidance
            TextFormField(
              controller: _careerGuidanceController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: context.tr('feedback_career'),
                alignLabelWithHint: true,
                hintText: 'Advise on academic priorities, research, or industry internships...',
              ),
            ),
            const SizedBox(height: 14),

            // Optional Grade / Marks
            TextFormField(
              controller: _gradeController,
              decoration: InputDecoration(
                labelText: context.tr('feedback_grade'),
                hintText: 'e.g. 95/100, A+, Excellent (Optional)',
                prefixIcon: const Icon(Icons.grade_outlined),
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.send),
                label: Text(context.tr('btn_give_feedback')),
                onPressed: _submitReview,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _detailField(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryLight)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}
