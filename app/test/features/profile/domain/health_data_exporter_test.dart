import 'dart:convert';

import 'package:alcohol_health_app/features/auth/domain/auth_user.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/profile/domain/health_data_exporter.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ts = DateTime.utc(2026, 12, 9, 10, 0);

  const user = AuthUser(
    id: 1,
    name: 'Aung',
    email: 'aung@example.com',
    timezone: 'Asia/Yangon',
    standardDrinkG: null,
    effectiveStandardDrinkG: 10.0,
  );

  final drink = DrinkLog(
    id: 'd-1',
    drinkName: 'Craft Beer',
    category: 'beer',
    volumeMl: 350,
    abvPercent: 5.0,
    pureAlcoholGrams: 13.81,
    consumedAt: ts,
    note: 'Dinner, "IPA"',
    syncStatus: 'synced',
    isDeleted: false,
    createdAt: ts,
    updatedAt: ts,
  );

  final sleep = SleepRecord(
    id: 's-1',
    sleepStartAt: ts.subtract(const Duration(hours: 7)),
    sleepEndAt: ts,
    durationMinutes: 420,
    qualityRating: 4,
    syncStatus: 'synced',
    isDeleted: false,
    createdAt: ts,
    updatedAt: ts,
  );

  final hr = HeartRateRecord(
    id: 'h-1',
    bpm: 62,
    context: 'resting',
    measuredAt: ts,
    syncStatus: 'synced',
    isDeleted: false,
    createdAt: ts,
    updatedAt: ts,
  );

  group('HealthDataExporter', () {
    test('toJsonString outputs valid structured JSON with non-medical notice', () {
      final jsonStr = HealthDataExporter.toJsonString(
        user: user,
        drinkLogs: [drink],
        sleepRecords: [sleep],
        heartRateRecords: [hr],
        exportedAtUtc: ts,
      );

      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['non_medical_notice'], HealthDataExporter.nonMedicalNotice);
      expect((decoded['user'] as Map<String, dynamic>)['email'], 'aung@example.com');
      expect((decoded['drink_logs'] as List<dynamic>).length, 1);
      expect((decoded['sleep_records'] as List<dynamic>).length, 1);
      expect((decoded['heart_rate_records'] as List<dynamic>).length, 1);
    });

    test('toCsvString escapes commas and quotes per RFC-4180', () {
      final csv = HealthDataExporter.toCsvString(
        drinkLogs: [drink],
        sleepRecords: [sleep],
        heartRateRecords: [hr],
      );

      final lines = csv.split('\n');
      expect(lines.length, 4);
      expect(lines.first, 'type,id,timestamp_utc,summary,value,unit,note');
      expect(lines[1], contains('"Dinner, ""IPA"""'));
      expect(lines[2], contains('sleep,s-1'));
      expect(lines[3], contains('heart_rate,h-1'));
    });
  });
}
