<?php

namespace Tests\Feature;

use App\Models\Cours;
use App\Models\Creneau;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Laravel\Sanctum\Sanctum;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use Tests\TestCase;

class ImportEmploiTempsTest extends TestCase
{
    use RefreshDatabase;

    private const TITRES = ['code_cours', 'intitulé', 'filière', 'enseignant_email', 'jour', 'heure_début', 'heure_fin', 'salle'];

    private const LIGNE = ['MAT301', 'Algèbre linéaire', 'Mathématiques', 'enseignant1@example.com', 'Mardi', '8h30', '10:00', 'Salle A1'];

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DemoSeeder::class);
        Sanctum::actingAs(User::where('role', 'admin')->firstOrFail(), ['*']);
    }

    private function csv(array $lignes, string $separateur = ';', ?string $encodage = null): UploadedFile
    {
        $texte = implode("\n", array_map(fn ($l) => implode($separateur, $l), $lignes));

        return UploadedFile::fake()->createWithContent('edt.csv', $encodage ? mb_convert_encoding($texte, $encodage, 'UTF-8') : $texte);
    }

    private function importer(UploadedFile $fichier)
    {
        return $this->postJson('/api/import/emploi-temps', ['fichier' => $fichier]);
    }

    public function test_import_csv_relancable(): void
    {
        foreach ([[';', null], [',', null], [';', 'Windows-1252']] as [$separateur, $encodage]) {
            $this->importer($this->csv([self::TITRES, self::LIGNE], $separateur, $encodage))
                ->assertOk()->assertJsonPath('lignes', 1);
        }

        $cours = Cours::where('code', 'MAT301')->with('creneaux.salle', 'filiere')->firstOrFail();
        $this->assertSame('Algèbre linéaire', $cours->intitule);
        $this->assertSame('Mathématiques', $cours->filiere->nom);
        $this->assertCount(1, $cours->creneaux);
        $this->assertSame([2, '08:30:00', '10:00:00', 'Salle A1'], [
            $cours->creneaux[0]->jour, $cours->creneaux[0]->heure_debut, $cours->creneaux[0]->heure_fin, $cours->creneaux[0]->salle->nom,
        ]);
    }

    public function test_reimport_des_donnees_de_demo_sans_doublon(): void
    {
        $avant = Creneau::count();
        $this->importer($this->csv([self::TITRES, ['INF101', 'Développement mobile', 'Génie logiciel', 'enseignant1@example.com', 'lundi', '08:00', '10:00', 'Salle A1']]))->assertOk();
        $this->assertSame($avant, Creneau::count());
    }

    public function test_import_excel_avec_heures_natives(): void
    {
        $classeur = new Spreadsheet;
        $ligne = self::LIGNE;
        [$ligne[5], $ligne[6]] = [8.5 / 24, 10 / 24];
        $classeur->getActiveSheet()->fromArray([self::TITRES, $ligne]);
        $classeur->getActiveSheet()->getStyle('F2:G2')->getNumberFormat()->setFormatCode('hh:mm');
        $chemin = tempnam(sys_get_temp_dir(), 'edt');
        (new Xlsx($classeur))->save($chemin);

        $this->importer(new UploadedFile($chemin, 'edt.xlsx', null, null, true))->assertOk();
        $this->assertDatabaseHas('creneaux', ['jour' => 2, 'heure_debut' => '08:30:00', 'heure_fin' => '10:00:00']);
    }

    public function test_erreurs_par_ligne_et_rien_enregistre(): void
    {
        $salle = array_replace(self::LIGNE, [7 => 'Inconnue']);
        $prof = array_replace(self::LIGNE, [3 => 'etudiant1@example.com']);
        $heures = array_replace(self::LIGNE, [5 => '11:00']);
        $jour = array_replace(self::LIGNE, [4 => 'lundredi']);

        $this->importer($this->csv([self::TITRES, self::LIGNE, $salle, $prof, $heures, $jour]))
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['ligne 3', 'ligne 4', 'ligne 5', 'ligne 6'])
            ->assertJsonMissingValidationErrors('ligne 2');
        $this->assertDatabaseMissing('cours', ['code' => 'MAT301']);
        $this->assertDatabaseMissing('filieres', ['nom' => 'Mathématiques']);
    }

    public function test_fichiers_refuses(): void
    {
        $this->importer($this->csv([['a', 'b'], ['1', '2']]))->assertUnprocessable()->assertJsonValidationErrors('fichier');
        $this->importer($this->csv([self::TITRES]))->assertUnprocessable();
        $this->importer(UploadedFile::fake()->createWithContent('edt.php', '<?php'))->assertUnprocessable();

        Sanctum::actingAs(User::where('role', 'enseignant')->firstOrFail(), ['*']);
        $this->importer($this->csv([self::TITRES, self::LIGNE]))->assertForbidden();
    }
}
