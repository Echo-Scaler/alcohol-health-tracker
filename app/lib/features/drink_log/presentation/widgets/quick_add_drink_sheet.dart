import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/drink_log_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showQuickAddDrinkSheet(
  BuildContext context, {
  required double standardDrinkUnitGrams,
  DrinkLog? existingLog,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => QuickAddDrinkSheet(
      standardDrinkUnitGrams: standardDrinkUnitGrams,
      existingLog: existingLog,
    ),
  );
}

class QuickAddDrinkSheet extends ConsumerStatefulWidget {
  const QuickAddDrinkSheet({
    super.key,
    required this.standardDrinkUnitGrams,
    this.existingLog,
  });

  final double standardDrinkUnitGrams;
  final DrinkLog? existingLog;

  @override
  ConsumerState<QuickAddDrinkSheet> createState() => _QuickAddDrinkSheetState();
}

class _QuickAddDrinkSheetState extends ConsumerState<QuickAddDrinkSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _volumeController;
  late final TextEditingController _abvController;
  late final TextEditingController _noteController;

  late String _selectedCategory;
  String? _selectedPresetId;
  bool _isSaving = false;
  String? _submitError;

  bool get _isEditing => widget.existingLog != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingLog;
    _nameController = TextEditingController(text: existing?.drinkName ?? '');
    _volumeController = TextEditingController(
      text: existing != null ? existing.volumeMl.toString() : '',
    );
    _abvController = TextEditingController(
      text: existing != null ? existing.abvPercent.toStringAsFixed(1) : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _selectedCategory = existing?.category ?? 'beer';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _volumeController.dispose();
    _abvController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double get _previewPureAlcoholGrams {
    final volume = int.tryParse(_volumeController.text.trim());
    final abv = double.tryParse(_abvController.text.trim());
    if (volume == null || volume <= 0 || abv == null || abv < 0 || abv > 100) {
      return 0.0;
    }
    return AlcoholCalculator.calculatePureAlcoholGrams(
      volumeMl: volume,
      abvPercent: abv,
    );
  }

  double get _previewStandardDrinks {
    return AlcoholCalculator.calculateStandardDrinks(
      pureAlcoholGrams: _previewPureAlcoholGrams,
      standardDrinkGrams: widget.standardDrinkUnitGrams,
    );
  }

  void _applyPreset(DrinkPreset preset) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedPresetId = preset.id;
      _nameController.text = preset.drinkName;
      _selectedCategory = preset.category;
      _volumeController.text = preset.volumeMl.toString();
      _abvController.text = preset.abvPercent.toStringAsFixed(1);
      _submitError = null;
    });
  }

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
      final volumeMl = int.parse(_volumeController.text.trim());
      final abvPercent = double.parse(_abvController.text.trim());
      final notifier = ref.read(drinkLogControllerProvider.notifier);

      if (_isEditing) {
        await notifier.updateDrink(
          existing: widget.existingLog!,
          drinkName: _nameController.text,
          category: _selectedCategory,
          volumeMl: volumeMl,
          abvPercent: abvPercent,
          note: _noteController.text,
        );
      } else {
        await notifier.addDrink(
          drinkName: _nameController.text,
          category: _selectedCategory,
          volumeMl: volumeMl,
          abvPercent: abvPercent,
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
        _submitError = 'Unable to save drink log. Please try again.';
      });
    }
  }

  Future<void> _delete() async {
    final existing = widget.existingLog;
    if (existing == null) {
      return;
    }

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    try {
      await ref
          .read(drinkLogControllerProvider.notifier)
          .deleteDrink(existing.id);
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
        _submitError = 'Unable to delete drink log. Please try again.';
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
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Drink Log' : 'Log Drink',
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
              const SizedBox(height: AppSpacing.sm),
              Container(
                key: const Key('quick_add_alcohol_preview'),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.alcoholAmber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(
                      'Pure alcohol preview',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${_previewPureAlcoholGrams.toStringAsFixed(1)} g · ${_previewStandardDrinks.toStringAsFixed(1)} WHO drinks',
                      key: const Key('quick_add_preview_value'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              if (!_isEditing) ...[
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
                  children: DrinkPreset.defaults.map((preset) {
                    return ChoiceChip(
                      key: Key('preset_${preset.id}'),
                      label: Text(preset.label),
                      selected: _selectedPresetId == preset.id,
                      onSelected: _isSaving ? null : (_) => _applyPreset(preset),
                    );
                  }).toList(),
                ),
              ],
              if (_submitError != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _submitError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('drink_name_field'),
                controller: _nameController,
                enabled: !_isSaving,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Drink Name',
                  hintText: 'e.g. Craft Lager',
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Please enter a drink name.';
                  }
                  if (trimmed.length > 100) {
                    return 'Drink name must be 100 characters or fewer.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('drink_volume_field'),
                      controller: _volumeController,
                      enabled: !_isSaving,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Volume (ml)',
                        hintText: '350',
                      ),
                      onChanged: (_) => setState(() {
                        _selectedPresetId = null;
                      }),
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 1 || parsed > 5000) {
                          return 'Enter 1–5000 ml.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      key: const Key('drink_abv_field'),
                      controller: _abvController,
                      enabled: !_isSaving,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'ABV (%)',
                        hintText: '5.0',
                      ),
                      onChanged: (_) => setState(() {
                        _selectedPresetId = null;
                      }),
                      validator: (value) {
                        final parsed = double.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 0 || parsed > 100) {
                          return 'Enter 0–100%.';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Category',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: DrinkCategories.all.map((category) {
                  return ChoiceChip(
                    key: Key('category_$category'),
                    label: Text(DrinkCategories.label(category)),
                    selected: _selectedCategory == category,
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() {
                              _selectedCategory = category;
                            }),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('drink_note_field'),
                controller: _noteController,
                enabled: !_isSaving,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Dinner, social, relaxing...',
                ),
                validator: (value) {
                  if (value != null && value.trim().length > 500) {
                    return 'Note must be 500 characters or fewer.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                key: const Key('save_drink_button'),
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Update Drink' : 'Save Drink'),
              ),
              if (_isEditing) ...[
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  key: const Key('delete_drink_button'),
                  onPressed: _isSaving ? null : _delete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.colorScheme.error,
                  ),
                  label: Text(
                    'Delete Drink',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
