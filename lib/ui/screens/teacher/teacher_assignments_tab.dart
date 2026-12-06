import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/assignment_model.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/providers/assignment_provider.dart';
import 'teacher_review_screen.dart';

class TeacherAssignmentsTab extends StatefulWidget {
  const TeacherAssignmentsTab({super.key});

  @override
  State<TeacherAssignmentsTab> createState() => _TeacherAssignmentsTabState();
}

class _TeacherAssignmentsTabState extends State<TeacherAssignmentsTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Multi-dimensional Filters (Requirement 7)
  int? _selectedSemester;
  String? _selectedInstitution;
  String? _selectedDepartment;
  String? _selectedStudentId;

  final List<AssignmentStatus?> _filterStatuses = [
    null, // All
    AssignmentStatus.submitted, // New Submissions
    AssignmentStatus.underReview, // Under Review
    AssignmentStatus.revisionRequested, // Revision Requested
    AssignmentStatus.reviewed, // Reviewed
    AssignmentStatus.completed, // Completed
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

  bool get _hasActiveFilters =>
      _selectedSemester != null ||
      _selectedInstitution != null ||
      _selectedDepartment != null ||
      _selectedStudentId != null;

  void _clearFilters() {
    setState(() {
      _selectedSemester = null;
      _selectedInstitution = null;
      _selectedDepartment = null;
      _selectedStudentId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    final accountProvider = Provider.of<AccountProvider>(context);
    final assignmentProvider = Provider.of<AssignmentProvider>(context);
    final teacherId = accountProvider.activeAccount.teacherId;

    final availableSemesters = assignmentProvider.getAvailableSemestersForTeacher(teacherId);
    final availableInstitutions = assignmentProvider.getAvailableInstitutionsForTeacher(teacherId);
    final availableDepartments = assignmentProvider.getAvailableDepartmentsForTeacher(teacherId);

    // Apply multi-dimensional filters (Requirement 7)
    final filteredAssignments = assignmentProvider.getAssignmentsForTeacher(
      teacherId,
      semester: _selectedSemester,
      institution: _selectedInstitution,
      department: _selectedDepartment,
      studentId: _selectedStudentId,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('nav_incoming_assignments')),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primaryLight,
          tabs: [
            Tab(text: context.tr('tab_all')),
            Tab(text: context.tr('tab_new')),
            Tab(text: context.tr('tab_under_review')),
            Tab(text: context.tr('tab_revision')),
            Tab(text: context.tr('tab_reviewed')),
            Tab(text: context.tr('tab_completed')),
          ],
        ),
      ),
      body: Column(
        children: [
          // Hierarchical Multi-Filter Toolbar (Requirement 7)
          _buildFilterToolbar(
            context,
            availableSemesters: availableSemesters.isEmpty ? [1, 2, 3, 4] : availableSemesters,
            availableInstitutions: availableInstitutions,
            availableDepartments: availableDepartments,
          ),

          // Tab Bar Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: _filterStatuses.map((filter) {
                final list = filter == null
                    ? filteredAssignments
                    : filteredAssignments.where((a) => a.status == filter).toList();

                if (list.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: Theme.of(context).disabledColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isBangla
                                ? (_hasActiveFilters
                                    ? 'নির্বাচিত সেমিস্টার বা ফিল্টারে কোনো অ্যাসাইনমেন্ট পাওয়া যায়নি।'
                                    : 'এই ক্যাটাগরিতে কোনো অ্যাসাইনমেন্ট জমা পড়েনি।')
                                : (_hasActiveFilters
                                    ? 'No assignments match the selected semester/institution filter.'
                                    : 'No assignments submitted in this category.'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ),
                          if (_hasActiveFilters) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _clearFilters,
                              icon: const Icon(Icons.clear_all),
                              label: Text(isBangla ? 'ফিল্টার রিসেট করুন' : 'Clear Filters'),
                            ),
                          ],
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
                          border: Border.all(
                            color: item.status == AssignmentStatus.submitted
                                ? AppColors.primaryLight.withOpacity(0.5)
                                : Theme.of(context).dividerColor,
                            width: item.status == AssignmentStatus.submitted ? 1.5 : 0.8,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row: Status Badge + Semester Badge + Grade
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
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

                            // Title
                            Text(
                              item.title,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),

                            // Academic Context: Institution & Department
                            Text(
                              '${item.institution} • ${item.department}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Student and Submission Info
                            Row(
                              children: [
                                const Icon(Icons.person_outline, size: 16, color: AppColors.primaryLight),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${accountProvider.resolveStudentDisplayName(item.studentId, candidateName: item.studentName)} (${item.studentId})',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  item.submittedAt != null
                                      ? '${item.submittedAt!.day}/${item.submittedAt!.month}/${item.submittedAt!.year}'
                                      : '',
                                  style: TextStyle(
                                    fontSize: 11,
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

  Widget _buildFilterToolbar(
    BuildContext context, {
    required List<int> availableSemesters,
    required List<String> availableInstitutions,
    required List<String> availableDepartments,
  }) {
    final isBangla = context.isBangla;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(bottom: BorderSide(color: theme.dividerColor, width: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isBangla ? 'সেমিস্টার ও প্রতিষ্ঠান ফিল্টার:' : 'Semester & Academic Filters:',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_hasActiveFilters) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: _clearFilters,
                  child: Text(
                    isBangla ? 'ফিল্টার মুছুন' : 'Reset All',
                    style: const TextStyle(fontSize: 11, color: Colors.redAccent, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),

          // Filters Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // 1. Semester Dropdown (Requirement 7)
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: _selectedSemester != null
                        ? AppColors.primaryLight.withOpacity(0.15)
                        : theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _selectedSemester != null ? AppColors.primaryLight : theme.dividerColor,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int?>(
                      value: _selectedSemester,
                      hint: Text(
                        isBangla ? 'সেমিস্টার (সব)' : 'Semester (All)',
                        style: const TextStyle(fontSize: 12),
                      ),
                      icon: const Icon(Icons.arrow_drop_down, size: 18),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(isBangla ? 'সব সেমিস্টার' : 'All Semesters', style: const TextStyle(fontSize: 12)),
                        ),
                        ...availableSemesters.map((s) => DropdownMenuItem<int?>(
                              value: s,
                              child: Text(isBangla ? '$sম সেমিস্টার' : 'Semester $s', style: const TextStyle(fontSize: 12)),
                            )),
                      ],
                      onChanged: (val) => setState(() => _selectedSemester = val),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 2. Institution Dropdown
                if (availableInstitutions.isNotEmpty) ...[
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: _selectedInstitution != null
                          ? AppColors.accentCyan.withOpacity(0.15)
                          : theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _selectedInstitution != null ? AppColors.accentCyan : theme.dividerColor,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        value: _selectedInstitution,
                        hint: Text(
                          isBangla ? 'বিশ্ববিদ্যালয় (সব)' : 'University (All)',
                          style: const TextStyle(fontSize: 12),
                        ),
                        icon: const Icon(Icons.arrow_drop_down, size: 18),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(isBangla ? 'সব বিশ্ববিদ্যালয়' : 'All Universities', style: const TextStyle(fontSize: 12)),
                          ),
                          ...availableInstitutions.map((inst) => DropdownMenuItem<String?>(
                                value: inst,
                                child: Text(inst, style: const TextStyle(fontSize: 12)),
                              )),
                        ],
                        onChanged: (val) => setState(() => _selectedInstitution = val),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],

                // 3. Department Dropdown
                if (availableDepartments.isNotEmpty) ...[
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: _selectedDepartment != null
                          ? AppColors.accentAmber.withOpacity(0.15)
                          : theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _selectedDepartment != null ? AppColors.accentAmber : theme.dividerColor,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String?>(
                        value: _selectedDepartment,
                        hint: Text(
                          isBangla ? 'বিভাগ (সব)' : 'Department (All)',
                          style: const TextStyle(fontSize: 12),
                        ),
                        icon: const Icon(Icons.arrow_drop_down, size: 18),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(isBangla ? 'সব বিভাগ' : 'All Departments', style: const TextStyle(fontSize: 12)),
                          ),
                          ...availableDepartments.map((dept) => DropdownMenuItem<String?>(
                                value: dept,
                                child: Text(dept, style: const TextStyle(fontSize: 12)),
                              )),
                        ],
                        onChanged: (val) => setState(() => _selectedDepartment = val),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
