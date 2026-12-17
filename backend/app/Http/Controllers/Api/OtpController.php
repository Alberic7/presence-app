<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Seance;
use App\Services\OtpService;
use Illuminate\Http\Request;

class OtpController extends Controller
{
    public function envoyer(Request $request, Seance $seance, OtpService $otp)
    {
        $this->verifierAcces($request, $seance);
        abort_unless($otp->envoyer($request->user(), $seance->id), 429, 'Patientez une minute.');

        return ['message' => 'Code envoyé.'];
    }

    public function verifier(Request $request, Seance $seance, OtpService $otp)
    {
        $this->verifierAcces($request, $seance);
        $data = $request->validate(['code' => 'required|digits:6']);
        abort_unless($otp->verifier($request->user(), $seance->id, $data['code']), 422, 'Code invalide ou expiré.');

        return ['message' => 'Code vérifié.'];
    }

    private function verifierAcces(Request $request, Seance $seance): void
    {
        abort_unless($seance->cours->etudiants()->whereKey($request->user()->id)->exists(), 403);
        abort_unless($seance->ouverte_a && ! $seance->fermee_a, 409, "La séance n'est pas ouverte.");
    }
}