<?php

namespace Tests\Feature;

use App\Models\Cours;
use App\Models\Filiere;
use App\Models\Presence;
use App\Models\Salle;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class GestionTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DemoSeeder::class);
    }

    private function user(string $email): User
    {
        return User::where('email', "$email@example.com")->firstOrFail();
    }

    private function connecter(string $email): void
    {
        Sanctum::actingAs($this->user($email), ['*']);
    }

    public function test_acces_par_role(): void
    {
        $this->getJson('/api/cours')->assertUnauthorized();

        $this->connecter('etudiant1');
        foreach (['cours', 'salles', 'etudiants', 'filieres', 'enseignants'] as $route) {
            $this->getJson("/api/$route")->assertForbidden();
        }

        $this->connecter('enseignant1');
        $this->getJson('/api/cours')->assertOk()->assertJsonCount(2);
        $this->getJson('/api/salles')->assertOk();
        $this->getJson('/api/etudiants')->assertForbidden();
        $this->postJson('/api/salles', [])->assertForbidden();
        $autre = Cours::where('code', 'RES201')->firstOrFail();
        $this->getJson("/api/cours/{$autre->id}")->assertForbidden();
        $this->deleteJson("/api/cours/{$autre->id}")->assertForbidden();

        $this->connecter('admin');
        $this->getJson('/api/cours')->assertOk()->assertJsonCount(3);
        $this->getJson('/api/filieres')->assertOk()->assertJsonCount(2);
        $this->getJson('/api/enseignants')->assertOk()->assertJsonCount(2);
    }

    public function test_gestion_des_salles(): void
    {
        $this->connecter('admin');
        $id = $this->postJson('/api/salles', ['nom' => 'C3', 'latitude' => 1.5, 'longitude' => 2.5])
            ->assertCreated()->assertJsonPath('rayon', 120)->json('id');

        $this->putJson("/api/salles/$id", ['nom' => 'C3', 'rayon' => 30])->assertOk()->assertJsonPath('rayon', 30);
        $this->postJson('/api/salles', ['nom' => 'C3', 'latitude' => 95, 'longitude' => 2])
            ->assertUnprocessable()->assertJsonValidationErrors(['nom', 'latitude']);
        $this->postJson('/api/salles', ['nom' => 'D4', 'latitude' => 1.5])->assertUnprocessable()->assertJsonValidationErrors('longitude');
        $this->postJson('/api/salles', ['nom' => 'D4'])->assertCreated()
            ->assertJsonPath('latitude', 6.3643047)->assertJsonPath('longitude', 2.4085315)->assertJsonPath('rayon', 120);
        $this->deleteJson("/api/salles/$id")->assertNoContent();
        $this->deleteJson('/api/salles/'.Salle::where('nom', 'Salle A1')->value('id'))->assertConflict();
    }

    public function test_gestion_des_cours(): void
    {
        $this->connecter('admin');
        $data = [
            'code' => 'INF999', 'intitule' => 'Test', 'filiere_id' => Filiere::value('id'),
            'enseignant_id' => $this->user('enseignant1')->id,
        ];

        $id = $this->postJson('/api/cours', $data)->assertCreated()
            ->assertJsonPath('enseignant.email', 'enseignant1@example.com')->json('id');
        $this->putJson("/api/cours/$id", ['intitule' => 'Nouveau'])->assertOk()->assertJsonPath('intitule', 'Nouveau');
        $this->putJson("/api/cours/$id", ['enseignant_id' => $this->user('etudiant1')->id])->assertUnprocessable();
        $this->postJson('/api/cours', $data)->assertUnprocessable()->assertJsonValidationErrors('code');
        $this->deleteJson("/api/cours/$id")->assertNoContent();
        $this->deleteJson('/api/cours/'.Cours::where('code', 'INF101')->value('id'))->assertConflict();
    }

    public function test_gestion_des_etudiants(): void
    {
        $this->connecter('admin');
        $cours = Cours::pluck('id')->all();

        $id = $this->postJson('/api/etudiants', [
            'name' => 'Nouveau', 'email' => 'nouveau@example.com', 'password' => 'motdepasse',
            'role' => 'admin', 'cours_ids' => $cours,
        ])->assertCreated()->assertJsonPath('role', 'etudiant')->assertJsonMissingPath('password')
            ->assertJsonCount(3, 'cours_suivis')->json('id');

        User::find($id)->createToken('mobile');
        $this->putJson("/api/etudiants/$id", ['name' => 'Renommé'])->assertOk()->assertJsonCount(3, 'cours_suivis');
        $this->assertSame(1, User::find($id)->tokens()->count());
        $this->putJson("/api/etudiants/$id", ['cours_ids' => [$cours[0]], 'password' => 'autremotdepasse'])
            ->assertOk()->assertJsonCount(1, 'cours_suivis');
        $this->assertSame(0, User::find($id)->tokens()->count());
        $this->deleteJson("/api/etudiants/$id")->assertNoContent();
        $this->assertDatabaseMissing('inscriptions', ['etudiant_id' => $id]);
    }

    public function test_etudiants_proteges(): void
    {
        $this->connecter('admin');
        $prof = $this->user('enseignant1')->id;
        $this->getJson("/api/etudiants/$prof")->assertNotFound();
        $this->putJson("/api/etudiants/$prof", ['name' => 'X'])->assertNotFound();
        $this->deleteJson("/api/etudiants/$prof")->assertNotFound();

        $etudiant = $this->user('etudiant1');
        Presence::create([
            'seance_id' => Cours::firstOrFail()->seances()->value('id'), 'etudiant_id' => $etudiant->id,
            'pointee_a' => now(), 'latitude' => 0, 'longitude' => 0, 'precision' => 5,
        ]);
        $this->deleteJson("/api/etudiants/{$etudiant->id}")->assertConflict();
    }
}
