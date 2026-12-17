<?php

use App\Http\Controllers\Api\PointageController;
use App\Http\Controllers\Api\SeanceController;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::middleware(['auth:sanctum', 'throttle:30,1'])->group(function () {
    Route::post('seances/{seance}/ouvrir', [SeanceController::class, 'ouvrir']);
    Route::post('seances/{seance}/fermer', [SeanceController::class, 'fermer']);
    Route::post('seances/{seance}/code', [PointageController::class, 'demanderCode']);
    Route::post('seances/{seance}/pointer', [PointageController::class, 'pointer']);
    Route::get('seances', [SeanceController::class, 'index']);

    // Changement de téléphone : réservé à l'admin.
    Route::delete('users/{user}/appareil', function (Request $request, User $user) {
        abort_unless($request->user()->role === 'admin', 403);
        $user->forceFill(['appareil_id' => null])->save();

        return response()->noContent();
    });
});

Route::post('connexion', [\App\Http\Controllers\Api\AuthController::class, 'connexion'])
    ->middleware('throttle:5,1');