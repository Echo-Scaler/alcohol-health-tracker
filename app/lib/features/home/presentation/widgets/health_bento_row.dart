import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/home/domain/home_dashboard_models.dart';
import 'package:flutter/material.dart';

class HealthBentoRow extends StatelessWidget {
  const HealthBentoRow({
    super.key,
    this.sleep,
    this.heartRate,
  });

  final SampleSleepSummary? sleep;
  final SampleHeartRateSummary? heartRate;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _MetricBentoCard(
            cardKey: const Key('sleep_bento_card'),
            title: 'Sleep',
            icon: Icons.bedtime_outlined,
            accentColor: AppColors.sleepIndigo,
            primaryValue: sleep?.formattedDuration ?? '--',
            subtitle: sleep != null
                ? '${sleep!.bedtimeLabel} – ${sleep!.wakeTimeLabel}'
                : 'No record yet',
            footer: sleep != null
                ? 'Quality ${sleep!.qualityRating}/5'
                : 'Log tonight',
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _MetricBentoCard(
            cardKey: const Key('heart_rate_bento_card'),
            title: 'Heart Rate',
            icon: Icons.favorite_border_rounded,
            accentColor: AppColors.heartRateRose,
            primaryValue: heartRate != null ? '${heartRate!.bpm} bpm' : '--',
            subtitle: heartRate != null
                ? '${heartRate!.contextLabel} · ${heartRate!.measuredAtLabel}'
                : 'No record yet',
            footer: heartRate != null ? 'Latest reading' : 'Add reading',
          ),
        ),
      ],
    );
  }
}

class _MetricBentoCard extends StatelessWidget {
  const _MetricBentoCard({
    required this.cardKey,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.primaryValue,
    required this.subtitle,
    required this.footer,
  });

  final Key cardKey;
  final String title;
  final IconData icon;
  final Color accentColor;
  final String primaryValue;
  final String subtitle;
  final String footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      key: cardKey,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, color: accentColor, size: 18),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                primaryValue,
                style: AppTheme.metricValueStyle.copyWith(
                  fontSize: 24,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              footer,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
