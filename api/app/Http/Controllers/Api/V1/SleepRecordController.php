<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\V1\SleepRecord\StoreSleepRecordRequest;
use App\Http\Requests\V1\SleepRecord\UpdateSleepRecordRequest;
use App\Http\Resources\V1\SleepRecordResource;
use App\Models\SleepRecord;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Gate;

class SleepRecordController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        Gate::authorize('viewAny', SleepRecord::class);

        $filters = $request->validate([
            'from' => ['sometimes', 'date'],
            'to' => ['sometimes', 'date'],
            'updated_since' => ['sometimes', 'date'],
            'include_deleted' => ['sometimes', 'boolean'],
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
        ]);

        $query = $request->user()->sleepRecords();

        if (! empty($filters['include_deleted'])) {
            $query->withTrashed();
        }

        if (! empty($filters['from'])) {
            $query->where('sleep_start_at', '>=', Carbon::parse((string) $filters['from'])->utc());
        }

        if (! empty($filters['to'])) {
            $query->where('sleep_start_at', '<=', Carbon::parse((string) $filters['to'])->utc());
        }

        if (! empty($filters['updated_since'])) {
            $query->where('updated_at', '>=', Carbon::parse((string) $filters['updated_since'])->utc());
        }

        $perPage = isset($filters['per_page']) ? (int) $filters['per_page'] : 20;

        $records = $query
            ->orderByDesc('sleep_start_at')
            ->orderByDesc('created_at')
            ->paginate($perPage);

        return SleepRecordResource::collection($records);
    }

    public function store(StoreSleepRecordRequest $request): JsonResponse
    {
        Gate::authorize('create', SleepRecord::class);

        $validated = $request->validated();
        $start = Carbon::parse((string) $validated['sleep_start_at'])->utc();
        $end = Carbon::parse((string) $validated['sleep_end_at'])->utc();
        $durationMinutes = (int) round($start->diffInMinutes($end, false));

        $attributes = [
            'user_id' => $request->user()->id,
            'sleep_start_at' => $start,
            'sleep_end_at' => $end,
            'duration_minutes' => $durationMinutes,
            'quality_rating' => isset($validated['quality_rating']) ? (int) $validated['quality_rating'] : null,
            'note' => $validated['note'] ?? null,
        ];

        if (isset($validated['id'])) {
            $attributes['id'] = $validated['id'];
        }

        $record = SleepRecord::create($attributes);

        return (new SleepRecordResource($record))
            ->response()
            ->setStatusCode(201);
    }

    public function show(SleepRecord $sleepRecord): SleepRecordResource
    {
        Gate::authorize('view', $sleepRecord);

        return new SleepRecordResource($sleepRecord);
    }

    public function update(UpdateSleepRecordRequest $request, SleepRecord $sleepRecord): SleepRecordResource
    {
        Gate::authorize('update', $sleepRecord);

        $validated = $request->validated();

        $start = isset($validated['sleep_start_at'])
            ? Carbon::parse((string) $validated['sleep_start_at'])->utc()
            : $sleepRecord->sleep_start_at->copy()->utc();

        $end = isset($validated['sleep_end_at'])
            ? Carbon::parse((string) $validated['sleep_end_at'])->utc()
            : $sleepRecord->sleep_end_at->copy()->utc();

        $updateData = [
            'sleep_start_at' => $start,
            'sleep_end_at' => $end,
            'duration_minutes' => (int) round($start->diffInMinutes($end, false)),
        ];

        if (array_key_exists('quality_rating', $validated)) {
            $updateData['quality_rating'] = $validated['quality_rating'] !== null
                ? (int) $validated['quality_rating']
                : null;
        }

        if (array_key_exists('note', $validated)) {
            $updateData['note'] = $validated['note'];
        }

        $sleepRecord->update($updateData);

        return new SleepRecordResource($sleepRecord->fresh());
    }

    public function destroy(SleepRecord $sleepRecord): Response
    {
        Gate::authorize('delete', $sleepRecord);

        $sleepRecord->delete();

        return response()->noContent();
    }
}
