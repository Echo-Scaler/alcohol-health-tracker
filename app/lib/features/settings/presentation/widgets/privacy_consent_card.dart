import 'package:alcohol_health_app/core/l10n/app_strings.dart';
import 'package:alcohol_health_app/core/l10n/locale_controller.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/settings/presentation/privacy_consent_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PrivacyConsentCard extends ConsumerWidget {
  const PrivacyConsentCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings(ref.watch(localeControllerProvider));
    final consent = ref.watch(privacyConsentControllerProvider);
    final ctrl = ref.read(privacyConsentControllerProvider.notifier);

    final acceptedAt = consent.acceptedAtUtc?.toLocal();
    final statusText = consent.isAccepted && acceptedAt != null
        ? 'Accepted (${consent.version}) · ${acceptedAt.year}-${acceptedAt.month.toString().padLeft(2, '0')}-${acceptedAt.day.toString().padLeft(2, '0')}'
        : 'Not yet confirmed';

    return BentoSurface(
      key: const Key('privacy_consent_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.privacyConsentTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                consent.isAccepted
                    ? Icons.verified_user_rounded
                    : Icons.shield_outlined,
                size: 20,
                color: consent.isAccepted
                    ? AppColors.primaryTeal
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            strings.privacyConsentBody,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            statusText,
            key: const Key('privacy_consent_status_text'),
            style: theme.textTheme.labelSmall?.copyWith(
              color: consent.isAccepted
                  ? AppColors.primaryTeal
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Anonymous crash & quality telemetry',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Health logs are never sent to analytics',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Switch(
                key: const Key('privacy_analytics_switch'),
                value: consent.analyticsOptIn,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  ctrl.setAnalyticsOptIn(v);
                },
              ),
            ],
          ),
          if (!consent.isAccepted) ...[
            const SizedBox(height: AppSpacing.xs),
            FilledButton.tonal(
              key: const Key('confirm_privacy_consent_button'),
              onPressed: () {
                HapticFeedback.lightImpact();
                ctrl.confirmConsent();
              },
              child: Text(strings.acceptConsentButton),
            ),
          ],
        ],
      ),
    );
  }
}
