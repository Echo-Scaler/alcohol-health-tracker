import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/check_in/domain/daily_check_in.dart';
import 'package:flutter/material.dart';

class DailyCheckInBentoCard extends StatelessWidget {
  const DailyCheckInBentoCard({
    super.key,
    required this.todayCheckIn,
    required this.onCheckInPressed,
  });

  final DailyCheckIn? todayCheckIn;
  final VoidCallback onCheckInPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final checkIn = todayCheckIn;

    if (checkIn == null) {
      return BentoSurface(
        key: const Key('daily_checkin_empty_card'),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.sleepIndigo.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadii.control),
              ),
              child: const Icon(
                Icons.self_improvement_rounded,
                color: AppColors.sleepIndigo,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const EditorialKicker('DAILY CHECK-IN'),
                  const SizedBox(height: 2),
                  Text(
                    'How are your mood, stress & energy today?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.tonal(
              key: const Key('open_checkin_cta_button'),
              onPressed: onCheckInPressed,
              child: const Text('Check In'),
            ),
          ],
        ),
      );
    }

    return BentoSurface(
      key: const Key('daily_checkin_summary_card'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: EditorialKicker('TODAY’S CHECK-IN')),
              if (checkIn.isAlcoholFreeDay)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBotanical.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Alcohol-Free Day',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.primaryBotanical,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              IconButton(
                key: const Key('edit_checkin_icon_button'),
                tooltip: 'Edit Check-In',
                onPressed: onCheckInPressed,
                icon: const Icon(Icons.edit_outlined, size: 18),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CheckInPill(
                label: 'Mood',
                value: '${checkIn.mood}/5',
                detail: DailyCheckIn.moodLabel(checkIn.mood),
                color: AppColors.primaryBotanical,
              ),
              _CheckInPill(
                label: 'Stress',
                value: '${checkIn.stressLevel}/5',
                detail: DailyCheckIn.stressLabel(checkIn.stressLevel),
                color: AppColors.alcoholAmber,
              ),
              _CheckInPill(
                label: 'Energy',
                value: '${checkIn.energyLevel}/5',
                detail: DailyCheckIn.energyLabel(checkIn.energyLevel),
                color: AppColors.primaryTeal,
              ),
              _CheckInPill(
                label: 'Anxiety',
                value: '${checkIn.anxietyLevel}/5',
                detail: DailyCheckIn.anxietyLabel(checkIn.anxietyLevel),
                color: AppColors.sleepIndigo,
              ),
            ],
          ),
          if (checkIn.note != null && checkIn.note!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '“${checkIn.note!}”',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CheckInPill extends StatelessWidget {
  const _CheckInPill({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Text(
        '$label $value · $detail',
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
