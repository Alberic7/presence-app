<?php

use App\Http\Controllers\Api\AppareilController;
use App\Http\Controllers\Api\OtpController;
use App\Http\Controllers\Api\PointageController;
use App\Http\Controllers\Api\SeanceController;
use Illuminate\Support\Facades\Route;

Route::middleware(['auth:sanctum', 'throttle:30,1'])->group(function () {
    Route::get('seances', [SeanceController::class, 'index']);

    Route::middleware('role:enseignant')->group(function () {
        Route::post('seances/{seance}/ouvrir', [SeanceController::class, 'ouvrir']);
        Route::post('seances/{seance}/fermer', [SeanceController::class, 'fermer']);
    });

    Route::middleware('role:etudiant')->group(function () {
        Route::post('appareils', [AppareilController::class, 'store']);

        Route::middleware('appareil')->group(function () {
            Route::post('seances/{seance}/code', [OtpController::class, 'envoyer']);
            Route::post('seances/{seance}/code/verifier', [OtpController::class, 'verifier']);
            Route::post('seances/{seance}/pointer', [PointageController::class, 'store'])->middleware('otp');
        });
    });

    Route::delete('users/{user}/appareil', [AppareilController::class, 'destroy'])->middleware('role:admin');
});