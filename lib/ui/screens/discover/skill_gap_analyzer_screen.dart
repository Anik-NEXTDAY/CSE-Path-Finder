import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/skill_gap_model.dart';
import '../../widgets/section_header.dart';

class SkillGapAnalyzerScreen extends StatefulWidget {
  const SkillGapAnalyzerScreen({super.key});

  @override
  State<SkillGapAnalyzerScreen> createState() => _SkillGapAnalyzerScreenState();
}

class _SkillGapAnalyzerScreenState extends State<SkillGapAnalyzerScreen> {
  String _selectedRole = 'Cybersecurity Analyst';

  final List<String> _targetRoles = [
    'Cybersecurity Analyst',
    'Software Engineer',
    'Machine Learning Engineer',
    'Cloud Platform & DevOps Engineer',
    'Bioinformatics Specialist',
  ];

  late List<SkillRequirement> _currentSkills;

  @override
  void initState() {
    super.initState();
    _loadSkillsForRole(_selectedRole);
  }

  void _loadSkillsForRole(String role) {
    if (role == 'Cybersecurity Analyst') {
      _currentSkills = [
        SkillRequirement(skillName: 'Networking Fundamentals (TCP/IP & OSI)', category: 'Core', isCore: true, practicalImportance: 'Critical for understanding packet inspection and port scans.'),
        SkillRequirement(skillName: 'Operating Systems & Linux Internals', category: 'Core', isCore: true, practicalImportance: 'Essential for server triage and bash automation.'),
        SkillRequirement(skillName: 'Network Packet Analysis (Wireshark)', category: 'Specialized', isCore: true, practicalImportance: 'Required to distinguish malicious payloads from normal traffic.'),
        SkillRequirement(skillName: 'SIEM Operations (Wazuh / Splunk)', category: 'Specialized', isCore: true, practicalImportance: 'Daily tool used for log ingestion and alert correlation.'),
        SkillRequirement(skillName: 'Incident Response & Triage Protocols', category: 'Applied', isCore: true, practicalImportance: 'Containing compromised hosts before malware spreads.'),
        SkillRequirement(skillName: 'Python / Bash Automation Scripting', category: 'Core', isCore: false, practicalImportance: 'Automating repetitive log extraction and threat IP checks.'),
      ];
    } else if (role == 'Machine Learning Engineer') {
      _currentSkills = [
        SkillRequirement(skillName: 'Linear Algebra & Multivariable Calculus', category: 'Core', isCore: true, practicalImportance: 'Foundation of neural network gradients and transformations.'),
        SkillRequirement(skillName: 'Python Data Stack (NumPy & Pandas)', category: 'Core', isCore: true, practicalImportance: 'Daily feature engineering and data cleaning.'),
        SkillRequirement(skillName: 'Deep Learning with PyTorch', category: 'Specialized', isCore: true, practicalImportance: 'Constructing, training, and validating neural architectures.'),
        SkillRequirement(skillName: 'Model Serving & FastAPI Containerization', category: 'Applied', isCore: true, practicalImportance: 'Exposing models as high-throughput REST APIs.'),
        SkillRequirement(skillName: 'MLOps & Pipeline Automation (MLflow)', category: 'Applied', isCore: false, practicalImportance: 'Tracking model drift and automated re-training.'),
      ];
    } else {
      _currentSkills = [
        SkillRequirement(skillName: 'Data Structures & Algorithms', category: 'Core', isCore: true, practicalImportance: 'Efficient memory usage and sub-second computational scaling.'),
        SkillRequirement(skillName: 'Object-Oriented Design & Clean Architecture', category: 'Core', isCore: true, practicalImportance: 'Writing modular code maintainable by large teams.'),
        SkillRequirement(skillName: 'Relational Database Schema & SQL', category: 'Core', isCore: true, practicalImportance: 'ACID transaction management and indexing.'),
        SkillRequirement(skillName: 'API Design & Microservices', category: 'Specialized', isCore: true, practicalImportance: 'Building resilient communication between services.'),
        SkillRequirement(skillName: 'Docker Containerization & CI/CD', category: 'Applied', isCore: false, practicalImportance: 'Reproducible builds and automated deployments.'),
      ];
    }
  }

  double _calculateReadinessScore() {
    if (_currentSkills.isEmpty) return 0.0;
    double totalEarned = 0;
    for (var skill in _currentSkills) {
      totalEarned += skill.currentProficiency.scoreWeight;
    }
    return (totalEarned / _currentSkills.length).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final readinessPercentage = (_calculateReadinessScore() * 100).toInt();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Gap Analyzer'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Target Role Dropdown Selector
            Text('Target Career Benchmark', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              isExpanded: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.track_changes_outlined),
              ),
              items: _targetRoles
                  .map((r) => DropdownMenuItem(
                        value: r,
                        child: Text(r, overflow: TextOverflow.ellipsis, maxLines: 1),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedRole = val;
                    _loadSkillsForRole(val);
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            // Readiness Score Visual Card
            Container(
              padding: const EdgeInsets.all(18),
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
                      const Expanded(
                        child: Text(
                          'Readiness Assessment',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$readinessPercentage% Alignment',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: readinessPercentage > 60
                              ? AppColors.accentEmerald
                              : readinessPercentage > 30
                                  ? AppColors.accentAmber
                                  : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _calculateReadinessScore(),
                      minHeight: 10,
                      backgroundColor: theme.dividerColor,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        readinessPercentage > 60
                            ? AppColors.accentEmerald
                            : readinessPercentage > 30
                                ? AppColors.accentAmber
                                : AppColors.error,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Note: Self-evaluated skill ratings are personal discovery benchmarks and do not replace formal employer technical screenings or accredited certifications.',
                    style: TextStyle(fontSize: 11, color: AppColors.darkTextSecondary, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Skill Checklist Matrix
            SectionHeader(
              title: 'Competency Matrix (${_currentSkills.length} Core Areas)',
              subtitle: 'Update your current confidence level for each requirement',
            ),
            const SizedBox(height: 8),

            ..._currentSkills.map((skill) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              skill.skillName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: skill.isCore
                                  ? AppColors.error.withOpacity(0.12)
                                  : AppColors.accentIndigo.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              skill.isCore ? 'CORE' : 'BONUS',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: skill.isCore ? AppColors.error : AppColors.accentIndigo,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        skill.practicalImportance,
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 10),

                      // Proficiency Radio Selector
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: SkillProficiency.values.map((prof) {
                          final isSelected = skill.currentProficiency == prof;
                          return ChoiceChip(
                            label: Text(prof.label, style: const TextStyle(fontSize: 11)),
                            selected: isSelected,
                            selectedColor: AppColors.primaryLight.withOpacity(0.2),
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  skill.currentProficiency = prof;
                                });
                              }
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),

            const SizedBox(height: 20),

            // Recommended Action Plan
            const SectionHeader(title: 'Recommended Next Action'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryLight.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.rocket_launch_outlined, color: AppColors.primaryLight),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      readinessPercentage < 40
                          ? 'Focus on foundational coursework and structured programming. Complete beginner hands-on challenges before advanced frameworks.'
                          : readinessPercentage < 75
                              ? 'You have solid foundations! Move into building end-to-end projects with live deployed endpoints and practice technical interview questions.'
                              : 'High readiness! Polish your GitHub portfolio documentation, earn a recognized certification, and begin applying for summer internships or global jobs.',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
