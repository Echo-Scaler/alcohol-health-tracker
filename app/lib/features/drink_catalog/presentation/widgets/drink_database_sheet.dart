import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:alcohol_health_app/features/drink_catalog/data/drink_catalog_repository.dart';
import 'package:alcohol_health_app/features/drink_catalog/domain/drink_catalog_item.dart';
import 'package:alcohol_health_app/features/drink_catalog/presentation/drink_catalog_controller.dart';
import 'package:alcohol_health_app/features/drink_catalog/presentation/widgets/custom_drink_editor_sheet.dart';
import 'package:alcohol_health_app/features/drink_log/domain/drink_log.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<DrinkSelectionResult?> showDrinkDatabaseSheet(BuildContext context) {
  return showModalBottomSheet<DrinkSelectionResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => const DrinkDatabaseSheet(),
  );
}

class DrinkDatabaseSheet extends ConsumerStatefulWidget {
  const DrinkDatabaseSheet({super.key});

  @override
  ConsumerState<DrinkDatabaseSheet> createState() => _DrinkDatabaseSheetState();
}

class _DrinkDatabaseSheetState extends ConsumerState<DrinkDatabaseSheet> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'all';
  bool _favoritesOnly = false;

  static const _filterTabs = [
    ('all', 'All'),
    ('favorites', 'Favorites'),
    ('beer', 'Beer'),
    ('wine', 'Wine'),
    ('whisky', 'Whisky'),
    ('sake', 'Sake'),
    ('shochu', 'Shochu'),
    ('cocktail', 'Cocktail'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectDrink(DrinkCatalogItem item, DrinkServingOption serving) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(
      DrinkSelectionResult(
        drinkName: item.name,
        brand: item.brand,
        category: item.category,
        volumeMl: serving.volumeMl,
        unitLabel: serving.unitLabel,
        abvPercent: item.abvPercent,
        barcode: item.barcode,
      ),
    );
  }

  Future<void> _openCustomDrinkEditor() async {
    final created = await showCustomDrinkEditorSheet(context);
    if (created != null && mounted) {
      _selectDrink(
        created,
        DrinkServingOption(
          label: '${created.defaultVolumeMl} ml',
          volumeMl: created.defaultVolumeMl,
          unitLabel: created.defaultUnitLabel,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalogAsync = ref.watch(drinkCatalogControllerProvider);
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.84;

    return SizedBox(
      height: sheetHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Drink Database',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Search by brand, drink name, or ABV (%)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  key: const Key('add_custom_drink_button'),
                  onPressed: _openCustomDrinkEditor,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Custom'),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const Key('drink_database_search_field'),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Asahi, Wine, Sake, 5.0%...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filterTabs.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final (key, label) = _filterTabs[index];
                  final isSelected = key == 'favorites'
                      ? _favoritesOnly
                      : (!_favoritesOnly && _selectedCategory == key);
                  return ChoiceChip(
                    key: Key('catalog_filter_$key'),
                    label: Text(label),
                    selected: isSelected,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        if (key == 'favorites') {
                          _favoritesOnly = true;
                          _selectedCategory = 'all';
                        } else {
                          _favoritesOnly = false;
                          _selectedCategory = key;
                        }
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: catalogAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Text(
                    'Unable to load drink catalog: $error',
                    textAlign: TextAlign.center,
                  ),
                ),
                data: (items) {
                  final filtered = DrinkCatalogRepository.filterItems(
                    items,
                    query: _searchController.text,
                    category: _selectedCategory,
                    favoritesOnly: _favoritesOnly,
                  );

                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _favoritesOnly
                                  ? Icons.favorite_border_rounded
                                  : Icons.local_bar_outlined,
                              size: 36,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              _favoritesOnly
                                  ? 'No favorite drinks yet. Tap the heart icon on any drink to pin it here.'
                                  : 'No matching drinks found.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            OutlinedButton.icon(
                              onPressed: _openCustomDrinkEditor,
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Add Custom Drink'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return _DrinkCatalogCard(
                        item: item,
                        onSelectServing: (serving) =>
                            _selectDrink(item, serving),
                        onToggleFavorite: () => ref
                            .read(drinkCatalogControllerProvider.notifier)
                            .toggleFavorite(item.id),
                        onDeleteCustom: item.isCustom
                            ? () => ref
                                .read(drinkCatalogControllerProvider.notifier)
                                .deleteCustomDrink(item.id)
                            : null,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrinkCatalogCard extends StatelessWidget {
  const _DrinkCatalogCard({
    required this.item,
    required this.onSelectServing,
    required this.onToggleFavorite,
    this.onDeleteCustom,
  });

  final DrinkCatalogItem item;
  final void Function(DrinkServingOption serving) onSelectServing;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onDeleteCustom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitleParts = <String>[
      if (item.brand != null && item.brand!.isNotEmpty) item.brand!,
      DrinkCategories.label(item.category),
      if (item.isCustom) 'Custom',
    ];

    return Container(
      key: Key('catalog_item_${item.id}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleParts.join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.alcoholAmber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${item.abvPercent.toStringAsFixed(1)}%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.alcoholAmber,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              IconButton(
                key: Key('catalog_fav_${item.id}'),
                tooltip: item.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                visualDensity: VisualDensity.compact,
                onPressed: onToggleFavorite,
                icon: Icon(
                  item.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: item.isFavorite
                      ? AppColors.heartRateRose
                      : theme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
              if (onDeleteCustom != null)
                IconButton(
                  key: Key('catalog_delete_${item.id}'),
                  tooltip: 'Delete custom drink',
                  visualDensity: VisualDensity.compact,
                  onPressed: onDeleteCustom,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: item.effectiveServingOptions.map((serving) {
              return ActionChip(
                key: Key('serving_${item.id}_${serving.volumeMl}'),
                label: Text(serving.label),
                onPressed: () => onSelectServing(serving),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
