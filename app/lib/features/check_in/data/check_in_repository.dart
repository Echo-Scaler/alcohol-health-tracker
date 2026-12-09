import 'package:alcohol_health_app/features/check_in/data/check_in_local_store.dart';
import 'package:alcohol_health_app/features/check_in/domain/daily_check_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class CheckInRepository {
  CheckInRepository({required this.localStore});

  final CheckInLocalStore localStore;
  static const Uuid _uuid = Uuid();

  static String formatDateKey(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DailyCheckIn? findTodayCheckIn(
    List<DailyCheckIn> items, {
    DateTime? referenceNow,
  }) {
    final key = formatDateKey(referenceNow ?? DateTime.now());
    for (final item in items) {
      if (!item.isDeleted && item.checkInDate == key) {
        return item;
      }
    }
    return null;
  }

  Future<List<DailyCheckIn>> fetchActiveCheckIns() {
    return localStore.fetchActiveCheckIns();
  }

  Future<DailyCheckIn> saveCheckIn({
    String? existingId,
    DateTime? existingCreatedAt,
    required String checkInDate,
    required int mood,
    required int stressLevel,
    required int energyLevel,
    required int anxietyLevel,
    required bool isAlcoholFreeDay,
    String? note,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    final trimmedNote = note?.trim();
    final record = DailyCheckIn(
      id: existingId ?? _uuid.v4(),
      checkInDate: checkInDate,
      mood: mood.clamp(1, 5),
      stressLevel: stressLevel.clamp(1, 5),
      energyLevel: energyLevel.clamp(1, 5),
      anxietyLevel: anxietyLevel.clamp(1, 5),
      isAlcoholFreeDay: isAlcoholFreeDay,
      note: (trimmedNote != null && trimmedNote.isNotEmpty)
          ? trimmedNote
          : null,
      syncStatus: 'pending',
      isDeleted: false,
      createdAt: existingCreatedAt ?? nowUtc,
      updatedAt: nowUtc,
    );

    await localStore.upsertCheckIn(record);
    return record;
  }

  Future<void> deleteCheckIn(String id) {
    return localStore.markDeleted(
      id: id,
      updatedAtUtc: DateTime.now().toUtc(),
    );
  }
}

final checkInRepositoryProvider = Provider<CheckInRepository>((ref) {
  return CheckInRepository(
    localStore: ref.watch(checkInLocalStoreProvider),
  );
});
