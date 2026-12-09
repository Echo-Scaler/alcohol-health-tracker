import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/insights/domain/health_insights.dart';
import 'package:flutter/material.dart';

/// 2026 Warm Editorial Bento card surfacing objective personal patterns
/// across alcohol dosage, overnight sleep, and resting vs. post-drink heart rate.
class PersonalInsightsBentoCard extends StatelessWidget {
  const PersonalInsightsBentoCard({
    required this.insights,
    super.key,
  });

  final HealthInsights insights;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasAnyComparison =
        insights.hasSleepComparison || insights.hasHeartRateComparison;

    return BentoSurface(
      key: const Key('personal_insights_bento_card'),
      radius: AppRadii.card,
      accentTint: AppColors.primaryBotanical,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: AppColors.primaryTeal,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EditorialKicker('Personal Pattern Insights'),
                    Text(
                      'Alcohol, Sleep & Heart Rate',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (insights.todayHydrationMl > 0 ||
              insights.alcoholFreeStreakDays > 0) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (insights.todayHydrationMl > 0)
                  _InsightPill(
                    pillKey: const Key('insights_hydration_pill'),
                    icon: Icons.water_drop_outlined,
                    color: AppColors.primaryTeal,
                    text: 'Hydration habit: ~${insights.todayHydrationMl} ml water',
                  ),
                if (insights.alcoholFreeStreakDays > 0)
                  _InsightPill(
                    pillKey: const Key('insights_streak_pill'),
                    icon: Icons.event_available_outlined,
                    color: AppColors.primaryBotanical,
                    text:
                        '${insights.alcoholFreeStreakDays}d alcohol-free streak',
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (!hasAnyComparison)
            Text(
              'Log both drinking and alcohol-free days alongside sleep & heart rate to compare your personal baseline.',
              key: const Key('insights_empty_hint'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            )
          else ...[
            if (insights.hasSleepComparison) ...[
              _ComparisonRow(
                rowKey: const Key('insights_sleep_comparison_row'),
                icon: Icons.bedtime_outlined,
                accent: AppColors.sleepIndigo,
                title: 'Overnight Sleep (18h drink window)',
                leftLabel: 'After drink',
                leftValue: HealthInsights.formatMinutes(
                  insights.avgSleepAfterDrinkMinutes,
                ),
                rightLabel: 'Alcohol-free',
                rightValue: HealthInsights.formatMinutes(
                  insights.avgSleepAlcoholFreeMinutes,
                ),
                deltaText: _formatSignedMinutes(insights.sleepDeltaMinutes!),
              ),
              if (insights.lateNightDrinkCount > 0) ...[
                const SizedBox(height: 6),
                Text(
                  '${insights.lateNightDrinkCount} night(s) had a drink within 3h of bedtime.',
                  key: const Key('insights_late_drink_note'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.alcoholAmber,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
            if (insights.hasSleepComparison && insights.hasHeartRateComparison)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(height: 1),
              ),
            if (insights.hasHeartRateComparison)
              _ComparisonRow(
                rowKey: const Key('insights_hr_comparison_row'),
                icon: Icons.favorite_border_rounded,
                accent: AppColors.heartRateRose,
                title: 'Heart Rate Baseline vs. Post-Drink',
                leftLabel: 'Resting / Waking',
                leftValue: '${insights.avgRestingBaselineBpm} bpm',
                rightLabel: 'Post-drink',
                rightValue: '${insights.avgPostDrinkBpm} bpm',
                deltaText: _formatSignedBpm(insights.heartRateDeltaBpm!),
              ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Objective comparison of your own logs — not a medical score or diagnosis.',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatSignedMinutes(int delta) {
    final sign = delta > 0 ? '+' : '';
    return '$sign${delta}m';
  }

  static String _formatSignedBpm(int delta) {
    final sign = delta > 0 ? '+' : '';
    return '$sign$delta bpm';
  }
}

class _InsightPill extends StatelessWidget {
  const _InsightPill({
    required this.pillKey,
    required this.icon,
    required this.color,
    required this.text,
  });

  final Key pillKey;
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      key: pillKey,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.rowKey,
    required this.icon,
    required this.accent,
    required this.title,
    required this.leftLabel,
    required this.leftValue,
    required this.rightLabel,
    required this.rightValue,
    required this.deltaText,
  });

  final Key rowKey;
  final IconData icon;
  final Color accent;
  final String title;
  final String leftLabel;
  final String leftValue;
  final String rightLabel;
  final String rightValue;
  final String deltaText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      key: rowKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: accent),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                deltaText,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: Text(
                '$leftLabel: $leftValue',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                '$rightLabel: $rightValue',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
