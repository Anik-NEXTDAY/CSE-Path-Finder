import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/dependency_node.dart';
import '../../../data/repositories/skill_dependency_data.dart';

class SkillDependencyScreen extends StatefulWidget {
  const SkillDependencyScreen({super.key});

  @override
  State<SkillDependencyScreen> createState() => _SkillDependencyScreenState();
}

class _SkillDependencyScreenState extends State<SkillDependencyScreen> {
  String _selectedCategory = 'All Tracks';
  SkillDependencyNode? _selectedNode;

  final List<String> _categories = [
    'All Tracks',
    'Software Engineering',
    'Cybersecurity',
    'AI & Data',
  ];

  @override
  void initState() {
    super.initState();
    _selectedNode = SkillDependencyData.nodes.first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredNodes = _selectedCategory == 'All Tracks'
        ? SkillDependencyData.nodes
        : SkillDependencyData.nodes.where((n) => n.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Dependency Map'),
      ),
      body: Column(
        children: [
          // Category selector chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = cat;
                        if (filteredNodes.isNotEmpty) {
                          _selectedNode = filteredNodes.first;
                        }
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // Top guidance tip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Tap any node to view its prerequisite dependencies and what it unlocks.',
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.darkTextSecondary),
            ),
          ),

          const SizedBox(height: 8),

          // Scrollable Flow Map of Nodes
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: 4, // 4 Levels
              itemBuilder: (context, levelIndex) {
                final currentLevel = levelIndex + 1;
                final levelNodes = filteredNodes.where((n) => n.level == currentLevel).toList();

                if (levelNodes.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'LEVEL $currentLevel',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            currentLevel == 1
                                ? 'Foundations'
                                : currentLevel == 2
                                    ? 'Core Engineering'
                                    : currentLevel == 3
                                        ? 'Specialization'
                                        : 'Advanced Systems',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: levelNodes.map((node) {
                        final isSelected = _selectedNode?.id == node.id;
                        return InkWell(
                          onTap: () {
                            setState(() => _selectedNode = node);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryLight.withOpacity(0.2)
                                  : theme.cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryLight
                                    : theme.dividerColor,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  node.category == 'Cybersecurity'
                                      ? Icons.security_outlined
                                      : node.category == 'AI & Data'
                                          ? Icons.psychology_outlined
                                          : Icons.code_outlined,
                                  size: 15,
                                  color: isSelected ? AppColors.primaryLight : AppColors.darkTextSecondary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    node.name,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected ? AppColors.primaryLight : null,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    if (levelIndex < 3)
                      const Center(
                        child: Icon(Icons.arrow_downward, size: 16, color: AppColors.darkTextSecondary),
                      ),
                    const SizedBox(height: 8),
                  ],
                );
              },
            ),
          ),

          // Bottom Node Inspector Sheet
          if (_selectedNode != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border.all(color: theme.dividerColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _selectedNode!.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _selectedNode!.category,
                            style: const TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _selectedNode!.description,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Practical Impact: ${_selectedNode!.practicalApplication}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.accentCyan,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.work_outline, size: 14, color: AppColors.darkTextSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Related Roles: ${_selectedNode!.relatedRoles.join(", ")}',
                            style: const TextStyle(fontSize: 11, color: AppColors.darkTextSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
