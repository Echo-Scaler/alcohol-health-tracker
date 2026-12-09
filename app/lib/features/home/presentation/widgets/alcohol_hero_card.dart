import 'dart:math' as math;

import 'package:alcohol_health_app/core/config/health_constants.dart';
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
    final isDark = theme.brightness == Brightness.dark;
    final maxGrams = weeklyTrend.fold<double>(
      10.0,
      (currentMax, point) => math.max(currentMax, point.pureAlcoholGrams),
    );
    // Neutral visual dial progress (0..1 across 40g pure alcohol = 4 WHO drinks = 2 JP units).
    final dialProgress = (pureAlcoholGrams / 40.0).clamp(0.0, 1.0);
    final unitLabel =
        HealthConstants.standardDrinkUnitLabel(standardDrinkUnitGrams);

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
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.alcoholAmber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_bar_outlined,
                  color: AppColors.alcoholAmber,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EditorialKicker('Daily Pure Alcohol'),
                    Text(
                      "Today's Pure Alcohol",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 56,
                height: 56,
                child: CustomPaint(
                  painter: _EditorialRingPainter(
                    progress: dialProgress,
                    trackColor: isDark
                        ? AppColors.darkBorder
                        : AppColors.alcoholAmber.withValues(alpha: 0.16),
                    fillColor: AppColors.alcoholAmber,
                  ),
                  child: Center(
                    child: Text(
                      standardDrinks.toStringAsFixed(1),
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.alcoholAmber,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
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
                  fontSize: 38,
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
                    color: AppColors.alcoholAmber.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${standardDrinks.toStringAsFixed(1)} $unitLabel (${standardDrinkUnitGrams.toStringAsFixed(0)}g unit)',
                    key: const Key('today_standard_drinks_value'),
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
          if (weeklyTrend.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            const EditorialKicker('7-Day Objective Trend (g)'),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 112,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: weeklyTrend.map((point) {
                  final ratio = maxGrams > 0
                      ? (point.pureAlcoholGrams / maxGrams).clamp(0.0, 1.0)
                      : 0.0;
                  final barHeight = point.pureAlcoholGrams > 0
                      ? math.max(10.0, ratio * 58.0)
                      : 0.0;
                  final trackColor = isDark
                      ? AppColors.darkSurfaceTinted
                      : AppColors.lightSurfaceTinted;

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: 16,
                          child: point.pureAlcoholGrams > 0
                              ? FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${point.pureAlcoholGrams.round()}g',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 10,
                                      fontWeight: point.isToday
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: point.isToday
                                          ? AppColors.alcoholAmber
                                          : theme.colorScheme.onSurfaceVariant,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 16,
                          height: 58,
                          decoration: BoxDecoration(
                            color: trackColor,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          alignment: Alignment.bottomCenter,
                          child: point.pureAlcoholGrams > 0
                              ? Container(
                                  width: 16,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: point.isToday
                                          ? const [
                                              AppColors.alcoholAmber,
                                              Color(0xFFE09145),
                                            ]
                                          : [
                                              AppColors.alcoholAmber
                                                  .withValues(alpha: 0.78),
                                              AppColors.alcoholAmber
                                                  .withValues(alpha: 0.42),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                )
                              : Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryTeal
                                          .withValues(alpha: 0.45),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: point.isToday
                                ? AppColors.alcoholAmber.withValues(alpha: 0.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            point.dayLabel,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: point.isToday
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: point.isToday
                                  ? AppColors.alcoholAmber
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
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

class _EditorialRingPainter extends CustomPainter {
  const _EditorialRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  final double progress;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 5.5;
    final rect = Offset.zero & size;
    final insetRect = rect.deflate(strokeWidth / 2);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(insetRect, 0, math.pi * 2, false, trackPaint);

    if (progress > 0) {
      canvas.drawArc(
        insetRect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EditorialRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor;
  }
}
