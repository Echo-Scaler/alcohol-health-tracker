import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/drink_catalog/domain/drink_catalog_item.dart';
import 'package:alcohol_health_app/features/drink_catalog/presentation/drink_catalog_controller.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<DrinkCatalogItem?> showCustomDrinkEditorSheet(
  BuildContext context, {
  String? initialBarcode,
}) {
  return showModalBottomSheet<DrinkCatalogItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => CustomDrinkEditorSheet(
      initialBarcode: initialBarcode,
    ),
  );
}

class CustomDrinkEditorSheet extends ConsumerStatefulWidget {
  const CustomDrinkEditorSheet({
    super.key,
    this.initialBarcode,
  });

  final String? initialBarcode;

  @override
  ConsumerState<CustomDrinkEditorSheet> createState() =>
      _CustomDrinkEditorSheetState();
}

class _CustomDrinkEditorSheetState
    extends ConsumerState<CustomDrinkEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _volumeController = TextEditingController(text: '350');
  final _abvController = TextEditingController(text: '5.0');
  late final TextEditingController _barcodeController;

  String _selectedCategory = 'beer';
  String _selectedUnitLabel = 'can';
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _barcodeController = TextEditingController(
      text: widget.initialBarcode ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _volumeController.dispose();
    _abvController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final created = await ref
          .read(drinkCatalogControllerProvider.notifier)
          .createCustomDrink(
            name: _nameController.text.trim(),
            brand: _brandController.text.trim(),
            category: _selectedCategory,
            defaultVolumeMl: int.parse(_volumeController.text.trim()),
            defaultUnitLabel: _selectedUnitLabel,
            abvPercent: double.parse(_abvController.text.trim()),
            barcode: _barcodeController.text.trim(),
          );
      HapticFeedback.lightImpact();
      if (mounted) {
        Navigator.of(context).pop(created);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = 'Unable to save custom drink. Please try again.';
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
                      'Add Custom Drink',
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
              TextFormField(
                key: const Key('custom_drink_name_field'),
                controller: _nameController,
                enabled: !_isSaving,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Drink Name',
                  hintText: 'e.g. Yuzu Craft Ale',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a drink name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const Key('custom_drink_brand_field'),
                controller: _brandController,
                enabled: !_isSaving,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Brand (optional)',
                  hintText: 'e.g. Kyoto Brewing',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Category',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: const [
                  'beer',
                  'wine',
                  'whisky',
                  'sake',
                  'shochu',
                  'cocktail',
                  'other',
                ].map((cat) {
                  return ChoiceChip(
                    key: Key('custom_cat_$cat'),
                    label: Text(DrinkCategories.label(cat)),
                    selected: _selectedCategory == cat,
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('custom_drink_volume_field'),
                      controller: _volumeController,
                      enabled: !_isSaving,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Volume (ml)',
                        hintText: '350',
                      ),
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
                      key: const Key('custom_drink_abv_field'),
                      controller: _abvController,
                      enabled: !_isSaving,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'ABV (%)',
                        hintText: '5.0',
                      ),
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
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: DrinkUnitLabels.all.map((unit) {
                  return ChoiceChip(
                    label: Text(DrinkUnitLabels.label(unit)),
                    selected: _selectedUnitLabel == unit,
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() => _selectedUnitLabel = unit),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('custom_drink_barcode_field'),
                controller: _barcodeController,
                enabled: !_isSaving,
                decoration: const InputDecoration(
                  labelText: 'Barcode (optional)',
                  hintText: 'e.g. 4901004006714',
                  prefixIcon: Icon(Icons.qr_code_2_rounded),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                key: const Key('save_custom_drink_button'),
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.bookmark_add_rounded, size: 18),
                label: Text(_isSaving ? 'Saving...' : 'Save Custom Drink'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
