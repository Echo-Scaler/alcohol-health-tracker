<?php

declare(strict_types=1);

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\DailyCheckInController;
use App\Http\Controllers\Api\V1\DataExportController;
use App\Http\Controllers\Api\V1\DrinkCatalogController;
use App\Http\Controllers\Api\V1\DrinkLogController;
use App\Http\Controllers\Api\V1\GoalController;
use App\Http\Controllers\Api\V1\HeartRateRecordController;
use App\Http\Controllers\Api\V1\ProfileAvatarController;
use App\Http\Controllers\Api\V1\SettingsController;
use App\Http\Controllers\Api\V1\SleepRecordController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function (): void {
    Route::prefix('auth')->group(function (): void {
        Route::post('/register', [AuthController::class, 'register'])
            ->middleware('throttle:auth-register');

        Route::post('/login', [AuthController::class, 'login'])
            ->middleware('throttle:auth-login');

        Route::middleware('auth:sanctum')->group(function (): void {
            Route::get('/me', [AuthController::class, 'me']);
            Route::patch('/preferences', [AuthController::class, 'updatePreferences']);
            Route::post('/logout', [AuthController::class, 'logout']);
            Route::delete('/account', [AuthController::class, 'deleteAccount']);
        });
    });

    Route::middleware('auth:sanctum')->group(function (): void {
        Route::patch('/profile', [AuthController::class, 'updatePreferences']);
        Route::post('/profile/avatar', [ProfileAvatarController::class, 'store']);
        Route::delete('/profile/avatar', [ProfileAvatarController::class, 'destroy']);
        Route::get('/export', [DataExportController::class, 'show']);
        Route::get('/goals', [GoalController::class, 'show']);
        Route::put('/goals', [GoalController::class, 'upsert']);
        Route::get('/reminders', [SettingsController::class, 'showReminders']);
        Route::put('/reminders', [SettingsController::class, 'upsertReminders']);
        Route::put('/privacy/consent', [SettingsController::class, 'updatePrivacyConsent']);
        Route::get('/drink-catalog', [DrinkCatalogController::class, 'index']);
        Route::post('/drink-catalog', [DrinkCatalogController::class, 'store']);
        Route::get('/drink-catalog/barcode/{barcode}', [DrinkCatalogController::class, 'findByBarcode']);
        Route::post('/drink-catalog/{drinkCatalogItem}/favorite', [DrinkCatalogController::class, 'toggleFavorite']);
        Route::delete('/drink-catalog/{drinkCatalogItem}', [DrinkCatalogController::class, 'destroy']);
        Route::apiResource('drink-logs', DrinkLogController::class);
        Route::apiResource('sleep-records', SleepRecordController::class);
        Route::apiResource('heart-rate-records', HeartRateRecordController::class);
        Route::apiResource('daily-check-ins', DailyCheckInController::class);
    });
});
