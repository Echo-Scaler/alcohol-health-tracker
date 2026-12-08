<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\V1\HeartRateRecord\StoreHeartRateRecordRequest;
use App\Http\Requests\V1\HeartRateRecord\UpdateHeartRateRecordRequest;
use App\Http\Resources\V1\HeartRateRecordResource;
use App\Models\HeartRateRecord;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Gate;

class HeartRateRecordController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        Gate::authorize('viewAny', HeartRateRecord::class);

        $filters = $request->validate([
            'from' => ['sometimes', 'date'],
            'to' => ['sometimes', 'date'],
            'updated_since' => ['sometimes', 'date'],
            'include_deleted' => ['sometimes', 'boolean'],
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
        ]);

        $query = $request->user()->heartRateRecords();

        if (! empty($filters['include_deleted'])) {
            $query->withTrashed();
        }

        if (! empty($filters['from'])) {
            $query->where('measured_at', '>=', Carbon::parse((string) $filters['from'])->utc());
        }

        if (! empty($filters['to'])) {
            $query->where('measured_at', '<=', Carbon::parse((string) $filters['to'])->utc());
        }

        if (! empty($filters['updated_since'])) {
            $query->where('updated_at', '>=', Carbon::parse((string) $filters['updated_since'])->utc());
        }

        $perPage = isset($filters['per_page']) ? (int) $filters['per_page'] : 20;

        $records = $query
            ->orderByDesc('measured_at')
            ->orderByDesc('created_at')
            ->paginate($perPage);

        return HeartRateRecordResource::collection($records);
    }

    public function store(StoreHeartRateRecordRequest $request): JsonResponse
    {
        Gate::authorize('create', HeartRateRecord::class);

        $validated = $request->validated();

        $attributes = [
            'user_id' => $request->user()->id,
            'bpm' => (int) $validated['bpm'],
            'context' => $validated['context'] ?? 'resting',
            'measured_at' => Carbon::parse((string) $validated['measured_at'])->utc(),
            'note' => $validated['note'] ?? null,
        ];

        if (isset($validated['id'])) {
            $attributes['id'] = $validated['id'];
        }

        $record = HeartRateRecord::create($attributes);

        return (new HeartRateRecordResource($record))
            ->response()
            ->setStatusCode(201);
    }

    public function show(HeartRateRecord $heartRateRecord): HeartRateRecordResource
    {
        Gate::authorize('view', $heartRateRecord);

        return new HeartRateRecordResource($heartRateRecord);
    }

    public function update(UpdateHeartRateRecordRequest $request, HeartRateRecord $heartRateRecord): HeartRateRecordResource
    {
        Gate::authorize('update', $heartRateRecord);

        $validated = $request->validated();
        $updateData = [];

        if (array_key_exists('bpm', $validated)) {
            $updateData['bpm'] = (int) $validated['bpm'];
        }

        if (array_key_exists('context', $validated)) {
            $updateData['context'] = $validated['context'];
        }

        if (array_key_exists('measured_at', $validated)) {
            $updateData['measured_at'] = Carbon::parse((string) $validated['measured_at'])->utc();
        }

        if (array_key_exists('note', $validated)) {
            $updateData['note'] = $validated['note'];
        }

        if ($updateData !== []) {
            $heartRateRecord->update($updateData);
        }

        return new HeartRateRecordResource($heartRateRecord->fresh());
    }

    public function destroy(HeartRateRecord $heartRateRecord): Response
    {
        Gate::authorize('delete', $heartRateRecord);

        $heartRateRecord->delete();

        return response()->noContent();
    }
}
