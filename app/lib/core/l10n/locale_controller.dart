import 'dart:async';

import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/features/settings/data/settings_local_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocaleController extends Notifier<String> {
  static const _prefKey = 'app_locale';
  bool _loaded = false;

  @override
  String build() {
    if (!_loaded) {
      _loaded = true;
      unawaited(Future<void>.microtask(_loadSaved));
    }
    return 'en';
  }

  Future<void> _loadSaved() async {
    try {
      final saved =
          await ref.read(settingsLocalStoreProvider).readString(_prefKey);
      if (ref.mounted &&
          saved != null &&
          const {'en', 'my', 'ja'}.contains(saved)) {
        state = saved;
      }
    } catch (_) {
      // Fall back to 'en' when sqflite host bindings are unavailable (e.g. VM tests).
    }
  }

  Future<void> setLocale(String localeCode) async {
    if (!const {'en', 'my', 'ja'}.contains(localeCode)) {
      return;
    }
    state = localeCode;
    try {
      await ref
          .read(settingsLocalStoreProvider)
          .writeString(_prefKey, localeCode);
    } catch (_) {
      // Keep in-memory locale applied if local storage is unavailable.
    }

    try {
      await ref.read(dioProvider).patch<void>(
        '/auth/preferences',
        data: {'locale': localeCode},
      );
    } on DioException {
      // Offline-first: local language already updated.
    }
  }
}

final localeControllerProvider = NotifierProvider<LocaleController, String>(
  LocaleController.new,
);
