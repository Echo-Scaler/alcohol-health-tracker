import 'package:alcohol_health_app/core/config/health_constants.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/auth/presentation/auth_controller.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_repository.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/drink_log_controller.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/widgets/quick_add_drink_sheet.dart';
import 'package:alcohol_health_app/features/home/data/sample_home_dashboard_data.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/alcohol_hero_card.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/health_bento_row.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/home_dashboard_skeleton.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/today_drink_list_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final drinkLogsAsync = ref.watch(drinkLogControllerProvider);
    final user = authState.user;
    final standardDrinkUnit =
        user?.effectiveStandardDrinkG ?? HealthConstants.standardDrinkGrams;
    final sampleHealth = SampleHomeDashboardData.populated();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user != null ? 'Hello, ${user.name}' : 'Health Overview',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Personal Alcohol & Health Log',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('sign_out_icon_button'),
            tooltip: 'Sign Out',
            onPressed: authState.isSubmitting
                ? null
                : () => ref.read(authControllerProvider.notifier).logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('log_drink_fab'),
        onPressed: () => showQuickAddDrinkSheet(
          context,
          standardDrinkUnitGrams: standardDrinkUnit,
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Drink'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            96,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: drinkLogsAsync.when(
                loading: () => const HomeDashboardSkeleton(),
                error: (error, _) => Card(
                  key: const Key('home_dashboard_error_card'),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: theme.colorScheme.error,
                          size: 32,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Unable to load dashboard',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          error.toString(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FilledButton(
                          key: const Key('home_dashboard_retry_button'),
                          onPressed: () => ref
                              .read(drinkLogControllerProvider.notifier)
                              .refresh(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (allLogs) {
                  final todayDrinks = DrinkLogRepository.todayLogs(allLogs);
                  final todayPureAlcohol =
                      DrinkLogRepository.totalPureAlcoholGrams(todayDrinks);
                  final todayStandardDrinks =
                      AlcoholCalculator.calculateStandardDrinks(
                    pureAlcoholGrams: todayPureAlcohol,
                    standardDrinkGrams: standardDrinkUnit,
                  );
                  final weeklyTrend =
                      DrinkLogRepository.lastSevenDaysTrend(allLogs);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Today · Offline Local Log',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AlcoholHeroCard(
                        pureAlcoholGrams: todayPureAlcohol,
                        standardDrinks: todayStandardDrinks,
                        standardDrinkUnitGrams: standardDrinkUnit,
                        weeklyTrend: weeklyTrend,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      HealthBentoRow(
                        sleep: sampleHealth.sleep,
                        heartRate: sampleHealth.heartRate,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TodayDrinkListSection(
                        drinks: todayDrinks,
                        onLogDrinkPressed: () => showQuickAddDrinkSheet(
                          context,
                          standardDrinkUnitGrams: standardDrinkUnit,
                        ),
                        onDrinkTap: (drink) => showQuickAddDrinkSheet(
                          context,
                          standardDrinkUnitGrams: standardDrinkUnit,
                          existingLog: drink,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Personal tracking summary only — not medical advice or a safety verdict.',
                        key: const Key('non_medical_disclaimer'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
