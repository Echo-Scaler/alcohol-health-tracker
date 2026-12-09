<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\V1\DrinkCatalog\StoreDrinkCatalogItemRequest;
use App\Http\Resources\V1\DrinkCatalogItemResource;
use App\Models\DrinkCatalogItem;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;

class DrinkCatalogController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        $favoriteIds = DB::table('user_favorite_drinks')
            ->where('user_id', $user->id)
            ->pluck('drink_catalog_item_id')
            ->all();
        $favoriteLookup = array_fill_keys($favoriteIds, true);

        $query = DrinkCatalogItem::query()
            ->where(function ($builder) use ($user): void {
                $builder->whereNull('user_id')
                    ->orWhere('user_id', $user->id);
            });

        $category = $request->query('category');
        if (is_string($category) && trim($category) !== '' && strtolower(trim($category)) !== 'all') {
            $query->where('category', strtolower(trim($category)));
        }

        $search = $request->query('q');
        if (is_string($search) && trim($search) !== '') {
            $term = '%'.trim($search).'%';
            $query->where(function ($builder) use ($term): void {
                $builder->where('name', 'like', $term)
                    ->orWhere('brand', 'like', $term)
                    ->orWhere('barcode', 'like', $term);
            });
        }

        $minAbv = $request->query('min_abv');
        if (is_numeric($minAbv)) {
            $query->where('abv_percent', '>=', (float) $minAbv);
        }

        $maxAbv = $request->query('max_abv');
        if (is_numeric($maxAbv)) {
            $query->where('abv_percent', '<=', (float) $maxAbv);
        }

        if ($request->boolean('favorites_only')) {
            if ($favoriteIds === []) {
                return response()->json(['data' => []]);
            }
            $query->whereIn('id', $favoriteIds);
        }

        $items = $query
            ->orderByRaw('CASE WHEN user_id IS NOT NULL THEN 0 ELSE 1 END')
            ->orderBy('name')
            ->limit(200)
            ->get();

        $data = $items->map(
            fn (DrinkCatalogItem $item) => (new DrinkCatalogItemResource($item, $favoriteLookup))->resolve($request),
        )->values();

        return response()->json(['data' => $data]);
    }

    public function store(StoreDrinkCatalogItemRequest $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $validated = $request->validated();

        $item = DrinkCatalogItem::create([
            'id' => $validated['id'] ?? null,
            'user_id' => $user->id,
            'name' => $validated['name'],
            'brand' => $validated['brand'] ?? null,
            'category' => $validated['category'],
            'default_volume_ml' => (int) $validated['default_volume_ml'],
            'default_unit_label' => $validated['default_unit_label'] ?? 'serving',
            'abv_percent' => (float) $validated['abv_percent'],
            'barcode' => $validated['barcode'] ?? null,
            'serving_presets_json' => $validated['serving_presets'] ?? null,
        ]);

        return response()->json([
            'data' => (new DrinkCatalogItemResource($item))->resolve($request),
        ], 201);
    }

    public function destroy(Request $request, DrinkCatalogItem $drinkCatalogItem): Response
    {
        Gate::authorize('delete', $drinkCatalogItem);

        $drinkCatalogItem->delete();

        return response()->noContent();
    }

    public function findByBarcode(Request $request, string $barcode): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $normalized = trim($barcode);

        if ($normalized === '') {
            return response()->json(['message' => 'Barcode is required.'], 422);
        }

        $item = DrinkCatalogItem::query()
            ->where('barcode', $normalized)
            ->where(function ($builder) use ($user): void {
                $builder->where('user_id', $user->id)
                    ->orWhereNull('user_id');
            })
            ->orderByRaw('CASE WHEN user_id IS NOT NULL THEN 0 ELSE 1 END')
            ->first();

        if ($item === null) {
            return response()->json([
                'message' => 'Drink not found for this barcode.',
                'barcode' => $normalized,
            ], 404);
        }

        $isFavorite = DB::table('user_favorite_drinks')
            ->where('user_id', $user->id)
            ->where('drink_catalog_item_id', $item->id)
            ->exists();

        $favoriteLookup = $isFavorite ? [$item->id => true] : [];

        return response()->json([
            'data' => (new DrinkCatalogItemResource($item, $favoriteLookup))->resolve($request),
        ]);
    }

    public function toggleFavorite(Request $request, DrinkCatalogItem $drinkCatalogItem): JsonResponse
    {
        Gate::authorize('view', $drinkCatalogItem);

        /** @var User $user */
        $user = $request->user();

        $existing = DB::table('user_favorite_drinks')
            ->where('user_id', $user->id)
            ->where('drink_catalog_item_id', $drinkCatalogItem->id)
            ->first();

        if ($existing !== null) {
            DB::table('user_favorite_drinks')
                ->where('user_id', $user->id)
                ->where('drink_catalog_item_id', $drinkCatalogItem->id)
                ->delete();
            $isFavorite = false;
        } else {
            DB::table('user_favorite_drinks')->insert([
                'user_id' => $user->id,
                'drink_catalog_item_id' => $drinkCatalogItem->id,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            $isFavorite = true;
        }

        return response()->json([
            'drink_catalog_item_id' => $drinkCatalogItem->id,
            'is_favorite' => $isFavorite,
        ]);
    }
}
