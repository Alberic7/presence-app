<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Seance;
use Illuminate\Http\Request;

class SeanceController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        return Seance::with('cours')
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
    }

    public function ouvrir(Request $request, Seance $seance)
    {
        abort_unless($seance->cours->enseignant_id === $request->user()->id, 403);

        $data = $request->validate([
            'latitude' => 'required|numeric|between:-90,90',
            'longitude' => 'required|numeric|between:-180,180',
            'rayon' => 'sometimes|integer|between:10,200',
        ]);

        $ouverte = Seance::whereKey($seance->id)->whereNull('ouverte_a')
            ->update($data + ['ouverte_a' => now()]);

        abort_unless($ouverte, 409, 'Séance déjà ouverte.');

        return $seance->fresh();
    }

    public function fermer(Request $request, Seance $seance)
    {
        abort_unless($seance->cours->enseignant_id === $request->user()->id, 403);
        abort_unless($seance->ouverte_a, 409, "Séance pas encore ouverte.");

        Seance::whereKey($seance->id)->whereNull('fermee_a')->update(['fermee_a' => now()]);

        return $seance->fresh();
    }
}