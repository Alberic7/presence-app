<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use App\Models\Cours;
use App\Models\Presence;
use App\Models\User;
use Illuminate\Database\Query\Builder;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Seules les séances terminées comptent : ouvertes par l'enseignant, puis fermées ou arrivées à leur fin.
 * Taux = présences / présences attendues (inscrits x séances terminées), en %, ou null sans séance terminée.
 */
class DashboardController extends Controller
{
    private const JOURS = 7;

    private const SEANCES = 10;

    public function etudiant(Request $request)
    {
        $base = $this->attendues()->where('inscriptions.etudiant_id', $request->user()->id);
        $total = $this->total($base);

        return [
            'indicateurs' => [
                'cours_suivis' => $request->user()->coursSuivis()->count(),
                'seances_terminees' => $total['attendues'],
                'presences' => $total['presences'],
                'absences' => $total['attendues'] - $total['presences'],
                'taux_presence' => $total['taux'],
            ],
            'par_cours' => $this->grouper($base, ['cours.id', 'cours.code', 'cours.intitule'], 'cours.code'),
        ];
    }

    public function enseignant(Request $request)
    {
        $id = $request->user()->id;
        $base = $this->attendues()->where('cours.enseignant_id', $id);

        return [
            'indicateurs' => [
                'cours' => Cours::where('enseignant_id', $id)->count(),
                'etudiants' => DB::table('inscriptions')
                    ->join('cours', 'cours.id', '=', 'inscriptions.cours_id')
                    ->where('cours.enseignant_id', $id)
                    ->distinct()->count('inscriptions.etudiant_id'),
                'seances_terminees' => $this->seancesTerminees()->where('cours.enseignant_id', $id)->count(),
                'taux_presence' => $this->total($base)['taux'],
            ],
            'par_cours' => $this->grouper($base, ['cours.id', 'cours.code', 'cours.intitule'], 'cours.code'),
            'dernieres_seances' => $this->dernieresSeances($base),
        ];
    }

    public function admin()
    {
        $base = $this->attendues();

        return [
            'indicateurs' => [
                'etudiants' => User::where('role', 'etudiant')->count(),
                'enseignants' => User::where('role', 'enseignant')->count(),
                'cours' => Cours::count(),
                'taux_presence' => $this->total($base)['taux'],
                'pointages_refuses' => AuditLog::where('action', 'pointage.refuse')
                    ->where('created_at', '>=', $this->debutPeriode())->count(),
            ],
            'par_filiere' => $this->grouper(
                $base->join('filieres', 'filieres.id', '=', 'cours.filiere_id'),
                ['filieres.id', 'filieres.nom'],
                'filieres.nom'
            ),
            'presences_par_jour' => $this->presencesParJour(),
        ];
    }

    private function seancesTerminees(): Builder
    {
        return DB::table('seances')
            ->join('cours', 'cours.id', '=', 'seances.cours_id')
            ->whereNotNull('seances.ouverte_a')
            ->where(fn ($q) => $q->whereNotNull('seances.fermee_a')->orWhere('seances.fin', '<', now()));
    }

    /** Une ligne par étudiant inscrit et par séance terminée, avec sa présence si elle existe. */
    private function attendues(): Builder
    {
        return $this->seancesTerminees()
            ->join('inscriptions', 'inscriptions.cours_id', '=', 'cours.id')
            ->leftJoin('presences', fn ($join) => $join
                ->on('presences.seance_id', '=', 'seances.id')
                ->on('presences.etudiant_id', '=', 'inscriptions.etudiant_id'));
    }

    private function total(Builder $base): array
    {
        return $this->calculer((clone $base)->selectRaw('COUNT(*) AS attendues, COUNT(presences.id) AS presences')->first());
    }

    private function grouper(Builder $base, array $colonnes, string $tri): Collection
    {
        return (clone $base)
            ->select($colonnes)
            ->selectRaw('COUNT(*) AS attendues, COUNT(presences.id) AS presences')
            ->groupBy($colonnes)
            ->orderBy($tri)
            ->get()
            ->map($this->calculer(...));
    }

    private function dernieresSeances(Builder $base): Collection
    {
        return (clone $base)
            ->select(['seances.id', 'cours.code', 'seances.debut'])
            ->selectRaw('COUNT(*) AS attendues, COUNT(presences.id) AS presences')
            ->groupBy(['seances.id', 'cours.code', 'seances.debut'])
            ->orderByDesc('seances.debut')->orderByDesc('seances.id')
            ->limit(self::SEANCES)
            ->get()
            ->reverse()->values() // de la plus ancienne à la plus récente, pour le graphique
            ->map(fn ($s) => ['debut' => now()->parse($s->debut)->toJSON()] + $this->calculer($s));
    }

    private function calculer(object $ligne): array
    {
        $attendues = (int) $ligne->attendues;
        $presences = (int) $ligne->presences;

        return [
            'attendues' => $attendues,
            'presences' => $presences,
            'taux' => $attendues ? round(100 * $presences / $attendues, 1) : null,
        ] + (array) $ligne;
    }

    /** Minuit, heure locale, il y a 7 jours en comptant aujourd'hui. */
    private function debutPeriode()
    {
        return now(config('app.fuseau_affichage'))->startOfDay()->subDays(self::JOURS - 1)->utc();
    }

    /** Les jours sans pointage sont présents, avec 0. */
    private function presencesParJour(): Collection
    {
        $fuseau = config('app.fuseau_affichage');
        $totaux = Presence::where('pointee_a', '>=', $this->debutPeriode())
            ->get(['id', 'pointee_a'])
            ->countBy(fn (Presence $p) => $p->pointee_a->timezone($fuseau)->toDateString());

        return collect(range(self::JOURS - 1, 0))->map(function (int $i) use ($fuseau, $totaux) {
            $date = now($fuseau)->subDays($i)->toDateString();

            return ['date' => $date, 'presences' => $totaux->get($date, 0)];
        });
    }
}
