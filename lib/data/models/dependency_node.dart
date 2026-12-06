class SkillDependencyNode {
  final String id;
  final String name;
  final String category;
  final int level; // 1 (Foundational), 2 (Core), 3 (Specialized), 4 (Advanced/Applied)
  final String description;
  final List<String> prerequisites; // IDs of prerequisite nodes
  final List<String> unlocks; // IDs of unlocked nodes
  final List<String> relatedRoles;
  final String practicalApplication;

  const SkillDependencyNode({
    required this.id,
    required this.name,
    required this.category,
    required this.level,
    required this.description,
    required this.prerequisites,
    required this.unlocks,
    required this.relatedRoles,
    required this.practicalApplication,
  });
}
