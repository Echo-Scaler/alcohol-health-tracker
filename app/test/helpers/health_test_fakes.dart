import 'package:alcohol_health_app/features/heart_rate/data/heart_rate_local_store.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/sleep/data/sleep_local_store.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';

class InMemorySleepLocalStore implements SleepLocalStore {
  InMemorySleepLocalStore([List<SleepRecord>? initial]) {
    if (initial != null) {
      for (final item in initial) {
        _items[item.id] = item;
      }
    }
  }

  final Map<String, SleepRecord> _items = {};

  List<SleepRecord> get allRawRecords => _items.values.toList();

  @override
  Future<List<SleepRecord>> fetchActiveRecords() async {
    final active = _items.values.where((r) => !r.isDeleted).toList()
      ..sort((a, b) => b.sleepStartAt.compareTo(a.sleepStartAt));
    return active;
  }

  @override
  Future<List<SleepRecord>> fetchPendingRecords() async {
    final pending = _items.values
        .where((r) => r.syncStatus == 'pending')
        .toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    return pending;
  }

  @override
  Future<SleepRecord?> findById(String id) async => _items[id];

  @override
  Future<void> upsertRecord(SleepRecord record) async {
    _items[record.id] = record;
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

class InMemoryHeartRateLocalStore implements HeartRateLocalStore {
  InMemoryHeartRateLocalStore([List<HeartRateRecord>? initial]) {
    if (initial != null) {
      for (final item in initial) {
        _items[item.id] = item;
      }
    }
  }

  final Map<String, HeartRateRecord> _items = {};

  List<HeartRateRecord> get allRawRecords => _items.values.toList();

  @override
  Future<List<HeartRateRecord>> fetchActiveRecords() async {
    final active = _items.values.where((r) => !r.isDeleted).toList()
      ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    return active;
  }

  @override
  Future<List<HeartRateRecord>> fetchPendingRecords() async {
    final pending = _items.values
        .where((r) => r.syncStatus == 'pending')
        .toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    return pending;
  }

  @override
  Future<HeartRateRecord?> findById(String id) async => _items[id];

  @override
  Future<void> upsertRecord(HeartRateRecord record) async {
    _items[record.id] = record;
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
