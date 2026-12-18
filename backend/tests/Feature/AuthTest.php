<?php

namespace Tests\Feature;

use App\Models\Cours;
use App\Models\Salle;
use App\Models\Seance;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DemoSeeder::class);
    }

    private function login(string $email)
    {
        return $this->postJson('/api/login', ['email' => "$email@example.com", 'password' => DemoSeeder::MOT_DE_PASSE]);
    }

    private function entetes(string $token): array
    {
        $this->app['auth']->forgetGuards();

        return ['Authorization' => "Bearer $token"];
    }

    private function codeRecu(): string
    {
        $message = Mail::mailer()->getSymfonyTransport()->messages()->last()->getOriginalMessage();
        preg_match('/\b\d{6}\b/', $message->getTextBody(), $resultat);

        return $resultat[0];
    }

    public function test_enseignant_se_connecte_sans_code(): void
    {
        $token = $this->login('enseignant1')->assertOk()->assertJsonPath('otp_requis', false)
            ->assertJsonMissingPath('user.password')->json('token');

        $this->getJson('/api/me', $this->entetes($token))->assertOk()->assertJsonPath('role', 'enseignant');
        $this->postJson('/api/logout', [], $this->entetes($token))->assertNoContent();
        $this->assertDatabaseCount('personal_access_tokens', 0);
        $this->getJson('/api/me', $this->entetes($token))->assertUnauthorized();
    }

    public function test_etudiant_bloque_tant_que_le_code_n_est_pas_verifie(): void
    {
        $provisoire = $this->login('etudiant1')->assertOk()->assertJsonPath('otp_requis', true)->json('token');

        foreach (['me', 'seances', 'dashboard/etudiant'] as $route) {
            $this->getJson("/api/$route", $this->entetes($provisoire))->assertForbidden();
        }
        $this->postJson('/api/appareils', ['identifiant' => 'x'], $this->entetes($provisoire))->assertForbidden();

        $code = $this->codeRecu();
        $faux = $code === '000000' ? '111111' : '000000';
        $this->postJson('/api/otp/send', [], $this->entetes($provisoire))->assertTooManyRequests();
        $this->postJson('/api/otp/verify', ['code' => $faux], $this->entetes($provisoire))->assertUnprocessable();

        $complet = $this->postJson('/api/otp/verify', ['code' => $code], $this->entetes($provisoire))->assertOk()->json('token');
        $this->getJson('/api/me', $this->entetes($complet))->assertOk()->assertJsonPath('email', 'etudiant1@example.com');
        $this->getJson('/api/me', $this->entetes($provisoire))->assertUnauthorized();
        $this->postJson('/api/otp/send', [], $this->entetes($complet))->assertConflict();
    }

    public function test_code_bloque_apres_cinq_erreurs_et_expire(): void
    {
        $token = $this->login('etudiant1')->json('token');
        $code = $this->codeRecu();
        $faux = $code === '000000' ? '111111' : '000000';
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/otp/verify', ['code' => $faux], $this->entetes($token))->assertUnprocessable();
        }
        $this->postJson('/api/otp/verify', ['code' => $code], $this->entetes($token))->assertUnprocessable();

        $this->travel(61)->seconds();
        $this->postJson('/api/otp/send', [], $this->entetes($token))->assertOk();
        $nouveau = $this->codeRecu();
        $this->travel(6)->minutes();
        $this->postJson('/api/otp/verify', ['code' => $nouveau], $this->entetes($token))->assertUnprocessable();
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
