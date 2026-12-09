import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/check_in/data/check_in_local_store.dart';
import 'package:alcohol_health_app/features/check_in/data/check_in_repository.dart';
import 'package:alcohol_health_app/features/check_in/domain/daily_check_in.dart';
import 'package:alcohol_health_app/features/check_in/presentation/check_in_controller.dart';
import 'package:alcohol_health_app/features/check_in/presentation/widgets/daily_check_in_bento_card.dart';
import 'package:alcohol_health_app/features/check_in/presentation/widgets/quick_check_in_sheet.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/goals/data/goal_local_store.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:alcohol_health_app/features/goals/presentation/goal_controller.dart';
import 'package:alcohol_health_app/features/goals/presentation/widgets/goal_editor_sheet.dart';
import 'package:alcohol_health_app/features/goals/presentation/widgets/goal_progress_bento_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeGoalStore implements GoalLocalStore {
  UserGoal? _goal;

  @override
  Future<UserGoal?> fetchGoal() async => _goal;

  @override
  Future<void> upsertGoal(UserGoal goal) async {
    _goal = goal;
  }
}

class _FakeCheckInStore implements CheckInLocalStore {
  final Map<String, DailyCheckIn> _items = {};

  @override
  Future<List<DailyCheckIn>> fetchActiveCheckIns() async =>
      _items.values.where((e) => !e.isDeleted).toList();

  @override
  Future<List<DailyCheckIn>> fetchPendingCheckIns() async =>
      _items.values.where((e) => e.syncStatus == 'pending').toList();

  @override
  Future<DailyCheckIn?> findById(String id) async => _items[id];

  @override
  Future<void> upsertCheckIn(DailyCheckIn checkIn) async {
    _items[checkIn.id] = checkIn;
  }

  @override
  Future<void> markDeleted({
    required String id,
    required DateTime updatedAtUtc,
  }) async {
    final existing = _items[id];
    if (existing != null) {
      _items[id] = existing.copyWith(isDeleted: true, updatedAt: updatedAtUtc);
    }
  }
}

class _TestHarness extends ConsumerWidget {
  const _TestHarness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(goalControllerProvider).asData?.value;
    final checkIns =
        ref.watch(checkInControllerProvider).asData?.value ?? const [];
    final todayCheckIn = CheckInRepository.findTodayCheckIn(checkIns);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GoalProgressBentoCard(
              goal: goal,
              drinkLogs: const <DrinkLog>[],
              standardDrinkUnitGrams: 10.0,
              onEditPressed: () => showGoalEditorSheet(
                context,
                existingGoal: goal,
              ),
              onTogglePausePressed: () =>
                  ref.read(goalControllerProvider.notifier).togglePause(),
            ),
            const SizedBox(height: 16),
            DailyCheckInBentoCard(
              todayCheckIn: todayCheckIn,
              onCheckInPressed: () => showQuickCheckInSheet(
                context,
                existingCheckIn: todayCheckIn,
                defaultAlcoholFreeDay: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  testWidgets(
    'goals and daily check-in full flow renders cleanly at 360x780',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final goalStore = _FakeGoalStore();
      final checkInStore = _FakeCheckInStore();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            goalLocalStoreProvider.overrideWithValue(goalStore),
            checkInLocalStoreProvider.overrideWithValue(checkInStore),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const _TestHarness(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Set Personal Goals
      expect(find.byKey(const Key('goal_empty_bento_card')), findsOneWidget);
      await tester.tap(find.byKey(const Key('set_goals_cta_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('goal_af_day_chip_3')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('save_goal_button')));
      await tester.tap(find.byKey(const Key('save_goal_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('goal_progress_bento_card')), findsOneWidget);
      expect(find.text('7 / 3 days'), findsOneWidget);

      // Pause goal
      await tester.tap(find.byKey(const Key('goal_pause_toggle_button')));
      await tester.pumpAndSettle();
      expect(find.text('Goals gently paused'), findsOneWidget);

      // 2. Complete Daily Check-In
      expect(find.byKey(const Key('daily_checkin_empty_card')), findsOneWidget);
      await tester.tap(find.byKey(const Key('open_checkin_cta_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('checkin_mood_5')));
      await tester.tap(find.byKey(const Key('checkin_stress_1')));
      await tester.tap(find.byKey(const Key('checkin_energy_5')));
      await tester.tap(find.byKey(const Key('checkin_anxiety_1')));
      await tester.enterText(
        find.byKey(const Key('checkin_note_field')),
        'Clear morning and deep rest',
      );
      await tester.ensureVisible(find.byKey(const Key('save_checkin_button')));
      await tester.tap(find.byKey(const Key('save_checkin_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('daily_checkin_summary_card')),
        findsOneWidget,
      );
      expect(find.text('Alcohol-Free Day'), findsOneWidget);
      expect(find.textContaining('Mood 5/5'), findsOneWidget);
      expect(find.textContaining('Clear morning and deep rest'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );
}
