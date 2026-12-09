import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_repository.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HeartRateController extends AsyncNotifier<List<HeartRateRecord>> {
  @override
  Future<List<HeartRateRecord>> build() {
    return ref.watch(heartRateRepositoryProvider).listActiveRecords();
  }

  Future<HeartRateRecord> addHeartRate({
    required int bpm,
    required String context,
    String? note,
  }) async {
    final repo = ref.read(heartRateRepositoryProvider);
    final created = await repo.addRecord(
      bpm: bpm,
      context: context,
      note: note,
    );
    await refresh();
    return created;
  }

  Future<HeartRateRecord> updateHeartRate({
    required HeartRateRecord existing,
    required int bpm,
    required String context,
    String? note,
  }) async {
    final repo = ref.read(heartRateRepositoryProvider);
    final updated = await repo.updateRecord(
      existing: existing,
      bpm: bpm,
      context: context,
      note: note,
    );
    await refresh();
    return updated;
  }

  Future<void> deleteHeartRate(String id) async {
    await ref.read(heartRateRepositoryProvider).softDeleteRecord(id);
    await refresh();
  }

  Future<void> refresh() async {
    final updated =
        await ref.read(heartRateRepositoryProvider).listActiveRecords();
    if (!ref.mounted) {
      return;
    }
    state = AsyncData(updated);
  }
}

final heartRateControllerProvider =
    AsyncNotifierProvider<HeartRateController, List<HeartRateRecord>>(
  HeartRateController.new,
);
