<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CoursController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\EtudiantController;
use App\Http\Controllers\Api\ExportPresenceController;
use App\Http\Controllers\Api\ImportEmploiTempsController;
use App\Http\Controllers\Api\OtpController;
use App\Http\Controllers\Api\SalleController;
use App\Models\Filiere;
use App\Models\User;
use Illuminate\Support\Facades\Route;

Route::post('login', [AuthController::class, 'login'])->middleware('throttle:20,1');
Route::post('connexion', [AuthController::class, 'login'])->middleware('throttle:20,1'); // ancien nom, conservé

Route::middleware('auth:sanctum')->group(function () {
    Route::post('logout', [AuthController::class, 'logout']);

    // Seules routes ouvertes au jeton provisoire, avec logout.
    Route::middleware('throttle:10,1')->group(function () {
        Route::post('otp/send', [OtpController::class, 'envoyer']);
        Route::post('otp/verify', [OtpController::class, 'verifier']);
    });

    Route::get('me', [AuthController::class, 'me'])->middleware('otp');

    Route::middleware(['otp', 'throttle:60,1'])->group(function () {
        foreach (['etudiant', 'enseignant', 'admin'] as $role) {
            Route::get("dashboard/$role", [DashboardController::class, $role])->middleware("role:$role");
        }

        $cours = ['cours' => 'cours']; // évite le singulier anglais "cour"

        Route::middleware('role:admin,enseignant')->group(function () use ($cours) {
            Route::apiResource('cours', CoursController::class)->only(['index', 'show'])->parameters($cours);
            Route::apiResource('salles', SalleController::class)->only(['index', 'show']);
            Route::get('export/seances/{seance}', [ExportPresenceController::class, 'show']);
        });

        Route::middleware('role:admin')->group(function () use ($cours) {
            Route::apiResource('cours', CoursController::class)->except(['index', 'show'])->parameters($cours);
            Route::apiResource('salles', SalleController::class)->except(['index', 'show']);
            Route::apiResource('etudiants', EtudiantController::class);

            // Listes de choix du formulaire de cours.
            Route::get('filieres', fn () => Filiere::orderBy('nom')->get(['id', 'nom']));
            Route::get('enseignants', fn () => User::where('role', 'enseignant')->orderBy('name')->get(['id', 'name', 'email']));

            Route::post('import/emploi-temps', [ImportEmploiTempsController::class, 'store']);
        });
    });
});

require __DIR__.'/pointage.php';
