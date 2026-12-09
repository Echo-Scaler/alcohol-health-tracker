import 'package:alcohol_health_app/core/config/health_constants.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/auth/presentation/auth_controller.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/drink_log_controller.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/widgets/quick_add_drink_sheet.dart';
import 'package:alcohol_health_app/features/goals/presentation/goal_controller.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/heart_rate/presentation/heart_rate_controller.dart';
import 'package:alcohol_health_app/features/heart_rate/presentation/widgets/quick_add_heart_rate_sheet.dart';
import 'package:alcohol_health_app/features/history/domain/alcohol_stats_and_savings.dart';
import 'package:alcohol_health_app/features/history/domain/history_aggregator.dart';
import 'package:alcohol_health_app/features/history/domain/history_models.dart';
import 'package:alcohol_health_app/features/history/presentation/widgets/alcohol_statistics_bento_card.dart';
import 'package:alcohol_health_app/features/history/presentation/widgets/financial_savings_bento_card.dart';
import 'package:alcohol_health_app/features/history/presentation/widgets/history_summary_bento.dart';
import 'package:alcohol_health_app/features/history/presentation/widgets/history_timeline_section.dart';
import 'package:alcohol_health_app/features/history/presentation/widgets/monthly_calendar_heatmap_card.dart';
import 'package:alcohol_health_app/features/history/presentation/widgets/savings_goal_editor_sheet.dart';
import 'package:alcohol_health_app/features/home/presentation/widgets/home_dashboard_skeleton.dart';
import 'package:alcohol_health_app/features/insights/domain/health_insights_analyzer.dart';
import 'package:alcohol_health_app/features/insights/presentation/widgets/personal_insights_bento_card.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:alcohol_health_app/features/sleep/presentation/sleep_controller.dart';
import 'package:alcohol_health_app/features/sleep/presentation/widgets/quick_add_sleep_sheet.dart';
import 'package:alcohol_health_app/features/sync/presentation/sync_controller.dart';
import 'package:alcohol_health_app/features/sync/presentation/widgets/sync_status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HistoryTrendsScreen extends ConsumerStatefulWidget {
  const HistoryTrendsScreen({super.key});

  @override
  ConsumerState<HistoryTrendsScreen> createState() =>
      _HistoryTrendsScreenState();
}

