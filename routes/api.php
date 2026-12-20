<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\AuthController;
use App\Http\Controllers\API\PropertyController;
use App\Http\Controllers\API\PropertyImageController;

// Authentication
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Public property browsing
Route::get('/properties', [PropertyController::class, 'index']);
Route::get('/properties/{property}', [PropertyController::class, 'show']);

// Protected routes
Route::middleware('auth:sanctum')->group(function () {

    // Authentication
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'user']);

    // Owner property management
    Route::get('/my-properties', [
        PropertyController::class, 'myProperties'
    ]);

    Route::post('/properties', [
        PropertyController::class, 'store'
    ]);

    Route::put('/properties/{property}', [
        PropertyController::class, 'update'
    ]);

    Route::delete('/properties/{property}', [
        PropertyController::class, 'destroy'
    ]);

    // Property images
    Route::post('/properties/{property}/images', [
        PropertyImageController::class, 'store'
    ]);

    Route::delete('/properties/{property}/images/{image}', [
        PropertyImageController::class, 'destroy'
    ]);
});
