import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/insights/domain/health_insights.dart';
import 'package:alcohol_health_app/features/insights/presentation/widgets/personal_insights_bento_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'PersonalInsightsBentoCard renders populated comparisons cleanly at 360x780 in Light & Dark',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const populated = HealthInsights(
      todayPureAlcoholGrams: 20.0,
      todayStandardDrinks: 2.0,
      todayHydrationMl: 500,
      alcoholFreeStreakDays: 0,
      drinkNightSleepCount: 2,
      alcoholFreeSleepCount: 3,
      lateNightDrinkCount: 1,
      avgSleepAfterDrinkMinutes: 390,
      avgSleepAlcoholFreeMinutes: 450,
      avgRestingBaselineBpm: 61,
      avgPostDrinkBpm: 73,
    );

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: PersonalInsightsBentoCard(insights: populated),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('insights_hydration_pill')), findsOneWidget);
      expect(find.text('Hydration habit: ~500 ml water'), findsOneWidget);
      expect(
        find.byKey(const Key('insights_sleep_comparison_row')),
        findsOneWidget,
      );
      expect(find.text('-60m'), findsOneWidget);
      expect(find.byKey(const Key('insights_late_drink_note')), findsOneWidget);
      expect(
        find.byKey(const Key('insights_hr_comparison_row')),
        findsOneWidget,
      );
      expect(find.text('+12 bpm'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('PersonalInsightsBentoCard shows helpful empty hint when unpaired',
      (tester) async {
    const empty = HealthInsights(
      todayPureAlcoholGrams: 0,
      todayStandardDrinks: 0,
      todayHydrationMl: 0,
      alcoholFreeStreakDays: 5,
      drinkNightSleepCount: 0,
      alcoholFreeSleepCount: 0,
      lateNightDrinkCount: 0,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: PersonalInsightsBentoCard(insights: empty),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('insights_streak_pill')), findsOneWidget);
    expect(find.byKey(const Key('insights_empty_hint')), findsOneWidget);
  });
}
