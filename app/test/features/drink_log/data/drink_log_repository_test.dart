import 'package:alcohol_health_app/features/drink_log/data/drink_log_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/drink_log_test_fakes.dart';

void main() {
  group('DrinkLogRepository (Offline-First)', () {
    test('addLog generates UUID, calculates pure alcohol, and marks pending',
        () async {
      final store = InMemoryDrinkLogLocalStore();
      final repo = DrinkLogRepository(localStore: store);

      final created = await repo.addLog(
        drinkName: '  Craft Lager  ',
        category: 'beer',
        volumeMl: 350,
        abvPercent: 5.0,
        note: '  Evening  ',
      );

      expect(created.id.length, 36);
      expect(created.drinkName, 'Craft Lager');
      expect(created.pureAlcoholGrams, 13.81);
      expect(created.note, 'Evening');
      expect(created.syncStatus, 'pending');
      expect(created.isDeleted, isFalse);

      final active = await repo.listActiveLogs();
      expect(active, hasLength(1));
      expect(active.first.id, created.id);
    });

    test('updateLog recalculates pure alcohol and keeps syncStatus pending',
        () async {
      final store = InMemoryDrinkLogLocalStore();
      final repo = DrinkLogRepository(localStore: store);

      final created = await repo.addLog(
        drinkName: 'Beer',
        category: 'beer',
        volumeMl: 350,
        abvPercent: 5.0,
      );

      final updated = await repo.updateLog(
        existing: created,
        drinkName: 'Draft Beer',
        category: 'beer',
        volumeMl: 500,
        abvPercent: 5.0,
      );

      expect(updated.id, created.id);
      expect(updated.drinkName, 'Draft Beer');
      expect(updated.pureAlcoholGrams, 19.73);
      expect(updated.syncStatus, 'pending');
    });

    test('softDeleteLog marks deleted and hides record from active list',
        () async {
      final store = InMemoryDrinkLogLocalStore();
      final repo = DrinkLogRepository(localStore: store);

      final created = await repo.addLog(
        drinkName: 'Wine',
        category: 'wine',
        volumeMl: 150,
        abvPercent: 12.0,
      );

      await repo.softDeleteLog(created.id);

      expect(await repo.listActiveLogs(), isEmpty);
      expect(store.allRawLogs.single.isDeleted, isTrue);
      expect(store.allRawLogs.single.syncStatus, 'pending');
    });

    test('groups todayLogs and lastSevenDaysTrend by local calendar day',
        () async {
      final store = InMemoryDrinkLogLocalStore();
      final repo = DrinkLogRepository(localStore: store);
      final fixedLocalNow = DateTime(2026, 12, 8, 20, 0);

      await repo.addLog(
        drinkName: 'Today Beer',
        category: 'beer',
        volumeMl: 350,
        abvPercent: 5.0,
        consumedAt: fixedLocalNow.subtract(const Duration(hours: 1)),
      );
      await repo.addLog(
        drinkName: 'Yesterday Wine',
        category: 'wine',
        volumeMl: 150,
        abvPercent: 12.0,
        consumedAt: fixedLocalNow.subtract(const Duration(days: 1)),
      );

      final active = await repo.listActiveLogs();
      final today = DrinkLogRepository.todayLogs(active, now: fixedLocalNow);
      expect(today, hasLength(1));
      expect(today.first.drinkName, 'Today Beer');
      expect(DrinkLogRepository.totalPureAlcoholGrams(today), 13.81);

      final trend = DrinkLogRepository.lastSevenDaysTrend(
        active,
        now: fixedLocalNow,
      );
      expect(trend, hasLength(7));
      expect(trend.last.isToday, isTrue);
      expect(trend.last.pureAlcoholGrams, 13.81);
      expect(trend[5].pureAlcoholGrams, 14.2);
    });
  });
}
