import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/sleep/domain/sleep_record.dart';
import 'package:alcohol_health_app/features/sleep/presentation/sleep_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showQuickAddSleepSheet(
  BuildContext context, {
  SleepRecord? existingRecord,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => QuickAddSleepSheet(existingRecord: existingRecord),
  );
}

class QuickAddSleepSheet extends ConsumerStatefulWidget {
  const QuickAddSleepSheet({super.key, this.existingRecord});

  final SleepRecord? existingRecord;

  @override
  ConsumerState<QuickAddSleepSheet> createState() => _QuickAddSleepSheetState();
}

class _QuickAddSleepSheetState extends ConsumerState<QuickAddSleepSheet> {
  final _formKey = GlobalKey<FormState>();
  final _hoursController = TextEditingController(text: '7');
  final _minutesController = TextEditingController(text: '30');
  final _noteController = TextEditingController();

  String? _selectedPresetId = '7h30m';
  int? _qualityRating = 4;
  bool _isSaving = false;
  String? _submitError;

  bool get _isEditing => widget.existingRecord != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRecord;
    if (existing != null) {
      _hoursController.text = (existing.durationMinutes ~/ 60).toString();
      _minutesController.text = (existing.durationMinutes % 60).toString();
      _qualityRating = existing.qualityRating;
      _noteController.text = existing.note ?? '';
      _selectedPresetId = null;
    }
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int get _totalMinutes {
    final hours = int.tryParse(_hoursController.text.trim()) ?? 0;
    final minutes = int.tryParse(_minutesController.text.trim()) ?? 0;
    return (hours * 60) + minutes;
  }

  String get _formattedPreview {
    final total = _totalMinutes;
    if (total <= 0) {
      return '--';
    }
    final h = total ~/ 60;
    final m = total % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  void _applyPreset(SleepPreset preset) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedPresetId = preset.id;
      _hoursController.text = preset.hours.toString();
      _minutesController.text = preset.minutes.toString();
      _submitError = null;
    });
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final totalMinutes = _totalMinutes;
    if (totalMinutes < 1 || totalMinutes > 1440) {
      setState(() {
        _submitError = 'Total sleep duration must be between 1 minute and 24 hours.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    try {
      final existing = widget.existingRecord;
      if (existing != null) {
        await ref.read(sleepControllerProvider.notifier).updateSleep(
              existing: existing,
              durationMinutes: totalMinutes,
              qualityRating: _qualityRating,
              note: _noteController.text,
            );
      } else {
        await ref.read(sleepControllerProvider.notifier).addSleep(
              durationMinutes: totalMinutes,
              qualityRating: _qualityRating,
              note: _noteController.text,
            );
      }
      HapticFeedback.lightImpact();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _submitError = 'Unable to save sleep record. Please try again.';
      });
    }
  }

  Future<void> _delete() async {
    final existing = widget.existingRecord;
    if (existing == null) {
      return;
    }

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    try {
      await ref.read(sleepControllerProvider.notifier).deleteSleep(existing.id);
      HapticFeedback.mediumImpact();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _submitError = 'Unable to delete sleep record. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        bottomInset + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
                      color: AppColors.sleepIndigo.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.bedtime_outlined,
                      color: AppColors.sleepIndigo,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Sleep' : 'Log Sleep',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.sleepIndigo.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.sleepIndigo.withValues(alpha: 0.22),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(
                      'Duration preview',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      _formattedPreview,
                      key: const Key('sleep_duration_preview'),
                      style: AppTheme.metricValueStyle.copyWith(
                        fontSize: 22,
                        color: AppColors.sleepIndigo,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Quick Presets',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: SleepPreset.defaults.map((preset) {
                  return ChoiceChip(
                    key: Key('sleep_preset_${preset.id}'),
                    label: Text(preset.label),
                    selected: _selectedPresetId == preset.id,
                    onSelected: _isSaving ? null : (_) => _applyPreset(preset),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('sleep_hours_field'),
                      controller: _hoursController,
                      enabled: !_isSaving,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Hours'),
                      onChanged: (_) => setState(() {
                        _selectedPresetId = null;
                        _submitError = null;
                      }),
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 0 || parsed > 24) {
                          return '0–24h';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      key: const Key('sleep_minutes_field'),
                      controller: _minutesController,
                      enabled: !_isSaving,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Minutes'),
                      onChanged: (_) => setState(() {
                        _selectedPresetId = null;
                        _submitError = null;
                      }),
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 0 || parsed > 59) {
                          return '0–59m';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Subjective Quality (1–5)',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [1, 2, 3, 4, 5].map((rating) {
                  return ChoiceChip(
                    key: Key('sleep_quality_$rating'),
                    label: Text('$rating / 5'),
                    selected: _qualityRating == rating,
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() {
                              _qualityRating = rating;
                            }),
                  );
                }).toList(),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _submitError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('sleep_note_field'),
                controller: _noteController,
                enabled: !_isSaving,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Woke up refreshed, late bedtime...',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                key: const Key('save_sleep_button'),
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Save Changes' : 'Save Sleep'),
              ),
              if (_isEditing) ...[
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  key: const Key('delete_sleep_button'),
                  onPressed: _isSaving ? null : _delete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(
                      color: theme.colorScheme.error.withValues(alpha: 0.4),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Delete Sleep Record'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
