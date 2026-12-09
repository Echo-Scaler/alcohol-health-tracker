import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/history/domain/history_models.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:flutter/material.dart';

class HistoryTimelineSection extends StatelessWidget {
  const HistoryTimelineSection({
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.dayGroups,
    required this.onResetFilter,
    required this.onDrinkTap,
    required this.onSleepTap,
    required this.onHeartRateTap,
    this.searchController,
    this.onSearchChanged,
    this.sortOrder = HistorySortOrder.newest,
    this.onSortChanged,
    this.drinkCategoryFilter = 'all',
    this.onDrinkCategoryChanged,
    this.activeRangeBanner,
    this.onClearRangeBanner,
    super.key,
  });

  final HistoryCategoryFilter selectedFilter;
  final ValueChanged<HistoryCategoryFilter> onFilterChanged;
  final List<HistoryDayGroup> dayGroups;
  final VoidCallback onResetFilter;
  final ValueChanged<DrinkLog> onDrinkTap;
  final ValueChanged<SleepRecord> onSleepTap;
  final ValueChanged<HeartRateRecord> onHeartRateTap;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final HistorySortOrder sortOrder;
  final ValueChanged<HistorySortOrder>? onSortChanged;
  final String drinkCategoryFilter;
  final ValueChanged<String>? onDrinkCategoryChanged;
  final String? activeRangeBanner;
  final VoidCallback? onClearRangeBanner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Timeline',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (onSortChanged != null)
              DropdownButton<HistorySortOrder>(
                key: const Key('history_sort_dropdown'),
                value: sortOrder,
                underline: const SizedBox.shrink(),
                isDense: true,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
                items: HistorySortOrder.values
                    .map(
                      (order) => DropdownMenuItem(
                        value: order,
                        child: Text(order.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    onSortChanged!(value);
                  }
                },
              ),
          ],
        ),
        if (activeRangeBanner != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              InputChip(
                key: const Key('history_active_range_chip'),
                label: Text(activeRangeBanner!),
                onDeleted: onClearRangeBanner,
              ),
            ],
          ),
        ],
        if (onSearchChanged != null) ...[
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: const Key('history_search_field'),
            controller: searchController,
            decoration: const InputDecoration(
              hintText: 'Search drink name, category, or note...',
              prefixIcon: Icon(Icons.search_rounded, size: 20),
              isDense: true,
            ),
            onChanged: onSearchChanged,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: HistoryCategoryFilter.values.map((filter) {
            return ChoiceChip(
              key: Key('history_filter_${filter.name}'),
              label: Text(filter.label),
              selected: selectedFilter == filter,
              onSelected: (_) => onFilterChanged(filter),
            );
          }).toList(),
        ),
        if (onDrinkCategoryChanged != null &&
            (selectedFilter == HistoryCategoryFilter.all ||
                selectedFilter == HistoryCategoryFilter.drinks)) ...[
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                'all',
                'beer',
                'wine',
                'whisky',
                'sake',
                'shochu',
                'cocktail',
              ].map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    key: Key('history_drink_cat_$cat'),
                    label: Text(
                      cat == 'all' ? 'All Drinks' : DrinkCategories.label(cat),
                    ),
                    selected: drinkCategoryFilter == cat,
                    onSelected: (_) => onDrinkCategoryChanged!(cat),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (dayGroups.isEmpty)
          Card(
            key: const Key('history_empty_state_card'),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 32,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    selectedFilter == HistoryCategoryFilter.all
                        ? 'No records in this timeframe'
                        : 'No ${selectedFilter.label.toLowerCase()} logs in this timeframe',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    selectedFilter == HistoryCategoryFilter.all
                        ? 'Log a drink, sleep session, or heart rate from Home to see your history here.'
                        : 'Try switching back to All categories or expanding to 30D.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (selectedFilter != HistoryCategoryFilter.all) ...[
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton(
                      key: const Key('history_reset_filter_button'),
                      onPressed: onResetFilter,
                      child: const Text('Reset filter'),
                    ),
                  ],
                ],
              ),
            ),
          )
        else
          ...dayGroups.map(
            (group) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          group.headerLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (group.dayPureAlcoholGrams > 0)
                          Text(
                            '${group.dayPureAlcoholGrams.toStringAsFixed(1)} g alcohol',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.alcoholAmber,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Card(
                    child: Column(
                      children: group.entries.asMap().entries.map((entryItem) {
                        final idx = entryItem.key;
                        final entry = entryItem.value;
                        return Column(
                          children: [
                            _TimelineRow(
                              entry: entry,
                              onTap: () {
                                switch (entry.type) {
                                  case HistoryEntryType.drink:
                                    onDrinkTap(entry.drinkLog!);
                                  case HistoryEntryType.sleep:
                                    onSleepTap(entry.sleepRecord!);
                                  case HistoryEntryType.heartRate:
                                    onHeartRateTap(entry.heartRateRecord!);
                                }
                              },
                            ),
                            if (idx < group.entries.length - 1)
                              const Divider(height: 1, indent: 60),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.entry,
    required this.onTap,
  });

  final HistoryTimelineEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final IconData icon;
    final Color accent;
    final String title;
    final String subtitle;
    final String trailingMetric;

    switch (entry.type) {
      case HistoryEntryType.drink:
        final log = entry.drinkLog!;
        final localTime = log.consumedAt.toLocal();
        final timeStr =
            '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
        icon = Icons.local_bar_outlined;
        accent = AppColors.alcoholAmber;
        title = log.drinkName;
        subtitle = log.quantity > 1
            ? '$timeStr · ${log.formattedServing} · ${log.abvPercent.toStringAsFixed(1)}%'
            : '$timeStr · ${log.volumeMl} ml · ${log.abvPercent.toStringAsFixed(1)}%';
        trailingMetric = '${log.pureAlcoholGrams.toStringAsFixed(1)} g';
      case HistoryEntryType.sleep:
        final sleep = entry.sleepRecord!;
        icon = Icons.bedtime_outlined;
        accent = AppColors.sleepIndigo;
        title = 'Sleep · ${sleep.formattedDuration}';
        final qualityText =
            sleep.qualityRating != null ? ' · Quality ${sleep.qualityRating}/5' : '';
        subtitle = '${sleep.formattedLocalWindow}$qualityText';
        trailingMetric = sleep.formattedDuration;
      case HistoryEntryType.heartRate:
        final hr = entry.heartRateRecord!;
        icon = Icons.favorite_border_rounded;
        accent = AppColors.heartRateRose;
        title = 'Heart Rate · ${HeartRateContexts.label(hr.context)}';
        subtitle = hr.note != null && hr.note!.isNotEmpty
            ? '${hr.formattedLocalTime} · ${hr.note}'
            : hr.formattedLocalTime;
        trailingMetric = '${hr.bpm} bpm';
    }

    return InkWell(
      key: Key('history_entry_${entry.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    trailingMetric,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (entry.isPendingSync)
                    Text(
                      'Pending',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.alcoholAmber,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
