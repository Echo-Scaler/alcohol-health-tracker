import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AlcoholHealthApp extends StatelessWidget {
  const AlcoholHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alcohol & Health Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const _BootstrapPlaceholderScreen(),
    );
  }
}

class _BootstrapPlaceholderScreen extends StatelessWidget {
  const _BootstrapPlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alcohol & Health Tracker')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'Phase 01 Foundation Ready',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
