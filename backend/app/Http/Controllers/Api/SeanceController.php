<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Seance;
use App\Services\QrService;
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