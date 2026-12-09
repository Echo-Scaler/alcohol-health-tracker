<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SettingsAndPrivacyApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_reminders_and_privacy_require_authentication(): void
    {
        $this->getJson('/api/v1/reminders')->assertUnauthorized();
        $this->putJson('/api/v1/reminders', [])->assertUnauthorized();
        $this->putJson('/api/v1/privacy/consent', [])->assertUnauthorized();
    }

    public function test_user_can_manage_reminders_locale_and_privacy_consent(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        // Default reminders
        $this->getJson('/api/v1/reminders')
            ->assertOk()
            ->assertJsonPath('data.daily_checkin_time', '21:00');

        // Upsert reminders
        $this->putJson('/api/v1/reminders', [
            'daily_checkin_enabled' => true,
            'daily_checkin_time' => '20:45',
            'water_reminder_enabled' => true,
            'water_reminder_time' => '19:30',
            'sleep_reminder_enabled' => true,
            'sleep_reminder_time' => '22:15',
            'goal_progress_enabled' => false,
            'goal_progress_time' => '08:30',
        ])->assertOk()
            ->assertJsonPath('data.daily_checkin_time', '20:45')
            ->assertJsonPath('data.water_reminder_enabled', true);

        // Invalid time format rejected
        $this->putJson('/api/v1/reminders', [
            'daily_checkin_enabled' => true,
            'daily_checkin_time' => '25:99',
            'water_reminder_enabled' => false,
            'water_reminder_time' => '20:30',
            'sleep_reminder_enabled' => false,
            'sleep_reminder_time' => '22:30',
            'goal_progress_enabled' => true,
            'goal_progress_time' => '09:00',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['daily_checkin_time']);

        // Locale selection (EN / MY / JA)
        $this->patchJson('/api/v1/auth/preferences', [
            'locale' => 'my',
        ])->assertOk()
            ->assertJsonPath('user.locale', 'my');

        $this->patchJson('/api/v1/auth/preferences', [
            'locale' => 'fr',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['locale']);

        // Privacy consent log
        $this->putJson('/api/v1/privacy/consent', [
            'privacy_consent_version' => 'v2.0',
            'accepted' => true,
            'analytics_opt_in' => false,
        ])->assertOk()
            ->assertJsonPath('data.privacy_consent_version', 'v2.0')
            ->assertJsonPath('data.analytics_opt_in', false);

        // Export includes reminders and privacy consent
        $this->getJson('/api/v1/export')
            ->assertOk()
            ->assertJsonPath('reminders.daily_checkin_time', '20:45')
            ->assertJsonPath('privacy_consent.version', 'v2.0');
    }
}
