<?php

use App\Http\Controllers\Api\AppareilController;
use App\Http\Controllers\Api\PointageController;
use App\Http\Controllers\Api\SeanceController;
use Illuminate\Support\Facades\Route;

Route::middleware(['auth:sanctum', 'otp', 'throttle:30,1'])->group(function () {
    Route::get('seances', [SeanceController::class, 'index']);

    Route::middleware('role:enseignant')->group(function () {
        Route::post('seances', [SeanceController::class, 'store']);
        Route::post('seances/{seance}/ouvrir', [SeanceController::class, 'ouvrir']);
        Route::get('seances/{seance}/qr', [SeanceController::class, 'qr']);
        Route::post('seances/{seance}/fermer', [SeanceController::class, 'fermer']);
    });

    Route::get('seances/{seance}/presences', [\App\Http\Controllers\Api\PresenceController::class, 'parSeance'])
        ->middleware('role:enseignant,admin');
    Route::get('mes-presences', [\App\Http\Controllers\Api\PresenceController::class, 'miennes'])
        ->middleware('role:etudiant');

    Route::middleware('role:etudiant')->group(function () {
        Route::post('appareils', [AppareilController::class, 'store']);

        Route::middleware('appareil')->group(function () {
            Route::post('seances/{seance}/pointer', [PointageController::class, 'store']);
        });
    });

    Route::delete('users/{user}/appareil', [AppareilController::class, 'destroy'])->middleware('role:admin');
});