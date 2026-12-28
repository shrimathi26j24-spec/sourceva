import 'package:material_ui/material_ui.dart';

import '../data/reference_data.dart';
import '../models/learning_topic.dart';
import '../services/progress_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';

/// Interactive 7-step source verification guide and checklist.
/// Clearly communicates that it provides educational guidance rather than
/// automated live website verification.
class SourceVerificationGuideScreen extends StatelessWidget {
  const SourceVerificationGuideScreen({
    super.key,
    required this.progress,
  });

  final ProgressController progress;

  String _evaluationMessage(int checked, int total) {
    if (checked == 0) {
      return 'Tick each signal below as you review a source manually.';
    }
    if (checked < 5) {
      return 'Partial self-check — keep reviewing the remaining signals before trusting or sharing.';
    }
    if (checked < total) {
      return 'Almost complete — finish the last checks and confirm with an official portal if unsure.';
    }
    return 'All 7 self-checks completed. Reminder: this reflects your manual review, not automatic website verification.';
  }

  @override
  Widget build(BuildContext context) {
    final List<VerificationStep> steps = ReferenceData.verificationChecklist;

    return ListenableBuilder(
      listenable: progress,
      builder: (BuildContext context, _) {
        final ColorScheme colorScheme = Theme.of(context).colorScheme;
        final TextTheme textTheme = Theme.of(context).textTheme;
        final int checkedCount = steps
            .where((VerificationStep s) => progress.isVerificationStepChecked(s.id))
            .length;
        final double ratio = checkedCount / steps.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Source Verification Guide'),
            actions: [
              if (checkedCount > 0)
                TextButton(
                  onPressed: progress.resetVerificationChecklist,
                  child: const Text('Reset'),
                ),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  padding: Responsive.pagePadding(constraints.maxWidth),
                  child: ResponsiveContainer(
                    maxWidth: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Educational disclaimer banner
                        Card(
                          color: colorScheme.primaryContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLarge),
                            side: BorderSide(
                              color: colorScheme.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.info_rounded,
                                  color: AppColors.darkGreen,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Educational Guidance Only',
                                        style: textTheme.titleSmall?.copyWith(
                                          color: AppColors.deepGreen,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'This checklist helps you practice evaluating reliability manually. It does not perform automatic live verification or certify that any website is officially verified.',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: AppColors.deepGreen,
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

                        // Progress card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Interactive Checklist',
                                      style: textTheme.titleMedium,
                                    ),
                                    const Spacer(),
                                    Chip(
                                      label: Text(
                                        '$checkedCount / ${steps.length} checked',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 8,
                                    backgroundColor:
                                        colorScheme.primaryContainer,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      colorScheme.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _evaluationMessage(
                                    checkedCount,
                                    steps.length,
                                  ),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: checkedCount == steps.length
                                        ? colorScheme.primary
                                        : colorScheme.onSurfaceVariant,
                                    fontWeight: checkedCount == steps.length
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 7 Interactive checklist steps
                        for (int i = 0; i < steps.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _ChecklistStepCard(
                            step: steps[i],
                            isChecked:
                                progress.isVerificationStepChecked(steps[i].id),
                            onToggle: () =>
                                progress.toggleVerificationStep(steps[i].id),
                          ),
                        ],
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _ChecklistStepCard extends StatelessWidget {
  const _ChecklistStepCard({
    required this.step,
    required this.isChecked,
    required this.onToggle,
  });

  final VerificationStep step;
  final bool isChecked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: AppTheme.animationFast,
      decoration: BoxDecoration(
        color: isChecked ? colorScheme.surfaceContainer : colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(
          color: isChecked ? colorScheme.primary : colorScheme.outlineVariant,
          width: isChecked ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: isChecked,
                  onChanged: (_) => onToggle(),
                  activeColor: colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            step.icon,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${step.number}. ${step.title}',
                              style: textTheme.titleMedium?.copyWith(
                                decoration: isChecked
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(step.description, style: textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer
                              .withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Tip: ${step.tip}',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
