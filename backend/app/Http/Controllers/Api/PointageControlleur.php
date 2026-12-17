<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Presence;
use App\Models\Seance;
use App\Models\User;
use App\Services\GeoService;
use App\Services\OtpService;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class PointageController extends Controller
{
    public function demanderCode(Request $request, Seance $seance, OtpService $otp)
    {
        $this->verifierAcces($request, $seance);

        abort_unless($otp->envoyer($request->user(), $seance->id), 429, 'Patientez avant de redemander un code.');

        return response()->json(['message' => 'Code envoyé.']);
    }

    public function pointer(Request $request, Seance $seance, OtpService $otp, GeoService $geo)
    {
        $this->verifierAcces($request, $seance);

        $data = $request->validate([
            'code' => 'required|digits:6',
            'appareil_id' => 'required|string|max:100',
            'latitude' => 'required|numeric|between:-90,90',
            'longitude' => 'required|numeric|between:-180,180',
            'precision' => 'required|numeric|min:0',
        ]);

        $user = $request->user();

        $existante = Presence::where('seance_id', $seance->id)->where('etudiant_id', $user->id)->first();
        if ($existante) {
            return response()->json($existante);
        }

        if ($user->appareil_id && $user->appareil_id !== $data['appareil_id']) {
            $this->refuser($seance, $user, 'appareil', 'Appareil non reconnu.');
        }

        if (! $geo->estDansLeRayon(
            $data['latitude'], $data['longitude'], $data['precision'],
            $seance->latitude, $seance->longitude, $seance->rayon
        )) {
            $this->refuser($seance, $user, 'position', 'Position hors de la salle ou trop imprécise.');
        }

        if (! $otp->verifier($user, $seance->id, $data['code'])) {
            $this->refuser($seance, $user, 'otp', 'Code invalide ou expiré.');
        }

        $this->lierAppareil($user, $data['appareil_id']);

        $presence = Presence::firstOrCreate(
            ['seance_id' => $seance->id, 'etudiant_id' => $user->id],
            [
                'pointee_a' => now(),
                'latitude' => $data['latitude'],
                'longitude' => $data['longitude'],
                'precision' => $data['precision'],
                'appareil_id' => $data['appareil_id'],
            ]
        );

        return response()->json($presence, 201);
    }

    private function verifierAcces(Request $request, Seance $seance): void
    {
        $user = $request->user();

        abort_unless(
            $user->role === 'etudiant'
                && $seance->cours->etudiants()->whereKey($user->id)->exists(),
            403
        );
        abort_unless($seance->ouverte_a && ! $seance->fermee_a, 409, "La séance n'est pas ouverte.");
    }

    /** Lie le premier appareil utilisé ; la colonne unique empêche le partage d'un téléphone. */
    private function lierAppareil(User $user, string $appareilId): void
    {
        try {
            User::whereKey($user->id)->whereNull('appareil_id')->update(['appareil_id' => $appareilId]);
        } catch (UniqueConstraintViolationException) {
            abort(403, 'Cet appareil est déjà lié à un autre étudiant.');
        }

        abort_unless($user->fresh()->appareil_id === $appareilId, 403, 'Appareil non reconnu.');
    }

    private function refuser(Seance $seance, User $user, string $motif, string $message): never
    {
        Log::warning('pointage.refuse', ['seance_id' => $seance->id, 'user_id' => $user->id, 'motif' => $motif]);
        abort(422, $message);
    }
}