import 'dart:async';
import 'dart:convert';

import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/features/settings/data/settings_local_store.dart';
import 'package:alcohol_health_app/features/settings/domain/reminder_settings.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReminderSettingsController extends Notifier<ReminderSettings> {
  static const _prefKey = 'reminder_settings_v1';
  bool _loaded = false;

  @override
  ReminderSettings build() {
    if (!_loaded) {
      _loaded = true;
      unawaited(Future<void>.microtask(_loadSaved));
    }
    return const ReminderSettings();
  }

  Future<void> _loadSaved() async {
    try {
      final raw =
          await ref.read(settingsLocalStoreProvider).readString(_prefKey);
      if (!ref.mounted || raw == null || raw.isEmpty) {
        return;
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        state = ReminderSettings.fromJson(
          decoded.map((k, v) => MapEntry(k.toString(), v)),
        );
      }
    } catch (_) {
      // Fall back to defaults when sqflite host bindings are absent.
    }
  }

  Future<void> update(ReminderSettings updated) async {
    state = updated;
    try {
      await ref
          .read(settingsLocalStoreProvider)
          .writeString(_prefKey, jsonEncode(updated.toJson()));
    } catch (_) {
      // Keep in-memory state if local storage is unavailable.
    }

    try {
      await ref.read(dioProvider).put<void>(
            '/reminders',
            data: updated.toJson(),
          );
    } on DioException {
      // Offline-first: local reminder settings already saved.
    }
  }
}

final reminderSettingsControllerProvider =
    NotifierProvider<ReminderSettingsController, ReminderSettings>(
  ReminderSettingsController.new,
);
