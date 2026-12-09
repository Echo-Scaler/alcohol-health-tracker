import 'dart:math' as math;

import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/home/domain/home_dashboard_models.dart';
import 'package:flutter/material.dart';

class AlcoholHeroCard extends StatelessWidget {
  const AlcoholHeroCard({
    super.key,
    required this.pureAlcoholGrams,
    required this.standardDrinks,
    required this.standardDrinkUnitGrams,
    required this.weeklyTrend,
  });

  final double pureAlcoholGrams;
  final double standardDrinks;
  final double standardDrinkUnitGrams;
  final List<DailyAlcoholPoint> weeklyTrend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxGrams = weeklyTrend.fold<double>(
      10.0,
      (currentMax, point) => math.max(currentMax, point.pureAlcoholGrams),
    );

    return BentoSurface(
      key: const Key('alcohol_hero_card'),
      radius: AppRadii.hero,
      accentTint: AppColors.alcoholAmber,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.alcoholAmber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_bar_outlined,
                    color: AppColors.alcoholAmber,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    "Today's Pure Alcohol",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  '${pureAlcoholGrams.toStringAsFixed(1)} g',
                  key: const Key('today_pure_alcohol_value'),
                  style: AppTheme.metricValueStyle.copyWith(
                    fontSize: 36,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  '${standardDrinks.toStringAsFixed(1)} WHO drinks (${standardDrinkUnitGrams.toStringAsFixed(0)}g unit)',
                  key: const Key('today_standard_drinks_value'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            if (weeklyTrend.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Last 7 Days (g)',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 88,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: weeklyTrend.map((point) {
                    final ratio = (point.pureAlcoholGrams / maxGrams)
                        .clamp(0.0, 1.0);
                    final barHeight = math.max(6.0, ratio * 56.0);
                    final barColor = point.isToday
                        ? AppColors.alcoholAmber
                        : theme.colorScheme.outlineVariant;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              height: barHeight,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              point.dayLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: point.isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: point.isToday
                                    ? theme.colorScheme.onSurface
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ],
        ),
    );
  }
}
