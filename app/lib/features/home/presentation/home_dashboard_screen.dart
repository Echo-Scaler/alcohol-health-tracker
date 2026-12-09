import 'package:alcohol_health_app/core/config/health_constants.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/auth/presentation/auth_controller.dart';
import 'package:alcohol_health_app/features/check_in/data/check_in_repository.dart';
import 'package:alcohol_health_app/features/check_in/domain/daily_check_in.dart';
import 'package:alcohol_health_app/features/check_in/presentation/check_in_controller.dart';
import 'package:alcohol_health_app/features/check_in/presentation/widgets/daily_check_in_bento_card.dart';
import 'package:alcohol_health_app/features/check_in/presentation/widgets/quick_check_in_sheet.dart';
import 'package:alcohol_health_app/features/demo/demo_data_seeder.dart';
import 'package:alcohol_health_app/features/drink_log/data/drink_log_repository.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/drink_log_controller.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/widgets/quick_add_drink_sheet.dart';
import 'package:alcohol_health_app/features/goals/presentation/goal_controller.dart';
import 'package:alcohol_health_app/features/goals/presentation/widgets/goal_editor_sheet.dart';
import 'package:alcohol_health_app/features/goals/presentation/widgets/goal_progress_bento_card.dart';
import 'package:alcohol_health_app/features/heart_rate/presentation/heart_rate_controller.dart';
import 'package:alcohol_health_app/features/heart_rate/presentation/widgets/quick_add_heart_rate_sheet.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/alcohol_hero_card.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/health_bento_row.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/home_dashboard_skeleton.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/today_drink_list_section.dart';
import 'package:alcohol_health_app/features/insights/domain/health_insights_analyzer.dart';
import 'package:alcohol_health_app/features/insights/presentation/widgets/personal_insights_bento_card.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:alcohol_health_app/features/sleep/presentation/sleep_controller.dart';
import 'package:alcohol_health_app/features/sleep/presentation/widgets/quick_add_sleep_sheet.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/sync/presentation/sync_controller.dart';
import 'package:alcohol_health_app/features/sync/presentation/widgets/sync_status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  static String _formattedTodayLabel() {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now().toLocal();
    return 'Today · ${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final drinkLogsAsync = ref.watch(drinkLogControllerProvider);
    final sleepAsync = ref.watch(sleepControllerProvider);
    final heartRateAsync = ref.watch(heartRateControllerProvider);
    final goalAsync = ref.watch(goalControllerProvider);
    final checkInsAsync = ref.watch(checkInControllerProvider);
    final user = authState.user;
    final standardDrinkUnit =
        user?.effectiveStandardDrinkG ?? HealthConstants.standardDrinkGrams;
    final theme = Theme.of(context);

    final latestSleep = sleepAsync.maybeWhen(
      data: (items) => items.isNotEmpty ? items.first : null,
      orElse: () => null,
    );
    final latestHeartRate = heartRateAsync.maybeWhen(
      data: (items) => items.isNotEmpty ? items.first : null,
      orElse: () => null,
    );

    final initialLetter = (user?.name.trim().isNotEmpty ?? false)
        ? user!.name.trim().substring(0, 1).toUpperCase()
        : 'H';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              key: const Key('home_user_avatar'),
              radius: 18,
              backgroundColor: AppColors.primaryBotanical.withValues(alpha: 0.14),
              backgroundImage: user?.avatarUrl != null
                  ? NetworkImage(user!.avatarUrl!)
                  : null,
              child: user?.avatarUrl == null
                  ? Text(
                      initialLetter,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.primaryBotanical,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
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
                    user?.age != null
                        ? 'Age ${user!.age} · Personal Wellness Log'
                        : 'Personal Alcohol & Health Log',
                    key: const Key('home_header_subtitle'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          const SyncStatusPill(),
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
        child: RefreshIndicator(
          onRefresh: () => ref.read(syncControllerProvider.notifier).syncNow(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.dockClearance + 96,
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
                      EditorialKicker(_formattedTodayLabel()),
                      const SizedBox(height: AppSpacing.sm),
                      AlcoholHeroCard(
                        pureAlcoholGrams: todayPureAlcohol,
                        standardDrinks: todayStandardDrinks,
                        standardDrinkUnitGrams: standardDrinkUnit,
                        weeklyTrend: weeklyTrend,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      HealthBentoRow(
                        latestSleep: latestSleep,
                        latestHeartRate: latestHeartRate,
                        onSleepTap: () => showQuickAddSleepSheet(context),
                        onHeartRateTap: () =>
                            showQuickAddHeartRateSheet(context),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      GoalProgressBentoCard(
                        goal: goalAsync.asData?.value,
                        drinkLogs: allLogs,
                        standardDrinkUnitGrams: standardDrinkUnit,
                        onEditPressed: () => showGoalEditorSheet(
                          context,
                          existingGoal: goalAsync.asData?.value,
                        ),
                        onTogglePausePressed: () => ref
                            .read(goalControllerProvider.notifier)
                            .togglePause(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DailyCheckInBentoCard(
                        todayCheckIn: CheckInRepository.findTodayCheckIn(
                          checkInsAsync.asData?.value ??
                              const <DailyCheckIn>[],
                        ),
                        onCheckInPressed: () => showQuickCheckInSheet(
                          context,
                          existingCheckIn: CheckInRepository.findTodayCheckIn(
                            checkInsAsync.asData?.value ??
                                const <DailyCheckIn>[],
                          ),
                          defaultAlcoholFreeDay: todayDrinks.isEmpty,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PersonalInsightsBentoCard(
                        insights: HealthInsightsAnalyzer.analyze(
                          drinkLogs: allLogs,
                          sleepRecords:
                              sleepAsync.asData?.value ?? const <SleepRecord>[],
                          heartRateRecords: heartRateAsync.asData?.value ??
                              const <HeartRateRecord>[],
                          standardDrinkUnitGrams: standardDrinkUnit,
                        ),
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
                      if (allLogs.isEmpty &&
                          latestSleep == null &&
                          latestHeartRate == null) ...[
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton.icon(
                          key: const Key('home_load_demo_data_button'),
                          onPressed: () => ref
                              .read(demoDataSeederProvider)
                              .loadSevenDayDemoData(),
                          icon: const Icon(Icons.auto_graph_rounded, size: 18),
                          label: const Text('Load 7-Day Demo Data'),
                        ),
                      ],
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
    ),
    );
  }
}
