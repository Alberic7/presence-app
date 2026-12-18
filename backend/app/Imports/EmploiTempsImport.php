<?php

namespace App\Imports;

use App\Models\Cours;
use App\Models\Creneau;
use App\Models\Filiere;
use App\Models\Salle;
use App\Models\User;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Maatwebsite\Excel\Concerns\SkipsEmptyRows;
use Maatwebsite\Excel\Concerns\ToCollection;
use Maatwebsite\Excel\Concerns\WithHeadingRow;
use Maatwebsite\Excel\Concerns\WithMultipleSheets;

/**
 * Colonnes : code_cours | intitulé | filière | enseignant_email | jour | heure_début | heure_fin | salle.
 * Tout ou rien : à la moindre erreur, aucune ligne n'est enregistrée.
 */
class EmploiTempsImport implements SkipsEmptyRows, ToCollection, WithHeadingRow, WithMultipleSheets
{
    private const COLONNES = ['code_cours', 'intitule', 'filiere', 'enseignant_email', 'jour', 'heure_debut', 'heure_fin', 'salle'];

    private const JOURS = ['lundi' => 1, 'mardi' => 2, 'mercredi' => 3, 'jeudi' => 4, 'vendredi' => 5, 'samedi' => 6, 'dimanche' => 7];

    private const LIGNES_MAX = 1000;

    public int $lignes = 0;

    /** Seule la première feuille est lue. */
    public function sheets(): array
    {
        return [0 => $this];
    }

    public function collection(Collection $collection): void
    {
        if ($collection->isEmpty()) {
            throw ValidationException::withMessages(['fichier' => 'Le fichier ne contient aucune ligne.']);
        }
        if ($collection->count() > self::LIGNES_MAX) {
            throw ValidationException::withMessages(['fichier' => 'Le fichier dépasse '.self::LIGNES_MAX.' lignes.']);
        }

        $manquantes = array_diff(self::COLONNES, $collection->first()->keys()->all());
        if ($manquantes) {
            throw ValidationException::withMessages(['fichier' => 'Colonnes manquantes : '.implode(', ', $manquantes).'.']);
        }

        $enseignants = User::where('role', 'enseignant')->pluck('id', 'email')
            ->mapWithKeys(fn ($id, $email) => [Str::lower($email) => $id]);
        $salles = Salle::pluck('id', 'nom')->mapWithKeys(fn ($id, $nom) => [Str::lower($nom) => $id]);

        $erreurs = [];
        $lignes = [];

        foreach ($collection as $index => $brute) {
            $ligne = $this->normaliser($brute);
            $messages = $this->verifier($ligne);

            if (! $messages && ! $enseignants->has($ligne['enseignant_email'])) {
                $messages[] = "Enseignant inconnu : {$ligne['enseignant_email']}.";
            }
            if (! $messages && ! $salles->has(Str::lower($ligne['salle']))) {
                $messages[] = "Salle inconnue : {$ligne['salle']}.";
            }

            if ($messages) {
                $erreurs['ligne '.($index + 2)] = $messages; // la ligne 1 porte les titres
            }
            $lignes[] = $ligne;
        }

        if ($erreurs) {
            throw ValidationException::withMessages($erreurs);
        }

        DB::transaction(function () use ($lignes, $enseignants, $salles) {
            foreach ($lignes as $ligne) {
                $cours = Cours::updateOrCreate(['code' => $ligne['code_cours']], [
                    'intitule' => $ligne['intitule'],
                    'filiere_id' => Filiere::firstOrCreate(['nom' => $ligne['filiere']])->id,
                    'enseignant_id' => $enseignants[$ligne['enseignant_email']],
                ]);

                Creneau::updateOrCreate(
                    ['cours_id' => $cours->id, 'jour' => $ligne['jour'], 'heure_debut' => $ligne['heure_debut']],
                    ['salle_id' => $salles[Str::lower($ligne['salle'])], 'heure_fin' => $ligne['heure_fin']]
                );
            }
        });

        $this->lignes = count($lignes);
    }

    private function normaliser(Collection $brute): array
    {
        $ligne = [];
        foreach (self::COLONNES as $colonne) {
            $ligne[$colonne] = trim((string) ($brute[$colonne] ?? ''));
        }

        $jour = Str::lower($ligne['jour']);

        return [
            'enseignant_email' => Str::lower($ligne['enseignant_email']),
            'jour' => self::JOURS[$jour] ?? $jour,
            'heure_debut' => $this->heure($ligne['heure_debut']),
            'heure_fin' => $this->heure($ligne['heure_fin']),
        ] + $ligne;
    }

    /** Accepte 8:00, 08:00, 08:00:00, 8h, 8h30 et les heures Excel (fraction de jour). */
    private function heure(string $valeur): string
    {
        if (is_numeric($valeur) && $valeur >= 0 && $valeur < 1) {
            return gmdate('H:i:s', (int) round($valeur * 86400));
        }
        if (preg_match('/^(\d{1,2})(?::(\d{2})(?::\d{2})?|h(\d{2})?)$/i', $valeur, $m)) {
            return sprintf('%02d:%02d:00', $m[1], ($m[2] ?? '') ?: ($m[3] ?? 0));
        }

        return $valeur;
    }

    /** @return list<string> */
    private function verifier(array $ligne): array
    {
        return Validator::make($ligne, [
            'code_cours' => 'required|max:30',
            'intitule' => 'required|max:255',
            'filiere' => 'required|max:255',
            'enseignant_email' => 'required|email',
            'jour' => 'required|integer|between:1,7',
            'heure_debut' => 'required|date_format:H:i:s',
            'heure_fin' => 'required|date_format:H:i:s|after:heure_debut',
            'salle' => 'required|max:255',
        ], [
            'required' => 'La colonne :attribute est vide.',
            'max' => 'La colonne :attribute est trop longue.',
            'email' => "L'adresse de l'enseignant est invalide.",
            'jour.*' => 'Le jour doit être lundi à dimanche, ou 1 à 7.',
            'date_format' => 'La colonne :attribute doit être une heure, par exemple 08:00.',
            'after' => "L'heure de fin doit suivre l'heure de début.",
        ], array_combine(self::COLONNES, self::COLONNES))->errors()->all();
    }
}
