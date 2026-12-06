import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/url_helper.dart';
import '../../../data/models/scholarship.dart';
import '../../../providers/app_state_provider.dart';
import '../../widgets/section_header.dart';
import '../../widgets/verified_source_badge.dart';

class ScholarshipDetailScreen extends StatelessWidget {
  final Scholarship scholarship;

  const ScholarshipDetailScreen({super.key, required this.scholarship});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = Provider.of<AppStateProvider>(context);
    final isBookmarked = appState.bookmarkedScholarships.contains(scholarship.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(scholarship.name),
        actions: [
          IconButton(
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
              color: isBookmarked ? AppColors.accentAmber : null,
            ),
            tooltip: isBookmarked ? 'Remove Bookmark' : 'Bookmark Opportunity',
            onPressed: () => appState.toggleBookmarkScholarship(scholarship.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accentAmber.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          scholarship.fundingCoverage,
                          style: const TextStyle(
                            color: AppColors.accentAmber,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: scholarship.isEligibleDuringUndergrad
                              ? AppColors.accentEmerald.withOpacity(0.15)
                              : AppColors.accentIndigo.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          scholarship.isEligibleDuringUndergrad
                              ? '🎓 Undergrad Final Year Can Apply'
                              : '💼 Work Experience Required',
                          style: TextStyle(
                            color: scholarship.isEligibleDuringUndergrad
                                ? AppColors.accentEmerald
                                : AppColors.accentIndigo,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    scholarship.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Provider: ${scholarship.scholarshipProvider}',
                    style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
                  ),
                  Text(
                    'Destination: ${scholarship.fundingCountry}',
                    style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  VerifiedSourceBadge(
                    sourceUrl: scholarship.officialWebsite,
                    verificationDate: scholarship.lastVerificationDate,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Funding Coverage Details
            const SectionHeader(title: 'Funding Coverage & Benefits'),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentEmerald.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentEmerald.withOpacity(0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.attach_money, color: AppColors.accentEmerald, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      scholarship.fundingCoverage,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Eligibility Criteria
            const SectionHeader(title: 'Eligibility Requirements'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Academic CGPA / Degree Standing:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(scholarship.academicRequirements, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                    const Divider(height: 20),
                    const Text('Work Experience Requirement:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(scholarship.workExperienceRequirements, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                    const Divider(height: 20),
                    const Text('English Proficiency Standard:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(scholarship.englishRequirements, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Application Documents
            const SectionHeader(title: 'Required Application Documents'),
            ...scholarship.applicationDocuments.map((doc) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.description_outlined, size: 16, color: AppColors.primaryLight),
                    const SizedBox(width: 8),
                    Expanded(child: Text(doc, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Tips & Advice
            const SectionHeader(title: 'Mentor Application Insights'),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentIndigo.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentIndigo.withOpacity(0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.accentIndigo),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      scholarship.applicationTips,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Official Website Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => UrlHelper.launchURL(context, scholarship.officialWebsite),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Open Official Scholarship Portal', maxLines: 1),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
