class StoryCuriosityQuestion {
  final String question;
  final String sparkInsight;

  const StoryCuriosityQuestion({
    required this.question,
    required this.sparkInsight,
  });
}

class StoryQuizOption {
  final String id;
  final String text;
  final String observationFeedback;
  final Map<String, int> excitementWeights;

  const StoryQuizOption({
    required this.id,
    required this.text,
    required this.observationFeedback,
    required this.excitementWeights,
  });
}

class CareerStory {
  final String id;
  final String title;
  final String subtitle;
  final String eraOrYear;
  final String domainTag;
  final String primaryDomainKey;
  final String heroHook;
  final String excitingStory;
  final String awarenessRealityCheck;
  final List<StoryCuriosityQuestion> curiosityQuestions;
  final String quizPrompt;
  final List<StoryQuizOption> quizOptions;
  final String relatedFieldId;
  final String relatedJobId;

  const CareerStory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.eraOrYear,
    required this.domainTag,
    required this.primaryDomainKey,
    required this.heroHook,
    required this.excitingStory,
    required this.awarenessRealityCheck,
    required this.curiosityQuestions,
    required this.quizPrompt,
    required this.quizOptions,
    required this.relatedFieldId,
    required this.relatedJobId,
  });
}

class ExcitementProfileItem {
  final String domainKey;
  final String domainTitle;
  final String excitementSummary;
  final int score;
  final int percentage;
  final String recommendedFieldId;
  final String recommendedJobId;
  final List<String> starterNextSteps;

  const ExcitementProfileItem({
    required this.domainKey,
    required this.domainTitle,
    required this.excitementSummary,
    required this.score,
    required this.percentage,
    required this.recommendedFieldId,
    required this.recommendedJobId,
    required this.starterNextSteps,
  });
}
