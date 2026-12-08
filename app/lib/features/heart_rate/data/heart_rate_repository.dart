import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class HeartRateRepository {
  HeartRateRepository({
    required this.localStore,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final HeartRateLocalStore localStore;
  final Uuid _uuid;

  Future<List<HeartRateRecord>> listActiveRecords() {
    return localStore.fetchActiveRecords();
  }

  Future<HeartRateRecord> addRecord({
    required int bpm,
    required String context,
    DateTime? measuredAt,
    String? note,
  }) async {
    if (bpm < 30 || bpm > 250) {
      throw ArgumentError.value(bpm, 'bpm', 'BPM must be between 30 and 250.');
    }
    if (!HeartRateContexts.all.contains(context)) {
      throw ArgumentError.value(context, 'context', 'Invalid context.');
    }

    final nowUtc = DateTime.now().toUtc();
    final trimmedNote = note?.trim();

    final record = HeartRateRecord(
      id: _uuid.v4(),
      bpm: bpm,
      context: context,
      measuredAt: (measuredAt ?? nowUtc).toUtc(),
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      syncStatus: 'pending',
      isDeleted: false,
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

    await localStore.upsertRecord(record);
    return record;
  }

  Future<void> softDeleteRecord(String id) {
    return localStore.markDeleted(
      id: id,
      updatedAtUtc: DateTime.now().toUtc(),
    );
  }
}

final heartRateRepositoryProvider = Provider<HeartRateRepository>((ref) {
  return HeartRateRepository(
    localStore: ref.watch(heartRateLocalStoreProvider),
  );
});
