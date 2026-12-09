import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/auth/presentation/auth_controller.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/drink_log_controller.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/heart_rate/presentation/heart_rate_controller.dart';
import 'package:alcohol_health_app/features/profile/domain/health_data_exporter.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:alcohol_health_app/features/sleep/presentation/sleep_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _ExportFormat { json, csv }

Future<void> showDataExportSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => const DataExportSheet(),
  );
}

class DataExportSheet extends ConsumerStatefulWidget {
  const DataExportSheet({super.key});

  @override
  ConsumerState<DataExportSheet> createState() => _DataExportSheetState();
}

class _DataExportSheetState extends ConsumerState<DataExportSheet> {
  _ExportFormat _format = _ExportFormat.json;
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).user;
    final drinks =
        ref.watch(drinkLogControllerProvider).asData?.value ?? const <DrinkLog>[];
    final sleeps =
        ref.watch(sleepControllerProvider).asData?.value ?? const <SleepRecord>[];
    final heartRates =
        ref.watch(heartRateControllerProvider).asData?.value ??
            const <HeartRateRecord>[];

    final exportText = _format == _ExportFormat.json
        ? HealthDataExporter.toJsonString(
            user: user,
            drinkLogs: drinks,
            sleepRecords: sleeps,
            heartRateRecords: heartRates,
          )
        : HealthDataExporter.toCsvString(
            drinkLogs: drinks,
            sleepRecords: sleeps,
            heartRateRecords: heartRates,
          );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.download_outlined,
                  color: AppColors.primaryTeal,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Export Personal Data',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${drinks.length} drinks · ${sleeps.length} sleep · ${heartRates.length} heart rate records',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<_ExportFormat>(
            key: const Key('export_format_selector'),
            showSelectedIcon: false,
            segments: const [
              ButtonSegment<_ExportFormat>(
                value: _ExportFormat.json,
                label: Text('JSON'),
              ),
              ButtonSegment<_ExportFormat>(
                value: _ExportFormat.csv,
                label: Text('CSV'),
              ),
            ],
            selected: {_format},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                setState(() {
                  _format = selection.first;
                  _copied = false;
                });
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  exportText,
                  key: const Key('export_preview_text'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            key: const Key('copy_export_button'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: exportText));
              HapticFeedback.lightImpact();
              if (!mounted) {
                return;
              }
              setState(() {
                _copied = true;
              });
            },
            icon: Icon(
              _copied ? Icons.check_rounded : Icons.copy_rounded,
              size: 18,
            ),
            label: Text(
              _copied
                  ? 'Copied ${_format.name.toUpperCase()} to Clipboard'
                  : 'Copy ${_format.name.toUpperCase()}',
            ),
          ),
        ],
      ),
    );
  }
}
