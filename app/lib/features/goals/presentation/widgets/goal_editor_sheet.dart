import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/goals/domain/user_goal.dart';
import 'package:alcohol_health_app/features/goals/presentation/goal_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showGoalEditorSheet(
  BuildContext context, {
  UserGoal? existingGoal,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => GoalEditorSheet(existingGoal: existingGoal),
  );
}

class GoalEditorSheet extends ConsumerStatefulWidget {
  const GoalEditorSheet({super.key, this.existingGoal});

  final UserGoal? existingGoal;

  @override
  ConsumerState<GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends ConsumerState<GoalEditorSheet> {
  late bool _hasDailyLimit;
  late double _dailyLimit;
  late bool _hasWeeklyLimit;
  late double _weeklyLimit;
  late int _alcoholFreeDaysTarget;
  late bool _isPaused;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final g = widget.existingGoal;
    _hasDailyLimit = g == null ? true : g.dailyMaxStandardDrinks != null;
    _dailyLimit = g?.dailyMaxStandardDrinks ?? 2.0;
    _hasWeeklyLimit = g == null ? true : g.weeklyMaxStandardDrinks != null;
    _weeklyLimit = g?.weeklyMaxStandardDrinks ?? 10.0;
    _alcoholFreeDaysTarget = g?.weeklyAlcoholFreeDaysTarget ?? 2;
    _isPaused = g?.isPaused ?? false;
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(goalControllerProvider.notifier).saveGoal(
            dailyMaxStandardDrinks: _hasDailyLimit ? _dailyLimit : null,
            weeklyMaxStandardDrinks: _hasWeeklyLimit ? _weeklyLimit : null,
            weeklyAlcoholFreeDaysTarget: _alcoholFreeDaysTarget,
            isPaused: _isPaused,
          );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.existingGoal == null
                  ? 'Set Personal Goals'
                  : 'Edit Personal Goals',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Choose gentle targets that fit your own rhythm. You can adjust or pause them anytime.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _LimitStepperRow(
              key: const Key('goal_daily_limit_row'),
              label: 'Daily pace target',
              subtitle: 'Standard drinks per day',
              enabled: _hasDailyLimit,
              value: _dailyLimit,
              step: 0.5,
              min: 0.5,
              max: 20,
              onToggle: (v) => setState(() => _hasDailyLimit = v),
              onChanged: (v) => setState(() => _dailyLimit = v),
            ),
            const SizedBox(height: AppSpacing.md),
            _LimitStepperRow(
              key: const Key('goal_weekly_limit_row'),
              label: 'Weekly pace target',
              subtitle: 'Standard drinks over 7 days',
              enabled: _hasWeeklyLimit,
              value: _weeklyLimit,
              step: 1.0,
              min: 1.0,
              max: 70,
              onToggle: (v) => setState(() => _hasWeeklyLimit = v),
              onChanged: (v) => setState(() => _weeklyLimit = v),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Alcohol-free days per week',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(8, (days) {
                final selected = _alcoholFreeDaysTarget == days;
                return ChoiceChip(
                  key: Key('goal_af_day_chip_$days'),
                  label: Text('$days d'),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _alcoholFreeDaysTarget = days),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile.adaptive(
              key: const Key('goal_pause_switch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Pause goals for now'),
              subtitle: const Text(
                'Keep logging freely without active targets.',
              ),
              value: _isPaused,
              onChanged: (v) => setState(() => _isPaused = v),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const Key('save_goal_button'),
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? 'Saving...' : 'Save Personal Goals'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LimitStepperRow extends StatelessWidget {
  const _LimitStepperRow({
    super.key,
    required this.label,
    required this.subtitle,
    required this.enabled,
    required this.value,
    required this.step,
    required this.min,
    required this.max,
    required this.onToggle,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool enabled;
  final double value;
  final double step;
  final double min;
  final double max;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(value: enabled, onChanged: onToggle),
            ],
          ),
          if (enabled) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.filledTonal(
                  tooltip: 'Decrease',
                  onPressed: value > min
                      ? () => onChanged((value - step).clamp(min, max))
                      : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                Expanded(
                  child: Text(
                    '$formatted std drinks',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Increase',
                  onPressed: value < max
                      ? () => onChanged((value + step).clamp(min, max))
                      : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
