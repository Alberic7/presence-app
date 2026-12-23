<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Cours;
use App\Models\Seance;
use App\Services\QrService;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Rule;

class SeanceController extends Controller
{
    /**
     * Séances en cours ou à venir, ou, avec ?terminees=1, les dernières séances terminées (pour l'export).
     * L'administrateur voit celles de tous les cours.
     */
    public function index(Request $request)
    {
        $user = $request->user();

        return Seance::with('cours')
            ->when($user->role === 'enseignant', fn ($q) => $q->whereRelation('cours', 'enseignant_id', $user->id))
            ->when($user->role === 'etudiant', fn ($q) => $q->whereHas(
                'cours.etudiants',
                fn ($etudiants) => $etudiants->whereKey($user->id)
            ))
            ->when(
                $request->boolean('terminees'),
                fn ($q) => $q->terminees()->orderByDesc('debut'),
                fn ($q) => $q->where('fin', '>=', now())->orderBy('debut')
            )
            ->limit(50)
            ->get();
    }

    /** Crée une séance pour un cours de l'enseignant. Elle reste à ouvrir au début du cours. */
    public function store(Request $request)
    {
        $data = $request->validate([
            'cours_id' => ['required', 'integer', Rule::exists('cours', 'id')],
            'debut' => ['required', 'date'],
            'fin' => ['required', 'date', 'after:debut', 'after:now'],
        ]);

        $cours = Cours::findOrFail($data['cours_id']);
        abort_unless($cours->enseignant_id === $request->user()->id, 403);

        // La base garde l'heure UTC, quel que soit le fuseau envoyé.
        $debut = Carbon::parse($data['debut'])->utc();
        $fin = Carbon::parse($data['fin'])->utc();

        $occupe = $cours->seances()->whereNull('fermee_a')
            ->where('debut', '<', $fin)->where('fin', '>', $debut)->exists();
        abort_if($occupe, 409, 'Ce cours a déjà une séance à cette heure.');

        $seance = $cours->seances()->create(['debut' => $debut, 'fin' => $fin]);

        return response()->json($seance->fresh('cours'), 201);
    }

    public function ouvrir(Request $request, Seance $seance)
    {
        abort_unless($seance->cours->enseignant_id === $request->user()->id, 403);

        // La zone est celle de l'établissement, jamais celle envoyée par le téléphone.
        $ouverte = Seance::whereKey($seance->id)->whereNull('ouverte_a')
            ->update(config('presence') + ['ouverte_a' => now()]);

        abort_unless($ouverte, 409, 'Séance déjà ouverte.');

        return $seance->fresh();
    }

    /** QR code à afficher en classe. L'application le redemande quand "expire_dans" secondes sont passées. */
    public function qr(Request $request, Seance $seance, QrService $qr)
    {
        abort_unless($seance->cours->enseignant_id === $request->user()->id, 403);
        abort_unless($seance->estEnCours(), 409, "La séance n'est pas ouverte.");

        return $qr->generer($seance);
    }

    public function fermer(Request $request, Seance $seance)
    {
        abort_unless($seance->cours->enseignant_id === $request->user()->id, 403);
        abort_unless($seance->ouverte_a, 409, "Séance pas encore ouverte.");

        Seance::whereKey($seance->id)->whereNull('fermee_a')->update(['fermee_a' => now()]);

        return $seance->fresh();
    }
}