<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\V1\Settings\UpdatePrivacyConsentRequest;
use App\Http\Requests\V1\Settings\UpsertReminderSettingsRequest;
use App\Http\Resources\V1\UserReminderSettingResource;
use App\Models\User;
use App\Models\UserReminderSetting;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SettingsController extends Controller
{
    public function showReminders(Request $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $setting = $user->reminderSetting;

        if ($setting === null) {
            return response()->json([
                'data' => [
                    'daily_checkin_enabled' => true,
                    'daily_checkin_time' => '21:00',
                    'water_reminder_enabled' => false,
                    'water_reminder_time' => '20:30',
                    'sleep_reminder_enabled' => false,
                    'sleep_reminder_time' => '22:30',
                    'goal_progress_enabled' => true,
                    'goal_progress_time' => '09:00',
                    'updated_at' => null,
                ],
            ]);
        }

        return response()->json([
            'data' => new UserReminderSettingResource($setting),
        ]);
    }

    public function upsertReminders(UpsertReminderSettingsRequest $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $validated = $request->validated();

        $setting = UserReminderSetting::updateOrCreate(
            ['user_id' => $user->id],
            [
                'daily_checkin_enabled' => (bool) $validated['daily_checkin_enabled'],
                'daily_checkin_time' => (string) $validated['daily_checkin_time'],
                'water_reminder_enabled' => (bool) $validated['water_reminder_enabled'],
                'water_reminder_time' => (string) $validated['water_reminder_time'],
                'sleep_reminder_enabled' => (bool) $validated['sleep_reminder_enabled'],
                'sleep_reminder_time' => (string) $validated['sleep_reminder_time'],
                'goal_progress_enabled' => (bool) $validated['goal_progress_enabled'],
                'goal_progress_time' => (string) $validated['goal_progress_time'],
            ],
        );

        return response()->json([
            'data' => new UserReminderSettingResource($setting->fresh()),
        ]);
    }

    public function updatePrivacyConsent(UpdatePrivacyConsentRequest $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $validated = $request->validated();

        $accepted = (bool) $validated['accepted'];
        $user->privacy_consent_version = $accepted ? (string) $validated['privacy_consent_version'] : null;
        $user->privacy_consent_accepted_at = $accepted ? now() : null;
        if (array_key_exists('analytics_opt_in', $validated)) {
            $user->analytics_opt_in = (bool) $validated['analytics_opt_in'];
        }
        $user->save();

        return response()->json([
            'data' => [
                'privacy_consent_version' => $user->privacy_consent_version,
                'privacy_consent_accepted_at' => $user->privacy_consent_accepted_at?->toIso8601String(),
                'analytics_opt_in' => (bool) $user->analytics_opt_in,
            ],
        ]);
    }
}
