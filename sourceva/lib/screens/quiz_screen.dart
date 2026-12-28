import 'package:material_ui/material_ui.dart';

import '../data/learning_topics_data.dart';
import '../models/learning_topic.dart';
import '../services/progress_controller.dart';
import '../services/quiz_repository.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';

/// Interactive quiz section powered by 32 local JSON questions across all
/// 8 learning categories with Submit Answer, feedback, and saved results.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.progress,
    this.onReturnHome,
  });

  final ProgressController progress;
  final VoidCallback? onReturnHome;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

enum _QuizStage { lobby, active, results }

class _QuizScreenState extends State<QuizScreen> {
  _QuizStage _stage = _QuizStage.lobby;
  bool _isLoading = false;
  String? _loadError;

  String _sessionTitle = 'All Categories (10 Questions)';
  List<QuizQuestionItem> _questions = <QuizQuestionItem>[];
  int _totalAvailableQuestions = 0;

  int _currentIndex = 0;
  int? _pendingSelection;
  bool _isSubmitted = false;
  int _correctCount = 0;

  @override
  void initState() {
    super.initState();
    _loadQuestionCount();
  }

  Future<void> _loadQuestionCount() async {
    try {
      final List<QuizQuestionItem> all = await QuizRepository.loadAllQuestions();
      if (mounted) {
        setState(() {
          _totalAvailableQuestions = all.length;
          _loadError = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadError = 'Unable to load quiz questions from local storage.';
        });
      }
    }
  }

