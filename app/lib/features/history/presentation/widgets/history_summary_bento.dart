import 'dart:math' as math;

import 'package:alcohol_health_app/core/config/health_constants.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/history/domain/history_models.dart';
import 'package:flutter/material.dart';

class HistorySummaryBento extends StatelessWidget {
  const HistorySummaryBento({
    required this.summary,
    super.key,
  });

  final HistorySummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxGrams = summary.dailyAlcoholPoints.fold<double>(
      10.0,
      (currentMax, point) => math.max(currentMax, point.pureAlcoholGrams),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BentoSurface(
          key: const Key('history_alcohol_chart_card'),
          radius: AppRadii.hero,
          accentTint: AppColors.alcoholAmber,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      'Pure Alcohol · ${summary.range.title}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      HealthConstants.activeUnitDescription(
                        summary.standardDrinkUnitGrams,
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      '${summary.totalPureAlcoholGrams.toStringAsFixed(1)} g',
                      key: const Key('history_total_alcohol_value'),
                      style: AppTheme.metricValueStyle.copyWith(
                        fontSize: 32,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.alcoholAmber.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${summary.totalStandardDrinks.toStringAsFixed(2)} ${HealthConstants.standardDrinkUnitLabel(summary.standardDrinkUnitGrams)}',
                          key: const Key('history_total_std_drinks'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.alcoholAmber,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 92,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: summary.dailyAlcoholPoints.asMap().entries.map((
                      entry,
                    ) {
                      final index = entry.key;
                      final point = entry.value;
                      final isSevenDay = summary.range == HistoryRange.sevenDays;
                      final barWidth = isSevenDay ? 16.0 : 6.0;
                      final isDark = theme.brightness == Brightness.dark;
                      final trackColor = isDark
                          ? AppColors.darkSurfaceTinted
                          : AppColors.lightSurfaceTinted;
                      final ratio = maxGrams > 0
                          ? (point.pureAlcoholGrams / maxGrams).clamp(0.0, 1.0)
                          : 0.0;
                      final barHeight = point.pureAlcoholGrams > 0
                          ? math.max(8.0, ratio * 56.0)
                          : 0.0;
                      final showLabel = isSevenDay ||
                          index == 0 ||
                          index == 9 ||
                          index == 19 ||
                          index == summary.dailyAlcoholPoints.length - 1;

                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: barWidth,
                              height: 56,
                              decoration: BoxDecoration(
                                color: trackColor,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              alignment: Alignment.bottomCenter,
                              child: point.pureAlcoholGrams > 0
                                  ? Container(
                                      width: barWidth,
                                      height: barHeight,
                                      decoration: BoxDecoration(
                                        color: point.isToday
                                            ? AppColors.alcoholAmber
                                            : AppColors.alcoholAmber
                                                .withValues(alpha: 0.68),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 14,
                              child: showLabel
                                  ? FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        point.label,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          fontWeight: point.isToday
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: point.isToday
                                              ? AppColors.alcoholAmber
                                              : theme
                                                  .colorScheme.onSurfaceVariant,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _BentoMetricTile(
                tileKey: const Key('history_alcohol_free_days_tile'),
                icon: Icons.event_available_outlined,
                accentColor: AppColors.primaryTeal,
                label: 'Alcohol-Free',
                value: '${summary.alcoholFreeDays}/${summary.range.days}d',
                subtitle: '${summary.loggedDrinkCount} drink logs',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _BentoMetricTile(
                tileKey: const Key('history_avg_sleep_tile'),
                icon: Icons.bedtime_outlined,
                accentColor: AppColors.sleepIndigo,
                label: 'Avg Sleep',
                value: summary.formattedAverageSleep,
                subtitle: summary.sleepRecordCount > 0
                    ? '${summary.sleepRecordCount} records'
                    : 'No logs in range',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _BentoMetricTile(
          tileKey: const Key('history_avg_hr_tile'),
          icon: Icons.favorite_border_rounded,
          accentColor: AppColors.heartRateRose,
          label: 'Average Heart Rate',
          value: summary.averageHeartRateBpm != null
              ? '${summary.averageHeartRateBpm} bpm'
              : '-- bpm',
          subtitle: summary.heartRateRecordCount > 0
              ? '${summary.heartRateRecordCount} readings recorded'
              : 'No heart rate readings in this range',
        ),
      ],
    );
  }
}

class _BentoMetricTile extends StatelessWidget {
  const _BentoMetricTile({
    required this.tileKey,
    required this.icon,
    required this.accentColor,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final Key tileKey;
  final IconData icon;
  final Color accentColor;
  final String label;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      key: tileKey,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: accentColor),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.metricValueStyle.copyWith(
                fontSize: 22,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
