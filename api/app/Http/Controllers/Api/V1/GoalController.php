<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\V1\Goal\UpsertGoalRequest;
use App\Http\Resources\V1\UserGoalResource;
use App\Models\User;
use App\Models\UserGoal;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class GoalController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $goal = $user->goal;

        return response()->json([
            'data' => $goal !== null ? new UserGoalResource($goal) : null,
        ]);
    }

    public function upsert(UpsertGoalRequest $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $validated = $request->validated();

        $existing = $user->goal;
        $isPaused = array_key_exists('is_paused', $validated)
            ? (bool) $validated['is_paused']
            : ($existing?->is_paused ?? false);

        $pausedAt = $existing?->paused_at;
        if ($isPaused && ! ($existing?->is_paused ?? false)) {
            $pausedAt = now();
        } elseif (! $isPaused) {
            $pausedAt = null;
        }

        $goal = UserGoal::updateOrCreate(
            ['user_id' => $user->id],
            [
                'daily_max_standard_drinks' => $validated['daily_max_standard_drinks'] !== null
                    ? round((float) $validated['daily_max_standard_drinks'], 2)
                    : null,
                'weekly_max_standard_drinks' => $validated['weekly_max_standard_drinks'] !== null
                    ? round((float) $validated['weekly_max_standard_drinks'], 2)
                    : null,
                'weekly_alcohol_free_days_target' => (int) $validated['weekly_alcohol_free_days_target'],
                'is_paused' => $isPaused,
                'paused_at' => $pausedAt,
                'currency_code' => $validated['currency_code'] ?? ($existing?->currency_code ?? 'JPY'),
                'avg_spend_per_drinking_day' => array_key_exists('avg_spend_per_drinking_day', $validated)
                    ? ($validated['avg_spend_per_drinking_day'] !== null ? round((float) $validated['avg_spend_per_drinking_day'], 2) : null)
                    : $existing?->avg_spend_per_drinking_day,
                'monthly_savings_goal' => array_key_exists('monthly_savings_goal', $validated)
                    ? ($validated['monthly_savings_goal'] !== null ? round((float) $validated['monthly_savings_goal'], 2) : null)
                    : $existing?->monthly_savings_goal,
            ],
        );

        return response()->json([
            'data' => new UserGoalResource($goal->fresh()),
        ]);
    }
}
