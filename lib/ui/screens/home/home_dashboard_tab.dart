import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../providers/app_state_provider.dart';
import '../../../providers/user_profile_provider.dart';
import '../../../providers/roadmap_provider.dart';
import '../../../providers/account_provider.dart';
import '../../../providers/assignment_provider.dart';
import '../../../data/repositories/cs_universe_data.dart';
import '../../../data/repositories/industries_data.dart';
import '../../../data/repositories/bd_gov_data.dart';
import '../../../data/repositories/scholarships_data.dart';
import '../discover/career_stories_screen.dart';
import '../explore/field_detail_screen.dart';
import '../explore/industry_detail_screen.dart';
import '../global_bd/gov_facility_detail_screen.dart';
import '../global_bd/scholarship_detail_screen.dart';
import '../assignments/student_assignments_screen.dart';
import '../teachers/student_teachers_screen.dart';
import '../profile/profile_settings_screen.dart';
import '../notifications_screen.dart';
import '../admin/admin_verification_screen.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/language_switcher_button.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';

class HomeDashboardTab extends StatelessWidget {
  const HomeDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userProfile = Provider.of<UserProfileProvider>(context).profile;
    final accountProvider = Provider.of<AccountProvider>(context);
    final assignmentProvider = Provider.of<AssignmentProvider>(context);
    final userAccount = accountProvider.activeAccount;
    final appState = Provider.of<AppStateProvider>(context);
    final roadmapProvider = Provider.of<RoadmapProvider>(context);

