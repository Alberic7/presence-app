<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Presence;
use App\Models\Seance;
use Illuminate\Http\Request;

class PresenceController extends Controller
{
    public function parSeance(Request $request, Seance $seance)
    {
        $user = $request->user();
        $seance->load('cours');

        abort_unless(
            $user->role === 'admin' || $seance->cours->enseignant_id === $user->id,
            403
        );

        $presences = $seance->presences()->get()->keyBy('etudiant_id');

        $etudiants = $seance->cours->etudiants()
            ->orderBy('users.name')
            ->get(['users.id', 'users.name'])
            ->map(fn ($e) => [
                'id' => $e->id,
                'nom' => $e->name,
                'present' => $presences->has($e->id),
                'pointee_a' => $presences->get($e->id)?->pointee_a,
            ]);

        return [
            'seance' => [
                'id' => $seance->id,
                'cours' => $seance->cours->intitule,
                'debut' => $seance->debut,
                'fin' => $seance->fin,
            ],
            'total' => $etudiants->count(),
            'presents' => $presences->count(),
            'etudiants' => $etudiants,
        ];
    }

    public function miennes(Request $request)
    {
        return Presence::with('seance.cours')
            ->where('etudiant_id', $request->user()->id)
            ->orderByDesc('pointee_a')
            ->limit(100)
            ->get()
            ->map(fn ($p) => [
                'id' => $p->id,
                'seance_id' => $p->seance_id,
                'cours' => $p->seance->cours->intitule,
                'debut' => $p->seance->debut,
                'pointee_a' => $p->pointee_a,
            ]);
    }
}