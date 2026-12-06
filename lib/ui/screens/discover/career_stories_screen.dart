import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/career_story.dart';
import '../../../data/repositories/career_stories_data.dart';
import '../../../data/repositories/cs_universe_data.dart';
import '../../../data/repositories/job_roles_data.dart';
import '../explore/field_detail_screen.dart';
import '../explore/job_role_detail_screen.dart';

class CareerStoriesScreen extends StatefulWidget {
  final int? initialStoryIndex;
  final bool initialShowExcitementMap;

  const CareerStoriesScreen({
    super.key,
    this.initialStoryIndex,
    this.initialShowExcitementMap = false,
  });

  @override
  State<CareerStoriesScreen> createState() => _CareerStoriesScreenState();
}

class _CareerStoriesScreenState extends State<CareerStoriesScreen> {
  /// Tracks which quiz option excited the user for each storyId.
  final Map<String, String> _selectedQuizOptions = {};

  /// Tracks which curiosity questions the user has revealed ("storyId:index").
  final Set<String> _revealedCuriosityKeys = {};

  /// Null = story hub list; non-null = reading that story index.
  int? _activeStoryIndex;

  /// True = displaying the personalized "What Excites You Most" observation dashboard.
  bool _showExcitementMap = false;

  @override
  void initState() {
    super.initState();
    _activeStoryIndex = widget.initialStoryIndex;
    _showExcitementMap = widget.initialShowExcitementMap;
  }

  Color _accentForDomain(String key) {
    switch (key) {
      case 'cybersecurity':
        return AppColors.accentEmerald;
      case 'aiData':
        return AppColors.accentIndigo;
      case 'infraDevops':
        return AppColors.accentAmber;
      case 'systemsEmbedded':
        return AppColors.accentCyan;
      case 'interdisciplinary':
        return const Color(0xFFEC4899);
      default:
        return AppColors.primaryLight;
    }
  }

  IconData _iconForDomain(String key) {
    switch (key) {
      case 'cybersecurity':
        return Icons.shield_outlined;
      case 'aiData':
        return Icons.auto_awesome;
      case 'infraDevops':
        return Icons.cloud_sync_outlined;
      case 'systemsEmbedded':
        return Icons.memory_outlined;
      case 'interdisciplinary':
        return Icons.biotech_outlined;
      default:
        return Icons.rocket_launch_outlined;
    }
  }

