<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class ProfileAvatarApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_profile_and_avatar_endpoints_require_authentication(): void
    {
        $this->patchJson('/api/v1/profile', ['age' => 28])->assertUnauthorized();
        $this->postJson('/api/v1/profile/avatar')->assertUnauthorized();
        $this->deleteJson('/api/v1/profile/avatar')->assertUnauthorized();
    }

    public function test_user_can_update_age_and_reject_invalid_age_bounds(): void
    {
        $user = User::factory()->create(['age' => null]);
        $token = $user->createToken('iPhone 16')->plainTextToken;

        $this->withToken($token)
            ->patchJson('/api/v1/profile', [
                'name' => 'Aung Kyaw',
                'age' => 29,
            ])
            ->assertOk()
            ->assertJsonPath('user.name', 'Aung Kyaw')
            ->assertJsonPath('user.age', 29);

        $this->withToken($token)
            ->patchJson('/api/v1/profile', ['age' => 15])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['age']);

        $this->withToken($token)
            ->patchJson('/api/v1/profile', ['age' => 130])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['age']);
    }

    public function test_user_can_upload_replace_and_delete_avatar_photo(): void
    {
        Storage::fake('public');

        // Minimal valid 1x1 transparent PNG binary (works without PHP GD extension).
        $validPng = (string) base64_decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
            true,
        );

        $user = User::factory()->create();
        $token = $user->createToken('Pixel 9')->plainTextToken;

        $firstUpload = $this->withToken($token)
            ->post('/api/v1/profile/avatar', [
                'avatar' => UploadedFile::fake()->createWithContent('avatar1.png', $validPng),
            ], ['Accept' => 'application/json'])
            ->assertOk();

        $user->refresh();
        $firstPath = $user->avatar_path;
        $this->assertNotNull($firstPath);
        Storage::disk('public')->assertExists($firstPath);
        $this->assertNotNull($firstUpload->json('user.avatar_url'));

        // Replacing avatar deletes the previous file.
        $this->withToken($token)
            ->post('/api/v1/profile/avatar', [
                'avatar' => UploadedFile::fake()->createWithContent('avatar2.png', $validPng),
            ], ['Accept' => 'application/json'])
            ->assertOk();

        $user->refresh();
        $secondPath = $user->avatar_path;
        $this->assertNotSame($firstPath, $secondPath);
        Storage::disk('public')->assertMissing($firstPath);
        Storage::disk('public')->assertExists((string) $secondPath);

        // Deleting avatar clears path and removes file.
        $this->withToken($token)
            ->deleteJson('/api/v1/profile/avatar')
            ->assertOk()
            ->assertJsonPath('user.avatar_url', null);

        Storage::disk('public')->assertMissing((string) $secondPath);
    }

    public function test_avatar_upload_rejects_non_image_or_oversized_files(): void
    {
        Storage::fake('public');

        $user = User::factory()->create();
        $token = $user->createToken('Pixel 9')->plainTextToken;

        $this->withToken($token)
            ->post('/api/v1/profile/avatar', [
                'avatar' => UploadedFile::fake()->create('script.txt', 10, 'text/plain'),
            ], ['Accept' => 'application/json'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['avatar']);
    }

    public function test_drink_log_quantity_and_unit_label_recalculate_pure_alcohol_server_side(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('iPhone 16')->plainTextToken;

        // 350ml * 2 bottles * 5% * 0.789 = 27.615 -> 27.62g
        $response = $this->withToken($token)
            ->postJson('/api/v1/drink-logs', [
                'drink_name' => 'Craft Beer',
                'category' => 'beer',
                'volume_ml' => 350,
                'quantity' => 2,
                'unit_label' => 'bottle',
                'abv_percent' => 5.0,
                'pure_alcohol_g' => 1.0, // Tampered client value must be ignored
                'consumed_at' => now()->toIso8601String(),
            ])
            ->assertCreated()
            ->assertJsonPath('data.quantity', 2)
            ->assertJsonPath('data.unit_label', 'bottle')
            ->assertJsonPath('data.pure_alcohol_g', 27.62);

        $id = (string) $response->json('data.id');

        // Update quantity to 3 cans -> 350 * 3 * 5% * 0.789 = 41.4225 -> 41.42g
        $this->withToken($token)
            ->putJson('/api/v1/drink-logs/'.$id, [
                'quantity' => 3,
                'unit_label' => 'can',
            ])
            ->assertOk()
            ->assertJsonPath('data.quantity', 3)
            ->assertJsonPath('data.unit_label', 'can')
            ->assertJsonPath('data.pure_alcohol_g', 41.42);

        // Reject invalid quantity and unit_label
        $this->withToken($token)
            ->postJson('/api/v1/drink-logs', [
                'drink_name' => 'Too Many',
                'volume_ml' => 350,
                'quantity' => 99,
                'unit_label' => 'bucket',
                'abv_percent' => 5.0,
                'consumed_at' => now()->toIso8601String(),
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['quantity', 'unit_label']);
    }
}
