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
        $this->postJson("$url/ouvrir", self::POSITION)->assertOk();

        Sanctum::actingAs($etudiant);
        $this->postJson("$url/code")->assertForbidden(); // appareil non enregistré
        $this->postJson('/api/appareils', ['identifiant' => self::APPAREIL])->assertSuccessful();

        $entetes = ['X-Appareil-Id' => self::APPAREIL];
        $position = self::POSITION + ['precision' => 10];

        $this->postJson("$url/pointer", $position, $entetes)->assertForbidden(); // code non vérifié
        $this->postJson("$url/code", [], $entetes)->assertOk();
        $this->postJson("$url/code/verifier", ['code' => $this->codeRecu()], $entetes)->assertOk();

        $this->postJson("$url/pointer", $position, ['X-Appareil-Id' => 'telephone-2'])->assertForbidden();
        // Environ 60 m au nord : refusé. Environ 40 m : accepté plus bas.
        $this->postJson("$url/pointer", ['latitude' => 6.3648443] + $position, $entetes)->assertUnprocessable();
        $this->assertDatabaseCount('presences', 0);

        $this->postJson("$url/pointer", ['latitude' => 6.3646644] + $position, $entetes)->assertCreated();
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
