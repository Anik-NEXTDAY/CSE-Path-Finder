import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/industry.dart';
import '../../widgets/section_header.dart';

class IndustryDetailScreen extends StatelessWidget {
  final Industry industry;

  const IndustryDetailScreen({super.key, required this.industry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(industry.name),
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
                border: Border.all(color: AppColors.accentCyan.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accentCyan.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.business_outlined, color: AppColors.accentCyan, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          industry.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    industry.tagline,
                    style: const TextStyle(
                      color: AppColors.accentCyan,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // How technology is used
            const SectionHeader(title: 'How Technology is Used Here'),
            Text(industry.howTechIsUsed, style: theme.textTheme.bodyMedium),

            const SizedBox(height: 20),

            // Why IT professionals are needed
            const SectionHeader(title: 'Why IT Professionals are Essential'),
            Text(industry.whyITProsAreNeeded, style: theme.textTheme.bodyMedium),

            const SizedBox(height: 20),

            // Existing Roles
            SectionHeader(
              title: 'Key IT Positions in this Industry (${industry.existingRoles.length})',
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: industry.existingRoles.map((role) {
                return Chip(
                  avatar: const Icon(Icons.badge_outlined, size: 14),
                  label: Text(role, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // What professionals actually do
            const SectionHeader(title: 'What Tech Teams Actually Do Here'),
            ...industry.whatProfessionalsDo.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 16, color: AppColors.accentEmerald),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13))),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Technologies Used
            const SectionHeader(title: 'Domain Technologies & Protocols'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: industry.technologiesUsed.map((tech) {
                return Chip(
                  avatar: const Icon(Icons.memory_outlined, size: 14),
                  label: Text(tech, style: const TextStyle(fontSize: 11)),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Industry-Specific Knowledge
            const SectionHeader(title: 'Useful Industry-Specific Knowledge'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: industry.industrySpecificKnowledge.map((k) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.star_outline, size: 15, color: AppColors.accentAmber),
                          const SizedBox(width: 8),
                          Expanded(child: Text(k, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Qualifications & Career Progression
            const SectionHeader(title: 'Qualifications & Career Progression'),
            Text(
              'Expected Background: ${industry.qualificationsAndExperience}',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.trending_up, size: 16, color: AppColors.accentCyan),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Progression: ${industry.careerProgression}',
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
