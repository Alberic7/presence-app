<?php

namespace Tests\Feature;

use App\Models\Cours;
use App\Models\Salle;
use App\Models\Seance;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DemoSeeder::class);
    }

    public function test_connexion_profil_puis_deconnexion(): void
    {
        $reponse = $this->postJson('/api/login', [
            'email' => 'etudiant1@example.com', 'password' => DemoSeeder::MOT_DE_PASSE,
        ])->assertOk()->assertJsonPath('user.role', 'etudiant')->assertJsonMissingPath('user.password');

        $entetes = ['Authorization' => 'Bearer '.$reponse->json('token')];

        $this->getJson('/api/me', $entetes)->assertOk()->assertJsonPath('email', 'etudiant1@example.com');
        $this->postJson('/api/logout', [], $entetes)->assertNoContent();

        $this->assertDatabaseCount('personal_access_tokens', 0);
        $this->app['auth']->forgetGuards();
        $this->getJson('/api/me', $entetes)->assertUnauthorized();
    }

    public function test_verrouillage_apres_cinq_echecs(): void
    {
        $mauvais = ['email' => 'etudiant1@example.com', 'password' => 'faux'];

        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/login', $mauvais)->assertUnauthorized();
        }

        $this->postJson('/api/login', ['password' => DemoSeeder::MOT_DE_PASSE] + $mauvais)->assertTooManyRequests();
    }

    public function test_role_non_modifiable_par_affectation_de_masse(): void
    {
        $user = new User(['name' => 'X', 'email' => 'x@example.com', 'password' => 'x', 'role' => 'admin']);

        $this->assertNull($user->role);
    }

    public function test_seeder_relancable_et_relations(): void
    {
        Salle::query()->update(['latitude' => 48.8566, 'longitude' => 2.3522]);
        $this->seed(DemoSeeder::class);

        $this->assertSame(2, Salle::where(['latitude' => 6.3643047, 'longitude' => 2.4085315, 'rayon' => 120])->count());
        $this->assertSame(13, User::count());
        $this->assertSame(3, Cours::count());
        $this->assertSame(3, Seance::count());

        $cours = Cours::where('code', 'INF101')->firstOrFail();
        $this->assertCount(10, $cours->etudiants);
        $this->assertSame('enseignant1@example.com', $cours->enseignant->email);
        $this->assertSame('Salle A1', $cours->creneaux->first()->salle->nom);
    }
}
