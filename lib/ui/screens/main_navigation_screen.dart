import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/models/user_account.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/account_provider.dart';
import '../widgets/app_logo.dart';
import '../widgets/language_switcher_button.dart';
import '../widgets/user_avatar.dart';
import '../widgets/user_profile_viewer_sheet.dart';
import '../widgets/verified_faculty_badge.dart';
import 'splash_onboarding_screen.dart';
import 'home/home_dashboard_tab.dart';
import 'explore/explore_tab.dart';
import 'discover/discover_tab.dart';
import 'global_bd/global_bd_tab.dart';
import 'journey/journey_tab.dart';
import 'assignments/student_assignments_screen.dart';
import 'teachers/student_teachers_screen.dart';
import 'profile/profile_settings_screen.dart';
import 'notifications_screen.dart';
import 'teacher/teacher_dashboard_tab.dart';
import 'teacher/teacher_assignments_tab.dart';
import 'teacher/teacher_connections_tab.dart';
import 'teacher/teacher_history_tab.dart';
import 'teacher/teacher_verification_tab.dart';
import 'admin/admin_verification_screen.dart';
import 'documents/documents_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // Student Tabs
  static const List<Widget> _studentTabs = [
    HomeDashboardTab(),
    ExploreTab(),
    DiscoverTab(),
    StudentAssignmentsScreen(),
    JourneyTab(),
  ];

  // Teacher Tabs
  static const List<Widget> _teacherTabs = [
    TeacherDashboardTab(),
    TeacherAssignmentsTab(),
    TeacherConnectionsTab(),
    TeacherHistoryTab(),
    TeacherVerificationTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);
    final accountProvider = Provider.of<AccountProvider>(context);
    final currentUser = accountProvider.currentUser;

    final isTeacher = accountProvider.isTeacher || accountProvider.isAdmin;
    final tabs = isTeacher ? _teacherTabs : _studentTabs;
    final currentIndex = appState.currentTabIndex >= tabs.length ? 0 : appState.currentTabIndex;

    return Scaffold(
      drawer: _buildAppDrawer(context, currentUser, isTeacher, accountProvider.isAdmin),
      body: IndexedStack(
        index: currentIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).dividerColor,
              width: 0.8,
            ),
          ),
        ),
        child: isTeacher
            ? BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: (index) => appState.setTabIndex(index),
                type: BottomNavigationBarType.fixed,
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.dashboard_outlined),
                    activeIcon: const Icon(Icons.dashboard),
                    label: context.tr('nav_teacher_dashboard'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.assignment_outlined),
                    activeIcon: const Icon(Icons.assignment),
                    label: context.tr('nav_incoming_assignments'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.people_outline),
                    activeIcon: const Icon(Icons.people),
                    label: context.tr('nav_student_connections'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.history_outlined),
                    activeIcon: const Icon(Icons.history),
                    label: context.tr('nav_assignment_history'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.verified_outlined),
                    activeIcon: const Icon(Icons.verified),
                    label: context.tr('nav_verification_status'),
                  ),
                ],
              )
            : BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: (index) => appState.setTabIndex(index),
                type: BottomNavigationBarType.fixed,
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.home_outlined),
                    activeIcon: const Icon(Icons.home),
                    label: context.tr('nav_home'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.explore_outlined),
                    activeIcon: const Icon(Icons.explore),
                    label: context.tr('nav_explore'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.psychology_outlined),
                    activeIcon: const Icon(Icons.psychology),
                    label: context.tr('nav_discover'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.assignment_turned_in_outlined),
                    activeIcon: const Icon(Icons.assignment_turned_in),
                    label: context.tr('nav_assignments'),
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.route_outlined),
                    activeIcon: const Icon(Icons.route),
                    label: context.tr('nav_journey'),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildAppDrawer(
    BuildContext context,
    UserAccount? currentUser,
    bool isTeacher,
    bool isAdmin,
  ) {
    final displayName = currentUser == null
        ? ''
        : AccountProvider.safeDisplayName(
            currentUser.name,
            email: currentUser.email,
            officialEmail: currentUser.officialEmail,
            fallback: isAdmin
                ? 'Administrator'
                : (isTeacher ? 'Faculty Member' : 'Student'),
          );

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.darkSurface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: currentUser == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppLogo(size: 36),
                      const SizedBox(height: 8),
                      Text(
                        context.isBangla ? 'সাইন ইন করা নেই' : 'Not Signed In',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.login, size: 16),
                        label: Text(context.isBangla ? 'সাইন ইন করুন' : 'Sign In'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryLight,
                          foregroundColor: Colors.white,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const SplashOnboardingScreen(
                                initialPage: 3,
                                initialLoginMode: true,
                              ),
                            ),
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  )
                : InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      Navigator.of(context).pop();
                      showUserProfileSheet(context, account: currentUser);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        UserAvatar(
                          avatarUrl: currentUser.avatarUrl,
                          displayName: displayName,
                          radius: 20,
                          accentColor: isAdmin
                              ? AppColors.accentAmber
                              : (isTeacher ? AppColors.accentCyan : AppColors.primaryLight),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                displayName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!isAdmin && isTeacher && currentUser.isVerifiedTeacher) ...[
                              const SizedBox(width: 6),
                              VerifiedFacultyBadge(showLabel: false, institution: currentUser.institution),
                            ],
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right, size: 16, color: Colors.white54),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (isAdmin)
                          Container(
                            margin: const EdgeInsets.only(bottom: 2),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.accentAmber.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.accentAmber, width: 1.2),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.shield_outlined, size: 12, color: AppColors.accentAmber),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    currentUser.adminId.isNotEmpty
                                        ? 'Admin • ${currentUser.adminId}'
                                        : 'Administrator',
                                    style: const TextStyle(
                                      color: AppColors.accentAmber,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.4,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Text(
                            isTeacher
                                ? (currentUser.teacherId.isNotEmpty ? currentUser.teacherId : 'Teacher')
                                : (currentUser.studentId.isNotEmpty ? currentUser.studentId : 'Student'),
                            style: const TextStyle(color: AppColors.accentCyan, fontSize: 11, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
          ),
          if (isAdmin) ...[
            ListTile(
              leading: const Icon(Icons.admin_panel_settings, color: AppColors.accentAmber),
              title: Text(
                context.isBangla ? 'অ্যাডমিন প্যানেল / ইউজার ব্যবস্থাপনা' : 'Admin Panel / Manage Users',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accentAmber),
              ),
              subtitle: Text(
                context.isBangla ? 'শিক্ষক যাচাইকরণ ও অ্যাডমিন পদোন্নতি' : 'Verify teachers & promote to admin',
                style: const TextStyle(fontSize: 12),
              ),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminVerificationScreen()),
                );
              },
            ),
            const Divider(),
          ],
          if (!isTeacher) ...[
            ListTile(
              leading: const Icon(Icons.school_outlined, color: AppColors.primaryLight),
              title: Text(context.tr('nav_teachers')),
              subtitle: Text(context.isBangla ? 'টিচার আইডি দিয়ে যুক্ত হন' : 'Connect via Teacher ID'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const StudentTeachersScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.public_outlined, color: AppColors.accentCyan),
              title: Text(context.tr('nav_global_bd')),
              subtitle: Text(context.isBangla ? 'আন্তর্জাতিক স্কলারশিপ ও সরকারি সুবিধা' : 'Global Scholarships & BD Gov'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: Text(context.tr('nav_global_bd'))),
                      body: const GlobalBdTab(),
                    ),
                  ),
                );
              },
            ),
          ],
          ListTile(
            leading: const Icon(Icons.folder_shared_outlined, color: AppColors.accentCyan),
            title: Text(context.isBangla ? 'ডকুমেন্টস ও ফাইল এক্সচেঞ্জ' : 'Academic Documents & Files'),
            subtitle: Text(context.isBangla ? 'স্টাডি মেটেরিয়ালস ও সাবমিশন ফাইল' : 'Study materials, submissions & feedback'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DocumentsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined, color: AppColors.accentAmber),
            title: Text(context.tr('notifications')),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: AppColors.primaryLight),
            title: Text(context.tr('nav_profile_settings')),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileSettingsScreen()),
              );
            },
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    context.tr('language'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                const LanguageSwitcherButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
