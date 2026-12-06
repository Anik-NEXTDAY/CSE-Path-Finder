import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/url_helper.dart';
import '../../../data/models/gov_facility.dart';
import '../../../providers/app_state_provider.dart';
import '../../widgets/section_header.dart';
import '../../widgets/verified_source_badge.dart';

class GovFacilityDetailScreen extends StatelessWidget {
  final BangladeshGovFacility facility;

  const GovFacilityDetailScreen({super.key, required this.facility});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = Provider.of<AppStateProvider>(context);
    final isBookmarked = appState.bookmarkedGovFacilities.contains(facility.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(facility.programName),
        actions: [
          IconButton(
            icon: Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
              color: isBookmarked ? AppColors.accentAmber : null,
            ),
            tooltip: isBookmarked ? 'Remove Bookmark' : 'Bookmark Facility',
            onPressed: () => appState.toggleBookmarkGov(facility.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accentEmerald.withOpacity(0.3)),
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
                          color: AppColors.accentEmerald.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          facility.category,
                          style: const TextStyle(
                            color: AppColors.accentEmerald,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Status: ${facility.currentStatus}',
                          style: const TextStyle(
                            color: AppColors.primaryLight,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    facility.programName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Authority: ${facility.governmentOrganization}',
                    style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  VerifiedSourceBadge(
                    sourceUrl: facility.officialWebsite,
                    verificationDate: facility.lastVerificationDate,
                    label: 'Official Government Record (${facility.lastVerificationDate})',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Purpose & Benefits
            const SectionHeader(title: 'Purpose & Benefits'),
            Text(facility.purposeAndBenefits, style: theme.textTheme.bodyMedium),

            const SizedBox(height: 20),

            // Financial & Training Benefits
            const SectionHeader(title: 'Financial & Training Coverage'),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentEmerald.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentEmerald.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Financial: ${facility.financialBenefits}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.accentEmerald),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    facility.trainingOrFundingCoverage,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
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
                    const Text('Eligible Applicants:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(facility.eligibleApplicants, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                    const Divider(height: 20),
                    const Text('Educational Requirements:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(facility.educationRequirements, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                    const Divider(height: 20),
                    const Text('Age Requirement:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(facility.ageRequirements, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Application Procedures
            const SectionHeader(title: 'Application Procedures & Documents'),
            Text(facility.applicationProcedures, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            ...facility.applicationDocuments.map((doc) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 15, color: AppColors.primaryLight),
                    const SizedBox(width: 8),
                    Expanded(child: Text(doc, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Official Contact Info
            const SectionHeader(title: 'Official Authority Contact'),
            Text(facility.contactInformation, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),

            const SizedBox(height: 24),

            // Official Website Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => UrlHelper.launchURL(context, facility.officialWebsite),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Open Official Bangladesh Government Portal', maxLines: 1),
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
