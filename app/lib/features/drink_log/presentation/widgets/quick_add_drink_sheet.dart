import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/core/utils/alcohol_calculator.dart';
import 'package:alcohol_health_app/features/drink_catalog/domain/drink_catalog_item.dart';
import 'package:alcohol_health_app/features/drink_catalog/presentation/drink_catalog_controller.dart';
import 'package:alcohol_health_app/features/drink_catalog/presentation/widgets/barcode_scanner_sheet.dart';
import 'package:alcohol_health_app/features/drink_catalog/presentation/widgets/drink_database_sheet.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:alcohol_health_app/features/drink_log/presentation/drink_log_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _BasketDraftItem {
  const _BasketDraftItem({
    required this.drinkName,
    required this.category,
    required this.volumeMl,
    required this.quantity,
    required this.unitLabel,
    required this.abvPercent,
    this.costAmount,
    this.note,
  });

  final String drinkName;
  final String category;
  final int volumeMl;
  final int quantity;
  final String unitLabel;
  final double abvPercent;
  final double? costAmount;
  final String? note;

  double get pureAlcoholGrams => AlcoholCalculator.calculatePureAlcoholGrams(
        volumeMl: volumeMl,
        abvPercent: abvPercent,
        quantity: quantity,
      );

  _BasketDraftItem copyWith({int? quantity}) {
    return _BasketDraftItem(
      drinkName: drinkName,
      category: category,
      volumeMl: volumeMl,
      quantity: quantity ?? this.quantity,
      unitLabel: unitLabel,
      abvPercent: abvPercent,
      costAmount: costAmount,
      note: note,
    );
  }
}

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
  late final TextEditingController _costController;
  late final TextEditingController _noteController;

  late String _selectedCategory;
  late String _selectedUnitLabel;
  late int _quantity;
  String? _selectedPresetId;
  bool _isSaving = false;
  String? _submitError;

  final List<_BasketDraftItem> _basket = [];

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
    _costController = TextEditingController(
      text: existing?.costAmount != null
          ? existing!.costAmount!.toStringAsFixed(
              existing.costAmount! == existing.costAmount!.roundToDouble()
                  ? 0
                  : 2,
            )
          : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _selectedCategory = existing?.category ?? 'beer';
    _selectedUnitLabel = existing?.unitLabel ?? 'bottle';
    _quantity = existing?.quantity ?? 1;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _volumeController.dispose();
    _abvController.dispose();
    _costController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double get _currentFormPureAlcoholGrams {
    final volume = int.tryParse(_volumeController.text.trim());
    final abv = double.tryParse(_abvController.text.trim());
    if (volume == null || volume <= 0 || abv == null || abv < 0 || abv > 100) {
      return 0.0;
    }
    return AlcoholCalculator.calculatePureAlcoholGrams(
      volumeMl: volume,
      abvPercent: abv,
      quantity: _quantity,
    );
  }

  double get _previewPureAlcoholGrams {
    if (_basket.isEmpty) {
      return _currentFormPureAlcoholGrams;
    }
    final basketSum = _basket.fold<double>(
      0.0,
      (acc, item) => acc + item.pureAlcoholGrams,
    );
    return ((basketSum + _currentFormPureAlcoholGrams) * 100).roundToDouble() /
        100;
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
      _selectedUnitLabel = preset.unitLabel;
      _volumeController.text = preset.volumeMl.toString();
      _abvController.text = preset.abvPercent.toStringAsFixed(1);
      _submitError = null;
    });
  }

  void _applyCatalogSelection(DrinkSelectionResult result) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedPresetId = null;
      _nameController.text = result.drinkName;
      _selectedCategory = result.category;
      _selectedUnitLabel = result.unitLabel;
      _volumeController.text = result.volumeMl.toString();
      _abvController.text = result.abvPercent.toStringAsFixed(1);
      _submitError = null;
    });
  }

  Future<void> _openDrinkDatabase() async {
    final result = await showDrinkDatabaseSheet(context);
    if (result != null && mounted) {
      _applyCatalogSelection(result);
    }
  }

  Future<void> _openBarcodeScanner() async {
    final result = await showBarcodeScannerSheet(context);
    if (result != null && mounted) {
      _applyCatalogSelection(result);
    }
  }

  void _addCurrentToBasket() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    final volume = int.parse(_volumeController.text.trim());
    final abv = double.parse(_abvController.text.trim());
    final cost = double.tryParse(_costController.text.trim());
    final note = _noteController.text.trim();

    HapticFeedback.selectionClick();
    setState(() {
      _basket.add(
        _BasketDraftItem(
          drinkName: _nameController.text.trim(),
          category: _selectedCategory,
          volumeMl: volume,
          quantity: _quantity,
          unitLabel: _selectedUnitLabel,
          abvPercent: abv,
          costAmount: cost,
          note: note.isEmpty ? null : note,
        ),
      );
      _selectedPresetId = null;
      _nameController.clear();
      _volumeController.clear();
      _abvController.clear();
      _costController.clear();
      _noteController.clear();
      _quantity = 1;
      _submitError = null;
    });
  }

  Future<void> _save() async {
    final hasCurrentInput = _nameController.text.trim().isNotEmpty ||
        _volumeController.text.trim().isNotEmpty ||
        _abvController.text.trim().isNotEmpty;

    if (_isEditing || _basket.isEmpty || hasCurrentInput) {
      final form = _formKey.currentState;
      if (form == null || !form.validate()) {
        return;
      }
    }

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    try {
      final controller = ref.read(drinkLogControllerProvider.notifier);
      final existing = widget.existingLog;

      if (existing != null) {
        final parsedCost = double.tryParse(_costController.text.trim());
        await controller.updateDrink(
          existing: existing,
          drinkName: _nameController.text.trim(),
          category: _selectedCategory,
          volumeMl: int.parse(_volumeController.text.trim()),
          quantity: _quantity,
          unitLabel: _selectedUnitLabel,
          abvPercent: double.parse(_abvController.text.trim()),
          costAmount: parsedCost,
          clearCostAmount: _costController.text.trim().isEmpty,
          note: _noteController.text,
        );
      } else if (_basket.isNotEmpty) {
        final parsedCost = double.tryParse(_costController.text.trim());
        final itemsToSave = [
          ..._basket,
          if (hasCurrentInput)
            _BasketDraftItem(
              drinkName: _nameController.text.trim(),
              category: _selectedCategory,
              volumeMl: int.parse(_volumeController.text.trim()),
              quantity: _quantity,
              unitLabel: _selectedUnitLabel,
              abvPercent: double.parse(_abvController.text.trim()),
              costAmount: parsedCost,
              note: _noteController.text.trim().isEmpty
                  ? null
                  : _noteController.text.trim(),
            ),
        ];

        await controller.addMultipleDrinks(
          itemsToSave
              .map(
                (item) => (
                  drinkName: item.drinkName,
                  category: item.category,
                  volumeMl: item.volumeMl,
                  quantity: item.quantity,
                  unitLabel: item.unitLabel,
                  abvPercent: item.abvPercent,
                  costAmount: item.costAmount,
                  note: item.note,
                ),
              )
              .toList(),
        );
      } else {
        await controller.addDrink(
          drinkName: _nameController.text.trim(),
          category: _selectedCategory,
          volumeMl: int.parse(_volumeController.text.trim()),
          quantity: _quantity,
          unitLabel: _selectedUnitLabel,
          abvPercent: double.parse(_abvController.text.trim()),
          costAmount: double.tryParse(_costController.text.trim()),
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
      await ref.read(drinkLogControllerProvider.notifier).deleteDrink(existing.id);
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
        _submitError = 'Unable to delete drink log. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final totalCount = _basket.length +
        (_nameController.text.trim().isNotEmpty && !_isEditing ? 1 : 0);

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
                      _isEditing ? 'Edit Drink' : 'Log Drinks',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed:
                        _isSaving ? null : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.alcoholAmber.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.alcoholAmber.withValues(alpha: 0.24),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _basket.isNotEmpty
                              ? 'Basket total (${_basket.length} queued)'
                              : 'Estimated pure alcohol',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_previewStandardDrinks.toStringAsFixed(2)} WHO drinks',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${_previewPureAlcoholGrams.toStringAsFixed(1)} g · ${_previewStandardDrinks.toStringAsFixed(1)} WHO drinks',
                      key: const Key('pure_alcohol_preview'),
                      style: AppTheme.metricValueStyle.copyWith(
                        fontSize: 18,
                        color: AppColors.alcoholAmber,
                      ),
                    ),
                  ],
                ),
              ),
              if (_basket.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Drink Basket (${_basket.length})',
                  key: const Key('drink_basket_header'),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                ..._basket.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.drinkName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${item.quantity} ${DrinkUnitLabels.label(item.unitLabel, quantity: item.quantity)} × ${item.volumeMl}ml · ${item.abvPercent.toStringAsFixed(1)}% · ${item.pureAlcoholGrams.toStringAsFixed(1)} g',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove item',
                          visualDensity: VisualDensity.compact,
                          onPressed: _isSaving
                              ? null
                              : () => setState(() => _basket.removeAt(idx)),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                      ],
                    ),
                  );
                }),
              ],
              if (!_isEditing) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('open_drink_database_button'),
                        onPressed: _isSaving ? null : _openDrinkDatabase,
                        icon: const Icon(Icons.menu_book_rounded, size: 18),
                        label: const Text(
                          'Database',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('open_barcode_scanner_button'),
                        onPressed: _isSaving ? null : _openBarcodeScanner,
                        icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                        label: const Text(
                          'Scan Bottle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                ..._buildFavoritesSection(theme),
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
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('drink_name_field'),
                controller: _nameController,
                enabled: !_isSaving,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Drink Name',
                  hintText: 'e.g. Beer, Red Wine, Whisky',
                ),
                onChanged: (_) => setState(() => _selectedPresetId = null),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a drink name.';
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
                      onChanged: (_) => setState(() => _selectedPresetId = null),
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
                      onChanged: (_) => setState(() => _selectedPresetId = null),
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
              Row(
                children: [
                  Text(
                    'Quantity',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton.outlined(
                    key: const Key('drink_qty_decrement'),
                    tooltip: 'Decrease quantity',
                    onPressed: _isSaving || _quantity <= 1
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            setState(() => _quantity--);
                          },
                    icon: const Icon(Icons.remove_rounded, size: 18),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      '$_quantity',
                      key: const Key('drink_qty_value'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  IconButton.outlined(
                    key: const Key('drink_qty_increment'),
                    tooltip: 'Increase quantity',
                    onPressed: _isSaving || _quantity >= 50
                        ? null
                        : () {
                            HapticFeedback.selectionClick();
                            setState(() => _quantity++);
                          },
                    icon: const Icon(Icons.add_rounded, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: DrinkUnitLabels.all.map((unit) {
                  return ChoiceChip(
                    key: Key('drink_unit_$unit'),
                    label: Text(DrinkUnitLabels.label(unit, quantity: _quantity)),
                    selected: _selectedUnitLabel == unit,
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() => _selectedUnitLabel = unit),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('drink_cost_field'),
                controller: _costController,
                enabled: !_isSaving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Cost (optional)',
                  hintText: 'e.g. 500',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) {
                  final raw = value?.trim() ?? '';
                  if (raw.isEmpty) {
                    return null;
                  }
                  final parsed = double.tryParse(raw);
                  if (parsed == null || parsed < 0 || parsed > 10000000) {
                    return 'Enter a valid cost (>= 0).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('drink_note_field'),
                controller: _noteController,
                enabled: !_isSaving,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Dinner with friends...',
                ),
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
              if (!_isEditing) ...[
                OutlinedButton.icon(
                  key: const Key('add_to_basket_button'),
                  onPressed: _isSaving ? null : _addCurrentToBasket,
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                  label: const Text('Add to Basket (+ Another Drink)'),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              FilledButton(
                key: const Key('save_drink_button'),
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _isEditing
                            ? 'Save Changes'
                            : (_basket.isNotEmpty
                                ? 'Save ${totalCount > 0 ? totalCount : _basket.length} Drinks'
                                : 'Save Drink'),
                      ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  key: const Key('delete_drink_button'),
                  onPressed: _isSaving ? null : _delete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(
                      color: theme.colorScheme.error.withValues(alpha: 0.4),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Delete Drink'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFavoritesSection(ThemeData theme) {
    final catalogItems =
        ref.watch(drinkCatalogControllerProvider).asData?.value ??
            const <DrinkCatalogItem>[];
    final favorites = catalogItems.where((item) => item.isFavorite).toList();
    if (favorites.isEmpty) {
      return const [];
    }

    return [
      const SizedBox(height: AppSpacing.md),
      Text(
        'Favorite Drinks',
        key: const Key('quick_add_favorites_header'),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: favorites.take(6).map((item) {
          return ActionChip(
            key: Key('favorite_chip_${item.id}'),
            avatar: const Icon(
              Icons.favorite_rounded,
              size: 16,
              color: AppColors.heartRateRose,
            ),
            label: Text(
              '${item.name} · ${item.defaultVolumeMl}ml',
            ),
            onPressed: _isSaving
                ? null
                : () => _applyCatalogSelection(
                      DrinkSelectionResult(
                        drinkName: item.name,
                        brand: item.brand,
                        category: item.category,
                        volumeMl: item.defaultVolumeMl,
                        unitLabel: item.defaultUnitLabel,
                        abvPercent: item.abvPercent,
                        barcode: item.barcode,
                      ),
                    ),
          );
        }).toList(),
      ),
    ];
  }
}
