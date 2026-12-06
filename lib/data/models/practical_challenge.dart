class PracticalChallenge {
  final String id;
  final String title;
  final String field; // AI, Web Development, Cybersecurity, Data Science, Networking, Database Engineering, Healthcare IT
  final String difficulty; // Beginner, Intermediate
  final String objective;
  final String requiredKnowledge;
  final String instructions;
  final String scenarioContext;
  final String interactiveType; // 'sql_query', 'network_packet', 'security_hash', 'ai_classifier', 'healthcare_ehr', 'web_styling'
  final Map<String, dynamic> simulationData;
  final String expectedOutput;
  final List<String> reflectionQuestions;
  final List<String> suggestedNextSteps;

  const PracticalChallenge({
    required this.id,
    required this.title,
    required this.field,
    required this.difficulty,
    required this.objective,
    required this.requiredKnowledge,
    required this.instructions,
    required this.scenarioContext,
    required this.interactiveType,
    required this.simulationData,
    required this.expectedOutput,
    required this.reflectionQuestions,
    required this.suggestedNextSteps,
  });
}
