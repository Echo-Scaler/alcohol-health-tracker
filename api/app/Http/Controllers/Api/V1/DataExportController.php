<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\V1\DailyCheckInResource;
use App\Http\Resources\V1\DrinkCatalogItemResource;
use App\Http\Resources\V1\DrinkLogResource;
use App\Http\Resources\V1\HeartRateRecordResource;
use App\Http\Resources\V1\SleepRecordResource;
use App\Http\Resources\V1\UserGoalResource;
use App\Http\Resources\V1\UserReminderSettingResource;
use App\Http\Resources\V1\UserResource;
use App\Models\DailyCheckIn;
use App\Models\DrinkCatalogItem;
use App\Models\DrinkLog;
use App\Models\HeartRateRecord;
use App\Models\SleepRecord;
use App\Models\User;
use App\Models\UserReminderSetting;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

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
        $reminderSetting = UserReminderSetting::query()
            ->where('user_id', $user->id)
            ->first();

        $favoriteIds = DB::table('user_favorite_drinks')
            ->where('user_id', $user->id)
            ->pluck('drink_catalog_item_id')
            ->all();
        $favoriteLookup = array_fill_keys($favoriteIds, true);

        $customDrinks = DrinkCatalogItem::query()
            ->where('user_id', $user->id)
            ->orderBy('name')
            ->get()
            ->map(fn (DrinkCatalogItem $item) => (new DrinkCatalogItemResource($item, $favoriteLookup))->resolve($request))
            ->values();

        return response()->json([
            'exported_at' => now()->toIso8601String(),
            'non_medical_notice' => 'Personal tracking export only — not a medical record, diagnosis, or safety verdict.',
            'user' => new UserResource($user),
            'goal' => $goal !== null ? new UserGoalResource($goal) : null,
            'drink_logs' => DrinkLogResource::collection($drinkLogs),
            'sleep_records' => SleepRecordResource::collection($sleepRecords),
            'heart_rate_records' => HeartRateRecordResource::collection($heartRateRecords),
            'daily_check_ins' => DailyCheckInResource::collection($dailyCheckIns),
            'custom_drinks' => $customDrinks,
            'favorite_drink_ids' => $favoriteIds,
            'reminders' => $reminderSetting !== null ? new UserReminderSettingResource($reminderSetting) : null,
            'privacy_consent' => [
                'version' => $user->privacy_consent_version,
                'accepted_at' => $user->privacy_consent_accepted_at?->toIso8601String(),
                'analytics_opt_in' => (bool) $user->analytics_opt_in,
            ],
        ]);
    }
}
