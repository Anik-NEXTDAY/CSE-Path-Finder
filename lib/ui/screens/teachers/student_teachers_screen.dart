import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';
import 'package:cse_pathfinder/providers/account_provider.dart';
import 'package:cse_pathfinder/ui/widgets/user_avatar.dart';
import 'package:cse_pathfinder/ui/widgets/user_profile_viewer_sheet.dart';
import 'package:cse_pathfinder/ui/widgets/user_role_badge.dart';
import 'package:cse_pathfinder/ui/widgets/verified_faculty_badge.dart';
import 'package:cse_pathfinder/ui/screens/assignments/create_assignment_screen.dart';

class StudentTeachersScreen extends StatefulWidget {
  const StudentTeachersScreen({super.key});

  @override
  State<StudentTeachersScreen> createState() => _StudentTeachersScreenState();
}

class _StudentTeachersScreenState extends State<StudentTeachersScreen> {
  final TextEditingController _idSearchController = TextEditingController();
  final TextEditingController _introNoteController = TextEditingController();
  UserAccount? _searchedTeacher;
  bool _hasSearched = false;

  @override
  void dispose() {
    _idSearchController.dispose();
    _introNoteController.dispose();
    super.dispose();
  }

  void _searchTeacher() async {
    final query = _idSearchController.text.trim();
    if (query.isEmpty) return;

    final accountProvider = Provider.of<AccountProvider>(context, listen: false);
    final teacher = await accountProvider.findTeacherByIdAsync(query);

    if (mounted) {
      setState(() {
        _searchedTeacher = teacher;
        _hasSearched = true;
      });
    }
  }

