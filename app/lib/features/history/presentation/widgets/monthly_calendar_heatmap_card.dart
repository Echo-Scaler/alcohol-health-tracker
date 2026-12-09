import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/history/domain/alcohol_stats_and_savings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MonthlyCalendarHeatmapCard extends StatelessWidget {
  const MonthlyCalendarHeatmapCard({
    super.key,
    required this.year,
    required this.month,
    required this.cells,
    required this.selectedDay,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onDaySelected,
  });

  final int year;
  final int month;
  final List<MonthlyCalendarDayCell> cells;
  final DateTime? selectedDay;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime?> onDaySelected;

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _weekdayHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final firstWeekdayOffset = DateTime(year, month, 1).weekday - 1;
    final totalGridSlots = firstWeekdayOffset + cells.length;
    final rowCount = (totalGridSlots / 7).ceil();

    return BentoSurface(
      key: const Key('monthly_calendar_heatmap_card'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EditorialKicker('Monthly Calendar'),
                    Text(
                      '${_monthNames[month - 1]} $year',
                      key: const Key('calendar_month_title'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('calendar_prev_month_button'),
                tooltip: 'Previous month',
                onPressed: onPreviousMonth,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                key: const Key('calendar_next_month_button'),
                tooltip: 'Next month',
                onPressed: onNextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: _weekdayHeaders
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          ...List.generate(rowCount, (rowIndex) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: List.generate(7, (colIndex) {
                  final slot = rowIndex * 7 + colIndex;
                  final cellIndex = slot - firstWeekdayOffset;
                  if (cellIndex < 0 || cellIndex >= cells.length) {
                    return const Expanded(child: SizedBox(height: 38));
                  }
                  final cell = cells[cellIndex];
                  final isSelected = selectedDay != null &&
                      selectedDay!.year == cell.localDate.year &&
                      selectedDay!.month == cell.localDate.month &&
                      selectedDay!.day == cell.localDate.day;

                  return Expanded(
                    child: _CalendarDayTile(
                      cell: cell,
                      isSelected: isSelected,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onDaySelected(isSelected ? null : cell.localDate);
                      },
                    ),
                  );
                }),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              _LegendDot(
                color: AppColors.primaryTeal.withValues(alpha: 0.25),
                label: 'Alcohol-free',
              ),
              _LegendDot(
                color: AppColors.alcoholAmber.withValues(alpha: 0.35),
                label: '1–20g',
              ),
              const _LegendDot(
                color: AppColors.alcoholAmber,
                label: '20g+',
              ),
              if (selectedDay != null)
                TextButton(
                  key: const Key('calendar_clear_day_button'),
                  onPressed: () => onDaySelected(null),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Show All Days'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CalendarDayTile extends StatelessWidget {
  const _CalendarDayTile({
    required this.cell,
    required this.isSelected,
    required this.onTap,
  });

  final MonthlyCalendarDayCell cell;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color bgColor;
    Color textColor = theme.colorScheme.onSurface;
    if (cell.isFuture) {
      bgColor = Colors.transparent;
      textColor = theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4);
    } else if (cell.pureAlcoholGrams <= 0) {
      bgColor = AppColors.primaryTeal.withValues(alpha: 0.14);
    } else if (cell.pureAlcoholGrams <= 20) {
      bgColor = AppColors.alcoholAmber.withValues(alpha: 0.28);
    } else if (cell.pureAlcoholGrams <= 40) {
      bgColor = AppColors.alcoholAmber.withValues(alpha: 0.52);
    } else {
      bgColor = AppColors.alcoholAmber.withValues(alpha: 0.8);
      textColor = Colors.white;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        key: Key('calendar_day_${cell.localDate.day}'),
        onTap: cell.isFuture ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: isSelected
                ? Border.all(color: AppColors.primaryBotanical, width: 2)
                : cell.isToday
                    ? Border.all(
                        color: AppColors.alcoholAmber,
                        width: 1.4,
                      )
                    : null,
          ),
          alignment: Alignment.center,
          child: Text(
            '${cell.localDate.day}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: textColor,
              fontWeight:
                  cell.isToday || isSelected ? FontWeight.w700 : FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
