import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class SleepRepository {
  SleepRepository({
    required this.localStore,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final SleepLocalStore localStore;
  final Uuid _uuid;

  Future<List<SleepRecord>> listActiveRecords() {
    return localStore.fetchActiveRecords();
  }

  Future<SleepRecord> addRecord({
    required int durationMinutes,
    DateTime? sleepEndAt,
    int? qualityRating,
    String? note,
  }) async {
    if (durationMinutes < 1 || durationMinutes > 1440) {
      throw ArgumentError.value(
        durationMinutes,
        'durationMinutes',
        'Sleep duration must be between 1 and 1440 minutes.',
      );
    }
    if (qualityRating != null && (qualityRating < 1 || qualityRating > 5)) {
      throw ArgumentError.value(
        qualityRating,
        'qualityRating',
        'Quality rating must be between 1 and 5.',
      );
    }

    final nowUtc = DateTime.now().toUtc();
    final endUtc = (sleepEndAt ?? nowUtc).toUtc();
    final startUtc = endUtc.subtract(Duration(minutes: durationMinutes));
    final trimmedNote = note?.trim();

    final record = SleepRecord(
      id: _uuid.v4(),
      sleepStartAt: startUtc,
      sleepEndAt: endUtc,
      durationMinutes: durationMinutes,
      qualityRating: qualityRating,
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      syncStatus: 'pending',
      isDeleted: false,
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

    await localStore.upsertRecord(record);
    return record;
  }

  Future<SleepRecord> updateRecord({
    required SleepRecord existing,
    required int durationMinutes,
    int? qualityRating,
    String? note,
  }) async {
    if (durationMinutes < 1 || durationMinutes > 1440) {
      throw ArgumentError.value(
        durationMinutes,
        'durationMinutes',
        'Sleep duration must be between 1 and 1440 minutes.',
      );
    }
    if (qualityRating != null && (qualityRating < 1 || qualityRating > 5)) {
      throw ArgumentError.value(
        qualityRating,
        'qualityRating',
        'Quality rating must be between 1 and 5.',
      );
    }

    final nowUtc = DateTime.now().toUtc();
    final endUtc = existing.sleepEndAt.toUtc();
    final startUtc = endUtc.subtract(Duration(minutes: durationMinutes));
    final trimmedNote = note?.trim();

    final updated = existing.copyWith(
      sleepStartAt: startUtc,
      sleepEndAt: endUtc,
      durationMinutes: durationMinutes,
      qualityRating: qualityRating,
      clearQuality: qualityRating == null,
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      clearNote: trimmedNote == null || trimmedNote.isEmpty,
      syncStatus: 'pending',
      updatedAt: nowUtc,
    );

    await localStore.upsertRecord(updated);
    return updated;
  }

  Future<void> softDeleteRecord(String id) {
    return localStore.markDeleted(
      id: id,
      updatedAtUtc: DateTime.now().toUtc(),
    );
  }
}

final sleepRepositoryProvider = Provider<SleepRepository>((ref) {
  return SleepRepository(
    localStore: ref.watch(sleepLocalStoreProvider),
  );
});
