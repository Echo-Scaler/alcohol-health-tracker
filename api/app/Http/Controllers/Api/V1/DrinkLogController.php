<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\V1\DrinkLog\StoreDrinkLogRequest;
use App\Http\Requests\V1\DrinkLog\UpdateDrinkLogRequest;
use App\Http\Resources\V1\DrinkLogResource;
use App\Models\DrinkLog;
use App\Services\AlcoholCalculatorService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Gate;

class DrinkLogController extends Controller
{
    public function __construct(
        private readonly AlcoholCalculatorService $calculator,
    ) {}

    public function index(Request $request): AnonymousResourceCollection
    {
        Gate::authorize('viewAny', DrinkLog::class);

        $filters = $request->validate([
            'from' => ['sometimes', 'date'],
            'to' => ['sometimes', 'date'],
            'updated_since' => ['sometimes', 'date'],
            'include_deleted' => ['sometimes', 'boolean'],
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
        ]);

        $query = $request->user()->drinkLogs();

        if (! empty($filters['include_deleted'])) {
            $query->withTrashed();
        }

        if (! empty($filters['from'])) {
            $query->where('consumed_at', '>=', Carbon::parse((string) $filters['from'])->utc());
        }

        if (! empty($filters['to'])) {
            $query->where('consumed_at', '<=', Carbon::parse((string) $filters['to'])->utc());
        }

        if (! empty($filters['updated_since'])) {
            $query->where('updated_at', '>=', Carbon::parse((string) $filters['updated_since'])->utc());
        }

        $perPage = isset($filters['per_page']) ? (int) $filters['per_page'] : 20;

        $logs = $query
            ->orderByDesc('consumed_at')
            ->orderByDesc('created_at')
            ->paginate($perPage);

        return DrinkLogResource::collection($logs);
    }

    public function store(StoreDrinkLogRequest $request): JsonResponse
    {
        Gate::authorize('create', DrinkLog::class);

        $validated = $request->validated();
        $volumeMl = (int) $validated['volume_ml'];
        $quantity = isset($validated['quantity']) ? (int) $validated['quantity'] : 1;
        $unitLabel = isset($validated['unit_label']) ? (string) $validated['unit_label'] : 'serving';
        $abvPercent = (float) $validated['abv_percent'];
        $pureAlcoholGrams = $this->calculator->calculatePureAlcoholGrams($volumeMl, $abvPercent, $quantity);

        $attributes = [
            'user_id' => $request->user()->id,
            'drink_name' => $validated['drink_name'],
            'category' => $validated['category'] ?? 'other',
            'volume_ml' => $volumeMl,
            'quantity' => $quantity,
            'unit_label' => $unitLabel,
            'abv_percent' => $abvPercent,
            'pure_alcohol_g' => $pureAlcoholGrams,
            'cost_amount' => array_key_exists('cost_amount', $validated) && $validated['cost_amount'] !== null
                ? round((float) $validated['cost_amount'], 2)
                : null,
            'consumed_at' => Carbon::parse((string) $validated['consumed_at'])->utc(),
            'note' => $validated['note'] ?? null,
        ];

        if (isset($validated['id'])) {
            $attributes['id'] = $validated['id'];
        }

        $drinkLog = DrinkLog::create($attributes);

        return (new DrinkLogResource($drinkLog))
            ->response()
            ->setStatusCode(201);
    }

    public function show(DrinkLog $drinkLog): DrinkLogResource
    {
        Gate::authorize('view', $drinkLog);

        return new DrinkLogResource($drinkLog);
    }

    public function update(UpdateDrinkLogRequest $request, DrinkLog $drinkLog): DrinkLogResource
    {
        Gate::authorize('update', $drinkLog);

        $validated = $request->validated();

        $volumeMl = isset($validated['volume_ml'])
            ? (int) $validated['volume_ml']
            : (int) $drinkLog->volume_ml;

        $quantity = isset($validated['quantity'])
            ? (int) $validated['quantity']
            : (int) ($drinkLog->quantity ?? 1);

        $abvPercent = isset($validated['abv_percent'])
            ? (float) $validated['abv_percent']
            : (float) $drinkLog->abv_percent;

        $pureAlcoholGrams = $this->calculator->calculatePureAlcoholGrams($volumeMl, $abvPercent, $quantity);

        $updateData = [
            'volume_ml' => $volumeMl,
            'quantity' => $quantity,
            'abv_percent' => $abvPercent,
            'pure_alcohol_g' => $pureAlcoholGrams,
        ];

        if (array_key_exists('unit_label', $validated)) {
            $updateData['unit_label'] = $validated['unit_label'];
        }

        if (array_key_exists('drink_name', $validated)) {
            $updateData['drink_name'] = $validated['drink_name'];
        }

        if (array_key_exists('category', $validated)) {
            $updateData['category'] = $validated['category'];
        }

        if (array_key_exists('consumed_at', $validated)) {
            $updateData['consumed_at'] = Carbon::parse((string) $validated['consumed_at'])->utc();
        }

        if (array_key_exists('note', $validated)) {
            $updateData['note'] = $validated['note'];
        }

        if (array_key_exists('cost_amount', $validated)) {
            $updateData['cost_amount'] = $validated['cost_amount'] !== null
                ? round((float) $validated['cost_amount'], 2)
                : null;
        }

        $drinkLog->update($updateData);

        return new DrinkLogResource($drinkLog->fresh());
    }

    public function destroy(DrinkLog $drinkLog): Response
    {
        Gate::authorize('delete', $drinkLog);

        $drinkLog->delete();

        return response()->noContent();
    }
}