  Future<void> _startQuiz({
    String? categoryId,
    required String label,
    int? maxQuestions,
  }) async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final List<QuizQuestionItem> session = await QuizRepository.getQuizSession(
        categoryId: categoryId,
        maxQuestions: maxQuestions,
      );
      if (!mounted) {
        return;
      }
      if (session.isEmpty) {
        setState(() {
          _isLoading = false;
          _loadError = 'No questions found for this category.';
        });
        return;
      }
      setState(() {
        _sessionTitle = label;
        _questions = session;
        _currentIndex = 0;
        _pendingSelection = null;
        _isSubmitted = false;
        _correctCount = 0;
        _isLoading = false;
        _stage = _QuizStage.active;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = 'Unable to start quiz right now.';
        });
      }
    }
  }

  void _submitAnswer() {
    if (_pendingSelection == null || _isSubmitted) {
      return;
    }
    final bool isCorrect =
        _pendingSelection == _questions[_currentIndex].correctIndex;
    setState(() {
      _isSubmitted = true;
      if (isCorrect) {
        _correctCount += 1;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex += 1;
        _pendingSelection = null;
        _isSubmitted = false;
      });
      return;
    }
    setState(() => _stage = _QuizStage.results);
    await widget.progress.recordQuizResult(
      category: _sessionTitle,
      score: _correctCount,
      total: _questions.length,
    );
  }

  void _retakeCurrentQuiz() {
    final List<QuizQuestionItem> shuffled =
        List<QuizQuestionItem>.from(_questions)..shuffle();
    setState(() {
      _questions = shuffled;
      _currentIndex = 0;
      _pendingSelection = null;
      _isSubmitted = false;
      _correctCount = 0;
      _stage = _QuizStage.active;
    });
  }

  void _backToLobby() {
    setState(() {
      _stage = _QuizStage.lobby;
      _pendingSelection = null;
      _isSubmitted = false;
    });
  }

  String _performanceMessage(int percent) {
    if (percent >= 90) {
      return 'Outstanding work! You have strong source verification skills.';
    }
    if (percent >= 70) {
      return 'Great job! You clearly understand how to evaluate public sources.';
    }
    if (percent >= 50) {
      return 'Good effort! Review the learning topics to sharpen your accuracy.';
    }
    return 'Keep practicing! Explore the guides and retake the quiz anytime.';
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            padding: Responsive.pagePadding(constraints.maxWidth),
            child: ResponsiveContainer(
              maxWidth: 740,
              child: switch (_stage) {
                _QuizStage.lobby => _buildLobby(textTheme, colorScheme),
                _QuizStage.active => _buildActiveQuiz(textTheme, colorScheme),
                _QuizStage.results => _buildResults(textTheme, colorScheme),
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildLobby(TextTheme textTheme, ColorScheme colorScheme) {
    return ListenableBuilder(
      listenable: widget.progress,
      builder: (BuildContext context, _) {
        final int average = widget.progress.averageQuizScore.round();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quiz', style: textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Test your knowledge with ${_totalAvailableQuestions > 0 ? _totalAvailableQuestions : 32} questions across all 8 categories.',
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),

            // Quick stats banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _BannerStat(
                      label: 'Quizzes Done',
                      value: '${widget.progress.quizzesCompleted}',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: AppColors.lightGreen.withValues(alpha: 0.3),
                  ),
                  Expanded(
                    child: _BannerStat(
                      label: 'Average Score',
                      value: '$average%',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: AppColors.lightGreen.withValues(alpha: 0.3),
                  ),
                  Expanded(
                    child: _BannerStat(
                      label: 'Best Score',
                      value: '${widget.progress.bestQuizScore}%',
                    ),
                  ),
                ],
              ),
            ),
            if (_loadError != null) ...[
              const SizedBox(height: 14),
              Card(
                color: colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    _loadError!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),

            // Featured quiz modes
            Text('Start a Quiz', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            Card(
              color: colorScheme.primaryContainer,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                leading: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.darkGreen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: AppColors.lightGreen,
                  ),
                ),
                title: Text(
                  'Quick Mixed Quiz',
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                subtitle: Text(
                  '10 randomized questions from all categories',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                trailing: FilledButton(
                  onPressed: _isLoading
                      ? null
                      : () => _startQuiz(
                            label: 'Quick Mixed Quiz',
                            maxQuestions: 10,
                          ),
                  child: const Text('Start'),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.quiz_rounded,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                title: Text('Full Practice Quiz', style: textTheme.titleMedium),
                subtitle: const Text(
                  'All 32 questions in randomized order',
                ),
                trailing: OutlinedButton(
                  onPressed: _isLoading
                      ? null
                      : () => _startQuiz(label: 'Full Practice Quiz'),
                  child: const Text('Start'),
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Category quizzes
            Text('Practice by Category', style: textTheme.titleLarge),
            const SizedBox(height: 10),
            for (final LearningTopic topic in LearningTopicsData.topics)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        topic.icon,
                        size: 20,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(topic.shortTitle, style: textTheme.titleSmall),
                    subtitle: Text(
                      '4 questions · ${topic.level}',
                      style: textTheme.labelMedium,
                    ),
                    trailing: const Icon(Icons.play_arrow_rounded),
                    onTap: _isLoading
                        ? null
                        : () => _startQuiz(
                              categoryId: topic.id,
                              label: topic.shortTitle,
                            ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildActiveQuiz(TextTheme textTheme, ColorScheme colorScheme) {
    final QuizQuestionItem question = _questions[_currentIndex];
    final double progressValue = (_currentIndex + 1) / _questions.length;
    final bool isCorrect =
        _isSubmitted && _pendingSelection == question.correctIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Back to quizzes',
              onPressed: _backToLobby,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            Expanded(
              child: Text(
                _sessionTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium,
              ),
            ),
            Chip(label: Text('${_currentIndex + 1} / ${_questions.length}')),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progressValue,
            minHeight: 7,
            backgroundColor: colorScheme.primaryContainer,
            valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question.categoryName.toUpperCase(),
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 10),
                Text(question.question, style: textTheme.titleLarge),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < question.options.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _QuizOptionCard(
            optionText: question.options[i],
            optionIndex: i,
            isSelected: _pendingSelection == i,
            isSubmitted: _isSubmitted,
            isCorrectAnswer: i == question.correctIndex,
            onTap: _isSubmitted
                ? null
                : () => setState(() => _pendingSelection = i),
          ),
        ],
        const SizedBox(height: 18),
        if (!_isSubmitted)
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _pendingSelection == null ? null : _submitAnswer,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Submit Answer'),
            ),
          )
        else ...[
          Card(
            color: isCorrect
                ? colorScheme.primaryContainer
                : colorScheme.errorContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isCorrect
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: isCorrect
                        ? AppColors.darkGreen
                        : colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCorrect ? 'Correct Answer!' : 'Incorrect Answer',
                          style: textTheme.titleSmall?.copyWith(
                            color: isCorrect
                                ? AppColors.deepGreen
                                : colorScheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (!isCorrect) ...[
                          Text(
                            'Correct option: ${question.options[question.correctIndex]}',
                            style: textTheme.labelLarge?.copyWith(
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          question.explanation,
                          style: textTheme.bodyMedium?.copyWith(
                            color: isCorrect
                                ? AppColors.deepGreen
                                : colorScheme.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _nextQuestion,
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _currentIndex == _questions.length - 1
                    ? Icons.emoji_events_rounded
                    : Icons.arrow_forward_rounded,
              ),
              label: Text(
                _currentIndex == _questions.length - 1
                    ? 'View Results'
                    : 'Next Question',
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildResults(TextTheme textTheme, ColorScheme colorScheme) {
    final int total = _questions.length;
    final int incorrect = total - _correctCount;
    final int percent = total == 0 ? 0 : ((_correctCount / total) * 100).round();

    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
          ),
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  size: 36,
                  color: AppColors.lightGreen,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Quiz Complete!',
                style: textTheme.headlineMedium?.copyWith(
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$percent%',
                style: textTheme.displaySmall?.copyWith(
                  color: AppColors.lightGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _performanceMessage(percent),
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.lightGreen.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ResultStatCard(
                label: 'Total',
                value: '$total',
                icon: Icons.format_list_numbered_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ResultStatCard(
                label: 'Correct',
                value: '$_correctCount',
                icon: Icons.check_circle_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ResultStatCard(
                label: 'Incorrect',
                value: '$incorrect',
                icon: Icons.cancel_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Icon(Icons.score_rounded, color: colorScheme.primary),
            title: const Text('Final Score'),
            trailing: Text(
              '$_correctCount / $total',
              style: textTheme.titleLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _retakeCurrentQuiz,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Retake Quiz'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              _backToLobby();
              widget.onReturnHome?.call();
            },
            icon: const Icon(Icons.home_rounded),
            label: const Text('Return to Home'),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _BannerStat extends StatelessWidget {
  const _BannerStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: textTheme.labelMedium?.copyWith(
            color: AppColors.lightGreen,
          ),
        ),
      ],
    );
  }
}

class _ResultStatCard extends StatelessWidget {
  const _ResultStatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        child: Column(
          children: [
            Icon(icon, color: colorScheme.primary, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(label, style: textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _QuizOptionCard extends StatelessWidget {
  const _QuizOptionCard({
    required this.optionText,
    required this.optionIndex,
    required this.isSelected,
    required this.isSubmitted,
    required this.isCorrectAnswer,
    this.onTap,
  });

  final String optionText;
  final int optionIndex;
  final bool isSelected;
  final bool isSubmitted;
  final bool isCorrectAnswer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    Color background = colorScheme.surface;
    Color borderColor = colorScheme.outlineVariant;
    IconData? trailingIcon;
    Color? trailingColor;

    if (isSubmitted) {
      if (isCorrectAnswer) {
        background = colorScheme.primaryContainer;
        borderColor = colorScheme.primary;
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = colorScheme.primary;
      } else if (isSelected) {
        background = colorScheme.errorContainer;
        borderColor = colorScheme.error;
        trailingIcon = Icons.cancel_rounded;
        trailingColor = colorScheme.error;
      }
    } else if (isSelected) {
      background = colorScheme.surfaceContainer;
      borderColor = colorScheme.primary;
      trailingIcon = Icons.radio_button_checked_rounded;
      trailingColor = colorScheme.primary;
    }

    final String letter = String.fromCharCode(65 + optionIndex);

    return AnimatedContainer(
      duration: AppTheme.animationFast,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(
          color: borderColor,
          width: (isSelected || (isSubmitted && isCorrectAnswer)) ? 1.6 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: textTheme.titleSmall?.copyWith(
                      color: isSelected
                          ? colorScheme.onPrimary
                          : colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    optionText,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(trailingIcon, color: trailingColor, size: 22),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
