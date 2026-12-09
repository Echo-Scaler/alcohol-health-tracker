<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_register_and_receives_sanctum_token_with_who_default(): void
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'name' => '  Aung Kyaw  ',
            'email' => '  Aung@Example.com ',
            'password' => 'SecretPass123',
            'password_confirmation' => 'SecretPass123',
            'device_name' => 'iPhone 16 Pro',
        ]);

        $response
            ->assertCreated()
            ->assertJsonStructure([
                'token',
                'token_type',
                'user' => [
                    'id',
                    'name',
                    'email',
                    'timezone',
                    'standard_drink_g',
                    'effective_standard_drink_g',
                    'created_at',
                ],
            ])
            ->assertJsonPath('token_type', 'Bearer')
            ->assertJsonPath('user.name', 'Aung Kyaw')
            ->assertJsonPath('user.email', 'aung@example.com')
            ->assertJsonPath('user.timezone', 'UTC')
            ->assertJsonPath('user.standard_drink_g', null)
            ->assertJsonPath('user.effective_standard_drink_g', 10)
            ->assertJsonMissingPath('user.password')
            ->assertJsonMissingPath('user.remember_token');

        $this->assertDatabaseHas('users', [
            'email' => 'aung@example.com',
            'timezone' => 'UTC',
        ]);

        $this->assertDatabaseHas('personal_access_tokens', [
            'name' => 'iPhone 16 Pro',
        ]);
    }

    public function test_user_can_register_with_custom_timezone_and_standard_drink_override(): void
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'Mya Mya',
            'email' => 'mya@example.com',
            'password' => 'StrongPass99',
            'password_confirmation' => 'StrongPass99',
            'device_name' => 'Pixel 9',
            'timezone' => 'Asia/Yangon',
            'standard_drink_g' => 14.0,
        ]);

        $response
            ->assertCreated()
            ->assertJsonPath('user.timezone', 'Asia/Yangon')
            ->assertJsonPath('user.standard_drink_g', 14)
            ->assertJsonPath('user.effective_standard_drink_g', 14);
    }

    public function test_register_rejects_duplicate_email_weak_password_and_invalid_preferences(): void
    {
        User::factory()->create(['email' => 'existing@example.com']);

        $response = $this->postJson('/api/v1/auth/register', [
            'name' => 'Duplicate User',
            'email' => 'EXISTING@example.com',
            'password' => 'weak',
            'password_confirmation' => 'mismatch',
            'device_name' => '',
            'timezone' => 'Invalid/Zone',
            'standard_drink_g' => 100,
        ]);

        $response
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'email',
                'password',
                'device_name',
                'timezone',
                'standard_drink_g',
            ]);
    }

    public function test_user_can_login_with_valid_credentials(): void
    {
        $user = User::factory()->create([
            'email' => 'member@example.com',
            'password' => Hash::make('ValidPass123'),
            'timezone' => 'Asia/Tokyo',
        ]);

        $response = $this->postJson('/api/v1/auth/login', [
            'email' => '  MEMBER@example.com ',
            'password' => 'ValidPass123',
            'device_name' => 'iPhone 16',
        ]);

        $response
            ->assertOk()
            ->assertJsonPath('token_type', 'Bearer')
            ->assertJsonPath('user.id', $user->id)
            ->assertJsonPath('user.email', 'member@example.com')
            ->assertJsonPath('user.timezone', 'Asia/Tokyo')
            ->assertJsonMissingPath('user.password');

        $this->assertNotEmpty($response->json('token'));
    }

    public function test_login_returns_identical_generic_error_for_wrong_password_and_unknown_email(): void
    {
        User::factory()->create([
            'email' => 'real@example.com',
            'password' => Hash::make('CorrectPass123'),
        ]);

        $wrongPassword = $this->postJson('/api/v1/auth/login', [
            'email' => 'real@example.com',
            'password' => 'WrongPass999',
            'device_name' => 'iPhone 16',
        ]);

        $unknownEmail = $this->postJson('/api/v1/auth/login', [
            'email' => 'nonexistent@example.com',
            'password' => 'WrongPass999',
            'device_name' => 'iPhone 16',
        ]);

        $wrongPassword->assertUnprocessable();
        $unknownEmail->assertUnprocessable();

        $this->assertSame(
            $wrongPassword->json('errors.email'),
            $unknownEmail->json('errors.email'),
        );
    }

    public function test_login_enforces_rate_limiting_after_five_attempts(): void
    {
        User::factory()->create([
            'email' => 'ratelimit@example.com',
            'password' => Hash::make('CorrectPass123'),
        ]);

        for ($attempt = 1; $attempt <= 5; $attempt++) {
            $this->postJson('/api/v1/auth/login', [
                'email' => 'ratelimit@example.com',
                'password' => 'WrongPass123',
                'device_name' => 'iPhone 16',
            ])->assertUnprocessable();
        }

        $this->postJson('/api/v1/auth/login', [
            'email' => 'ratelimit@example.com',
            'password' => 'WrongPass123',
            'device_name' => 'iPhone 16',
        ])->assertTooManyRequests();
    }

    public function test_me_endpoint_requires_authentication_and_returns_own_profile(): void
    {
        $this->getJson('/api/v1/auth/me')->assertUnauthorized();

        $user = User::factory()->create([
            'email' => 'me@example.com',
            'timezone' => 'Asia/Yangon',
            'standard_drink_g' => 10.0,
        ]);

        $token = $user->createToken('Test Device')->plainTextToken;

        $this->withToken($token)
            ->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('user.id', $user->id)
            ->assertJsonPath('user.email', 'me@example.com')
            ->assertJsonPath('user.timezone', 'Asia/Yangon')
            ->assertJsonPath('user.effective_standard_drink_g', 10)
            ->assertJsonMissingPath('user.password');
    }

    public function test_logout_revokes_only_current_device_token(): void
    {
        $user = User::factory()->create();

        $iphoneToken = $user->createToken('iPhone 16')->plainTextToken;
        $ipadToken = $user->createToken('iPad Air')->plainTextToken;

        $this->assertSame(2, $user->tokens()->count());

        $this->withToken($iphoneToken)
            ->postJson('/api/v1/auth/logout')
            ->assertOk()
            ->assertJsonPath('message', 'Logged out successfully.');

        $this->assertSame(1, $user->tokens()->count());

        // Reset in-memory Sanctum guard cache to verify real DB token validation.
        $this->app['auth']->forgetGuards();

        $this->withToken($iphoneToken)
            ->getJson('/api/v1/auth/me')
            ->assertUnauthorized();

        $this->app['auth']->forgetGuards();

        $this->withToken($ipadToken)
            ->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('user.id', $user->id);
    }

    public function test_update_preferences_requires_authentication(): void
    {
        $this->patchJson('/api/v1/auth/preferences', [
            'name' => 'Unauthorized',
        ])->assertUnauthorized();
    }

    public function test_update_preferences_updates_name_timezone_and_standard_drink_g(): void
    {
        $user = User::factory()->create([
            'name' => 'Old Name',
            'timezone' => 'UTC',
            'standard_drink_g' => null,
        ]);

        $token = $user->createToken('iPhone 16')->plainTextToken;

        $this->withToken($token)
            ->patchJson('/api/v1/auth/preferences', [
                'name' => '  Kyaw Wai Yan  ',
                'timezone' => 'Asia/Yangon',
                'standard_drink_g' => 14.0,
            ])
            ->assertOk()
            ->assertJsonPath('user.name', 'Kyaw Wai Yan')
            ->assertJsonPath('user.timezone', 'Asia/Yangon')
            ->assertJsonPath('user.standard_drink_g', 14)
            ->assertJsonPath('user.effective_standard_drink_g', 14);

        $user->refresh();
        $this->assertSame('Kyaw Wai Yan', $user->name);
        $this->assertSame('Asia/Yangon', $user->timezone);
        $this->assertEquals(14.0, (float) $user->standard_drink_g);
    }

    public function test_update_preferences_allows_resetting_standard_drink_to_who_default(): void
    {
        $user = User::factory()->create([
            'standard_drink_g' => 14.0,
        ]);

        $token = $user->createToken('Pixel 9')->plainTextToken;

        $this->withToken($token)
            ->patchJson('/api/v1/auth/preferences', [
                'standard_drink_g' => null,
            ])
            ->assertOk()
            ->assertJsonPath('user.standard_drink_g', null)
            ->assertJsonPath('user.effective_standard_drink_g', 10);
    }

    public function test_update_preferences_rejects_out_of_bounds_standard_drink_and_invalid_timezone(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('Pixel 9')->plainTextToken;

        $this->withToken($token)
            ->patchJson('/api/v1/auth/preferences', [
                'timezone' => 'Mars/Olympus',
                'standard_drink_g' => 3.5,
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['timezone', 'standard_drink_g']);

        $this->withToken($token)
            ->patchJson('/api/v1/auth/preferences', [
                'standard_drink_g' => 30.0,
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['standard_drink_g']);
    }
}
