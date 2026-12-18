<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CoursController;
use App\Http\Controllers\Api\EtudiantController;
use App\Http\Controllers\Api\SalleController;
use Illuminate\Support\Facades\Route;

Route::post('login', [AuthController::class, 'login'])->middleware('throttle:20,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::post('logout', [AuthController::class, 'logout']);
    Route::get('me', [AuthController::class, 'me']);

    Route::middleware('throttle:60,1')->group(function () {
        $cours = ['cours' => 'cours']; // évite le singulier anglais "cour"

        Route::middleware('role:admin,enseignant')->group(function () use ($cours) {
            Route::apiResource('cours', CoursController::class)->only(['index', 'show'])->parameters($cours);
            Route::apiResource('salles', SalleController::class)->only(['index', 'show']);
        });

        Route::middleware('role:admin')->group(function () use ($cours) {
            Route::apiResource('cours', CoursController::class)->except(['index', 'show'])->parameters($cours);
            Route::apiResource('salles', SalleController::class)->except(['index', 'show']);
            Route::apiResource('etudiants', EtudiantController::class);
        });
    });
});

require __DIR__.'/pointage.php';
