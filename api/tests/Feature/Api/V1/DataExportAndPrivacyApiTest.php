<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\DrinkLog;
use App\Models\HeartRateRecord;
use App\Models\SleepRecord;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class DataExportAndPrivacyApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_export_and_account_deletion_require_authentication(): void
    {
        $this->getJson('/api/v1/export')->assertUnauthorized();
        $this->deleteJson('/api/v1/auth/account', [
            'current_password' => 'SecretPass123',
        ])->assertUnauthorized();
    }

    public function test_export_returns_strictly_own_records_and_no_secrets(): void
    {
        $owner = User::factory()->create(['email' => 'owner@example.com']);
        $other = User::factory()->create(['email' => 'other@example.com']);

        DrinkLog::factory()->for($owner)->create(['drink_name' => 'Owner Beer']);
        DrinkLog::factory()->for($other)->create(['drink_name' => 'Other Beer']);
        SleepRecord::factory()->for($owner)->create();
        SleepRecord::factory()->for($other)->create();
        HeartRateRecord::factory()->for($owner)->create(['bpm' => 62]);
        HeartRateRecord::factory()->for($other)->create(['bpm' => 88]);

        $token = $owner->createToken('iPhone 16')->plainTextToken;

        $response = $this->withToken($token)
            ->getJson('/api/v1/export')
            ->assertOk()
            ->assertJsonPath('user.email', 'owner@example.com')
            ->assertJsonCount(1, 'drink_logs')
            ->assertJsonCount(1, 'sleep_records')
            ->assertJsonCount(1, 'heart_rate_records')
            ->assertJsonPath('drink_logs.0.drink_name', 'Owner Beer')
            ->assertJsonPath('heart_rate_records.0.bpm', 62)
            ->assertJsonMissingPath('user.password');

        $this->assertNotEmpty($response->json('exported_at'));
        $this->assertNotEmpty($response->json('non_medical_notice'));
    }

    public function test_delete_account_rejects_incorrect_password_without_deleting_data(): void
    {
        $user = User::factory()->create([
            'password' => Hash::make('CorrectPass123'),
        ]);
        DrinkLog::factory()->for($user)->create();

        $token = $user->createToken('Pixel 9')->plainTextToken;

        $this->withToken($token)
            ->deleteJson('/api/v1/auth/account', [
                'current_password' => 'WrongPass999',
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['current_password']);

        $this->assertDatabaseHas('users', ['id' => $user->id]);
        $this->assertSame(1, DrinkLog::where('user_id', $user->id)->count());
    }

    public function test_delete_account_permanently_wipes_user_tokens_and_all_health_records(): void
    {
        $user = User::factory()->create([
            'password' => Hash::make('CorrectPass123'),
        ]);
        $other = User::factory()->create();

        $activeDrink = DrinkLog::factory()->for($user)->create();
        $trashedDrink = DrinkLog::factory()->for($user)->create();
        $trashedDrink->delete();

        SleepRecord::factory()->for($user)->create();
        HeartRateRecord::factory()->for($user)->create();
        DrinkLog::factory()->for($other)->create();

        $token = $user->createToken('iPhone 16')->plainTextToken;
        $user->createToken('iPad Air');

        $this->withToken($token)
            ->deleteJson('/api/v1/auth/account', [
                'current_password' => 'CorrectPass123',
            ])
            ->assertOk()
            ->assertJsonPath(
                'message',
                'Account and personal health data permanently deleted.',
            );

        $this->assertDatabaseMissing('users', ['id' => $user->id]);
        $this->assertSame(0, DrinkLog::withTrashed()->where('user_id', $user->id)->count());
        $this->assertSame(0, SleepRecord::withTrashed()->where('user_id', $user->id)->count());
        $this->assertSame(0, HeartRateRecord::withTrashed()->where('user_id', $user->id)->count());
        $this->assertDatabaseMissing('personal_access_tokens', ['tokenable_id' => $user->id]);

        // Ensure another user's records are completely untouched.
        $this->assertSame(1, DrinkLog::where('user_id', $other->id)->count());
        $this->assertNotNull($activeDrink->id);
    }
}
