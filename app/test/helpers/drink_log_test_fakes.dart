import 'package:alcohol_health_app/features/drink_log/data/drink_log_local_store.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';

class InMemoryDrinkLogLocalStore implements DrinkLogLocalStore {
  InMemoryDrinkLogLocalStore([List<DrinkLog>? initial]) {
    if (initial != null) {
      for (final log in initial) {
        _items[log.id] = log;
      }
    }
  }

  final Map<String, DrinkLog> _items = {};

  List<DrinkLog> get allRawLogs => _items.values.toList();

  @override
  Future<List<DrinkLog>> fetchActiveLogs() async {
    final active = _items.values.where((log) => !log.isDeleted).toList()
      ..sort((a, b) => b.consumedAt.compareTo(a.consumedAt));
    return active;
  }

  @override
  Future<List<DrinkLog>> fetchPendingLogs() async {
    final pending = _items.values
        .where((log) => log.syncStatus == 'pending')
        .toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    return pending;
  }

  @override
  Future<DrinkLog?> findById(String id) async => _items[id];

  @override
  Future<void> upsertLog(DrinkLog log) async {
    _items[log.id] = log;
  }

  @override
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  }) async {
    final existing = _items[id];
    if (existing != null) {
      _items[id] = existing.copyWith(
        isDeleted: true,
        syncStatus: 'pending',
        updatedAt: updatedAtUtc.toUtc(),
      );
    }
  }
}
