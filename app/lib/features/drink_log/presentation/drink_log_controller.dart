import 'package:alcohol_health_app/features/drink_log/data/drink_log_repository.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DrinkLogController extends AsyncNotifier<List<DrinkLog>> {
  @override
  Future<List<DrinkLog>> build() {
    return ref.watch(drinkLogRepositoryProvider).listActiveLogs();
  }

  Future<DrinkLog> addDrink({
    required String drinkName,
    required String category,
    required int volumeMl,
    required double abvPercent,
    int quantity = 1,
    String unitLabel = 'serving',
    double? costAmount,
    DateTime? consumedAt,
    String? note,
  }) async {
    final repo = ref.read(drinkLogRepositoryProvider);
    final created = await repo.addLog(
      drinkName: drinkName,
      category: category,
      volumeMl: volumeMl,
      quantity: quantity,
      unitLabel: unitLabel,
      abvPercent: abvPercent,
      costAmount: costAmount,
      consumedAt: consumedAt,
      note: note,
    );
    await _reload();
    return created;
  }

  Future<List<DrinkLog>> addMultipleDrinks(
    List<({
      String drinkName,
      String category,
      int volumeMl,
      int quantity,
      String unitLabel,
      double abvPercent,
      double? costAmount,
      String? note,
    })> items,
  ) async {
    final repo = ref.read(drinkLogRepositoryProvider);
    final nowUtc = DateTime.now().toUtc();
    final created = <DrinkLog>[];
    for (final item in items) {
      created.add(
        await repo.addLog(
          drinkName: item.drinkName,
          category: item.category,
          volumeMl: item.volumeMl,
          quantity: item.quantity,
          unitLabel: item.unitLabel,
          abvPercent: item.abvPercent,
          costAmount: item.costAmount,
          consumedAt: nowUtc,
          note: item.note,
        ),
      );
    }
    await _reload();
    return created;
  }

  Future<DrinkLog> updateDrink({
    required DrinkLog existing,
    required String drinkName,
    required String category,
    required int volumeMl,
    required double abvPercent,
    int? quantity,
    String? unitLabel,
    double? costAmount,
    bool clearCostAmount = false,
    DateTime? consumedAt,
    String? note,
  }) async {
    final repo = ref.read(drinkLogRepositoryProvider);
    final updated = await repo.updateLog(
      existing: existing,
      drinkName: drinkName,
      category: category,
      volumeMl: volumeMl,
      quantity: quantity,
      unitLabel: unitLabel,
      abvPercent: abvPercent,
      costAmount: costAmount,
      clearCostAmount: clearCostAmount,
      consumedAt: consumedAt,
      note: note,
    );
    await _reload();
    return updated;
  }

  Future<void> deleteDrink(String id) async {
    final repo = ref.read(drinkLogRepositoryProvider);
    await repo.softDeleteLog(id);
    await _reload();
  }

  Future<void> refresh() => _reload();

  Future<void> _reload() async {
    final repo = ref.read(drinkLogRepositoryProvider);
    final updated = await repo.listActiveLogs();
    if (!ref.mounted) {
      return;
    }
    state = AsyncData(updated);
  }
}

final drinkLogControllerProvider =
    AsyncNotifierProvider<DrinkLogController, List<DrinkLog>>(
  DrinkLogController.new,
);
