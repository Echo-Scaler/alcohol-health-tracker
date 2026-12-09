import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/history/domain/alcohol_stats_and_savings.dart';
import 'package:flutter/material.dart';

class AlcoholStatisticsBentoCard extends StatelessWidget {
  const AlcoholStatisticsBentoCard({
    super.key,
    required this.report,
  });

  final AlcoholStatisticsReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cur = report.currentMonth;
    final prev = report.previousMonth;
    final deltaG = report.pureAlcoholDeltaGrams;
    final deltaPct = report.pureAlcoholDeltaPercent;

    final String comparisonText;
    if (prev.totalPureAlcoholGrams <= 0 && cur.totalPureAlcoholGrams <= 0) {
      comparisonText = 'No alcohol logged in either month.';
    } else if (deltaPct != null) {
      final sign = deltaG > 0 ? '+' : '';
      comparisonText =
          '$sign${deltaG.toStringAsFixed(1)} g ($sign${deltaPct.toStringAsFixed(1)}%) vs. previous month (${prev.totalPureAlcoholGrams.toStringAsFixed(1)} g)';
    } else {
      comparisonText =
          'Previous month: ${prev.totalPureAlcoholGrams.toStringAsFixed(1)} g · Current: ${cur.totalPureAlcoholGrams.toStringAsFixed(1)} g';
    }

    return BentoSurface(
      key: const Key('alcohol_statistics_bento_card'),
      accentTint: AppColors.alcoholAmber,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.alcoholAmber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  color: AppColors.alcoholAmber,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EditorialKicker('Advanced Alcohol Statistics'),
                    Text(
                      'Monthly Breakdown & Comparison',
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
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Total Pure Alcohol',
                  value: '${cur.totalPureAlcoholGrams.toStringAsFixed(1)} g',
                  sub: '${cur.totalStandardDrinks.toStringAsFixed(1)} std drinks',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatTile(
                  label: 'Std Drinks / Wk',
                  value: cur.standardDrinksPerWeek.toStringAsFixed(1),
                  sub: '${cur.standardDrinksPerDay.toStringAsFixed(2)} / day avg',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Drinking Frequency',
                  value: '${cur.drinkingDays} days',
                  sub:
                      '${cur.drinkingFrequencyPercent.toStringAsFixed(0)}% · ${cur.avgGramsPerDrinkingDay.toStringAsFixed(1)}g/drink day',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatTile(
                  label: 'Alcohol-Free Days',
                  value: '${cur.alcoholFreeDays} / ${cur.daysElapsed}',
                  sub:
                      'Prev month: ${prev.alcoholFreeDays} days',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.compare_arrows_rounded,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    comparisonText,
                    key: const Key('month_over_month_comparison_text'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.sub,
  });

  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
