import 'dart:async';

import 'package:alcohol_health_app/features/settings/data/biometric_auth_service.dart';
import 'package:alcohol_health_app/features/settings/data/settings_local_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppLockState {
  const AppLockState({
    this.isEnabled = false,
    this.isLocked = false,
  });

  final bool isEnabled;
  final bool isLocked;

  AppLockState copyWith({
    bool? isEnabled,
    bool? isLocked,
  }) {
    return AppLockState(
      isEnabled: isEnabled ?? this.isEnabled,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}

class AppLockController extends Notifier<AppLockState> {
  static const _prefKey = 'biometric_app_lock_enabled';
  bool _loaded = false;

  @override
  AppLockState build() {
    if (!_loaded) {
      _loaded = true;
      unawaited(Future<void>.microtask(_loadSaved));
    }
    return const AppLockState();
  }

  Future<void> _loadSaved() async {
    try {
      final raw =
          await ref.read(settingsLocalStoreProvider).readString(_prefKey);
      if (ref.mounted && raw == 'true') {
        state = state.copyWith(isEnabled: true);
      }
    } catch (_) {
      // Fall back to disabled when sqflite host bindings are absent.
    }
  }

  Future<void> setEnabled(bool enabled) async {
    state = state.copyWith(
      isEnabled: enabled,
      isLocked: enabled ? state.isLocked : false,
    );
    try {
      await ref
          .read(settingsLocalStoreProvider)
          .writeString(_prefKey, enabled ? 'true' : 'false');
    } catch (_) {
      // Keep in-memory setting applied.
    }
  }

  void lockIfEnabled() {
    if (state.isEnabled) {
      state = state.copyWith(isLocked: true);
    }
  }

  void lockNow() {
    state = state.copyWith(isEnabled: true, isLocked: true);
  }

  Future<bool> unlock() async {
    final authenticated = await ref
        .read(biometricAuthServiceProvider)
        .authenticate(localizedReason: 'Unlock Alcohol & Health Tracker');
    if (authenticated && ref.mounted) {
      state = state.copyWith(isLocked: false);
    }
    return authenticated;
  }
}

final appLockControllerProvider =
    NotifierProvider<AppLockController, AppLockState>(
  AppLockController.new,
);
