import 'package:alcohol_health_app/core/theme/theme_mode_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryThemePreferenceStore implements ThemePreferenceStore {
  _InMemoryThemePreferenceStore([this.stored]);

  ThemeMode? stored;

  @override
  Future<ThemeMode?> readThemeMode() async => stored;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    stored = mode;
  }
}

void main() {
  test('ThemeModeController loads persisted mode and saves updates', () async {
    final store = _InMemoryThemePreferenceStore(ThemeMode.dark);
    final container = ProviderContainer(
      overrides: [
        themePreferenceStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);

    // Initial synchronous default is system, then microtask loads stored dark.
    expect(container.read(themeModeControllerProvider), ThemeMode.system);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(themeModeControllerProvider), ThemeMode.dark);

    await container
        .read(themeModeControllerProvider.notifier)
        .setThemeMode(ThemeMode.light);

    expect(container.read(themeModeControllerProvider), ThemeMode.light);
    expect(store.stored, ThemeMode.light);
  });
}