    final connectedTeachers = accountProvider.getConnectedTeachersForStudent(userAccount.studentId);
    final studentAssignments = assignmentProvider.getAssignmentsForStudent(userAccount.studentId);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Row(
          children: [
            const AppLogo(size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${userAccount.academicLevel} • Sem ${userAccount.semester}',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          const LanguageSwitcherButton(),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, size: 20),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
                tooltip: context.tr('notifications'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                  );
                },
              ),
              if (accountProvider.unreadNotificationCount > 0)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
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
            icon: Icon(
              appState.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 19,
            ),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
            tooltip: 'Toggle Theme',
            onPressed: () => appState.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, size: 20),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
            tooltip: 'Profile & Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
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
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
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
                      const Icon(Icons.admin_panel_settings, color: AppColors.accentAmber, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.isBangla
                                  ? 'অ্যাডমিন প্যানেল / ইউজার ব্যবস্থাপনা'
                                  : 'Admin Panel / Manage Users',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                            ),
                            Text(
                              context.isBangla
                                  ? 'শিক্ষক অনুমোদন ও অ্যাডমিন রোল দিন'
                                  : 'Verify teachers & promote to admin',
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
            // Welcome Greeting Card
            Container(
              padding: const EdgeInsets.all(18),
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
                border: Border.all(color: AppColors.primaryLight.withOpacity(0.3), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Welcome back, ${AccountProvider.safeDisplayName(userAccount.name, email: userAccount.email, fallback: AccountProvider.safeDisplayName(userProfile.name, email: userProfile.email, fallback: 'Student'))}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            userAccount.id.isNotEmpty
                                ? userAccount.targetCareerRole
                                : userProfile.targetCareerRole,
                            style: const TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '"Discover your direction. Explore your opportunities. Build your future."',
                    style: TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => appState.setTabIndex(2), // Discover tab
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                          icon: const Icon(Icons.psychology_outlined, size: 16),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Take Career Quiz', maxLines: 1),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => appState.setTabIndex(4), // Journey tab
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          ),
                          icon: const Icon(Icons.route_outlined, size: 16),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('My Roadmap', maxLines: 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Newcomer Tech Stories & Excitement Quiz Quick Launch Card
            Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CareerStoriesScreen(),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.auto_stories_outlined,
                          color: AppColors.accentAmber,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.isBangla
                                  ? 'নতুনদের গাইড: বাস্তব টেক গল্প ও আগ্রহ কুইজ'
                                  : 'Newcomer Spark: Tech Stories & Quiz',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.isBangla
                                  ? 'রোমাঞ্চকর গল্প, কৌতূহল প্রশ্ন ও কুইজ দিয়ে জানুন কোন পথ আপনার'
                                  : 'Read inspiring & eye-opening stories, spark curiosity & discover what excites you',
                              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right, color: AppColors.accentAmber),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Metrics row
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Target Career',
                    value: userProfile.targetCareerRole.split(' ').first,
                    icon: Icons.track_changes_outlined,
                    color: AppColors.primaryLight,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'Roadmap Done',
                    value: '${(roadmapProvider.calculateProgressPercentage() * 100).toInt()}%',
                    icon: Icons.check_circle_outline,
                    color: AppColors.accentEmerald,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCard(
                    label: 'Weekly Study',
                    value: '${userProfile.weeklyStudyHours}h/wk',
                    icon: Icons.schedule_outlined,
                    color: AppColors.accentCyan,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Mentorship & Assignment Quick Cards
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const StudentAssignmentsScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.assignment_turned_in_outlined, color: AppColors.primaryLight, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('nav_assignments'),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                Text(
                                  '${studentAssignments.length} Submissions',
                                  style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const StudentTeachersScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.accentCyan.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.accentCyan.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.school_outlined, color: AppColors.accentCyan, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('nav_teachers'),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                Text(
                                  '${connectedTeachers.length} Mentors',
                                  style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Daily Insight Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accentIndigo.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentIndigo.withOpacity(0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, color: AppColors.accentIndigo, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pathfinder Fact of the Day',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppColors.accentIndigo,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Computer science is not limited to software startups! Pharmaceutical giants rely on Bioinformatics specialists to discover drugs, and commercial banks operate 24/7 SOCs to defend against cyber espionage.',
                          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 1: Explore Major CS Disciplines
            SectionHeader(
              title: 'Explore CS Universe',
              subtitle: 'Specializations beyond basic programming',
              actionText: 'View All',
              onActionTap: () => appState.setTabIndex(1),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: CSUniverseData.fields.length,
                itemBuilder: (context, index) {
                  final field = CSUniverseData.fields[index];
                  return Container(
                    width: 260,
                    margin: const EdgeInsets.only(right: 12),
                    child: Card(
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => FieldDetailScreen(field: field),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryLight.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.code_outlined, color: AppColors.primaryLight, size: 20),
                                  ),
                                  Text(
                                    '${field.subFields.length} Subfields',
                                    style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                field.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                field.shortSummary,
                                style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Row(
                                children: [
                                  Text(
                                    'Explore Field',
                                    style: TextStyle(
                                      color: theme.primaryColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(Icons.arrow_forward, size: 13, color: theme.primaryColor),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // Section 2: Cross-Industry Opportunities Spotlight
            SectionHeader(
              title: 'Cross-Industry Opportunities',
              subtitle: 'Where tech makes an impact in non-tech sectors',
              actionText: 'View All (18)',
              onActionTap: () => appState.setTabIndex(1),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 150,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: IndustriesData.industries.length,
                itemBuilder: (context, index) {
                  final industry = IndustriesData.industries[index];
                  return Container(
                    width: 220,
                    margin: const EdgeInsets.only(right: 12),
                    child: Card(
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => IndustryDetailScreen(industry: industry),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.business_outlined, size: 18, color: AppColors.accentCyan),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      industry.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                industry.tagline,
                                style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${industry.existingRoles.length} Tech Roles',
                                style: const TextStyle(fontSize: 11, color: AppColors.accentCyan, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // Section 3: Verified Opportunities (Scholarships & BD Gov)
            SectionHeader(
              title: 'Global & Bangladesh Highlights',
              subtitle: 'Verified scholarships and government initiatives',
              actionText: 'Explore More',
              onActionTap: () => appState.setTabIndex(3),
            ),
            const SizedBox(height: 8),

            // Card 1: Erasmus Mundus
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accentAmber.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.school, color: AppColors.accentAmber, size: 22),
                ),
                title: Text(
                  ScholarshipsData.scholarships[0].name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  '${ScholarshipsData.scholarships[0].fundingCountry} • Fully Funded (€1,400/mo)',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ScholarshipDetailScreen(
                        scholarship: ScholarshipsData.scholarships[0],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Card 2: EDGE Project
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accentEmerald.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.account_balance, color: AppColors.accentEmerald, size: 22),
                ),
                title: Text(
                  BangladeshGovData.facilities[0].programName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                subtitle: Text(
                  '${BangladeshGovData.facilities[0].governmentOrganization} • Free Training',
                  style: const TextStyle(fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GovFacilityDetailScreen(
                        facility: BangladeshGovData.facilities[0],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
