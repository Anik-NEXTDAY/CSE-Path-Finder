import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../data/repositories/job_roles_data.dart';
import '../../../data/repositories/scholarships_data.dart';
import '../../../data/repositories/bd_gov_data.dart';
import '../../../providers/user_profile_provider.dart';
import '../../../providers/roadmap_provider.dart';
import '../../../providers/app_state_provider.dart';
import '../../../providers/account_provider.dart';
import '../explore/job_role_detail_screen.dart';
import '../global_bd/scholarship_detail_screen.dart';
import '../global_bd/gov_facility_detail_screen.dart';
import '../profile/profile_settings_screen.dart';
import '../../widgets/language_switcher_button.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/user_role_badge.dart';
import 'personalized_roadmap_screen.dart';
import 'portfolio_builder_screen.dart';
import 'ai_mentor_screen.dart';
import '../../widgets/section_header.dart';

class JourneyTab extends StatelessWidget {
  const JourneyTab({super.key});

  void _showEditProfileDialog(BuildContext context) {
    final profileProvider = Provider.of<UserProfileProvider>(context, listen: false);
    final profile = profileProvider.profile;
    String name = profile.name;
    int semester = profile.semester;
    int hours = profile.weeklyStudyHours;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Update Academic Stage'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: name,
                decoration: const InputDecoration(labelText: 'Name'),
                onChanged: (val) => name = val,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: semester,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Current Semester'),
                items: List.generate(8, (i) => i + 1)
                    .map((s) => DropdownMenuItem(value: s, child: Text('Semester $s', overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (val) => semester = val ?? 1,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: hours,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Weekly Study Hours'),
                items: [10, 15, 18, 20, 25, 30]
                    .map((h) => DropdownMenuItem(value: h, child: Text('$h hours / week', overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (val) => hours = val ?? 15,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                profileProvider.updateProfile(name: name, semester: semester, weeklyStudyHours: hours);
                Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userProfile = Provider.of<UserProfileProvider>(context).profile;
    final roadmap = Provider.of<RoadmapProvider>(context);
    final appState = Provider.of<AppStateProvider>(context);
    final progress = roadmap.calculateProgressPercentage();

    final bookmarkedRoleObjects = JobRolesData.roles.where((r) => appState.bookmarkedRoles.contains(r.id)).toList();
    final bookmarkedScholarshipObjects = ScholarshipsData.scholarships.where((s) => appState.bookmarkedScholarships.contains(s.id)).toList();
    final bookmarkedGovObjects = BangladeshGovData.facilities.where((g) => appState.bookmarkedGovFacilities.contains(g.id)).toList();

    final accountProvider = Provider.of<AccountProvider>(context);
    final userAccount = accountProvider.activeAccount;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('nav_journey')),
        actions: [
          const LanguageSwitcherButton(),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Profile Stage',
            onPressed: () => _showEditProfileDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: context.tr('nav_profile_settings'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header Profile Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Row(
                children: [
                  UserAvatar(
                    avatarUrl: userAccount.avatarUrl,
                    displayName: AccountProvider.safeDisplayName(
                      userAccount.name,
                      email: userAccount.email,
                      officialEmail: userAccount.officialEmail,
                      fallback: 'Student',
                    ),
                    radius: 26,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AccountProvider.safeDisplayName(
                            userAccount.name,
                            email: userAccount.email,
                            officialEmail: userAccount.officialEmail,
                            fallback: userAccount.name.trim().isNotEmpty
                                ? userAccount.name.trim()
                                : 'Unnamed User',
                          ),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 3),
                        UserRoleBadge(
                          role: userAccount.activeRole,
                          authorizedRoles: userAccount.authorizedRoles,
                          fontSize: 9,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'ID: ${userAccount.studentId} • ${userAccount.academicLevel} (Sem ${userAccount.semester})',
                          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                        ),
                        Text(
                          'Target: ${userAccount.targetCareerRole}',
                          style: const TextStyle(color: AppColors.primaryLight, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 1. Active Roadmap Widget Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryDark,
                    AppColors.darkSurface,
                  ],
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Active Learning Roadmap',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${(progress * 100).toInt()}% Done',
                          style: const TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Track: ${roadmap.selectedTrack} (Semester 1 to 8)',
                    style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: theme.dividerColor,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const PersonalizedRoadmapScreen()),
                        );
                      },
                      icon: const Icon(Icons.route_outlined, size: 16),
                      label: const Text('Open Semester Roadmap'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Quick Hub Rows: AI Mentor & Portfolio Builder
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AIMentorScreen()),
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Icon(Icons.smart_toy_outlined, color: AppColors.primaryLight, size: 26),
                            SizedBox(height: 8),
                            Text('AI Pathfinder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            SizedBox(height: 2),
                            Text('Interactive Advisor', style: TextStyle(fontSize: 11, color: AppColors.darkTextSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Card(
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const PortfolioBuilderScreen()),
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.folder_special_outlined, color: AppColors.accentCyan, size: 26),
                            const SizedBox(height: 8),
                            const Text('Portfolio Builder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text('${userProfile.loggedProjects.length} Logged Projects', style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Saved Opportunities & Bookmarks Section
            SectionHeader(
              title: 'Saved Opportunities & Bookmarks',
              subtitle: 'Quick access to your shortlisted pathways',
            ),
            const SizedBox(height: 8),

            if (bookmarkedRoleObjects.isEmpty && bookmarkedScholarshipObjects.isEmpty && bookmarkedGovObjects.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: Text(
                      'No bookmarked opportunities yet.\nTap the bookmark icon on any job role, scholarship, or government facility to save it here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ),
                ),
              )
            else ...[
              // Bookmarked Roles
              ...bookmarkedRoleObjects.map((role) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.badge_outlined, color: AppColors.primaryLight),
                    title: Text(role.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('${role.category} • ${role.experienceLevel}', style: const TextStyle(fontSize: 11)),
                    trailing: const Icon(Icons.chevron_right, size: 18),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => JobRoleDetailScreen(role: role)),
                      );
                    },
                  ),
                );
              }),

              // Bookmarked Scholarships
              ...bookmarkedScholarshipObjects.map((sch) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.school_outlined, color: AppColors.accentAmber),
                    title: Text(sch.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('${sch.fundingCountry} • ${sch.fundingCoverage}', style: const TextStyle(fontSize: 11)),
                    trailing: const Icon(Icons.chevron_right, size: 18),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ScholarshipDetailScreen(scholarship: sch)),
                      );
                    },
                  ),
                );
              }),

              // Bookmarked Gov Facilities
              ...bookmarkedGovObjects.map((gov) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.account_balance_outlined, color: AppColors.accentEmerald),
                    title: Text(gov.programName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text(gov.governmentOrganization, style: const TextStyle(fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_right, size: 18),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => GovFacilityDetailScreen(facility: gov)),
                      );
                    },
                  ),
                );
              }),
            ],

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
