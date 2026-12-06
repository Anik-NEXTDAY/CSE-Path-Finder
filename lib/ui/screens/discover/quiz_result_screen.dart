import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/career_recommendation.dart';
import '../../../providers/quiz_provider.dart';
import '../../../providers/user_profile_provider.dart';
import '../../../providers/roadmap_provider.dart';
import '../../../providers/app_state_provider.dart';

class QuizResultScreen extends StatelessWidget {
  final List<CareerRecommendation> recommendations;

  const QuizResultScreen({super.key, required this.recommendations});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiz = Provider.of<QuizProvider>(context);
    final profileProvider = Provider.of<UserProfileProvider>(context, listen: false);
    final roadmapProvider = Provider.of<RoadmapProvider>(context, listen: false);
    final appState = Provider.of<AppStateProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Discovery Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Retake Quiz',
            onPressed: () => quiz.resetQuiz(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Congratulatory Header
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
                border: Border.all(color: AppColors.primaryLight.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppColors.accentAmber, size: 22),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Your Top 5 Career Directions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Based on your problem-solving style, mathematical inclination, and industry interests. Remember: this is a diagnostic compass, not a permanent constraint.',
                    style: TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Top 5 Recommendations List
            ...recommendations.asMap().entries.map((entry) {
              final index = entry.key;
              final rec = entry.value;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Match badge & Rank
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '#${index + 1} MATCH',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                      color: AppColors.primaryLight,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    rec.category,
                                    style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accentEmerald.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${rec.matchPercentage}% Alignment',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: AppColors.accentEmerald,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Text(
                        rec.roleTitle,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        rec.matchReason,
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                      ),

                      const SizedBox(height: 12),

                      // Skills to explore
                      const Text('Skills to Explore:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: rec.skillsToExplore.map((s) {
                          return Chip(
                            label: Text(s, style: const TextStyle(fontSize: 10)),
                            padding: EdgeInsets.zero,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 10),

                      // Academic subjects
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.school_outlined, size: 14, color: AppColors.accentAmber),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Strengthen in University: ${rec.academicSubjectsToStrengthen.join(", ")}',
                              style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // Industries
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.business_outlined, size: 14, color: AppColors.accentCyan),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Industries: ${rec.potentialIndustries.join(", ")}',
                              style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Set as Active Target Career Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await profileProvider.updateProfile(targetCareerRole: rec.roleTitle);
                            roadmapProvider.updateParameters(track: rec.roleTitle);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Target career set to: ${rec.roleTitle}! Personalized roadmap updated.'),
                                action: SnackBarAction(
                                  label: 'View Roadmap',
                                  onPressed: () {
                                    appState.setTabIndex(4);
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.track_changes, size: 16),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Set as My Active Career Track', maxLines: 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  quiz.resetQuiz();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.refresh),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Retake Career Assessment', maxLines: 1),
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
