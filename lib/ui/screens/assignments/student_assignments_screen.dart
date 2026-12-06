import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'create_assignment_screen.dart';
import 'assignment_detail_screen.dart';

class StudentAssignmentsScreen extends StatefulWidget {
  const StudentAssignmentsScreen({super.key});

  @override
  State<StudentAssignmentsScreen> createState() => _StudentAssignmentsScreenState();
}

class _StudentAssignmentsScreenState extends State<StudentAssignmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int? _selectedSemester;

  final List<AssignmentStatus?> _filterStatuses = [
    null, // All
    AssignmentStatus.draft,
    AssignmentStatus.submitted,
    AssignmentStatus.underReview,
    AssignmentStatus.revisionRequested,
    AssignmentStatus.reviewed,
    AssignmentStatus.completed,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _filterStatuses.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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

  String _statusLabel(BuildContext context, AssignmentStatus status) {
    switch (status) {
      case AssignmentStatus.draft:
        return context.tr('status_draft');
      case AssignmentStatus.submitted:
        return context.tr('status_submitted');
      case AssignmentStatus.underReview:
        return context.tr('status_under_review');
      case AssignmentStatus.revisionRequested:
        return context.tr('status_revision_requested');
      case AssignmentStatus.reviewed:
        return context.tr('status_reviewed');
      case AssignmentStatus.completed:
        return context.tr('status_completed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context);
    final assignmentProvider = Provider.of<AssignmentProvider>(context);
    final user = accountProvider.activeAccount;
    final studentId = user.studentId;

    final allAssignments = assignmentProvider.getAssignmentsForStudent(
      studentId,
      semester: _selectedSemester,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('nav_assignments')),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: context.tr('btn_create_assignment'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CreateAssignmentScreen()),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primaryLight,
          tabs: [
            Tab(text: context.tr('tab_all')),
            Tab(text: context.tr('status_draft')),
            Tab(text: context.tr('status_submitted')),
            Tab(text: context.tr('status_under_review')),
            Tab(text: context.tr('status_revision_requested')),
            Tab(text: context.tr('status_reviewed')),
            Tab(text: context.tr('status_completed')),
          ],
        ),
      ),
      body: Column(
        children: [
          // Semester Banner & Filter Bar (Requirement 7)
          _buildSemesterHeader(context, user, assignmentProvider),

          // Assignment Tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _filterStatuses.map((filter) {
                final list = filter == null
                    ? allAssignments
                    : allAssignments.where((a) => a.status == filter).toList();

                if (list.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.assignment_outlined,
                            size: 64,
                            color: Theme.of(context).disabledColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isBangla
                                ? (_selectedSemester != null
                                    ? '$_selectedSemesterম সেমিস্টারে কোনো অ্যাসাইনমেন্ট নেই।'
                                    : 'এই ক্যাটাগরিতে কোনো অ্যাসাইনমেন্ট নেই।')
                                : (_selectedSemester != null
                                    ? 'No assignments found for Semester $_selectedSemester.'
                                    : 'No assignments found in this category.'),
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add),
                            label: Text(context.tr('btn_create_assignment')),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const CreateAssignmentScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    final color = _statusColor(item.status);

                    return InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AssignmentDetailScreen(assignmentId: item.id),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: item.status == AssignmentStatus.revisionRequested
                                ? Colors.deepOrangeAccent.withOpacity(0.5)
                                : Theme.of(context).dividerColor,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      // Status Badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: color.withOpacity(0.4), width: 0.8),
                                        ),
                                        child: Text(
                                          _statusLabel(context, item.status),
                                          style: TextStyle(
                                            color: color,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),

                                      // Semester Badge (Requirement 7)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentCyan.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AppColors.accentCyan.withOpacity(0.4), width: 0.8),
                                        ),
                                        child: Text(
                                          isBangla ? '${item.semester}ম সেমিস্টার' : 'Sem ${item.semester}',
                                          style: const TextStyle(
                                            color: AppColors.accentCyan,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (item.grade != null && item.grade!.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.green.withOpacity(0.4)),
                                    ),
                                    child: Text(
                                      item.grade!,
                                      style: const TextStyle(
                                        color: Colors.greenAccent,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.title,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.institution} • ${item.department}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.psychology_outlined, size: 16, color: AppColors.accentCyan),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    item.teacherName != null
                                        ? '${context.tr('role_teacher')}: ${item.teacherName}'
                                        : (isBangla ? 'কোনো শিক্ষক নিযুক্ত করা হয়নি' : 'No teacher assigned'),
                                    style: const TextStyle(fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  'ID: ${item.id}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                    color: Theme.of(context).textTheme.bodySmall?.color,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSemesterHeader(
    BuildContext context,
    dynamic user,
    AssignmentProvider assignmentProvider,
  ) {
    final isBangla = context.isBangla;
    final theme = Theme.of(context);
    final availableSemesters = [1, 2, 3, 4, 5, 6, 7, 8];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(bottom: BorderSide(color: theme.dividerColor, width: 0.8)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Active Semester Info
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.school, size: 18, color: AppColors.primaryLight),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isBangla
                            ? 'বর্তমান শিক্ষাবর্ষ: ${user.semester}ম সেমিস্টার (${user.academicYear})'
                            : 'Current Academic Term: Semester ${user.semester} (${user.academicYear})',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Advance Semester Button
              InkWell(
                onTap: () => _showAdvanceSemesterDialog(context),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isBangla ? 'সেমিস্টার পরিবর্তন' : 'Advance Sem',
                        style: const TextStyle(fontSize: 11, color: AppColors.accentCyan, fontWeight: FontWeight.bold),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 10, color: AppColors.accentCyan),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Horizontal Semester Filter Chips (Requirement 7)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(isBangla ? 'সব সেমিস্টার' : 'All Semesters'),
                    selected: _selectedSemester == null,
                    onSelected: (_) => setState(() => _selectedSemester = null),
                    selectedColor: AppColors.primaryLight.withOpacity(0.2),
                    checkmarkColor: AppColors.primaryLight,
                  ),
                ),
                ...availableSemesters.map((sem) {
                  final isSelected = _selectedSemester == sem;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(isBangla ? '$semম সেমিস্টার' : 'Semester $sem'),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedSemester = sem),
                      selectedColor: AppColors.primaryLight.withOpacity(0.2),
                      checkmarkColor: AppColors.primaryLight,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? AppColors.primaryLight : null,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAdvanceSemesterDialog(BuildContext context) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final user = accountProvider.activeAccount;
    int targetSem = user.semester;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isBangla ? 'শিক্ষাবর্ষ ও সেমিস্টার পরিবর্তন' : 'Academic Semester Progression'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBangla
                    ? 'আপনার নতুন সেমিস্টার নির্বাচন করুন। পূর্ববর্তী সেমিস্টারের সমস্ত অ্যাসাইনমেন্ট ও ফিডব্যাক তাদের নিজ নিজ সেমিস্টারেই অক্ষত থাকবে।'
                    : 'Select your advanced semester. All previous assignments and teacher reviews will remain organized under their original semesters.',
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: targetSem,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: isBangla ? 'নতুন সেমিস্টার' : 'Target Semester',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: List.generate(8, (i) => i + 1).map((s) {
                  return DropdownMenuItem(
                    value: s,
                    child: Text(
                      isBangla ? '$sম সেমিস্টার' : 'Semester $s',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => targetSem = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(isBangla ? 'বাতিল' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await accountProvider.updateStudentProfile(semester: targetSem);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isBangla
                            ? 'সেমিস্টার $targetSem এ আপডেট করা হয়েছে!'
                            : 'Updated to Semester $targetSem successfully!',
                      ),
                      backgroundColor: AppColors.accentCyan,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryLight),
              child: Text(isBangla ? 'নিশ্চিত করুন' : 'Confirm'),
            ),
          ],
        ),
      ),
    );
  }
}