  void _openFieldById(String fieldId) {
    final matches = CSUniverseData.fields.where((f) => f.id == fieldId);
    if (matches.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FieldDetailScreen(field: matches.first)),
    );
  }

  void _openJobById(String jobId) {
    final matches = JobRolesData.roles.where((j) => j.id == jobId);
    if (matches.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => JobRoleDetailScreen(role: matches.first)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stories = CareerStoriesData.stories;
    final answeredCount = _selectedQuizOptions.length;

    if (_showExcitementMap) {
      return _buildExcitementMapScaffold(context, stories.length, answeredCount);
    }

    if (_activeStoryIndex != null &&
        _activeStoryIndex! >= 0 &&
        _activeStoryIndex! < stories.length) {
      return _buildStoryReaderScaffold(
        context,
        stories[_activeStoryIndex!],
        _activeStoryIndex!,
        stories.length,
      );
    }

    return _buildStoryHubScaffold(context, stories, answeredCount);
  }

  Widget _buildStoryHubScaffold(
    BuildContext context,
    List<CareerStory> stories,
    int answeredCount,
  ) {
    final theme = Theme.of(context);
    final isBn = context.isBangla;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isBn ? 'টেক গল্প ও আগ্রহ কুইজ' : 'Tech Stories & Excitement Quiz',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero introduction card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.darkSurface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.accentAmber.withOpacity(0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.auto_stories_outlined,
                          color: AppColors.accentAmber,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isBn
                                  ? 'গল্প পড়ে আবিষ্কার করুন কোন পথ আপনাকে রোমাঞ্চিত করে'
                                  : 'Discover What Truly Excites You',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isBn
                                  ? 'বাস্তব গল্প • কৌতূহল প্রশ্ন • সচেতনতা • কুইজ পর্যবেক্ষণ'
                                  : 'True Stories • Curiosity Sparks • Reality Checks • Quiz',
                              style: const TextStyle(
                                color: AppColors.accentAmber,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Before picking a CSE track from hearsay, read real engineering breakthroughs & eye-opening disasters, explore curiosity questions, and answer each story’s mini-quiz so we can observe what genuinely sparks your excitement.',
                    style: TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$answeredCount / ${stories.length} Story Quizzes Completed',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: stories.isEmpty ? 0 : answeredCount / stories.length,
                                minHeight: 7,
                                backgroundColor: Colors.white12,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.accentAmber,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          // Jump to the first unanswered story, or story 0
                          final nextIdx = stories.indexWhere(
                            (s) => !_selectedQuizOptions.containsKey(s.id),
                          );
                          setState(() {
                            _activeStoryIndex = nextIdx == -1 ? 0 : nextIdx;
                          });
                        },
                        icon: const Icon(Icons.play_arrow, size: 17),
                        label: Text(
                          answeredCount == 0
                              ? 'Start Story 1'
                              : answeredCount < stories.length
                                  ? 'Continue Next Story'
                                  : 'Re-read Stories',
                        ),
                      ),
                      if (answeredCount > 0)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accentAmber,
                            side: const BorderSide(color: AppColors.accentAmber),
                          ),
                          onPressed: () => setState(() => _showExcitementMap = true),
                          icon: const Icon(Icons.insights, size: 17),
                          label: const Text('My Excitement Map'),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'Real-World Tech Stories (${stories.length})',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap any story to read the breakthrough, reveal curiosity sparks, and take its 1-question excitement check.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),

            ...List.generate(stories.length, (index) {
              final story = stories[index];
              final accent = _accentForDomain(story.primaryDomainKey);
              final isQuizzed = _selectedQuizOptions.containsKey(story.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _activeStoryIndex = index),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _iconForDomain(story.primaryDomainKey),
                                color: accent,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accent.withOpacity(0.14),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          story.domainTag,
                                          style: TextStyle(
                                            color: accent,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        story.eraOrYear,
                                        style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.5),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${index + 1}. ${story.title}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    story.subtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: accent,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          story.heroHook,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isQuizzed
                                        ? Icons.check_circle
                                        : Icons.quiz_outlined,
                                    size: 14,
                                    color: isQuizzed
                                        ? AppColors.accentEmerald
                                        : AppColors.accentAmber,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      isQuizzed
                                          ? 'Excitement Observed'
                                          : '${story.curiosityQuestions.length} Curiosity Qs + Quiz',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: isQuizzed
                                            ? AppColors.accentEmerald
                                            : AppColors.accentAmber,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isQuizzed ? 'Review' : 'Read Story',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Icon(Icons.arrow_forward, size: 14, color: accent),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryReaderScaffold(
    BuildContext context,
    CareerStory story,
    int index,
    int total,
  ) {
    final theme = Theme.of(context);
    final accent = _accentForDomain(story.primaryDomainKey);
    final selectedOptionId = _selectedQuizOptions[story.id];
    StoryQuizOption? selectedOption;
    if (selectedOptionId != null) {
      for (final opt in story.quizOptions) {
        if (opt.id == selectedOptionId) {
          selectedOption = opt;
          break;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'All Stories',
          onPressed: () => setState(() => _activeStoryIndex = null),
        ),
        title: Text('Story ${index + 1} of $total'),
        actions: [
          if (_selectedQuizOptions.isNotEmpty)
            TextButton.icon(
              onPressed: () => setState(() => _showExcitementMap = true),
              icon: const Icon(Icons.insights, size: 16),
              label: const Text('Results'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Story Hero Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.darkCard, accent.withOpacity(0.18)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: accent.withOpacity(0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          story.domainTag,
                          style: TextStyle(
                            color: accent,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          story.eraOrYear,
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    story.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    story.subtitle,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    story.heroHook,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Full True Story Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.bolt, size: 18, color: accent),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            'What Actually Happened',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      story.excitingStory,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13.5, height: 1.55),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Awareness Reality Check Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accentAmber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accentAmber.withOpacity(0.35)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.lightbulb_outline, color: AppColors.accentAmber, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      story.awarenessRealityCheck,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 12.8,
                        height: 1.48,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Curiosity Questions Section
            const Row(
              children: [
                Icon(Icons.psychology_alt, color: AppColors.accentCyan, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Curiosity Sparks — Tap to Uncover',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Pause for 5 seconds and think about each question before revealing the real CS secret behind it.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),

            ...List.generate(story.curiosityQuestions.length, (qIdx) {
              final cq = story.curiosityQuestions[qIdx];
              final key = '${story.id}:$qIdx';
              final revealed = _revealedCuriosityKeys.contains(key);

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() {
                      if (revealed) {
                        _revealedCuriosityKeys.remove(key);
                      } else {
                        _revealedCuriosityKeys.add(key);
                      }
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.help_outline, color: AppColors.accentCyan, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                cq.question,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            Icon(
                              revealed ? Icons.expand_less : Icons.expand_more,
                              color: AppColors.accentCyan,
                            ),
                          ],
                        ),
                        if (revealed) ...[
                          const Divider(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.auto_awesome,
                                  size: 16,
                                  color: AppColors.accentEmerald,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  cq.sparkInsight,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.8,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          const SizedBox(height: 6),
                          const Text(
                            'Tap to reveal the CS secret →',
                            style: TextStyle(
                              color: AppColors.accentCyan,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 18),

            // Story Excitement Quiz Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryLight.withOpacity(0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.favorite_outline, color: AppColors.primaryLight, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Story Excitement Check (Observe Yourself)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                            color: AppColors.primaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    story.quizPrompt,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...story.quizOptions.map((opt) {
                    final isSelected = selectedOptionId == opt.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() {
                            _selectedQuizOptions[story.id] = opt.id;
                          });
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryLight.withOpacity(0.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryLight
                                  : theme.dividerColor,
                              width: isSelected ? 1.6 : 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                size: 18,
                                color: isSelected
                                    ? AppColors.primaryLight
                                    : theme.textTheme.bodySmall?.color,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  opt.text,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.8,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  if (selectedOption != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accentEmerald.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.accentEmerald.withOpacity(0.4)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.insights,
                            color: AppColors.accentEmerald,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              selectedOption.observationFeedback,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Explore Related Field & Job directly
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _openFieldById(story.relatedFieldId),
                  icon: const Icon(Icons.hub_outlined, size: 16),
                  label: const Text('Explore Related Field'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openJobById(story.relatedJobId),
                  icon: const Icon(Icons.work_outline, size: 16),
                  label: const Text('Related Job & Market'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Story Navigation Buttons
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (index > 0)
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _activeStoryIndex = index - 1),
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: const Text('Previous Story'),
                  ),
                if (index < total - 1)
                  ElevatedButton.icon(
                    onPressed: () => setState(() => _activeStoryIndex = index + 1),
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: const Text('Next Story'),
                  ),
                if (_selectedQuizOptions.isNotEmpty)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentEmerald,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () => setState(() => _showExcitementMap = true),
                    icon: const Icon(Icons.auto_graph, size: 17),
                    label: Text(
                      index == total - 1
                          ? 'See What Excites Me Most'
                          : 'View My Excitement Map (${_selectedQuizOptions.length}/$total)',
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

  Widget _buildExcitementMapScaffold(
    BuildContext context,
    int totalStories,
    int answeredCount,
  ) {
    final theme = Theme.of(context);
    final profile = CareerStoriesData.calculateExcitementProfile(_selectedQuizOptions);
    final topSpark = profile.isNotEmpty ? profile.first : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Stories',
          onPressed: () => setState(() => _showExcitementMap = false),
        ),
        title: const Text('What Excites You Most'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (answeredCount == 0 || topSpark == null || topSpark.score == 0)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Answer at least 1 story quiz to observe your excitement sparks!',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => setState(() {
                          _showExcitementMap = false;
                          _activeStoryIndex = 0;
                        }),
                        child: const Text('Read First Story'),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Top Spark Hero Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _accentForDomain(topSpark.domainKey).withOpacity(0.6),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          color: _accentForDomain(topSpark.domainKey),
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Your #1 Observed Spark ($answeredCount/$totalStories stories)',
                            style: TextStyle(
                              color: _accentForDomain(topSpark.domainKey),
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      topSpark.domainTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      topSpark.excitementSummary,
                      style: const TextStyle(
                        color: AppColors.darkTextSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Recommended First Steps for You:',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...topSpark.starterNextSteps.map(
                      (step) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 15,
                              color: AppColors.accentEmerald,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                step,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _openFieldById(topSpark.recommendedFieldId),
                          icon: const Icon(Icons.explore_outlined, size: 17),
                          label: const Text('Explore Matching Field'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accentCyan,
                            side: const BorderSide(color: AppColors.accentCyan),
                          ),
                          onPressed: () => _openJobById(topSpark.recommendedJobId),
                          icon: const Icon(Icons.work_outline, size: 17),
                          label: const Text('View Market & Job'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'Your Excitement Breakdown',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                answeredCount < totalStories
                    ? 'Tip: Answer the remaining ${totalStories - answeredCount} stories for an even sharper picture of your interests.'
                    : 'All $totalStories stories completed! Tap any track below to inspect its pros, cons, and live market links.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),

              ...profile.map((item) {
                final accent = _accentForDomain(item.domainKey);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _openFieldById(item.recommendedFieldId),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(_iconForDomain(item.domainKey), color: accent, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.domainTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${item.percentage}%',
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: item.percentage / 100.0,
                              minHeight: 7,
                              backgroundColor: theme.dividerColor.withOpacity(0.3),
                              valueColor: AlwaysStoppedAnimation<Color>(accent),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.excitementSummary,
                            style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (answeredCount < totalStories)
                    ElevatedButton.icon(
                      onPressed: () {
                        final nextIdx = CareerStoriesData.stories.indexWhere(
                          (s) => !_selectedQuizOptions.containsKey(s.id),
                        );
                        setState(() {
                          _showExcitementMap = false;
                          _activeStoryIndex = nextIdx == -1 ? 0 : nextIdx;
                        });
                      },
                      icon: const Icon(Icons.play_arrow, size: 17),
                      label: const Text('Continue Remaining Stories'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => setState(() {
                      _showExcitementMap = false;
                      _activeStoryIndex = null;
                    }),
                    icon: const Icon(Icons.list_alt, size: 17),
                    label: const Text('All Stories'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
