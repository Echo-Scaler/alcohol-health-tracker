import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/heart_rate/domain/heart_rate_record.dart';
import 'package:alcohol_health_app/features/heart_rate/presentation/heart_rate_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showQuickAddHeartRateSheet(
  BuildContext context, {
  HeartRateRecord? existingRecord,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) =>
        QuickAddHeartRateSheet(existingRecord: existingRecord),
  );
}

class QuickAddHeartRateSheet extends ConsumerStatefulWidget {
  const QuickAddHeartRateSheet({super.key, this.existingRecord});

  final HeartRateRecord? existingRecord;

  @override
  ConsumerState<QuickAddHeartRateSheet> createState() =>
      _QuickAddHeartRateSheetState();
}

class _QuickAddHeartRateSheetState
    extends ConsumerState<QuickAddHeartRateSheet> {
  static const List<int> _quickBpmPresets = [58, 62, 68, 75];

  final _formKey = GlobalKey<FormState>();
  final _bpmController = TextEditingController(text: '62');
  final _noteController = TextEditingController();

  String _selectedContext = 'resting';
  bool _isSaving = false;
  String? _submitError;

  bool get _isEditing => widget.existingRecord != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRecord;
    if (existing != null) {
      _bpmController.text = existing.bpm.toString();
      _selectedContext = existing.context;
      _noteController.text = existing.note ?? '';
    }
  }

  @override
  void dispose() {
    _bpmController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int? get _parsedBpm => int.tryParse(_bpmController.text.trim());

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    try {
      final existing = widget.existingRecord;
      if (existing != null) {
        await ref.read(heartRateControllerProvider.notifier).updateHeartRate(
              existing: existing,
              bpm: int.parse(_bpmController.text.trim()),
              context: _selectedContext,
              note: _noteController.text,
            );
      } else {
        await ref.read(heartRateControllerProvider.notifier).addHeartRate(
              bpm: int.parse(_bpmController.text.trim()),
              context: _selectedContext,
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
        _submitError = 'Unable to save heart rate. Please try again.';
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
      await ref
          .read(heartRateControllerProvider.notifier)
          .deleteHeartRate(existing.id);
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
        _submitError = 'Unable to delete heart rate. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bpmValue = _parsedBpm;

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
                      color: AppColors.heartRateRose.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      color: AppColors.heartRateRose,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Heart Rate' : 'Log Heart Rate',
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
                  color: AppColors.heartRateRose.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.heartRateRose.withValues(alpha: 0.22),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(
                      HeartRateContexts.label(_selectedContext),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      bpmValue != null ? '$bpmValue bpm' : '-- bpm',
                      key: const Key('heart_rate_preview'),
                      style: AppTheme.metricValueStyle.copyWith(
                        fontSize: 22,
                        color: AppColors.heartRateRose,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Quick BPM',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: _quickBpmPresets.map((presetBpm) {
                  return ChoiceChip(
                    key: Key('hr_preset_$presetBpm'),
                    label: Text('$presetBpm bpm'),
                    selected: bpmValue == presetBpm,
                    onSelected: _isSaving
                        ? null
                        : (_) {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _bpmController.text = presetBpm.toString();
                            });
                          },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('hr_bpm_field'),
                controller: _bpmController,
                enabled: !_isSaving,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Heart Rate (bpm)',
                  hintText: '30–250',
                ),
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  final parsed = int.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed < 30 || parsed > 250) {
                    return 'Enter a valid heart rate between 30 and 250 bpm.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Context',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: HeartRateContexts.all.map((ctx) {
                  return ChoiceChip(
                    key: Key('hr_context_$ctx'),
                    label: Text(HeartRateContexts.label(ctx)),
                    selected: _selectedContext == ctx,
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() {
                              _selectedContext = ctx;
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
                key: const Key('hr_note_field'),
                controller: _noteController,
                enabled: !_isSaving,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Morning smartwatch reading...',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                key: const Key('save_heart_rate_button'),
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Save Changes' : 'Save Heart Rate'),
              ),
              if (_isEditing) ...[
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  key: const Key('delete_heart_rate_button'),
                  onPressed: _isSaving ? null : _delete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(
                      color: theme.colorScheme.error.withValues(alpha: 0.4),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Delete Heart Rate'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