class _HistoryTrendsScreenState extends ConsumerState<HistoryTrendsScreen> {
  final _searchController = TextEditingController();
  HistoryRange _selectedRange = HistoryRange.sevenDays;
  HistoryCategoryFilter _selectedFilter = HistoryCategoryFilter.all;
  HistorySortOrder _sortOrder = HistorySortOrder.newest;
  String _drinkCategoryFilter = 'all';
  DateTime _calendarMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );
  DateTime? _selectedCalendarDay;
  DateTimeRange? _customDateRange;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      initialDateRange: _customDateRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 13)),
            end: now,
          ),
    );
    if (picked != null && mounted) {
      setState(() {
        _customDateRange = picked;
        _selectedCalendarDay = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final drinkLogsAsync = ref.watch(drinkLogControllerProvider);
    final sleepAsync = ref.watch(sleepControllerProvider);
    final heartRateAsync = ref.watch(heartRateControllerProvider);
    final goal = ref.watch(goalControllerProvider).asData?.value;

    final standardDrinkUnit = authState.user?.effectiveStandardDrinkG ??
        HealthConstants.standardDrinkGrams;

    final isInitialLoading = drinkLogsAsync.isLoading &&
        !drinkLogsAsync.hasValue &&
        sleepAsync.isLoading &&
        !sleepAsync.hasValue &&
        heartRateAsync.isLoading &&
        !heartRateAsync.hasValue;

    final hasError = drinkLogsAsync.hasError ||
        sleepAsync.hasError ||
        heartRateAsync.hasError;

    final drinkLogs = drinkLogsAsync.asData?.value ?? const <DrinkLog>[];
    final sleepRecords = sleepAsync.asData?.value ?? const <SleepRecord>[];
    final heartRateRecords =
        heartRateAsync.asData?.value ?? const <HeartRateRecord>[];

    final summary = HistoryAggregator.buildSummary(
      range: _selectedRange,
      drinkLogs: drinkLogs,
      sleepRecords: sleepRecords,
      heartRateRecords: heartRateRecords,
      standardDrinkUnitGrams: standardDrinkUnit,
    );

    final calendarCells = AlcoholStatsAndSavingsCalculator.buildMonthlyCalendar(
      year: _calendarMonth.year,
      month: _calendarMonth.month,
      drinkLogs: drinkLogs,
    );
    final monthlyStats =
        AlcoholStatsAndSavingsCalculator.buildMonthlyStatistics(
      year: _calendarMonth.year,
      month: _calendarMonth.month,
      drinkLogs: drinkLogs,
      standardDrinkUnitGrams: standardDrinkUnit,
    );
    final savingsReport =
        AlcoholStatsAndSavingsCalculator.buildFinancialSavings(
      year: _calendarMonth.year,
      month: _calendarMonth.month,
      drinkLogs: drinkLogs,
      goal: goal,
    );

    final dayGroups = HistoryAggregator.buildTimeline(
      range: _selectedRange,
      filter: _selectedFilter,
      drinkLogs: drinkLogs,
      sleepRecords: sleepRecords,
      heartRateRecords: heartRateRecords,
      customStartDate: _customDateRange?.start,
      customEndDate: _customDateRange?.end,
      selectedDay: _selectedCalendarDay,
      searchQuery: _searchController.text,
      drinkCategoryFilter: _drinkCategoryFilter,
      sortOrder: _sortOrder,
    );

    String? activeRangeBanner;
    if (_selectedCalendarDay != null) {
      final d = _selectedCalendarDay!;
      activeRangeBanner =
          'Filtered day: ${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    } else if (_customDateRange != null) {
      final s = _customDateRange!.start;
      final e = _customDateRange!.end;
      activeRangeBanner =
          'Range: ${s.month}/${s.day} – ${e.month}/${e.day}';
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'History & Trends',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Objective Personal Tracking Log',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('history_date_range_button'),
            tooltip: 'Custom date range',
            onPressed: _pickCustomDateRange,
            icon: const Icon(Icons.date_range_rounded),
          ),
          const Padding(
            padding: EdgeInsets.only(right: AppSpacing.sm),
            child: SyncStatusPill(),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(syncControllerProvider.notifier).syncNow(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.dockClearance,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: isInitialLoading
                    ? const HomeDashboardSkeleton()
                    : hasError
                        ? _HistoryErrorCard(
                            onRetry: () {
                              ref
                                  .read(drinkLogControllerProvider.notifier)
                                  .refresh();
                              ref
                                  .read(sleepControllerProvider.notifier)
                                  .refresh();
                              ref
                                  .read(heartRateControllerProvider.notifier)
                                  .refresh();
                            },
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SegmentedButton<HistoryRange>(
                                key: const Key('history_range_selector'),
                                showSelectedIcon: false,
                                segments: const [
                                  ButtonSegment<HistoryRange>(
                                    value: HistoryRange.sevenDays,
                                    label: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text('Last 7 Days'),
                                    ),
                                  ),
                                  ButtonSegment<HistoryRange>(
                                    value: HistoryRange.thirtyDays,
                                    label: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text('Last 30 Days'),
                                    ),
                                  ),
                                ],
                                selected: {_selectedRange},
                                onSelectionChanged: (selection) {
                                  if (selection.isNotEmpty) {
                                    setState(() {
                                      _selectedRange = selection.first;
                                      _customDateRange = null;
                                      _selectedCalendarDay = null;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                              HistorySummaryBento(summary: summary),
                              const SizedBox(height: AppSpacing.md),
                              MonthlyCalendarHeatmapCard(
                                year: _calendarMonth.year,
                                month: _calendarMonth.month,
                                cells: calendarCells,
                                selectedDay: _selectedCalendarDay,
                                onPreviousMonth: () => setState(() {
                                  _calendarMonth = DateTime(
                                    _calendarMonth.year,
                                    _calendarMonth.month - 1,
                                  );
                                  _selectedCalendarDay = null;
                                }),
                                onNextMonth: () => setState(() {
                                  _calendarMonth = DateTime(
                                    _calendarMonth.year,
                                    _calendarMonth.month + 1,
                                  );
                                  _selectedCalendarDay = null;
                                }),
                                onDaySelected: (day) => setState(() {
                                  _selectedCalendarDay = day;
                                  if (day != null) {
                                    _customDateRange = null;
                                  }
                                }),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AlcoholStatisticsBentoCard(report: monthlyStats),
                              const SizedBox(height: AppSpacing.md),
                              FinancialSavingsBentoCard(
                                report: savingsReport,
                                onEditPressed: () => showSavingsGoalEditorSheet(
                                  context,
                                  existingGoal: goal,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              PersonalInsightsBentoCard(
                                initialWeekly: true,
                                insights: HealthInsightsAnalyzer.analyze(
                                  drinkLogs: drinkLogs,
                                  sleepRecords: sleepRecords,
                                  heartRateRecords: heartRateRecords,
                                  standardDrinkUnitGrams: standardDrinkUnit,
                                  windowDays: _selectedRange.days,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              HistoryTimelineSection(
                                selectedFilter: _selectedFilter,
                                onFilterChanged: (filter) {
                                  setState(() {
                                    _selectedFilter = filter;
                                  });
                                },
                                searchController: _searchController,
                                onSearchChanged: (_) => setState(() {}),
                                sortOrder: _sortOrder,
                                onSortChanged: (order) => setState(() {
                                  _sortOrder = order;
                                }),
                                drinkCategoryFilter: _drinkCategoryFilter,
                                onDrinkCategoryChanged: (cat) => setState(() {
                                  _drinkCategoryFilter = cat;
                                }),
                                activeRangeBanner: activeRangeBanner,
                                onClearRangeBanner: () => setState(() {
                                  _selectedCalendarDay = null;
                                  _customDateRange = null;
                                }),
                                dayGroups: dayGroups,
                                onResetFilter: () {
                                  setState(() {
                                    _selectedFilter = HistoryCategoryFilter.all;
                                    _drinkCategoryFilter = 'all';
                                    _searchController.clear();
                                    _selectedCalendarDay = null;
                                    _customDateRange = null;
                                  });
                                },
                                onDrinkTap: (log) => showQuickAddDrinkSheet(
                                  context,
                                  standardDrinkUnitGrams: standardDrinkUnit,
                                  existingLog: log,
                                ),
                                onSleepTap: (record) => showQuickAddSleepSheet(
                                  context,
                                  existingRecord: record,
                                ),
                                onHeartRateTap: (record) =>
                                    showQuickAddHeartRateSheet(
                                  context,
                                  existingRecord: record,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'Personal tracking history only — not medical advice or a safety verdict.',
                                key: const Key('history_non_medical_disclaimer'),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryErrorCard extends StatelessWidget {
  const _HistoryErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const Key('history_error_card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.error_outline,
              color: theme.colorScheme.error,
              size: 32,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Unable to load history',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const Key('history_retry_button'),
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
