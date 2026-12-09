import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/insights/domain/health_insights.dart';
import 'package:flutter/material.dart';

enum _InsightScope { today, weekly }

/// 2026 Warm Editorial Bento card showing dynamic Today (Daily) and 7-Day
/// (Weekly) personal insights with transparent calculation explanations.
class PersonalInsightsBentoCard extends StatefulWidget {
  const PersonalInsightsBentoCard({
    required this.insights,
    super.key,
    this.initialWeekly = false,
  });

  final HealthInsights insights;
  final bool initialWeekly;

  @override
  State<PersonalInsightsBentoCard> createState() =>
      _PersonalInsightsBentoCardState();
}

class _PersonalInsightsBentoCardState extends State<PersonalInsightsBentoCard> {
  late _InsightScope _scope;
  bool _showCalculationGuide = false;

  @override
  void initState() {
    super.initState();
    _scope =
        widget.initialWeekly ? _InsightScope.weekly : _InsightScope.today;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final insights = widget.insights;
    final daily = insights.daily;
    final weekly = insights.weekly;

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
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<_InsightScope>(
            key: const Key('insights_scope_toggle'),
            showSelectedIcon: false,
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 10),
              ),
            ),
            segments: const [
              ButtonSegment<_InsightScope>(
                value: _InsightScope.today,
                label: Text('Today'),
              ),
              ButtonSegment<_InsightScope>(
                value: _InsightScope.weekly,
                label: Text('7-Day'),
              ),
            ],
            selected: {_scope},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                setState(() => _scope = selection.first);
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          if (_scope == _InsightScope.today) ...[
            if (daily.hydrationReminderMl > 0 ||
                insights.alcoholFreeStreakDays > 0) ...[
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  if (daily.hydrationReminderMl > 0)
                    _InsightPill(
                      pillKey: const Key('insights_hydration_pill'),
                      icon: Icons.water_drop_outlined,
                      color: AppColors.primaryTeal,
                      text: daily.isHydrationCapped
                          ? 'Hydration pacing: up to ${daily.hydrationReminderMl} ml (sip steadily)'
                          : 'Hydration habit: ~${daily.hydrationReminderMl} ml water',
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
              const SizedBox(height: AppSpacing.sm),
            ],
            _CompactMetricStrip(
              key: const Key('insights_today_metrics'),
              items: [
                _CompactMetric(
                  label: 'Today Logs',
                  value: '${daily.drinkCount} drinks',
                  accent: AppColors.alcoholAmber,
                ),
                _CompactMetric(
                  label: 'WHO Units',
                  value: '${daily.standardDrinks.toStringAsFixed(1)} std',
                  accent: AppColors.sleepIndigo,
                ),
                _CompactMetric(
                  label: 'Water Pace',
                  value: daily.hydrationReminderMl > 0
                      ? '~${daily.hydrationReminderMl} ml'
                      : 'On track',
                  accent: AppColors.primaryTeal,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              daily.explanation,
              key: const Key('insights_daily_explanation'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ] else ...[
            _CompactMetricStrip(
              key: const Key('insights_weekly_metrics'),
              items: [
                _CompactMetric(
                  label: '7d Alcohol',
                  value: '${weekly.totalPureAlcoholGrams.toStringAsFixed(1)} g',
                  accent: AppColors.alcoholAmber,
                ),
                _CompactMetric(
                  label: 'Alcohol-Free',
                  value: '${weekly.alcoholFreeDays}/7d',
                  accent: AppColors.primaryTeal,
                ),
                _CompactMetric(
                  label: 'Avg Sleep',
                  value: HealthInsights.formatMinutes(weekly.avgSleepMinutes),
                  accent: AppColors.sleepIndigo,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (weekly.hasSleepComparison) ...[
              _ComparisonRow(
                rowKey: const Key('insights_sleep_comparison_row'),
                icon: Icons.bedtime_outlined,
                accent: AppColors.sleepIndigo,
                title: 'Overnight Sleep (18h drink window)',
                leftLabel: 'After drink',
                leftValue: HealthInsights.formatMinutes(
                  weekly.avgSleepAfterDrinkMinutes,
                ),
                rightLabel: 'Alcohol-free',
                rightValue: HealthInsights.formatMinutes(
                  weekly.avgSleepAlcoholFreeMinutes,
                ),
                deltaText: _formatSignedMinutes(weekly.sleepDeltaMinutes!),
              ),
              if (weekly.lateNightDrinkCount > 0) ...[
                const SizedBox(height: 6),
                Text(
                  '${weekly.lateNightDrinkCount} night(s) had a drink within 3h of bedtime.',
                  key: const Key('insights_late_drink_note'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.alcoholAmber,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
            if (weekly.hasSleepComparison && weekly.hasHeartRateComparison)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(height: 1),
              ),
            if (weekly.hasHeartRateComparison)
              _ComparisonRow(
                rowKey: const Key('insights_hr_comparison_row'),
                icon: Icons.favorite_border_rounded,
                accent: AppColors.heartRateRose,
                title: 'Heart Rate Baseline vs. Post-Drink',
                leftLabel: 'Resting / Waking',
                leftValue: '${weekly.avgRestingBaselineBpm} bpm',
                rightLabel: 'Post-drink',
                rightValue: '${weekly.avgPostDrinkBpm} bpm',
                deltaText: _formatSignedBpm(weekly.heartRateDeltaBpm!),
              )
            else if (weekly.avgHeartRateBpm != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  '7-day average heart rate: ${weekly.avgHeartRateBpm} bpm'
                  '${daily.latestHeartRateContext != null ? ' (latest: ${HeartRateContexts.label(daily.latestHeartRateContext!)})' : ''}.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              weekly.explanation,
              key: const Key('insights_weekly_explanation'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          InkWell(
            key: const Key('insights_formula_toggle'),
            onTap: () => setState(
              () => _showCalculationGuide = !_showCalculationGuide,
            ),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    _showCalculationGuide
                        ? Icons.expand_less_rounded
                        : Icons.info_outline_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      "How it's calculated",
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showCalculationGuide) ...[
            Container(
              key: const Key('insights_formula_details'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FormulaRow(
                    icon: Icons.local_bar_outlined,
                    color: AppColors.alcoholAmber,
                    title: 'Pure Alcohol & Standard Units',
                    detail:
                        'ml × qty × ABV% ÷ 100 × 0.789  •  1 unit = ${insights.standardDrinkUnitGrams.toStringAsFixed(0)} g'
                        '${daily.pureAlcoholGrams > 0 ? '\nToday: ${daily.pureAlcoholGrams.toStringAsFixed(1)} g ÷ ${insights.standardDrinkUnitGrams.toStringAsFixed(0)} g = ${daily.standardDrinks.toStringAsFixed(1)} units' : ''}',
                  ),
                  const SizedBox(height: 10),
                  const _FormulaRow(
                    icon: Icons.bedtime_outlined,
                    color: AppColors.sleepIndigo,
                    title: 'Overnight Sleep (18h Link)',
                    detail:
                        'Drinks within 18h before sleep start are paired with that night’s duration vs. alcohol-free nights.',
                  ),
                  const SizedBox(height: 10),
                  const _FormulaRow(
                    icon: Icons.favorite_border_rounded,
                    color: AppColors.heartRateRose,
                    title: 'Heart Rate Baseline Split',
                    detail:
                        'Resting & Waking readings form your personal baseline compared against Post-Drink BPM.',
                  ),
                  const SizedBox(height: 10),
                  const _FormulaRow(
                    icon: Icons.water_drop_outlined,
                    color: AppColors.primaryTeal,
                    title: 'Safe Hydration Pacing',
                    detail:
                        '~250 ml water per standard drink, safely capped at 1,500 ml reminder (general wellness habit).',
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 4),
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

class _CompactMetric {
  const _CompactMetric({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;
}

class _CompactMetricStrip extends StatelessWidget {
  const _CompactMetricStrip({
    required this.items,
    super.key,
  });

  final List<_CompactMetric> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: items.asMap().entries.map((entry) {
        final idx = entry.key;
        final item = entry.value;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: idx < items.length - 1 ? 8 : 0),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: item.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    item.value,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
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
              maxLines: 2,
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

class _FormulaRow extends StatelessWidget {
  const _FormulaRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.35,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
