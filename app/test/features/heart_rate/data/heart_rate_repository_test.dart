import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/health_test_fakes.dart';

void main() {
  group('HeartRateRepository (Offline-First)', () {
    test('addRecord generates UUID, saves BPM/context, and marks pending',
        () async {
      final store = InMemoryHeartRateLocalStore();
      final repo = HeartRateRepository(localStore: store);

      final created = await repo.addRecord(
        bpm: 62,
        context: 'resting',
        note: 'Morning reading',
      );

      expect(created.id.length, 36);
      expect(created.bpm, 62);
      expect(created.context, 'resting');
      expect(created.syncStatus, 'pending');
      expect(await repo.listActiveRecords(), hasLength(1));
    });

    test('rejects out-of-range BPM or invalid context', () {
      final repo =
          HeartRateRepository(localStore: InMemoryHeartRateLocalStore());

      expect(
        () => repo.addRecord(bpm: 20, context: 'resting'),
        throwsArgumentError,
      );
      expect(
        () => repo.addRecord(bpm: 260, context: 'resting'),
        throwsArgumentError,
      );
      expect(
        () => repo.addRecord(bpm: 65, context: 'invalid'),
        throwsArgumentError,
      );
    });

    test('softDeleteRecord hides record from active list', () async {
      final store = InMemoryHeartRateLocalStore();
      final repo = HeartRateRepository(localStore: store);

      final created = await repo.addRecord(bpm: 64, context: 'waking');
      await repo.softDeleteRecord(created.id);

      expect(await repo.listActiveRecords(), isEmpty);
      expect(store.allRawRecords.single.isDeleted, isTrue);
    });
  });
}
