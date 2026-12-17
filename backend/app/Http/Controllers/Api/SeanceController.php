<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Seance;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class SeanceController extends Controller
{
    public function ouvrir(Request $request, Seance $seance)
    {
        $this->verifierEnseignant($request, $seance);

        $data = $request->validate([
            'latitude' => 'required|numeric|between:-90,90',
            'longitude' => 'required|numeric|between:-180,180',
            'rayon' => 'sometimes|integer|between:10,200',
        ]);

        // Mise à jour conditionnelle : une séance ne s'ouvre qu'une fois.
        $ouverte = Seance::whereKey($seance->id)
            ->whereNull('ouverte_a')
            ->update($data + ['ouverte_a' => now()]);

        abort_unless($ouverte, 409, 'Séance déjà ouverte ou terminée.');

        Log::info('seance.ouverte', ['seance_id' => $seance->id, 'par' => $request->user()->id]);

        return response()->json($seance->fresh());
    }

    public function fermer(Request $request, Seance $seance)
    {
        $this->verifierEnseignant($request, $seance);
        abort_if(! $seance->ouverte_a, 409, "Séance pas encore ouverte.");

        Seance::whereKey($seance->id)->whereNull('fermee_a')->update(['fermee_a' => now()]);

        Log::info('seance.fermee', ['seance_id' => $seance->id, 'par' => $request->user()->id]);

        return response()->json($seance->fresh());
    }

    private function verifierEnseignant(Request $request, Seance $seance): void
    {
        abort_unless(
            $request->user()->role === 'enseignant'
                && $seance->cours->enseignant_id === $request->user()->id,
            403
        );
    }

    public function index(Request $request)
    {
        $user = $request->user();

        $seances = Seance::with('cours')
            ->whereHas('cours', function ($cours) use ($user) {
                if ($user->role === 'enseignant') {
                    $cours->where('enseignant_id', $user->id);
                } else {
                    $cours->whereHas('etudiants', fn ($q) => $q->whereKey($user->id));
                }
            })
            ->where('fin', '>=', now())
            ->orderBy('debut')
            ->limit(50)
            ->get();

        return response()->json($seances);
    }

}