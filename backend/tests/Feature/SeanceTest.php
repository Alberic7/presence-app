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

class SeanceTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow('2026-12-18 10:00:00');
        $this->seed(DemoSeeder::class); // une séance de 10:00 à 12:00 par cours
    }

    private function connecter(string $email): void
    {
        Sanctum::actingAs(User::where('email', "$email@example.com")->firstOrFail(), ['*']);
    }

    private function creer(array $champs = [])
    {
        return $this->postJson('/api/seances', $champs + [
            'cours_id' => Cours::where('code', 'INF101')->value('id'),
            'debut' => '2026-12-21T08:00:00+01:00',
            'fin' => '2026-12-21T10:00:00+01:00',
        ]);
    }

    public function test_l_enseignant_cree_une_seance_de_son_cours_puis_l_ouvre(): void
    {
        $this->connecter('enseignant1');

        $id = $this->creer()->assertCreated()
            ->assertJsonPath('debut', '2026-12-21T07:00:00.000000Z') // enregistrée en UTC
            ->assertJsonPath('ouverte_a', null)
            ->assertJsonPath('cours.code', 'INF101')
            ->json('id');

        $this->getJson('/api/seances')->assertJsonFragment(['id' => $id]);
        $this->postJson("/api/seances/$id/ouvrir")->assertOk()->assertJsonPath('rayon', 120);
    }

    public function test_creation_refusee(): void
    {
        $this->connecter('enseignant1');
        $this->creer(['fin' => '2026-12-21T07:00:00+01:00'])->assertJsonValidationErrors('fin');
        $this->creer(['debut' => '2026-12-17T08:00:00Z', 'fin' => '2026-12-17T10:00:00Z'])->assertJsonValidationErrors('fin');
        $this->creer(['debut' => '2026-12-18T11:00:00Z', 'fin' => '2026-12-18T13:00:00Z'])->assertStatus(409);
        $this->creer(['cours_id' => Cours::where('code', 'RES201')->value('id')])->assertForbidden();

        $this->connecter('etudiant1');
        $this->creer()->assertForbidden();
    }

    public function test_les_seances_terminees_sont_listees_a_part(): void
    {
        $terminee = Cours::where('code', 'INF101')->first()->seances()->first();
        $terminee->update(['ouverte_a' => now(), 'fermee_a' => now()]);
        $autre = Cours::where('code', 'RES201')->first()->seances()->first();
        $autre->update(['ouverte_a' => now()]);

        Carbon::setTestNow('2026-12-18 13:00:00'); // INF102 est passée sans avoir été ouverte

        $ids = fn () => $this->getJson('/api/seances?terminees=1')->assertOk()->collect()->pluck('id')->sort()->values()->all();

        $this->connecter('enseignant1');
        $this->assertSame([$terminee->id], $ids());

        $this->connecter('admin');
        $this->assertSame([$terminee->id, $autre->id], $ids());
        $this->assertCount(0, $this->getJson('/api/seances')->json());
    }

    public function test_l_administrateur_voit_les_seances_a_venir_de_tous_les_cours(): void
    {
        $this->connecter('admin');
        $this->assertCount(Seance::count(), $this->getJson('/api/seances')->assertOk()->json());
    }
}
