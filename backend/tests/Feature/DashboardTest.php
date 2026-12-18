<?php

namespace Tests\Feature;

use App\Models\AuditLog;
use App\Models\Cours;
use App\Models\Presence;
use App\Models\Seance;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DashboardTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-18 10:00:00');
        $this->seed(DemoSeeder::class);
    }

    private function user(string $email): User
    {
        return User::where('email', "$email@example.com")->firstOrFail();
    }

    private function dashboard(string $role, string $email)
    {
        Sanctum::actingAs($this->user($email), ['*']);

        return $this->getJson("/api/dashboard/$role");
    }

    private function seance(string $code, string $debut, array $presents, array $champs = []): Seance
    {
        $debut = Carbon::parse($debut);
        $seance = Seance::create($champs + [
            'cours_id' => Cours::where('code', $code)->value('id'), 'debut' => $debut,
            'fin' => $debut->copy()->addHours(2), 'ouverte_a' => $debut,
        ]);
        foreach ($presents as $n) {
            Presence::create([
                'seance_id' => $seance->id, 'etudiant_id' => $this->user("etudiant$n")->id,
                'pointee_a' => $debut, 'latitude' => 0, 'longitude' => 0, 'precision' => 5,
            ]);
        }

        return $seance;
    }

    /** INF101 : 10 inscrits. INF102 : 6 inscrits (1 à 6). RES201 : 6 inscrits (5 à 10). */
    private function donnees(): void
    {
        $this->seance('INF101', '2026-12-16 08:00', [1, 2, 3, 4, 5]);
        $this->seance('INF102', '2026-12-17 23:30', [1, 2, 3]); // le 18 à 00:30, heure locale
        $this->seance('RES201', '2026-12-17 08:00', [5, 6]);
        // Ne comptent pas : séance en cours et séance jamais ouverte.
        $this->seance('INF101', '2026-12-18 09:30', []);
        $this->seance('INF101', '2026-12-15 08:00', [], ['ouverte_a' => null]);
        // Une présence d'un étudiant non inscrit ne gonfle pas le taux.
        $this->seance('INF102', '2026-12-10 08:00', [9]);
    }

    public function test_sans_seance_terminee(): void
    {
        $this->dashboard('etudiant', 'etudiant1')->assertOk()
            ->assertJsonPath('indicateurs.taux_presence', null)->assertJsonPath('par_cours', []);
        $this->dashboard('enseignant', 'enseignant1')->assertOk()->assertJsonPath('dernieres_seances', []);
        $this->dashboard('admin', 'admin')->assertOk()->assertJsonCount(7, 'presences_par_jour');
    }

    public function test_etudiant(): void
    {
        $this->donnees();

        $this->dashboard('etudiant', 'etudiant1')->assertOk()
            ->assertJsonPath('indicateurs', [
                'cours_suivis' => 2, 'seances_terminees' => 3, 'presences' => 2, 'absences' => 1, 'taux_presence' => 66.7,
            ])
            ->assertJsonCount(2, 'par_cours')
            ->assertJsonPath('par_cours.1.code', 'INF102')
            ->assertJsonPath('par_cours.1.taux', 50);
    }

    public function test_enseignant_limite_a_ses_cours(): void
    {
        $this->donnees();

        $this->dashboard('enseignant', 'enseignant1')->assertOk()
            ->assertJsonPath('indicateurs', [
                'cours' => 2, 'etudiants' => 10, 'seances_terminees' => 3, 'taux_presence' => 36.4, // 8 sur 22
            ])
            ->assertJsonPath('dernieres_seances.*.code', ['INF102', 'INF101', 'INF102'])
            ->assertJsonPath('dernieres_seances.1.debut', '2026-12-16T08:00:00.000000Z')
            ->assertJsonPath('dernieres_seances.1.taux', 50);
        $this->dashboard('enseignant', 'enseignant2')->assertJsonPath('par_cours.*.code', ['RES201']);
    }

    public function test_seance_fermee_avant_la_fin_compte(): void
    {
        $this->seance('INF102', '2026-12-18 09:30', [1], ['fermee_a' => now()]);

        $this->dashboard('enseignant', 'enseignant1')->assertJsonPath('indicateurs.seances_terminees', 1);
    }

    public function test_admin(): void
    {
        $this->donnees();
        AuditLog::create(['action' => 'pointage.refuse']);
        AuditLog::create(['action' => 'pointage.accepte']);
        AuditLog::forceCreate(['action' => 'pointage.refuse', 'created_at' => now()->subDays(8)]);

        $this->dashboard('admin', 'admin')->assertOk()
            ->assertJsonPath('indicateurs', [
                'etudiants' => 10, 'enseignants' => 2, 'cours' => 3, 'taux_presence' => 35.7, 'pointages_refuses' => 1, // 10 sur 28
            ])
            ->assertJsonPath('par_filiere.*.nom', ['Génie logiciel', 'Réseaux et sécurité'])
            ->assertJsonPath('presences_par_jour.6', ['date' => '2026-12-18', 'presences' => 3])
            ->assertJsonPath('presences_par_jour.5', ['date' => '2026-12-17', 'presences' => 2])
            ->assertJsonPath('presences_par_jour.0', ['date' => '2026-12-12', 'presences' => 0]);
    }

    public function test_acces_par_role(): void
    {
        $this->getJson('/api/dashboard/admin')->assertUnauthorized();
        $this->dashboard('admin', 'enseignant1')->assertForbidden();
        $this->dashboard('enseignant', 'etudiant1')->assertForbidden();
        $this->dashboard('etudiant', 'admin')->assertForbidden();
    }
}
