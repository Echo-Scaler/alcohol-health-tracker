<?php

declare(strict_types=1);

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\DrinkLogController;
use App\Http\Controllers\Api\V1\HeartRateRecordController;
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
        });
    });

    Route::middleware('auth:sanctum')->group(function (): void {
        Route::apiResource('drink-logs', DrinkLogController::class);
        Route::apiResource('sleep-records', SleepRecordController::class);
        Route::apiResource('heart-rate-records', HeartRateRecordController::class);
    });
});
