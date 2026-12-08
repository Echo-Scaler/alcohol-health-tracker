import 'package:alcohol_health_app/core/config/health_constants.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/auth/presentation/auth_controller.dart';
import 'package:alcohol_health_app/features/home/presentation/home_dashboard_provider.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/alcohol_hero_card.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/health_bento_row.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/home_dashboard_skeleton.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/today_drink_list_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  void _showLogDrinkPreview(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Quick drink logging will be connected in Phase 06.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final dashboardAsync = ref.watch(homeDashboardProvider);
    final user = authState.user;
    final standardDrinkUnit =
        user?.effectiveStandardDrinkG ?? HealthConstants.standardDrinkGrams;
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
        onPressed: () => _showLogDrinkPreview(context),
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
              child: dashboardAsync.when(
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
                              .read(homeDashboardProvider.notifier)
                              .reloadSample(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (data) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      data.dateLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AlcoholHeroCard(
                      pureAlcoholGrams: data.todayPureAlcoholGrams,
                      standardDrinks:
                          data.todayStandardDrinks(standardDrinkUnit),
                      standardDrinkUnitGrams: standardDrinkUnit,
                      weeklyTrend: data.weeklyTrend,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    HealthBentoRow(
                      sleep: data.sleep,
                      heartRate: data.heartRate,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TodayDrinkListSection(
                      drinks: data.todayDrinks,
                      onLogDrinkPressed: () => _showLogDrinkPreview(context),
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
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
