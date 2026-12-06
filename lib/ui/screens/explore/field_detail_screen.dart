import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/cs_field.dart';
import '../../widgets/market_pros_cons_section.dart';
import '../../widgets/section_header.dart';

class FieldDetailScreen extends StatelessWidget {
  final CSField field;

  const FieldDetailScreen({super.key, required this.field});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(field.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header summary card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.hub_outlined, color: AppColors.primaryLight, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              field.category,
                              style: const TextStyle(
                                color: AppColors.primaryLight,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              field.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    field.shortSummary,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // What professionals do
            const SectionHeader(title: 'What Professionals Do in this Field'),
            Text(
              field.whatProfessionalsDo,
              style: theme.textTheme.bodyMedium,
            ),

            const SizedBox(height: 20),

            // Real-World Applications
            const SectionHeader(title: 'Real-World Applications'),
            ...field.realWorldApplications.map((app) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 16, color: AppColors.accentEmerald),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(app, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Subfields Explorer
            if (field.subFields.isNotEmpty) ...[
              SectionHeader(
                title: 'Specialized Sub-Fields (${field.subFields.length})',
                subtitle: 'Tap any sub-field to inspect its pros, cons & live market links',
              ),
              ...field.subFields.map((sub) {
                final hasMarketDetails = sub.pros.isNotEmpty ||
                    sub.cons.isNotEmpty ||
                    sub.marketLinks.isNotEmpty;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sub.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          sub.description,
                          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: sub.keyTechnologies.map((tech) {
                            return Chip(
                              label: Text(tech, style: const TextStyle(fontSize: 10)),
                              padding: EdgeInsets.zero,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            );
                          }).toList(),
                        ),
                        if (sub.targetRoles.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Target Roles: ${sub.targetRoles.join(' • ')}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              color: AppColors.primaryLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        if (hasMarketDetails) ...[
                          const SizedBox(height: 6),
                          Theme(
                            data: theme.copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              childrenPadding: const EdgeInsets.only(top: 6),
                              dense: true,
                              leading: const Icon(
                                Icons.insights_outlined,
                                size: 18,
                                color: AppColors.accentCyan,
                              ),
                              title: const Text(
                                'Pros, Cons & Live Market View',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accentCyan,
                                ),
                              ),
                              children: [
                                MarketProsConsSection(
                                  pros: sub.pros,
                                  cons: sub.cons,
                                  marketLinks: sub.marketLinks,
                                  compact: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
              const SizedBox(height: 20),
            ],

            // Foundational Knowledge & Mathematics
            const SectionHeader(title: 'Foundations & Math Requirements'),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentAmber.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentAmber.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.functions, size: 16, color: AppColors.accentAmber),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Mathematics Expectation:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.accentAmber),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(field.mathRequirements, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ...field.foundationalKnowledge.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.arrow_right, size: 18, color: AppColors.primaryLight),
                    Expanded(child: Text(item, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Programming Languages & Tools
            const SectionHeader(title: 'Languages & Frameworks'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...field.programmingLanguages.map((lang) {
                  return Chip(
                    avatar: const Icon(Icons.code, size: 14),
                    label: Text(lang),
                  );
                }),
                ...field.frameworksAndTools.map((tool) {
                  return Chip(
                    avatar: const Icon(Icons.build_outlined, size: 14),
                    label: Text(tool),
                  );
                }),
              ],
            ),

            const SizedBox(height: 20),

            // Skill progression: Beginner, Intermediate, Advanced
            const SectionHeader(title: 'Skill Progression Ladder'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🟢 Beginner Foundations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(field.beginnerSkills.join(' • '), style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                    const Divider(),
                    const Text('🟡 Intermediate Practitioner', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(field.intermediateSkills.join(' • '), style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                    const Divider(),
                    const Text('🔴 Advanced Specialist', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(field.advancedSkills.join(' • '), style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Project Ideas
            const SectionHeader(title: 'Recommended Project Ideas'),
            const Text('Beginner-Friendly Projects:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            ...field.beginnerProjects.map((p) => Text('• $p', style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
            const SizedBox(height: 8),
            const Text('Advanced Portfolio Projects:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            ...field.advancedProjects.map((p) => Text('• $p', style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),

            const SizedBox(height: 20),

            // Career Progression & Salary
            const SectionHeader(title: 'Career Progression & Compensation'),
            ...field.careerProgression.map((tier) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.trending_up, size: 16, color: AppColors.accentCyan),
                    const SizedBox(width: 8),
                    Expanded(child: Text(tier, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Learning Resources
            const SectionHeader(title: 'Curated Free Learning Resources'),
            ...field.learningResources.map((res) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.bookmark_outline, size: 15, color: AppColors.accentIndigo),
                    const SizedBox(width: 8),
                    Expanded(child: Text(res, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12))),
                  ],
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
