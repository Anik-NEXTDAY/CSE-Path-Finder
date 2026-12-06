import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/job_role.dart';
import '../../../providers/app_state_provider.dart';
import '../../widgets/market_pros_cons_section.dart';
import '../../widgets/section_header.dart';

class JobRoleDetailScreen extends StatelessWidget {
  final JobRole role;

  const JobRoleDetailScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = Provider.of<AppStateProvider>(context);
    final isBookmarked = appState.bookmarkedRoles.contains(role.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(role.title),
        actions: [
          IconButton(
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
              color: isBookmarked ? AppColors.accentAmber : null,
            ),
            tooltip: isBookmarked ? 'Remove Bookmark' : 'Bookmark Role',
            onPressed: () => appState.toggleBookmarkRole(role.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Hero Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.darkCard,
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
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            role.category,
                            style: const TextStyle(
                              color: AppColors.primaryLight,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accentCyan.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          role.experienceLevel,
                          style: const TextStyle(
                            color: AppColors.accentCyan,
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    role.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    role.overview,
                    style: const TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Daily Responsibilities
            const SectionHeader(title: 'Actual Daily Responsibilities'),
            ...role.dailyResponsibilities.map((resp) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.arrow_right, size: 18, color: AppColors.primaryLight),
                    Expanded(child: Text(resp, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13))),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Real-world problems solved
            const SectionHeader(title: 'Real-World Problems Solved'),
            ...role.realWorldProblemsSolved.map((prob) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 16, color: AppColors.accentEmerald),
                    const SizedBox(width: 8),
                    Expanded(child: Text(prob, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13))),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Technical & Non-Technical Skills
            const SectionHeader(title: 'Required Skills Matrix'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Technical Skills:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: role.technicalSkills.map((s) => Chip(label: Text(s, style: const TextStyle(fontSize: 11)))).toList(),
                    ),
                    const Divider(height: 20),
                    const Text('Non-Technical & Cognitive Skills:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: role.nonTechnicalSkills.map((s) => Chip(label: Text(s, style: const TextStyle(fontSize: 11)))).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Programming & Tools
            const SectionHeader(title: 'Programming & Platforms'),
            Text(
              'Programming: ${role.programmingRequirements}',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: role.commonToolsAndPlatforms.map((tool) {
                return Chip(
                  avatar: const Icon(Icons.build_outlined, size: 13),
                  label: Text(tool, style: const TextStyle(fontSize: 11)),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Certifications
            if (role.recommendedCertifications.isNotEmpty) ...[
              const SectionHeader(title: 'Recognized Certifications'),
              ...role.recommendedCertifications.map((cert) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(Icons.verified_outlined, size: 16, color: AppColors.accentAmber),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(cert, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13)),
                      ),
                    ],
                  ),
                );
              }).toList(),
              const SizedBox(height: 20),
            ],

            // Portfolio & Entry-Level Prep
            const SectionHeader(title: 'Portfolio & Internship Preparation'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Beginner Project Ideas:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    ...role.beginnerProjects.map((p) => Text('• $p', style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
                    const SizedBox(height: 12),
                    const Text('Portfolio Expectation:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(role.portfolioRequirements, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                    const SizedBox(height: 12),
                    const Text('Internship & Screening Prep:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(role.internshipAndEntryPrep, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Job Market Nuance: Bangladesh vs Global vs Remote
            const SectionHeader(title: 'Market Intelligence & Sectors'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🇧🇩 Bangladesh Market:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.accentEmerald)),
                  const SizedBox(height: 4),
                  Text(role.bangladeshOpportunities, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  const Divider(height: 20),
                  const Text('🌍 Global Market & Visas:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.accentCyan)),
                  const SizedBox(height: 4),
                  Text(role.internationalOpportunities, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  const Divider(height: 20),
                  const Text('💻 Remote Work & Freelance:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.accentIndigo)),
                  const SizedBox(height: 4),
                  Text(role.remoteAndFreelancing, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  const Divider(height: 20),
                  const Text('📈 Career Growth Progression:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.accentAmber)),
                  const SizedBox(height: 4),
                  Text(role.careerGrowth, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                ],
              ),
            ),

            if (role.pros.isNotEmpty ||
                role.cons.isNotEmpty ||
                role.marketLinks.isNotEmpty) ...[
              const SizedBox(height: 20),
              const SectionHeader(
                title: 'Pros, Cons & Live Market View',
                subtitle: 'Balanced trade-offs and verified external links to inspect the real job market',
              ),
              MarketProsConsSection(
                pros: role.pros,
                cons: role.cons,
                marketLinks: role.marketLinks,
              ),
            ],

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
