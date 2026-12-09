import 'package:alcohol_health_app/core/router/app_router.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/theme/theme_mode_controller.dart';
import 'package:alcohol_health_app/features/settings/presentation/widgets/app_lock_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AlcoholHealthApp extends ConsumerWidget {
  const AlcoholHealthApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeControllerProvider);

    return MaterialApp.router(
      title: 'Alcohol & Health Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) => AppLockGate(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
