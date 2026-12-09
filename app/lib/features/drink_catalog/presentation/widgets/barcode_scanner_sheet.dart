import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/drink_catalog/domain/drink_catalog_item.dart';
import 'package:alcohol_health_app/features/drink_catalog/presentation/drink_catalog_controller.dart';
import 'package:alcohol_health_app/features/drink_catalog/presentation/widgets/custom_drink_editor_sheet.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

Future<DrinkSelectionResult?> showBarcodeScannerSheet(
  BuildContext context, {
  bool enableLiveCamera = true,
}) {
  return showModalBottomSheet<DrinkSelectionResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => BarcodeScannerSheet(
      enableLiveCamera: enableLiveCamera,
    ),
  );
}

class BarcodeScannerSheet extends ConsumerStatefulWidget {
  const BarcodeScannerSheet({
    super.key,
    this.enableLiveCamera = true,
  });

  final bool enableLiveCamera;

  @override
  ConsumerState<BarcodeScannerSheet> createState() =>
      _BarcodeScannerSheetState();
}

class _BarcodeScannerSheetState extends ConsumerState<BarcodeScannerSheet> {
  final _barcodeController = TextEditingController();
  bool _isSearching = false;
  DrinkCatalogItem? _matchedItem;
  String? _notFoundBarcode;

  static const _sampleBarcodes = [
    ('Asahi 350ml', '4901004006714'),
    ('Dassai 45', '4936446001501'),
    ('Kakubin', '4901777284289'),
  ];

  bool get _supportsLiveMobileCamera {
    if (!widget.enableLiveCamera || kIsWeb) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _lookupBarcode(String rawCode) async {
    final code = rawCode.trim();
    if (code.isEmpty || _isSearching) {
      return;
    }

    setState(() {
      _isSearching = true;
      _matchedItem = null;
      _notFoundBarcode = null;
      _barcodeController.text = code;
    });

    final item = await ref
        .read(drinkCatalogControllerProvider.notifier)
        .lookupByBarcode(code);

    if (!mounted) {
      return;
    }

    HapticFeedback.selectionClick();
    setState(() {
      _isSearching = false;
      if (item != null) {
        _matchedItem = item;
      } else {
        _notFoundBarcode = code;
      }
    });
  }

  void _confirmSelection(DrinkCatalogItem item) {
    Navigator.of(context).pop(
      DrinkSelectionResult(
        drinkName: item.name,
        brand: item.brand,
        category: item.category,
        volumeMl: item.defaultVolumeMl,
        unitLabel: item.defaultUnitLabel,
        abvPercent: item.abvPercent,
        barcode: item.barcode,
      ),
    );
  }

  Future<void> _createCustomFromBarcode(String barcode) async {
    final created = await showCustomDrinkEditorSheet(
      context,
      initialBarcode: barcode,
    );
    if (created != null && mounted) {
      _confirmSelection(created);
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scan Bottle Barcode / QR',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Auto-fills ABV & volume when found in database',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (_supportsLiveMobileCamera)
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 190,
                  child: MobileScanner(
                    onDetect: (capture) {
                      for (final barcode in capture.barcodes) {
                        final raw = barcode.rawValue;
                        if (raw != null && raw.trim().isNotEmpty) {
                          _lookupBarcode(raw);
                          break;
                        }
                      }
                    },
                  ),
                ),
              )
            else
              Container(
                key: const Key('barcode_camera_fallback_card'),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryBotanical.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryBotanical.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: AppColors.primaryBotanical,
                      size: 28,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Live camera scanning runs automatically on iOS & Android. Enter or test a bottle barcode below.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('barcode_input_field'),
                    controller: _barcodeController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      labelText: 'Barcode / JAN / EAN Code',
                      hintText: 'e.g. 4901004006714',
                      prefixIcon: Icon(Icons.qr_code_2_rounded),
                    ),
                    onSubmitted: _lookupBarcode,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  key: const Key('barcode_lookup_button'),
                  onPressed: _isSearching
                      ? null
                      : () => _lookupBarcode(_barcodeController.text),
                  child: _isSearching
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Find'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _sampleBarcodes.map((entry) {
                final (label, code) = entry;
                return ActionChip(
                  key: Key('sample_barcode_$code'),
                  label: Text('Try: $label'),
                  onPressed: () => _lookupBarcode(code),
                );
              }).toList(),
            ),
            if (_matchedItem != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                key: const Key('barcode_match_card'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryBotanical.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryBotanical.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Product Found',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryBotanical,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _matchedItem!.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${_matchedItem!.brand ?? DrinkCategories.label(_matchedItem!.category)} · ${_matchedItem!.defaultVolumeMl} ml · ${_matchedItem!.abvPercent.toStringAsFixed(1)}% ABV',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FilledButton.icon(
                      key: const Key('barcode_autofill_button'),
                      onPressed: () => _confirmSelection(_matchedItem!),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Auto-fill Drink Details'),
                    ),
                  ],
                ),
              ),
            ],
            if (_notFoundBarcode != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                key: const Key('barcode_not_found_card'),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.alcoholAmber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.alcoholAmber.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Product not found for "$_notFoundBarcode"',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'You can enter the drink manually or save it as a custom drink so this barcode auto-fills next time.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('barcode_manual_entry_button'),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Manual Entry'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton(
                            key: const Key('barcode_save_custom_button'),
                            onPressed: () =>
                                _createCustomFromBarcode(_notFoundBarcode!),
                            child: const Text('Save Custom'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
