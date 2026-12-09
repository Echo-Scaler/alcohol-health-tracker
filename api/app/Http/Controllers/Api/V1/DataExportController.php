<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\DailyCheckInResource;
use App\Http\Resources\V1\DrinkLogResource;
use App\Http\Resources\V1\HeartRateRecordResource;
use App\Http\Resources\V1\SleepRecordResource;
use App\Http\Resources\V1\UserGoalResource;
use App\Http\Resources\V1\UserResource;
use App\Models\DailyCheckIn;
use App\Models\DrinkLog;
use App\Models\HeartRateRecord;
use App\Models\SleepRecord;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DataExportController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        $drinkLogs = DrinkLog::query()
            ->where('user_id', $user->id)
            ->orderByDesc('consumed_at')
            ->get();

        $sleepRecords = SleepRecord::query()
            ->where('user_id', $user->id)
            ->orderByDesc('sleep_start_at')
            ->get();

        $heartRateRecords = HeartRateRecord::query()
            ->where('user_id', $user->id)
            ->orderByDesc('measured_at')
            ->get();

        $dailyCheckIns = DailyCheckIn::query()
            ->where('user_id', $user->id)
            ->orderByDesc('check_in_date')
            ->get();

        $goal = $user->goal;

        return response()->json([
            'exported_at' => now()->toIso8601String(),
            'non_medical_notice' => 'Personal tracking export only — not a medical record, diagnosis, or safety verdict.',
            'user' => new UserResource($user),
            'goal' => $goal !== null ? new UserGoalResource($goal) : null,
            'drink_logs' => DrinkLogResource::collection($drinkLogs),
            'sleep_records' => SleepRecordResource::collection($sleepRecords),
            'heart_rate_records' => HeartRateRecordResource::collection($heartRateRecords),
            'daily_check_ins' => DailyCheckInResource::collection($dailyCheckIns),
        ]);
    }
}
