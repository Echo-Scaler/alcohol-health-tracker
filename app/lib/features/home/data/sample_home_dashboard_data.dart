import 'package:alcohol_health_app/features/home/domain/home_dashboard_models.dart';

/// Sample-only dashboard datasets for Phase 04 initial UI.
///
/// Does not call the Laravel API or SQLite yet.
abstract final class SampleHomeDashboardData {
  static HomeDashboardData populated() {
    const todayDrinks = [
      SampleDrinkEntry(
        id: 'sample-1',
        name: 'Craft Lager',
        category: 'Beer',
        volumeMl: 350,
        abvPercent: 5.0,
        consumedAtLabel: '19:20',
      ),
      SampleDrinkEntry(
        id: 'sample-2',
        name: 'Pinot Noir',
        category: 'Wine',
        volumeMl: 150,
        abvPercent: 12.0,
        consumedAtLabel: '20:45',
      ),
    ];

    return const HomeDashboardData(
      dateLabel: 'Today · Sample Preview',
      todayDrinks: todayDrinks,
      weeklyTrend: [
        DailyAlcoholPoint(dayLabel: 'Mon', pureAlcoholGrams: 0.0),
        DailyAlcoholPoint(dayLabel: 'Tue', pureAlcoholGrams: 13.81),
        DailyAlcoholPoint(dayLabel: 'Wed', pureAlcoholGrams: 0.0),
        DailyAlcoholPoint(dayLabel: 'Thu', pureAlcoholGrams: 20.5),
        DailyAlcoholPoint(dayLabel: 'Fri', pureAlcoholGrams: 34.2),
        DailyAlcoholPoint(dayLabel: 'Sat', pureAlcoholGrams: 14.2),
        DailyAlcoholPoint(
          dayLabel: 'Sun',
          pureAlcoholGrams: 28.01,
          isToday: true,
        ),
      ],
      sleep: SampleSleepSummary(
        durationMinutes: 440,
        bedtimeLabel: '23:30',
        wakeTimeLabel: '06:50',
        qualityRating: 4,
      ),
      heartRate: SampleHeartRateSummary(
        bpm: 62,
        contextLabel: 'Resting',
        measuredAtLabel: '07:05',
      ),
    );
  }

  static HomeDashboardData empty() {
    return const HomeDashboardData(
      dateLabel: 'Today · Sample Preview',
      todayDrinks: [],
      weeklyTrend: [
        DailyAlcoholPoint(dayLabel: 'Mon', pureAlcoholGrams: 0.0),
        DailyAlcoholPoint(dayLabel: 'Tue', pureAlcoholGrams: 0.0),
        DailyAlcoholPoint(dayLabel: 'Wed', pureAlcoholGrams: 0.0),
        DailyAlcoholPoint(dayLabel: 'Thu', pureAlcoholGrams: 0.0),
        DailyAlcoholPoint(dayLabel: 'Fri', pureAlcoholGrams: 0.0),
        DailyAlcoholPoint(dayLabel: 'Sat', pureAlcoholGrams: 0.0),
        DailyAlcoholPoint(
          dayLabel: 'Sun',
          pureAlcoholGrams: 0.0,
          isToday: true,
        ),
      ],
    );
  }
}
