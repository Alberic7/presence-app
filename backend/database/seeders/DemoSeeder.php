<?php

namespace Database\Seeders;

use App\Models\Cours;
use App\Models\Creneau;
use App\Models\Filiere;
use App\Models\Salle;
use App\Models\Seance;
use App\Models\User;
use Illuminate\Database\Seeder;
use RuntimeException;

/** Données de démonstration. Peut être relancé sans créer de doublons. */
class DemoSeeder extends Seeder
{
    /** Mot de passe commun des comptes de démonstration (jamais en production). */
    public const MOT_DE_PASSE = 'Demo-Presence-2026';

    public function run(): void
    {
        if (app()->isProduction()) {
            throw new RuntimeException('DemoSeeder ne doit pas être lancé en production.');
        }

        $this->user('Admin Démo', 'admin@example.com', 'admin');
        $prof1 = $this->user('Enseignant Un', 'enseignant1@example.com', 'enseignant');
        $prof2 = $this->user('Enseignant Deux', 'enseignant2@example.com', 'enseignant');

        $etudiants = collect(range(1, 10))->map(
            fn ($i) => $this->user("Étudiant $i", $this->emailEtudiant($i), 'etudiant')
        );

        $info = Filiere::firstOrCreate(['nom' => 'Génie logiciel']);
        $reseaux = Filiere::firstOrCreate(['nom' => 'Réseaux et sécurité']);

        // Toutes les salles sont à l'ENEAM ; une relance met à jour les anciennes coordonnées.
        $position = config('presence');
        $salleA = Salle::updateOrCreate(['nom' => 'Salle A1'], $position);
        $salleB = Salle::updateOrCreate(['nom' => 'Salle B2'], $position);

        $plan = [
            // code, intitulé, filière, enseignant, salle, jour, début, fin, étudiants
            ['INF101', 'Développement mobile', $info, $prof1, $salleA, 1, '08:00:00', '10:00:00', $etudiants],
            ['INF102', 'Bases de données', $info, $prof1, $salleB, 3, '10:00:00', '12:00:00', $etudiants->take(6)],
            ['RES201', 'Sécurité des réseaux', $reseaux, $prof2, $salleA, 5, '14:00:00', '16:00:00', $etudiants->skip(4)],
        ];

        foreach ($plan as [$code, $intitule, $filiere, $prof, $salle, $jour, $debut, $fin, $inscrits]) {
            $cours = Cours::updateOrCreate(['code' => $code], [
                'intitule' => $intitule,
                'filiere_id' => $filiere->id,
                'enseignant_id' => $prof->id,
            ]);

            Creneau::updateOrCreate(
                ['cours_id' => $cours->id, 'jour' => $jour, 'heure_debut' => $debut],
                ['salle_id' => $salle->id, 'heure_fin' => $fin]
            );

            $cours->etudiants()->syncWithoutDetaching($inscrits->pluck('id')->all());

            // Une séance à venir ou en cours par cours, pour pouvoir tester le pointage.
            if (! $cours->seances()->where('fin', '>', now())->exists()) {
                Seance::create([
                    'cours_id' => $cours->id,
                    'debut' => now(),
                    'fin' => now()->addHours(2),
                    'rayon' => $salle->rayon,
                ]);
            }
        }
    }

    /** Avec l'envoi réel (smtp), tous les codes arrivent dans la boîte du projet : adresse+etudiant1@gmail.com. */
    private function emailEtudiant(int $i): string
    {
        return config('mail.default') === 'smtp'
            ? str_replace('@', "+etudiant$i@", config('mail.from.address'))
            : "etudiant$i@example.com";
    }

    private function user(string $nom, string $email, string $role): User
    {
        $user = User::firstOrNew(['email' => $email]);
        $user->forceFill([
            'name' => $nom,
            'role' => $role,
            'password' => self::MOT_DE_PASSE,
            'email_verified_at' => now(),
        ])->save();

        return $user;
    }
}
