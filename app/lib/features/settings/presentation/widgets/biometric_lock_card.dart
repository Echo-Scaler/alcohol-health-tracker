import 'package:alcohol_health_app/core/l10n/app_strings.dart';
import 'package:alcohol_health_app/core/l10n/locale_controller.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/settings/presentation/app_lock_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BiometricLockCard extends ConsumerWidget {
  const BiometricLockCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings(ref.watch(localeControllerProvider));
    final lockState = ref.watch(appLockControllerProvider);
    final ctrl = ref.read(appLockControllerProvider.notifier);

    return BentoSurface(
      key: const Key('biometric_lock_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.fingerprint_rounded,
                size: 22,
                color: AppColors.primaryBotanical,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.biometricLockTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      strings.biometricLockSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                key: const Key('biometric_lock_switch'),
                value: lockState.isEnabled,
                onChanged: (v) {
                  HapticFeedback.selectionClick();
                  ctrl.setEnabled(v);
                },
              ),
            ],
          ),
          if (lockState.isEnabled) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              key: const Key('biometric_lock_now_button'),
              onPressed: () {
                HapticFeedback.lightImpact();
                ctrl.lockNow();
              },
              icon: const Icon(Icons.lock_outline_rounded, size: 18),
              label: Text(strings.lockNowButton),
            ),
          ],
        ],
      ),
    );
  }
}
