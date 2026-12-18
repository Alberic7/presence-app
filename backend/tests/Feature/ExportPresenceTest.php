<?php

namespace Tests\Feature;

use App\Models\Cours;
use App\Models\Presence;
use App\Models\Seance;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ExportPresenceTest extends TestCase
{
    use RefreshDatabase;

    private Seance $seance;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DemoSeeder::class);
        $this->seance = Cours::where('code', 'INF102')->firstOrFail()->seances()->firstOrFail();

        $etudiant = $this->user('etudiant1');
        $etudiant->update(['name' => '=1+1']);
        Presence::create([
            'seance_id' => $this->seance->id, 'etudiant_id' => $etudiant->id, 'pointee_a' => '2026-12-18 08:05:00',
            'latitude' => 0, 'longitude' => 0, 'precision' => 5,
        ]);
        $this->connecter('enseignant1');
    }

    private function user(string $email): User
    {
        return User::where('email', "$email@example.com")->firstOrFail();
    }

    private function connecter(string $email): void
    {
        Sanctum::actingAs($this->user($email), ['*']);
    }

    private function exporter(string $format)
    {
        return $this->getJson("/api/export/seances/{$this->seance->id}?format=$format");
    }

    public function test_csv(): void
    {
        $reponse = $this->exporter('csv')->assertOk()->assertDownload("presences-seance-{$this->seance->id}.csv");
        $contenu = $reponse->streamedContent() ?: $reponse->getFile()->getContent();

        $this->assertStringStartsWith("\u{FEFF}", $contenu);
        $lignes = array_map(fn ($l) => str_getcsv($l, ';', '"', ''), explode("\n", trim(str_replace("\r", '', substr($contenu, 3)))));
        $this->assertSame(['Nom', 'E-mail', 'Statut', 'Heure de pointage'], $lignes[0]);
        $this->assertCount(7, $lignes);
        $this->assertContains(["'=1+1", 'etudiant1@example.com', 'Présent', '09:05'], $lignes);
        $this->assertContains(['Étudiant 2', 'etudiant2@example.com', 'Absent', ''], $lignes);
    }

    public function test_pdf(): void
    {
        $reponse = $this->exporter('pdf')->assertOk()->assertHeader('Content-Type', 'application/pdf');
        $this->assertStringStartsWith('%PDF-', $reponse->getContent());
    }

    public function test_acces_et_format(): void
    {
        $this->exporter('docx')->assertUnprocessable();
        $this->connecter('enseignant2');
        $this->exporter('csv')->assertForbidden();
        $this->connecter('etudiant1');
        $this->exporter('csv')->assertForbidden();
        $this->connecter('admin');
        $this->exporter('csv')->assertOk();
    }
}
