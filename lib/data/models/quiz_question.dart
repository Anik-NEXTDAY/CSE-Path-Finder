class QuizOption {
  final String text;
  final String description;
  final Map<String, int> traitWeights; 
  // traits: 'software', 'aiData', 'cybersecurity', 'infraDevops', 'management', 'research', 'interdisciplinary'

  const QuizOption({
    required this.text,
    required this.description,
    required this.traitWeights,
  });
}

class QuizQuestion {
  final String id;
  final String title;
  final String category;
  final String helperContext;
  final List<QuizOption> options;

  const QuizQuestion({
    required this.id,
    required this.title,
    required this.category,
    required this.helperContext,
    required this.options,
  });
}
