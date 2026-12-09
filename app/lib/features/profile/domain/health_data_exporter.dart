import 'dart:convert';

import 'package:alcohol_health_app/features/auth/domain/auth_user.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';

/// Pure Dart offline-first exporter producing formatted JSON and RFC-4180 CSV
/// from personal tracking records. Never includes credentials or tokens.
abstract final class HealthDataExporter {
  static const String nonMedicalNotice =
      'Personal tracking export only — not a medical record, diagnosis, or safety verdict.';

  static String toJsonString({
    required AuthUser? user,
    required List<DrinkLog> drinkLogs,
    required List<SleepRecord> sleepRecords,
    required List<HeartRateRecord> heartRateRecords,
    DateTime? exportedAtUtc,
  }) {
    final payload = <String, Object?>{
      'exported_at': (exportedAtUtc ?? DateTime.now().toUtc()).toIso8601String(),
      'non_medical_notice': nonMedicalNotice,
      'user': user == null
          ? null
          : {
              'name': user.name,
              'email': user.email,
              'timezone': user.timezone,
              'effective_standard_drink_g': user.effectiveStandardDrinkG,
            },
      'drink_logs': drinkLogs
          .map(
            (d) => {
              'id': d.id,
              'drink_name': d.drinkName,
              'category': d.category,
              'volume_ml': d.volumeMl,
              'abv_percent': d.abvPercent,
              'pure_alcohol_g': d.pureAlcoholGrams,
              'consumed_at': d.consumedAt.toUtc().toIso8601String(),
              'note': d.note,
            },
          )
          .toList(),
      'sleep_records': sleepRecords
          .map(
            (s) => {
              'id': s.id,
              'sleep_start_at': s.sleepStartAt.toUtc().toIso8601String(),
              'sleep_end_at': s.sleepEndAt.toUtc().toIso8601String(),
              'duration_minutes': s.durationMinutes,
              'quality_rating': s.qualityRating,
              'note': s.note,
            },
          )
          .toList(),
      'heart_rate_records': heartRateRecords
          .map(
            (h) => {
              'id': h.id,
              'bpm': h.bpm,
              'context': h.context,
              'measured_at': h.measuredAt.toUtc().toIso8601String(),
              'note': h.note,
            },
          )
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static String toCsvString({
    required List<DrinkLog> drinkLogs,
    required List<SleepRecord> sleepRecords,
    required List<HeartRateRecord> heartRateRecords,
  }) {
    final buffer = StringBuffer()
      ..writeln('type,id,timestamp_utc,summary,value,unit,note');

    for (final d in drinkLogs) {
      buffer.writeln(
        [
          'drink',
          d.id,
          d.consumedAt.toUtc().toIso8601String(),
          '${d.drinkName} (${d.volumeMl}ml ${d.abvPercent.toStringAsFixed(1)}%)',
          d.pureAlcoholGrams.toStringAsFixed(2),
          'g_pure_alcohol',
          d.note ?? '',
        ].map(_escapeCsv).join(','),
      );
    }

    for (final s in sleepRecords) {
      buffer.writeln(
        [
          'sleep',
          s.id,
          s.sleepEndAt.toUtc().toIso8601String(),
          s.qualityRating != null ? 'Quality ${s.qualityRating}/5' : 'Sleep',
          s.durationMinutes.toString(),
          'minutes',
          s.note ?? '',
        ].map(_escapeCsv).join(','),
      );
    }

    for (final h in heartRateRecords) {
      buffer.writeln(
        [
          'heart_rate',
          h.id,
          h.measuredAt.toUtc().toIso8601String(),
          HeartRateContexts.label(h.context),
          h.bpm.toString(),
          'bpm',
          h.note ?? '',
        ].map(_escapeCsv).join(','),
      );
    }

    return buffer.toString().trimRight();
  }

  static String _escapeCsv(String value) {
    final needsQuoting = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuoting) {
      return value;
    }
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
