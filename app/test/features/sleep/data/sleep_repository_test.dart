import 'package:alcohol_health_app/features/sleep/data/sleep_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/health_test_fakes.dart';

void main() {
  group('SleepRepository (Offline-First)', () {
    test('addRecord generates UUID, computes window, and marks pending',
        () async {
      final store = InMemorySleepLocalStore();
      final repo = SleepRepository(localStore: store);

      final created = await repo.addRecord(
        durationMinutes: 440,
        qualityRating: 4,
        note: '  Restful  ',
      );

      expect(created.id.length, 36);
      expect(created.durationMinutes, 440);
      expect(created.formattedDuration, '7h 20m');
      expect(created.qualityRating, 4);
      expect(created.note, 'Restful');
      expect(created.syncStatus, 'pending');
      expect(await repo.listActiveRecords(), hasLength(1));
    });

    test('rejects invalid duration or quality rating', () {
      final repo = SleepRepository(localStore: InMemorySleepLocalStore());

      expect(() => repo.addRecord(durationMinutes: 0), throwsArgumentError);
      expect(() => repo.addRecord(durationMinutes: 1500), throwsArgumentError);
      expect(
        () => repo.addRecord(durationMinutes: 420, qualityRating: 6),
        throwsArgumentError,
      );
    });

    test('softDeleteRecord hides record from active list', () async {
      final store = InMemorySleepLocalStore();
      final repo = SleepRepository(localStore: store);

      final created = await repo.addRecord(durationMinutes: 420);
      await repo.softDeleteRecord(created.id);

      expect(await repo.listActiveRecords(), isEmpty);
      expect(store.allRawRecords.single.isDeleted, isTrue);
    });
  });
}
