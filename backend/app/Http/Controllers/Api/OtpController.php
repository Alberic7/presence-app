<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\OtpService;
use Illuminate\Http\Request;

/** Deuxième étape de la connexion d'un étudiant. */
class OtpController extends Controller
{
    public function envoyer(Request $request, OtpService $otp)
    {
        abort_if($request->user()->tokenCan('complet'), 409, 'Code déjà vérifié.');
        abort_unless($otp->envoyer($request->user()), 429, 'Patientez une minute.');

        return ['message' => 'Code envoyé.'];
    }

    public function verifier(Request $request, OtpService $otp)
    {
        $user = $request->user();
        abort_if($user->tokenCan('complet'), 409, 'Code déjà vérifié.');

        $data = $request->validate(['code' => 'required|digits:6']);
        abort_unless($otp->verifier($user, $data['code']), 422, 'Code invalide ou expiré.');

        // Le jeton provisoire est remplacé par un jeton complet.
        $user->currentAccessToken()->delete();

        return ['token' => $user->createToken('mobile')->plainTextToken, 'user' => $user->withoutRelations()];
    }
}
