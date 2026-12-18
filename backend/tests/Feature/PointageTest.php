<?php

namespace Tests\Feature;

use App\Models\Cours;
use App\Models\Seance;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PointageTest extends TestCase
{
    use RefreshDatabase;

    private const POSITION = ['latitude' => 6.3643047, 'longitude' => 2.4085315, 'precision' => 10]; // ENEAM

    private const APPAREIL = ['X-Appareil-Id' => 'telephone-1'];

    private Seance $seance;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-18 10:00:00'); // début exact d'une période de 2 minutes
        $this->seed(DemoSeeder::class);
        $this->seance = $this->seance('INF101');
    }

    private function seance(string $code): Seance
    {
        return Cours::where('code', $code)->firstOrFail()->seances()->firstOrFail();
    }

    private function connecter(string $email): User
    {
        $user = User::where('email', "$email@example.com")->firstOrFail();
        Sanctum::actingAs($user, ['*']);

        return $user;
    }

    /** Ouvre la séance si besoin et retourne le contenu du QR affiché. */
    private function qr(?Seance $seance = null): string
    {
        $seance ??= $this->seance;
        $this->connecter('enseignant1');
        if (! $seance->fresh()->ouverte_a) {
            $this->postJson("/api/seances/{$seance->id}/ouvrir")->assertOk()->assertJsonPath('rayon', 120);
        }

        return $this->getJson("/api/seances/{$seance->id}/qr")->assertOk()->json('contenu');
    }

    private function etudiant(string $email = 'etudiant1'): User
    {
        $user = $this->connecter($email);
        $this->postJson('/api/appareils', ['identifiant' => self::APPAREIL['X-Appareil-Id']])->assertSuccessful();

        return $user;
    }

    private function pointer(string $qr, array $champs = [], array $entetes = self::APPAREIL)
    {
        return $this->postJson("/api/seances/{$this->seance->id}/pointer", $champs + ['qr' => $qr] + self::POSITION, $entetes);
    }

    private function assertRefusJournalise(string $motif): void
    {
        $this->assertDatabaseHas('audit_logs', ['action' => 'pointage.refuse', 'details->motif' => $motif]);
    }

    public function test_pointage_reussi_puis_doublon_refuse(): void
    {
        $qr = $this->qr();
        $etudiant = $this->etudiant();

        // Coin du campus le plus éloigné, à 94 m.
        $this->pointer($qr, ['latitude' => 6.3645672, 'longitude' => 2.4077273])->assertCreated();
        $this->pointer($qr)->assertConflict();
        $this->assertRefusJournalise('doublon');

        $this->assertDatabaseCount('presences', 1);
        $this->assertDatabaseHas('audit_logs', ['user_id' => $etudiant->id, 'action' => 'pointage.accepte']);
    }

    public function test_pointages_refuses(): void
    {
        $qr = $this->qr();
        $this->etudiant();

        $this->pointer($qr, [], ['X-Appareil-Id' => 'telephone-2'])->assertForbidden();
        $this->pointer($qr, ['latitude' => 6.3654738])->assertUnprocessable(); // environ 130 m
        $this->pointer($qr, ['precision' => 80])->assertUnprocessable();
        $this->pointer('PRESENCE:'.$this->seance->id.':faux')->assertUnprocessable();
        foreach (['appareil', 'qr', 'position'] as $motif) {
            $this->assertRefusJournalise($motif);
        }

        $this->connecter('etudiant2'); // téléphone déjà lié à etudiant1
        $this->postJson('/api/appareils', ['identifiant' => self::APPAREIL['X-Appareil-Id']])->assertForbidden();
        $this->pointer($qr)->assertForbidden();
        $this->assertDatabaseCount('presences', 0);
    }

    public function test_qr_change_toutes_les_deux_minutes(): void
    {
        $qr = $this->qr();
        $this->getJson("/api/seances/{$this->seance->id}/qr")->assertJsonPath('expire_dans', 120);

        $this->travel(119)->seconds();
        $this->assertSame($qr, $this->qr());

        $this->travel(1)->seconds();
        $this->assertNotSame($qr, $this->qr());

        $this->travel(30)->seconds(); // fin de la tolérance
        $this->etudiant();
        $this->pointer($qr)->assertUnprocessable();

        $this->travel(-1)->seconds(); // scanné juste avant le changement
        $this->pointer($qr)->assertCreated();
    }

    public function test_qr_d_une_autre_seance_refuse(): void
    {
        $this->qr();
        $autre = $this->qr($this->seance('INF102'));
        $this->etudiant();

        $this->pointer($autre)->assertUnprocessable();
    }

    public function test_qr_reserve_a_l_enseignant_du_cours_et_a_la_seance_ouverte(): void
    {
        $url = "/api/seances/{$this->seance->id}/qr";

        $this->connecter('enseignant1');
        $this->getJson($url)->assertConflict();
        $qr = $this->qr();
        $this->connecter('enseignant2');
        $this->getJson($url)->assertForbidden();
        $this->connecter('etudiant1');
        $this->getJson($url)->assertForbidden();

        $this->connecter('enseignant1');
        $this->postJson("/api/seances/{$this->seance->id}/fermer")->assertOk();
        $this->getJson($url)->assertConflict();
        $this->etudiant();
        $this->pointer($qr)->assertConflict();
    }

    public function test_etudiant_non_inscrit_refuse_et_journalise(): void
    {
        $qr = $this->qr();
        $etudiant = $this->etudiant();
        $this->seance->cours->etudiants()->detach($etudiant->id);

        $this->pointer($qr)->assertForbidden();
        $this->assertRefusJournalise('inscription');
        $this->assertDatabaseCount('presences', 0);
    }

    public function test_pointage_refuse_apres_l_heure_de_fin(): void
    {
        $this->qr();
        $this->etudiant();
        $this->travelTo($this->seance->fin->copy()->addMinute());

        $this->pointer('peu importe')->assertConflict();
        $this->assertRefusJournalise('seance');
    }
}
