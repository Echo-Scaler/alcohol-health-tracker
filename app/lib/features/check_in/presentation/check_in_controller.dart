import 'package:alcohol_health_app/features/check_in/data/check_in_repository.dart';
import 'package:alcohol_health_app/features/check_in/domain/daily_check_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CheckInController extends AsyncNotifier<List<DailyCheckIn>> {
  @override
  Future<List<DailyCheckIn>> build() {
    return ref.read(checkInRepositoryProvider).fetchActiveCheckIns();
  }

  Future<void> refresh() async {
    state = AsyncValue.data(
      await ref.read(checkInRepositoryProvider).fetchActiveCheckIns(),
    );
  }

  Future<void> saveCheckIn({
    DailyCheckIn? existing,
    required String checkInDate,
    required int mood,
    required int stressLevel,
    required int energyLevel,
    required int anxietyLevel,
    required bool isAlcoholFreeDay,
    String? note,
  }) async {
    await ref.read(checkInRepositoryProvider).saveCheckIn(
          existingId: existing?.id,
          existingCreatedAt: existing?.createdAt,
          checkInDate: checkInDate,
          mood: mood,
          stressLevel: stressLevel,
          energyLevel: energyLevel,
          anxietyLevel: anxietyLevel,
          isAlcoholFreeDay: isAlcoholFreeDay,
          note: note,
        );
    await refresh();
  }

  Future<void> deleteCheckIn(String id) async {
    await ref.read(checkInRepositoryProvider).deleteCheckIn(id);
    await refresh();
  }
}

final checkInControllerProvider =
    AsyncNotifierProvider<CheckInController, List<DailyCheckIn>>(
  CheckInController.new,
);
