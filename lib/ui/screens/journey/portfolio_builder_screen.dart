import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/url_helper.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/projects_data.dart';
import '../../../providers/user_profile_provider.dart';
import '../../widgets/section_header.dart';

class PortfolioBuilderScreen extends StatefulWidget {
  const PortfolioBuilderScreen({super.key});

  @override
  State<PortfolioBuilderScreen> createState() => _PortfolioBuilderScreenState();
}

class _PortfolioBuilderScreenState extends State<PortfolioBuilderScreen> {
  void _showAddProjectDialog(BuildContext context) {
    String title = '';
    String track = 'Software Engineering';
    String repoUrl = '';
    String liveUrl = '';
    String notes = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Log Completed Project to Portfolio',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 14),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Project Title',
                    hintText: 'e.g. Hospital Patient Triage FHIR Portal',
                  ),
                  onChanged: (val) => title = val,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'GitHub Repository URL',
                    hintText: 'https://github.com/username/project',
                    prefixIcon: Icon(Icons.code),
                  ),
                  onChanged: (val) => repoUrl = val,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Live Demo URL (optional)',
                    hintText: 'https://myproject.vercel.app',
                    prefixIcon: Icon(Icons.link),
                  ),
                  onChanged: (val) => liveUrl = val,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Implementation Notes & Technologies',
                    hintText: 'Implemented with FastAPI, Docker, and PostgreSQL...',
                  ),
                  maxLines: 2,
                  onChanged: (val) => notes = val,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (title.trim().isNotEmpty) {
                        final record = UserProjectRecord(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          projectTitle: title.trim(),
                          track: track,
                          repoUrl: repoUrl.trim(),
                          liveDemoUrl: liveUrl.trim(),
                          notes: notes.trim(),
                          completionDate: DateTime.now(),
                        );
                        Provider.of<UserProfileProvider>(context, listen: false).addProject(record);
                        Navigator.of(ctx).pop();
                      }
                    },
                    child: const Text('Save to My Portfolio'),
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
    final theme = Theme.of(context);
    final userProfile = Provider.of<UserProfileProvider>(context).profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project & Portfolio Builder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Log Project',
            onPressed: () => _showAddProjectDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Logged Projects Section
            SectionHeader(
              title: 'My Documented Portfolio (${userProfile.loggedProjects.length})',
              subtitle: 'Showcase your real-world code and live demonstrations',
              actionText: '+ Log Project',
              onActionTap: () => _showAddProjectDialog(context),
            ),
            const SizedBox(height: 8),

            if (userProfile.loggedProjects.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Icons.folder_open_outlined, size: 40, color: AppColors.darkTextSecondary),
                        const SizedBox(height: 8),
                        const Text(
                          'No completed projects logged yet.',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pick a curated project idea below and start building!',
                          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...userProfile.loggedProjects.map((rec) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle, color: AppColors.accentEmerald),
                    title: Text(rec.projectTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (rec.notes.isNotEmpty) Text(rec.notes, style: const TextStyle(fontSize: 11)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (rec.repoUrl.isNotEmpty) ...[
                              InkWell(
                                onTap: () => UrlHelper.launchURL(context, rec.repoUrl),
                                child: const Text(
                                  'GitHub Repo',
                                  style: TextStyle(color: AppColors.primaryLight, fontSize: 11, decoration: TextDecoration.underline),
                                ),
                              ),
                              const SizedBox(width: 12),
                            ],
                            if (rec.liveDemoUrl.isNotEmpty)
                              InkWell(
                                onTap: () => UrlHelper.launchURL(context, rec.liveDemoUrl),
                                child: const Text(
                                  'Live Demo',
                                  style: TextStyle(color: AppColors.accentCyan, fontSize: 11, decoration: TextDecoration.underline),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),

            const SizedBox(height: 24),

            // Curated Project Bank
            SectionHeader(
              title: 'Curated Project Ideas Bank',
              subtitle: 'Tiered projects designed for high-impact tech portfolios',
            ),
            const SizedBox(height: 8),

            ...ProjectsData.projects.map((proj) {
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                proj.track,
                                style: const TextStyle(color: AppColors.primaryLight, fontSize: 10, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accentAmber.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              proj.level,
                              style: const TextStyle(color: AppColors.accentAmber, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        proj.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        proj.overview,
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Industry Focus: ${proj.industryContext}',
                        style: const TextStyle(fontSize: 11, color: AppColors.accentCyan, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      const Text('Milestones:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      ...proj.implementationMilestones.map((m) => Text('• $m', style: const TextStyle(fontSize: 11, height: 1.3))),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accentIndigo.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Portfolio Tip: ${proj.portfolioPresentationGuidance}',
                          style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.accentIndigo),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