  void _sendRequest() async {
    if (_searchedTeacher == null) return;
    final accountProvider = Provider.of<AccountProvider>(context, listen: false);

    final success = await accountProvider.sendConnectionRequest(
      teacherId: _searchedTeacher!.teacherId,
      introNote: _introNoteController.text.trim(),
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.isBangla
                ? 'শিক্ষকের কাছে কানেকশন রিকোয়েস্ট পাঠানো হয়েছে।'
                : 'Connection request sent to teacher successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _searchedTeacher = null;
          _hasSearched = false;
          _idSearchController.clear();
          _introNoteController.clear();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountProvider = Provider.of<AccountProvider>(context);
    final studentId = accountProvider.activeAccount.studentId;
    final connectedTeachers = accountProvider.getConnectedTeachersForStudent(studentId);
    final pendingRequests = accountProvider.getPendingRequestsForStudent(studentId);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('nav_teachers')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connect Teacher Banner / Input
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person_search_outlined, color: AppColors.primaryLight, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('connect_teacher_title'),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            Text(
                              context.tr('connect_teacher_subtitle'),
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Search Row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _idSearchController,
                          decoration: InputDecoration(
                            hintText: context.tr('enter_teacher_id'),
                            isDense: true,
                            prefixIcon: const Icon(Icons.badge_outlined, size: 18),
                          ),
                          onSubmitted: (_) => _searchTeacher(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _searchTeacher,
                        child: Text(context.tr('btn_search')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Search Result Card
                  if (_hasSearched) ...[
                    const SizedBox(height: 16),
                    if (_searchedTeacher == null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.error.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: AppColors.error),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                context.isBangla
                                    ? 'এই টিচার আইডি দিয়ে কোনো শিক্ষক প্রোফাইল পাওয়া যায়নি।'
                                    : 'No teacher found with this Teacher ID. Please verify the ID.',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.accentCyan.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.accentCyan.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => showUserProfileSheet(
                                context,
                                account: _searchedTeacher!,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AccountProvider.safeDisplayName(
                                            _searchedTeacher!.name,
                                            email: _searchedTeacher!.email,
                                            officialEmail: _searchedTeacher!.officialEmail,
                                            fallback: _searchedTeacher!.name.trim().isNotEmpty
                                                ? _searchedTeacher!.name.trim()
                                                : 'Unnamed Teacher',
                                          ),
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 3),
                                        UserRoleBadge(
                                          role: UserRole.teacher,
                                          authorizedRoles: _searchedTeacher!.canAccessAdmin
                                              ? const [UserRole.teacher, UserRole.admin]
                                              : null,
                                          fontSize: 9,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${_searchedTeacher!.designation} • ${_searchedTeacher!.institution}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(context).textTheme.bodySmall?.color,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (_searchedTeacher!.isVerifiedTeacher)
                                    VerifiedFacultyBadge(institution: _searchedTeacher!.institution)
                                  else
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        context.tr('verif_not_verified'),
                                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                                      ),
                                    ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _searchedTeacher!.bio,
                              style: const TextStyle(fontSize: 12, height: 1.4),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              children: _searchedTeacher!.expertise.map((exp) {
                                return Chip(
                                  label: Text(exp, style: const TextStyle(fontSize: 10)),
                                  visualDensity: VisualDensity.compact,
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _introNoteController,
                              maxLines: 2,
                              decoration: InputDecoration(
                                hintText: context.tr('connection_note_hint'),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.person_add),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(context.tr('send_connection_request'), maxLines: 1),
                                ),
                                onPressed: _sendRequest,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Pending Requests Section
            if (pendingRequests.isNotEmpty) ...[
              Text(
                context.tr('connection_pending_approval'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...pendingRequests.map((req) {
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => showUserProfileSheet(
                    context,
                    roleId: req.teacherId,
                    fallbackName: accountProvider.resolveTeacherDisplayName(
                      req.teacherId,
                      candidateName: req.teacherName,
                    ),
                    fallbackDesignation: req.teacherDesignation,
                    fallbackInstitution: req.teacherInstitution,
                    fallbackRole: UserRole.teacher,
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentAmber.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accentAmber.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        UserAvatar(
                          avatarUrl: req.teacherAvatarUrl,
                          roleId: req.teacherId,
                          displayName: accountProvider.resolveTeacherDisplayName(
                            req.teacherId,
                            candidateName: req.teacherName,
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
                                accountProvider.resolveTeacherDisplayName(
                                  req.teacherId,
                                  candidateName: req.teacherName,
                                ),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                '${req.teacherDesignation} (${req.teacherInstitution})',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Theme.of(context).textTheme.bodySmall?.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accentAmber.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            context.tr('btn_pending'),
                            style: const TextStyle(fontSize: 10, color: AppColors.accentAmber, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              const SizedBox(height: 16),
            ],

            // Connected Teachers Section
            Text(
              context.tr('connected_teachers'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (connectedTeachers.isEmpty)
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
                      Icon(Icons.people_outline, size: 48, color: Theme.of(context).disabledColor),
                      const SizedBox(height: 10),
                      Text(
                        context.tr('no_connected_teachers_yet'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...connectedTeachers.map((c) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => showUserProfileSheet(
                          context,
                          roleId: c.teacherId,
                          fallbackName: accountProvider.resolveTeacherDisplayName(
                            c.teacherId,
                            candidateName: c.teacherName,
                          ),
                          fallbackDesignation: c.teacherDesignation,
                          fallbackInstitution: c.teacherInstitution,
                          fallbackRole: UserRole.teacher,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            UserAvatar(
                              avatarUrl: c.teacherAvatarUrl,
                              roleId: c.teacherId,
                              displayName: accountProvider.resolveTeacherDisplayName(
                                c.teacherId,
                                candidateName: c.teacherName,
                              ),
                              radius: 20,
                              accentColor: AppColors.accentCyan,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    accountProvider.resolveTeacherDisplayName(
                                      c.teacherId,
                                      candidateName: c.teacherName,
                                    ),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  const UserRoleBadge(role: UserRole.teacher, fontSize: 9),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${c.teacherDesignation} • ${c.teacherInstitution}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context).textTheme.bodySmall?.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: VerifiedFacultyBadge(institution: c.teacherInstitution),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Teacher ID: ${c.teacherId}',
                              style: const TextStyle(fontSize: 11, color: AppColors.primaryLight, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.send_outlined, size: 14),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  context.isBangla ? 'অ্যাসাইনমেন্ট পাঠান' : 'Submit Assignment',
                                  maxLines: 1,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const CreateAssignmentScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }
}
