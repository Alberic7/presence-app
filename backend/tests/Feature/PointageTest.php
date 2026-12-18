<?php

namespace Tests\Feature;

use App\Models\Cours;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PointageTest extends TestCase
{
    use RefreshDatabase;

    private const POSITION = ['latitude' => 6.3643047, 'longitude' => 2.4085315]; // ENEAM

    private const APPAREIL = 'telephone-1';

    public function test_pointage_de_bout_en_bout(): void
    {
        $this->seed(DemoSeeder::class);
        $seance = Cours::where('code', 'INF101')->firstOrFail()->seances()->firstOrFail();
        $url = "/api/seances/{$seance->id}";
        $etudiant = User::where('email', 'etudiant1@example.com')->firstOrFail();

        Sanctum::actingAs(User::where('email', 'enseignant1@example.com')->firstOrFail());
        // La position envoyée par l'enseignant est ignorée : la zone reste celle de l'ENEAM.
        $this->postJson("$url/ouvrir", ['latitude' => 48.8566, 'longitude' => 2.3522, 'rayon' => 200])->assertOk()
            ->assertJsonPath('rayon', 120);

        Sanctum::actingAs($etudiant);
        $this->postJson("$url/code")->assertForbidden(); // appareil non enregistré
        $this->postJson('/api/appareils', ['identifiant' => self::APPAREIL])->assertSuccessful();

        $entetes = ['X-Appareil-Id' => self::APPAREIL];
        $position = self::POSITION + ['precision' => 10];

        $this->postJson("$url/pointer", $position, $entetes)->assertForbidden(); // code non vérifié
        $this->postJson("$url/code", [], $entetes)->assertOk();
        $this->postJson("$url/code/verifier", ['code' => $this->codeRecu()], $entetes)->assertOk();

        $this->postJson("$url/pointer", $position, ['X-Appareil-Id' => 'telephone-2'])->assertForbidden();
        // Environ 130 m au nord : refusé. Coin du campus le plus éloigné (94 m) : accepté plus bas.
        $this->postJson("$url/pointer", ['latitude' => 6.3654738] + $position, $entetes)->assertUnprocessable();
        $this->assertDatabaseCount('presences', 0);

        $this->postJson("$url/pointer", ['latitude' => 6.3645672, 'longitude' => 2.4077273] + $position, $entetes)->assertCreated();
        $this->postJson("$url/pointer", $position, $entetes)->assertForbidden(); // le code ne sert qu'une fois
        $this->assertDatabaseCount('presences', 1);
        $this->assertDatabaseHas('audit_logs', ['user_id' => $etudiant->id, 'action' => 'pointage.accepte']);
        $this->assertDatabaseHas('audit_logs', ['user_id' => $etudiant->id, 'action' => 'pointage.refuse']);
    }

    private function codeRecu(): string
    {
        $message = Mail::mailer()->getSymfonyTransport()->messages()->last()->getOriginalMessage();
        preg_match('/\b\d{6}\b/', $message->getTextBody(), $resultat);

        return $resultat[0];
    }
}
