import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:flutter/material.dart';

class HealthBentoRow extends StatelessWidget {
  const HealthBentoRow({
    super.key,
    this.latestSleep,
    this.latestHeartRate,
    this.onSleepTap,
    this.onHeartRateTap,
  });

  final SleepRecord? latestSleep;
  final HeartRateRecord? latestHeartRate;
  final VoidCallback? onSleepTap;
  final VoidCallback? onHeartRateTap;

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
            primaryValue: latestSleep?.formattedDuration ?? '--',
            subtitle: latestSleep?.formattedLocalWindow ?? 'Tap to log sleep',
            footer: latestSleep?.qualityRating != null
                ? 'Quality ${latestSleep!.qualityRating}/5'
                : (latestSleep != null ? 'Latest log' : '+ Add sleep'),
            onTap: onSleepTap,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _MetricBentoCard(
            cardKey: const Key('heart_rate_bento_card'),
            title: 'Heart Rate',
            icon: Icons.favorite_border_rounded,
            accentColor: AppColors.heartRateRose,
            primaryValue:
                latestHeartRate != null ? '${latestHeartRate!.bpm} bpm' : '--',
            subtitle: latestHeartRate != null
                ? '${HeartRateContexts.label(latestHeartRate!.context)} · ${latestHeartRate!.formattedLocalTime}'
                : 'Tap to log BPM',
            footer: latestHeartRate != null ? 'Latest reading' : '+ Add BPM',
            onTap: onHeartRateTap,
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
    this.onTap,
  });

  final Key cardKey;
  final String title;
  final IconData icon;
  final Color accentColor;
  final String primaryValue;
  final String subtitle;
  final String footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BentoSurface(
      key: cardKey,
      radius: AppRadii.card,
      accentTint: accentColor,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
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
                fontSize: 26,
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
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              footer,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
