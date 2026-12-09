import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/domain/goal_progress_evaluator.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:flutter/material.dart';

class GoalProgressBentoCard extends StatelessWidget {
  const GoalProgressBentoCard({
    super.key,
    required this.goal,
    required this.drinkLogs,
    required this.standardDrinkUnitGrams,
    required this.onEditPressed,
    required this.onTogglePausePressed,
  });

  final UserGoal? goal;
  final List<DrinkLog> drinkLogs;
  final double standardDrinkUnitGrams;
  final VoidCallback onEditPressed;
  final VoidCallback onTogglePausePressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentGoal = goal;

    if (currentGoal == null) {
      return BentoSurface(
        key: const Key('goal_empty_bento_card'),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primaryBotanical.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadii.control),
              ),
              child: const Icon(
                Icons.flag_outlined,
                color: AppColors.primaryBotanical,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const EditorialKicker('PERSONAL GOALS'),
                  const SizedBox(height: 2),
                  Text(
                    'Set gentle daily, weekly & alcohol-free targets',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.tonal(
              key: const Key('set_goals_cta_button'),
              onPressed: onEditPressed,
              child: const Text('Set Goals'),
            ),
          ],
        ),
      );
    }

    final snapshot = GoalProgressEvaluator.evaluate(
      goal: currentGoal,
      drinkLogs: drinkLogs,
      standardDrinkUnitGrams: standardDrinkUnitGrams,
    );

    final accentColor = switch (snapshot.tone) {
      GoalEncouragementTone.celebrating ||
      GoalEncouragementTone.onTrack =>
        AppColors.primaryBotanical,
      GoalEncouragementTone.gentleReflection => AppColors.alcoholAmber,
      GoalEncouragementTone.paused => theme.colorScheme.onSurfaceVariant,
    };

    final bannerIcon = switch (snapshot.tone) {
      GoalEncouragementTone.celebrating => Icons.eco_rounded,
      GoalEncouragementTone.onTrack => Icons.check_circle_outline_rounded,
      GoalEncouragementTone.gentleReflection => Icons.wb_sunny_outlined,
      GoalEncouragementTone.paused => Icons.pause_circle_outline_rounded,
    };

    return BentoSurface(
      key: const Key('goal_progress_bento_card'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: EditorialKicker('PERSONAL GOALS')),
              TextButton.icon(
                key: const Key('goal_pause_toggle_button'),
                onPressed: onTogglePausePressed,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: Icon(
                  currentGoal.isPaused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                  size: 16,
                ),
                label: Text(currentGoal.isPaused ? 'Resume' : 'Pause'),
              ),
              IconButton(
                key: const Key('goal_edit_icon_button'),
                tooltip: 'Edit Goals',
                onPressed: onEditPressed,
                icon: const Icon(Icons.tune_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (!currentGoal.isPaused) ...[
            if (currentGoal.dailyMaxStandardDrinks != null) ...[
              _GoalBarRow(
                label: 'Today',
                valueLabel:
                    '${snapshot.todayStandardDrinks.toStringAsFixed(1)} / ${currentGoal.dailyMaxStandardDrinks!.toStringAsFixed(1)} std',
                progress: snapshot.dailyProgress,
                color: snapshot.dailyExceeded
                    ? AppColors.alcoholAmber
                    : AppColors.primaryBotanical,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (currentGoal.weeklyMaxStandardDrinks != null) ...[
              _GoalBarRow(
                label: '7-Day Total',
                valueLabel:
                    '${snapshot.weeklyStandardDrinks.toStringAsFixed(1)} / ${currentGoal.weeklyMaxStandardDrinks!.toStringAsFixed(1)} std',
                progress: snapshot.weeklyProgress,
                color: snapshot.weeklyExceeded
                    ? AppColors.alcoholAmber
                    : AppColors.primaryTeal,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            _GoalBarRow(
              label: 'Alcohol-Free Days (7d)',
              valueLabel:
                  '${snapshot.weeklyAlcoholFreeDays} / ${currentGoal.weeklyAlcoholFreeDaysTarget} days',
              progress: snapshot.alcoholFreeProgress,
              color: AppColors.primaryBotanical,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Container(
            key: const Key('goal_encouragement_banner'),
            padding: const EdgeInsets.all(AppSpacing.sm + 4),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(bannerIcon, size: 18, color: accentColor),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        snapshot.encouragementTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        snapshot.encouragementMessage,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalBarRow extends StatelessWidget {
  const _GoalBarRow({
    required this.label,
    required this.valueLabel,
    required this.progress,
    required this.color,
  });

  final String label;
  final String valueLabel;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              valueLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: color.withValues(alpha: 0.14),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
