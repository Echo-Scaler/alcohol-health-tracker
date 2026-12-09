import 'package:alcohol_health_app/core/l10n/app_strings.dart';
import 'package:alcohol_health_app/core/l10n/locale_controller.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LanguageSelectorCard extends ConsumerWidget {
  const LanguageSelectorCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentLocale = ref.watch(localeControllerProvider);
    final strings = AppStrings(currentLocale);

    return BentoSurface(
      key: const Key('language_selector_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.languageTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: AppStrings.supported.map((entry) {
              return ChoiceChip(
                key: Key('locale_chip_${entry.code}'),
                label: Text(entry.label),
                selected: currentLocale == entry.code,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  ref
                      .read(localeControllerProvider.notifier)
                      .setLocale(entry.code);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
