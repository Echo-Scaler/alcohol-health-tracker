<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\V1\Auth\DeleteAccountRequest;
use App\Http\Requests\V1\Auth\LoginRequest;
use App\Http\Requests\V1\Auth\RegisterRequest;
use App\Http\Requests\V1\Auth\UpdatePreferencesRequest;
use App\Http\Resources\V1\UserResource;
use App\Models\DailyCheckIn;
use App\Models\DrinkCatalogItem;
use App\Models\DrinkLog;
use App\Models\HeartRateRecord;
use App\Models\SleepRecord;
use App\Models\User;
use App\Models\UserGoal;
use App\Models\UserReminderSetting;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;
use Laravel\Sanctum\PersonalAccessToken;

class AuthController extends Controller
{
    public function register(RegisterRequest $request): JsonResponse
    {
        $validated = $request->validated();

        $user = User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'password' => $validated['password'],
            'timezone' => $validated['timezone'] ?? 'UTC',
            'standard_drink_g' => $validated['standard_drink_g'] ?? null,
        ]);

        $token = $user->createToken($validated['device_name'])->plainTextToken;

        return response()->json([
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => new UserResource($user),
        ], 201);
    }

    /**
     * @throws ValidationException
     */
    public function login(LoginRequest $request): JsonResponse
    {
        $validated = $request->validated();

        $user = User::where('email', $validated['email'])->first();

        if ($user === null || ! Hash::check($validated['password'], $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['The provided credentials are incorrect.'],
            ]);
        }

        $token = $user->createToken($validated['device_name'])->plainTextToken;

        return response()->json([
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => new UserResource($user),
        ]);
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json([
            'user' => new UserResource($request->user()),
        ]);
    }

    public function updatePreferences(UpdatePreferencesRequest $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $validated = $request->validated();

        $updates = [];
        if (array_key_exists('name', $validated)) {
            $updates['name'] = $validated['name'];
        }
        if (array_key_exists('age', $validated)) {
            $updates['age'] = $validated['age'] !== null ? (int) $validated['age'] : null;
        }
        if (array_key_exists('timezone', $validated)) {
            $updates['timezone'] = $validated['timezone'];
        }
        if (array_key_exists('locale', $validated)) {
            $updates['locale'] = $validated['locale'];
        }
        if (array_key_exists('standard_drink_g', $validated)) {
            $updates['standard_drink_g'] = $validated['standard_drink_g'] !== null
                ? round((float) $validated['standard_drink_g'], 2)
                : null;
        }

        if ($updates !== []) {
            $user->fill($updates);
            $user->save();
        }

        return response()->json([
            'user' => new UserResource($user->fresh()),
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $token = $request->user()?->currentAccessToken();

        if ($token instanceof PersonalAccessToken) {
            $token->delete();
        }

        return response()->json([
            'message' => 'Logged out successfully.',
        ]);
    }

    /**
     * Permanently deletes the authenticated user's account, tokens, and all
     * associated health tracking records after verifying their current password.
     *
     * @throws ValidationException
     */
    public function deleteAccount(DeleteAccountRequest $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $validated = $request->validated();

        if (! Hash::check($validated['current_password'], $user->password)) {
            throw ValidationException::withMessages([
                'current_password' => ['The provided password is incorrect.'],
            ]);
        }

        DB::transaction(function () use ($user): void {
            if (is_string($user->avatar_path) && $user->avatar_path !== '') {
                Storage::disk('public')->delete($user->avatar_path);
            }
            DrinkLog::withTrashed()->where('user_id', $user->id)->forceDelete();
            SleepRecord::withTrashed()->where('user_id', $user->id)->forceDelete();
            HeartRateRecord::withTrashed()->where('user_id', $user->id)->forceDelete();
            DailyCheckIn::withTrashed()->where('user_id', $user->id)->forceDelete();
            DB::table('user_favorite_drinks')->where('user_id', $user->id)->delete();
            DrinkCatalogItem::withTrashed()->where('user_id', $user->id)->forceDelete();
            UserGoal::where('user_id', $user->id)->delete();
            UserReminderSetting::where('user_id', $user->id)->delete();
            $user->tokens()->delete();
            $user->delete();
        });

        return response()->json([
            'message' => 'Account and personal health data permanently deleted.',
        ]);
    }
}
