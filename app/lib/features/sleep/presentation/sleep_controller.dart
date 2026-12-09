import 'package:alcohol_health_app/features/sleep/data/sleep_repository.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SleepController extends AsyncNotifier<List<SleepRecord>> {
  @override
  Future<List<SleepRecord>> build() {
    return ref.watch(sleepRepositoryProvider).listActiveRecords();
  }

  Future<SleepRecord> addSleep({
    required int durationMinutes,
    int? qualityRating,
    String? note,
  }) async {
    final repo = ref.read(sleepRepositoryProvider);
    final created = await repo.addRecord(
      durationMinutes: durationMinutes,
      qualityRating: qualityRating,
      note: note,
    );
    await refresh();
    return created;
  }

  Future<SleepRecord> updateSleep({
    required SleepRecord existing,
    required int durationMinutes,
    int? qualityRating,
    String? note,
  }) async {
    final repo = ref.read(sleepRepositoryProvider);
    final updated = await repo.updateRecord(
      existing: existing,
      durationMinutes: durationMinutes,
      qualityRating: qualityRating,
      note: note,
    );
    await refresh();
    return updated;
  }

  Future<void> deleteSleep(String id) async {
    await ref.read(sleepRepositoryProvider).softDeleteRecord(id);
    await refresh();
  }

  Future<void> refresh() async {
    final updated =
        await ref.read(sleepRepositoryProvider).listActiveRecords();
    if (!ref.mounted) {
      return;
    }
    state = AsyncData(updated);
  }
}

final sleepControllerProvider =
    AsyncNotifierProvider<SleepController, List<SleepRecord>>(
  SleepController.new,
);
