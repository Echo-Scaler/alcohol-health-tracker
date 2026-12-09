<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\V1\DailyCheckIn\StoreDailyCheckInRequest;
use App\Http\Requests\V1\DailyCheckIn\UpdateDailyCheckInRequest;
use App\Http\Resources\V1\DailyCheckInResource;
use App\Models\DailyCheckIn;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Gate;

class DailyCheckInController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        Gate::authorize('viewAny', DailyCheckIn::class);

        $filters = $request->validate([
            'from' => ['sometimes', 'date_format:Y-m-d'],
            'to' => ['sometimes', 'date_format:Y-m-d'],
            'updated_since' => ['sometimes', 'date'],
            'include_deleted' => ['sometimes', 'boolean'],
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
        ]);

        $query = $request->user()->dailyCheckIns();

        if (! empty($filters['include_deleted'])) {
            $query->withTrashed();
        }

        if (! empty($filters['from'])) {
            $query->whereDate('check_in_date', '>=', (string) $filters['from']);
        }

        if (! empty($filters['to'])) {
            $query->whereDate('check_in_date', '<=', (string) $filters['to']);
        }

        if (! empty($filters['updated_since'])) {
            $query->where('updated_at', '>=', Carbon::parse((string) $filters['updated_since'])->utc());
        }

        $perPage = isset($filters['per_page']) ? (int) $filters['per_page'] : 20;

        $records = $query
            ->orderByDesc('check_in_date')
            ->orderByDesc('created_at')
            ->paginate($perPage);

        return DailyCheckInResource::collection($records);
    }

    public function store(StoreDailyCheckInRequest $request): JsonResponse
    {
        Gate::authorize('create', DailyCheckIn::class);

        $validated = $request->validated();

        $attributes = [
            'user_id' => $request->user()->id,
            'check_in_date' => (string) $validated['check_in_date'],
            'mood' => (int) $validated['mood'],
            'stress_level' => (int) $validated['stress_level'],
            'energy_level' => (int) $validated['energy_level'],
            'anxiety_level' => (int) $validated['anxiety_level'],
            'is_alcohol_free_day' => (bool) ($validated['is_alcohol_free_day'] ?? false),
            'note' => $validated['note'] ?? null,
        ];

        if (isset($validated['id'])) {
            $attributes['id'] = $validated['id'];
        }

        $record = DailyCheckIn::create($attributes);

        return (new DailyCheckInResource($record))
            ->response()
            ->setStatusCode(201);
    }

    public function show(DailyCheckIn $dailyCheckIn): DailyCheckInResource
    {
        Gate::authorize('view', $dailyCheckIn);

        return new DailyCheckInResource($dailyCheckIn);
    }

    public function update(UpdateDailyCheckInRequest $request, DailyCheckIn $dailyCheckIn): DailyCheckInResource
    {
        Gate::authorize('update', $dailyCheckIn);

        $validated = $request->validated();
        $updateData = [];

        if (array_key_exists('check_in_date', $validated)) {
            $updateData['check_in_date'] = (string) $validated['check_in_date'];
        }
        if (array_key_exists('mood', $validated)) {
            $updateData['mood'] = (int) $validated['mood'];
        }
        if (array_key_exists('stress_level', $validated)) {
            $updateData['stress_level'] = (int) $validated['stress_level'];
        }
        if (array_key_exists('energy_level', $validated)) {
            $updateData['energy_level'] = (int) $validated['energy_level'];
        }
        if (array_key_exists('anxiety_level', $validated)) {
            $updateData['anxiety_level'] = (int) $validated['anxiety_level'];
        }
        if (array_key_exists('is_alcohol_free_day', $validated)) {
            $updateData['is_alcohol_free_day'] = (bool) $validated['is_alcohol_free_day'];
        }
        if (array_key_exists('note', $validated)) {
            $updateData['note'] = $validated['note'];
        }

        if ($updateData !== []) {
            $dailyCheckIn->update($updateData);
        }

        return new DailyCheckInResource($dailyCheckIn->fresh());
    }

    public function destroy(DailyCheckIn $dailyCheckIn): Response
    {
        Gate::authorize('delete', $dailyCheckIn);

        $dailyCheckIn->delete();

        return response()->noContent();
    }
}
