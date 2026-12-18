<?php

namespace App\Http\Controllers\Api;

use App\Exports\PresencesExport;
use App\Http\Controllers\Controller;
use App\Models\Seance;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\Request;
use Maatwebsite\Excel\Excel as Format;
use Maatwebsite\Excel\Facades\Excel;

class ExportPresenceController extends Controller
{
    public function show(Request $request, Seance $seance)
    {
        $user = $request->user();
        abort_unless($user->role === 'admin' || $seance->cours->enseignant_id === $user->id, 403);

        $format = $request->validate(['format' => 'required|in:pdf,csv'])['format'];
        $export = new PresencesExport($seance);
        $nom = "presences-seance-{$seance->id}.$format";

        if ($format === 'csv') {
            return Excel::download($export, $nom, Format::CSV, ['Content-Type' => 'text/csv; charset=UTF-8']);
        }

        $seance->load('cours.filiere', 'cours.enseignant');

        return Pdf::loadView('exports.presences_pdf', [
            'seance' => $seance,
            'lignes' => $export->lignes(),
            'fuseau' => config('app.fuseau_affichage'),
        ])->download($nom);
    }
}
