import 'dart:async';
import 'dart:convert';

import 'package:alcohol_health_app/core/network/dio_client.dart';
import 'package:alcohol_health_app/features/settings/data/settings_local_store.dart';
import 'package:alcohol_health_app/features/settings/domain/privacy_consent.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PrivacyConsentController extends Notifier<PrivacyConsentState> {
  static const _prefKey = 'privacy_consent_v1';
  bool _loaded = false;

  @override
  PrivacyConsentState build() {
    if (!_loaded) {
      _loaded = true;
      unawaited(Future<void>.microtask(_loadSaved));
    }
    return const PrivacyConsentState();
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
        state = PrivacyConsentState.fromJson(
          decoded.map((k, v) => MapEntry(k.toString(), v)),
        );
      }
    } catch (_) {
      // Fall back safely when sqflite host bindings are absent.
    }
  }

  Future<void> confirmConsent({bool? analyticsOptIn}) async {
    final next = PrivacyConsentState(
      version: PrivacyConsentState.currentPolicyVersion,
      acceptedAtUtc: DateTime.now().toUtc(),
      analyticsOptIn: analyticsOptIn ?? state.analyticsOptIn,
    );
    state = next;
    await _persist(next);
  }

  Future<void> setAnalyticsOptIn(bool value) async {
    final next = state.copyWith(analyticsOptIn: value);
    state = next;
    await _persist(next);
  }

  Future<void> _persist(PrivacyConsentState next) async {
    try {
      await ref
          .read(settingsLocalStoreProvider)
          .writeString(_prefKey, jsonEncode(next.toJson()));
    } catch (_) {
      // Keep in-memory state if local storage is unavailable.
    }

    try {
      await ref.read(dioProvider).put<void>(
        '/privacy/consent',
        data: {
          'privacy_consent_version':
              next.version ?? PrivacyConsentState.currentPolicyVersion,
          'accepted': next.isAccepted,
          'analytics_opt_in': next.analyticsOptIn,
        },
      );
    } on DioException {
      // Offline-first: consent is already persisted locally.
    }
  }
}

final privacyConsentControllerProvider =
    NotifierProvider<PrivacyConsentController, PrivacyConsentState>(
  PrivacyConsentController.new,
);
