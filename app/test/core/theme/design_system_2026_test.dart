import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/core/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('2026 Warm Editorial Alabaster & Obsidian themes render cleanly at 360x780', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        BrandMark(size: 48),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: EditorialKicker('Personal Wellness Journal'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    BentoSurface(
                      radius: AppRadii.hero,
                      accentTint: AppColors.alcoholAmber,
                      onTap: () {},
                      child: const Text('13.8 g'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BrandMark), findsOneWidget);
      expect(find.byType(BentoSurface), findsOneWidget);
      expect(find.text('PERSONAL WELLNESS JOURNAL'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.lightBackground);
    expect(AppTheme.dark.scaffoldBackgroundColor, AppColors.darkBackground);
  });
}
