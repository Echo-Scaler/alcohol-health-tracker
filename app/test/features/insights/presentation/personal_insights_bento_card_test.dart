import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/insights/domain/health_insights.dart';
import 'package:alcohol_health_app/features/insights/presentation/widgets/personal_insights_bento_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'PersonalInsightsBentoCard toggles Today <-> 7-Day and expands formula explanation at 360x780',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const insights = HealthInsights(
      alcoholFreeStreakDays: 0,
      standardDrinkUnitGrams: 10.0,
      daily: DailyInsightSnapshot(
        pureAlcoholGrams: 20.0,
        standardDrinks: 2.0,
        drinkCount: 1,
        hydrationReminderMl: 500,
        isHydrationCapped: false,
        sleepMinutes: 450,
        latestHeartRateBpm: 61,
        latestHeartRateContext: 'resting',
        explanation: 'Today: 20.0 g (2.0 WHO drinks).',
      ),
      weekly: WeeklyInsightSnapshot(
        totalPureAlcoholGrams: 40.0,
        totalStandardDrinks: 4.0,
        alcoholFreeDays: 5,
        drinkLogCount: 2,
        avgSleepMinutes: 420,
        avgSleepAfterDrinkMinutes: 390,
        avgSleepAlcoholFreeMinutes: 450,
        drinkNightSleepCount: 1,
        alcoholFreeSleepCount: 1,
        lateNightDrinkCount: 1,
        avgHeartRateBpm: 65,
        avgRestingBaselineBpm: 61,
        avgPostDrinkBpm: 73,
        explanation: 'Last 7d: 40.0 g (4.0 WHO drinks) with 5/7 alcohol-free days.',
      ),
    );

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: PersonalInsightsBentoCard(
                key: ValueKey(theme.brightness),
                insights: insights,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Today view by default
      expect(find.byKey(const Key('insights_today_metrics')), findsOneWidget);
      expect(find.byKey(const Key('insights_hydration_pill')), findsOneWidget);
      expect(find.text('Hydration habit: ~500 ml water'), findsOneWidget);

      // Switch to 7-Day view
      await tester.tap(find.text('7-Day'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('insights_weekly_metrics')), findsOneWidget);
      expect(
        find.byKey(const Key('insights_sleep_comparison_row')),
        findsOneWidget,
      );
      expect(find.text('-60m'), findsOneWidget);
      expect(find.text('+12 bpm'), findsOneWidget);

      // Expand "How it's calculated"
      final formulaToggle = find.byKey(const Key('insights_formula_toggle'));
      await tester.ensureVisible(formulaToggle);
      await tester.tap(formulaToggle);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('insights_formula_details')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
