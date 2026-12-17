<?php

use App\Http\Controllers\Api\AuthController;
use Illuminate\Support\Facades\Route;

Route::post('connexion', [AuthController::class, 'connexion'])->middleware('throttle:5,1');

require __DIR__.'/pointage.php';