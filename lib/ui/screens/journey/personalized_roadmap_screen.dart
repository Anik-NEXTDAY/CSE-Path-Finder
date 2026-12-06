import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/roadmap_provider.dart';
import '../../../providers/user_profile_provider.dart';
import '../../widgets/section_header.dart';

class PersonalizedRoadmapScreen extends StatefulWidget {
  const PersonalizedRoadmapScreen({super.key});

  @override
  State<PersonalizedRoadmapScreen> createState() => _PersonalizedRoadmapScreenState();
}

class _PersonalizedRoadmapScreenState extends State<PersonalizedRoadmapScreen> {
  int _activeSemesterIndex = 0;

  final List<String> _availableTracks = [
    'Cybersecurity Analyst',
    'Software Engineer',
    'Machine Learning Engineer',
    'Cloud / DevOps Engineer',
    'Bioinformatics Specialist',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roadmap = Provider.of<RoadmapProvider>(context);
    final userProfile = Provider.of<UserProfileProvider>(context);
    final currentSem = roadmap.currentRoadmap.semesters[_activeSemesterIndex];
    final progress = roadmap.calculateProgressPercentage();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Semester-Wise Roadmap'),
      ),
      body: Column(
        children: [
          // Track & Progress Header Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border(bottom: BorderSide(color: theme.dividerColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Active Career Pathway',
                            style: TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                          ),
                          Text(
                            roadmap.selectedTrack,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.swap_horiz, color: AppColors.primaryLight),
                      tooltip: 'Change Track',
                      onSelected: (track) {
                        roadmap.updateParameters(track: track);
                        userProfile.updateProfile(targetCareerRole: track);
                      },
                      itemBuilder: (context) {
                        return _availableTracks.map((t) {
                          return PopupMenuItem(value: t, child: Text(t));
                        }).toList();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Roadmap Completion: ${(progress * 100).toInt()}%',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${roadmap.completedMilestoneIds.length} Milestones Checked', style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: theme.dividerColor,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryLight),
                  ),
                ),
              ],
            ),
          ),

          // Horizontal Semester Selector (1 to 8)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: List.generate(8, (index) {
                final isSelected = _activeSemesterIndex == index;
                final isUserCurrentSem = (userProfile.profile.semester - 1) == index;

                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: ChoiceChip(
                    label: Text('Sem ${index + 1}${isUserCurrentSem ? " (Now)" : ""}'),
                    selected: isSelected,
                    selectedColor: AppColors.primaryLight.withOpacity(0.2),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _activeSemesterIndex = index);
                      }
                    },
                  ),
                );
              }),
            ),
          ),

          // Active Semester Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryLight.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentSem.semesterName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryLight),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Core Theme: ${currentSem.coreTheme}',
                        style: const TextStyle(fontSize: 12, color: AppColors.darkTextSecondary),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // University Curriculum Section
                SectionHeader(
                  title: '1. University Curriculum Courses',
                  subtitle: 'Academic requirements to maintain high GPA (≥ 3.50+)',
                ),
                ...currentSem.universityCurriculum.map((item) {
                  final isDone = roadmap.isMilestoneCompleted(item.id);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: CheckboxListTile(
                      value: isDone,
                      activeColor: AppColors.primaryLight,
                      onChanged: (val) => roadmap.toggleMilestone(item.id),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 2),
                          Text(item.description, style: const TextStyle(fontSize: 11)),
                          const SizedBox(height: 4),
                          Text('Estimated: ${item.estimatedHours}', style: const TextStyle(fontSize: 10, color: AppColors.accentCyan)),
                        ],
                      ),
                    ),
                  );
                }).toList(),

                const SizedBox(height: 16),

                // Industry Practical Skills Section
                SectionHeader(
                  title: '2. Industry-Oriented Practical Skills',
                  subtitle: 'Real-world competencies outside textbook exams',
                ),
                ...currentSem.industryPracticalSkills.map((item) {
                  final isDone = roadmap.isMilestoneCompleted(item.id);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: CheckboxListTile(
                      value: isDone,
                      activeColor: AppColors.accentEmerald,
                      onChanged: (val) => roadmap.toggleMilestone(item.id),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 2),
                          Text(item.description, style: const TextStyle(fontSize: 11)),
                          const SizedBox(height: 4),
                          Text('Topics: ${item.keyTopics.join(" • ")}', style: const TextStyle(fontSize: 10, color: AppColors.accentEmerald)),
                        ],
                      ),
                    ),
                  );
                }).toList(),

                const SizedBox(height: 16),

                // Projects & Milestones
                SectionHeader(
                  title: '3. Semester Target Projects & Milestones',
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Target Projects for Portfolio:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 4),
                        ...currentSem.targetProjects.map((p) => Text('• $p', style: const TextStyle(fontSize: 11, height: 1.4))),
                        const Divider(height: 16),
                        const Text('Career / Higher Studies Milestones:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(height: 4),
                        ...currentSem.careerMilestones.map((m) => Text('🎯 $m', style: const TextStyle(fontSize: 11, height: 1.4, color: AppColors.accentAmber))),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
