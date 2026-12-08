import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/home/data/sample_home_dashboard_data.dart';
import 'package:alcohol_health_app/features/home/domain/home_dashboard_models.dart';
import 'package:alcohol_health_app/features/home/presentation/home_dashboard_provider.dart';
import 'package:alcohol_health_app/features/home/presentation/home_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedHomeDashboardNotifier extends HomeDashboardNotifier {
  _FixedHomeDashboardNotifier(this._initialState);

  final AsyncValue<HomeDashboardData> _initialState;

  @override
  AsyncValue<HomeDashboardData> build() => _initialState;
}

void main() {
  Widget buildSubject({
    required AsyncValue<HomeDashboardData> initialState,
  }) {
    return ProviderScope(
      overrides: [
        homeDashboardProvider.overrideWith(
          () => _FixedHomeDashboardNotifier(initialState),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const HomeDashboardScreen(),
      ),
    );
  }

  group('HomeDashboardScreen (Sample Data Only)', () {
    testWidgets(
      'renders populated Bento cards with accurate pure alcohol and WHO standard drinks',
      (tester) async {
        await tester.pumpWidget(
          buildSubject(
            initialState: AsyncData(SampleHomeDashboardData.populated()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('alcohol_hero_card')), findsOneWidget);
        // 350ml 5% (13.81g) + 150ml 12% (14.20g) = 28.01g -> 28.0 g, 2.8 WHO drinks
        expect(find.text('28.0 g'), findsOneWidget);
        expect(find.text('2.8 WHO drinks (10g unit)'), findsOneWidget);
        expect(find.text('7h 20m'), findsOneWidget);
        expect(find.text('62 bpm'), findsOneWidget);
        expect(find.text('Craft Lager'), findsOneWidget);
        expect(find.text('Pinot Noir'), findsOneWidget);
        expect(find.byKey(const Key('non_medical_disclaimer')), findsOneWidget);

        await tester.tap(find.byKey(const Key('log_drink_fab')));
        await tester.pumpAndSettle();
        expect(
          find.text('Quick drink logging will be connected in Phase 06.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('renders empty state with actionable Log Drink CTA',
        (tester) async {
      await tester.pumpWidget(
        buildSubject(
          initialState: AsyncData(SampleHomeDashboardData.empty()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0.0 g'), findsOneWidget);
      expect(find.byKey(const Key('empty_drink_logs_card')), findsOneWidget);
      expect(find.text('No drinks logged today'), findsOneWidget);
      expect(find.byKey(const Key('empty_log_drink_button')), findsOneWidget);
    });

    testWidgets('renders loading skeleton without errors', (tester) async {
      await tester.pumpWidget(
        buildSubject(initialState: const AsyncLoading()),
      );
      await tester.pump();

      expect(find.byKey(const Key('home_dashboard_skeleton')), findsOneWidget);
    });

    testWidgets('renders error state and recovers on Retry tap',
        (tester) async {
      await tester.pumpWidget(
        buildSubject(
          initialState: AsyncError(
            Exception('Sample load error'),
            StackTrace.empty,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home_dashboard_error_card')), findsOneWidget);
      await tester.tap(find.byKey(const Key('home_dashboard_retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('alcohol_hero_card')), findsOneWidget);
      expect(find.text('28.0 g'), findsOneWidget);
    });

    testWidgets('renders cleanly on narrow mobile viewport (360x780) without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        buildSubject(
          initialState: AsyncData(SampleHomeDashboardData.populated()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('alcohol_hero_card')), findsOneWidget);
      expect(find.byKey(const Key('sleep_bento_card')), findsOneWidget);
      expect(find.byKey(const Key('heart_rate_bento_card')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
