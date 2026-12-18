<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Imports\EmploiTempsImport;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Maatwebsite\Excel\Facades\Excel;
use PhpOffice\PhpSpreadsheet\Reader\Exception as LectureException;

class ImportEmploiTempsController extends Controller
{
    public function store(Request $request)
    {
        $request->validate(['fichier' => 'required|file|extensions:csv,xlsx|mimes:csv,txt,xlsx|max:2048']);

        $import = new EmploiTempsImport;

        try {
            Excel::import($import, $request->file('fichier'));
        } catch (LectureException) {
            throw ValidationException::withMessages(['fichier' => 'Fichier illisible.']);
        }

        return ['message' => 'Emploi du temps importé.', 'lignes' => $import->lignes];
    }
}
