import 'package:alcohol_health_app/core/l10n/app_strings.dart';
import 'package:alcohol_health_app/core/l10n/locale_controller.dart';
import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/widgets/bento_surface.dart';
import 'package:alcohol_health_app/features/settings/presentation/reminder_settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SmartRemindersCard extends ConsumerWidget {
  const SmartRemindersCard({super.key});

  TimeOfDay _parseTime(String hhmm) {
    final parts = hhmm.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 21 : 21;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickTime(
    BuildContext context, {
    required String currentTime,
    required ValueChanged<String> onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseTime(currentTime),
    );
    if (picked != null) {
      HapticFeedback.selectionClick();
      onSelected(_formatTime(picked));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings(ref.watch(localeControllerProvider));
    final settings = ref.watch(reminderSettingsControllerProvider);
    final ctrl = ref.read(reminderSettingsControllerProvider.notifier);

    return BentoSurface(
      key: const Key('smart_reminders_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.smartRemindersTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            strings.smartRemindersSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ReminderRow(
            switchKey: const Key('reminder_checkin_switch'),
            timeKey: const Key('reminder_checkin_time'),
            icon: Icons.mood_rounded,
            label: strings.dailyCheckInReminder,
            enabled: settings.dailyCheckInEnabled,
            time: settings.dailyCheckInTime,
            onToggle: (v) =>
                ctrl.update(settings.copyWith(dailyCheckInEnabled: v)),
            onPickTime: () => _pickTime(
              context,
              currentTime: settings.dailyCheckInTime,
              onSelected: (t) =>
                  ctrl.update(settings.copyWith(dailyCheckInTime: t)),
            ),
          ),
          const Divider(height: 1),
          _ReminderRow(
            switchKey: const Key('reminder_water_switch'),
            timeKey: const Key('reminder_water_time'),
            icon: Icons.water_drop_outlined,
            label: strings.waterReminder,
            enabled: settings.waterReminderEnabled,
            time: settings.waterReminderTime,
            onToggle: (v) =>
                ctrl.update(settings.copyWith(waterReminderEnabled: v)),
            onPickTime: () => _pickTime(
              context,
              currentTime: settings.waterReminderTime,
              onSelected: (t) =>
                  ctrl.update(settings.copyWith(waterReminderTime: t)),
            ),
          ),
          const Divider(height: 1),
          _ReminderRow(
            switchKey: const Key('reminder_sleep_switch'),
            timeKey: const Key('reminder_sleep_time'),
            icon: Icons.bedtime_outlined,
            label: strings.sleepReminder,
            enabled: settings.sleepReminderEnabled,
            time: settings.sleepReminderTime,
            onToggle: (v) =>
                ctrl.update(settings.copyWith(sleepReminderEnabled: v)),
            onPickTime: () => _pickTime(
              context,
              currentTime: settings.sleepReminderTime,
              onSelected: (t) =>
                  ctrl.update(settings.copyWith(sleepReminderTime: t)),
            ),
          ),
          const Divider(height: 1),
          _ReminderRow(
            switchKey: const Key('reminder_goal_switch'),
            timeKey: const Key('reminder_goal_time'),
            icon: Icons.flag_outlined,
            label: strings.goalProgressReminder,
            enabled: settings.goalProgressEnabled,
            time: settings.goalProgressTime,
            onToggle: (v) =>
                ctrl.update(settings.copyWith(goalProgressEnabled: v)),
            onPickTime: () => _pickTime(
              context,
              currentTime: settings.goalProgressTime,
              onSelected: (t) =>
                  ctrl.update(settings.copyWith(goalProgressTime: t)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.switchKey,
    required this.timeKey,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.time,
    required this.onToggle,
    required this.onPickTime,
  });

  final Key switchKey;
  final Key timeKey;
  final IconData icon;
  final String label;
  final bool enabled;
  final String time;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: enabled
                ? AppColors.primaryBotanical
                : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            key: timeKey,
            onPressed: enabled ? onPickTime : null,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              time,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Switch(
            key: switchKey,
            value: enabled,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              onToggle(v);
            },
          ),
        ],
      ),
    );
  }
}
