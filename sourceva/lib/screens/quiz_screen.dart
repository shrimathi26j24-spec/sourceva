import 'package:material_ui/material_ui.dart';

import '../data/content_data.dart';
import '../models/content_models.dart';
import '../services/progress_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';

/// Interactive knowledge testing tab with instant feedback and saved scores.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.progress,
  });

  final ProgressController progress;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final List<QuizQuestion> _questions = ContentData.quizQuestions;

  int _currentIndex = 0;
  int? _selectedOption;
  int _score = 0;
  bool _isFinished = false;

  void _selectOption(int index) {
    if (_selectedOption != null) {
      return;
    }
    setState(() {
      _selectedOption = index;
      if (index == _questions[_currentIndex].correctIndex) {
        _score += 1;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex += 1;
        _selectedOption = null;
      });
      return;
    }
    setState(() => _isFinished = true);
    await widget.progress.recordQuizResult(
      score: _score,
      total: _questions.length,
    );
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _score = 0;
      _isFinished = false;
    });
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
              maxWidth: 720,
              child: _isFinished
                  ? _buildSummary(textTheme, colorScheme)
                  : _buildQuestionView(textTheme, colorScheme),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuestionView(TextTheme textTheme, ColorScheme colorScheme) {
    final QuizQuestion question = _questions[_currentIndex];
    final bool hasAnswered = _selectedOption != null;
    final bool isCorrect = hasAnswered && _selectedOption == question.correctIndex;
    final double progressValue = (_currentIndex + 1) / _questions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Quiz', style: textTheme.headlineMedium),
            const Spacer(),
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
                  question.category.toUpperCase(),
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  question.question,
                  style: textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < question.options.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _OptionTile(
            label: question.options[i],
            optionIndex: i,
            isAnswered: hasAnswered,
            isSelected: _selectedOption == i,
            isCorrectAnswer: i == question.correctIndex,
            onTap: () => _selectOption(i),
          ),
        ],
        if (hasAnswered) ...[
          const SizedBox(height: 16),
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
                        : Icons.info_rounded,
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
                          isCorrect ? 'Correct!' : 'Not quite right',
                          style: textTheme.titleSmall?.copyWith(
                            color: isCorrect
                                ? AppColors.deepGreen
                                : colorScheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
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
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _nextQuestion,
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _currentIndex == _questions.length - 1
                    ? Icons.flag_rounded
                    : Icons.arrow_forward_rounded,
              ),
              label: Text(
                _currentIndex == _questions.length - 1
                    ? 'Finish Quiz'
                    : 'Next Question',
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSummary(TextTheme textTheme, ColorScheme colorScheme) {
    final int percent = ((_score / _questions.length) * 100).round();

    return Column(
      children: [
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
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
              const SizedBox(height: 16),
              Text(
                'Quiz Complete!',
                style: textTheme.headlineMedium?.copyWith(
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You scored $_score out of ${_questions.length} ($percent%)',
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.lightGreen,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _restartQuiz,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Retake Quiz'),
          ),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.optionIndex,
    required this.isAnswered,
    required this.isSelected,
    required this.isCorrectAnswer,
    required this.onTap,
  });

  final String label;
  final int optionIndex;
  final bool isAnswered;
  final bool isSelected;
  final bool isCorrectAnswer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    Color background = colorScheme.surface;
    Color borderColor = colorScheme.outlineVariant;
    IconData? trailingIcon;
    Color? trailingColor;

    if (isAnswered) {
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
    }

    final String letter = String.fromCharCode(65 + optionIndex);

    return AnimatedContainer(
      duration: AppTheme.animationFast,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(
          color: borderColor,
          width: isAnswered && (isSelected || isCorrectAnswer) ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isAnswered ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: textTheme.titleSmall?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(trailingIcon, color: trailingColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
