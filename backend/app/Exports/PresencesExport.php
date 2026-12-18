<?php

namespace App\Exports;

use App\Models\Seance;
use App\Models\User;
use Illuminate\Support\Collection;
use Illuminate\Support\Enumerable;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\WithCustomCsvSettings;
use Maatwebsite\Excel\Concerns\WithHeadings;

/** Étudiants inscrits au cours, présents ou absents à la séance. */
class PresencesExport implements FromCollection, WithCustomCsvSettings, WithHeadings
{
    public function __construct(private Seance $seance) {}

    /** @return Collection<int, array{nom: string, email: string, statut: string, heure: string}> */
    public function lignes(): Collection
    {
        $presences = $this->seance->presences()->get()->keyBy('etudiant_id');
        $inscrits = $this->seance->cours->etudiants()->pluck('users.id');

        // Un étudiant désinscrit depuis garde sa présence dans la liste.
        return User::whereIn('id', $inscrits->merge($presences->keys())->unique())
            ->orderBy('name')
            ->get()
            ->map(fn (User $etudiant) => [
                'nom' => $etudiant->name,
                'email' => $etudiant->email,
                'statut' => $presences->has($etudiant->id) ? 'Présent' : 'Absent',
                'heure' => $presences->get($etudiant->id)?->pointee_a
                    ->timezone(config('app.fuseau_affichage'))->format('H:i') ?? '',
            ]);
    }

    public function collection(): Enumerable
    {
        return $this->lignes()->map(fn (array $ligne) => array_map($this->neutraliser(...), $ligne));
    }

    public function headings(): array
    {
        return ['Nom', 'E-mail', 'Statut', 'Heure de pointage'];
    }

    /** Point-virgule et BOM : Excel en français ouvre le fichier avec les bons accents. */
    public function getCsvSettings(): array
    {
        return ['delimiter' => ';', 'use_bom' => true];
    }

    /** Évite qu'un nom commençant par =, +, - ou @ soit exécuté comme une formule. */
    private function neutraliser(string $valeur): string
    {
        return preg_match('/^[=+\-@\t\r]/', $valeur) ? "'".$valeur : $valeur;
    }
}
