<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="utf-8">
    <title>Liste de présences</title>
    <style>
        @page { margin: 2cm 1.8cm; }
        body { font-family: "DejaVu Sans", sans-serif; font-size: 10pt; color: #1f2933; }
        h1 { font-size: 16pt; margin: 0 0 12pt; }
        .infos { margin-bottom: 14pt; line-height: 1.6; }
        table { width: 100%; border-collapse: collapse; }
        thead { display: table-header-group; }
        tr { page-break-inside: avoid; }
        th, td { border: 0.5pt solid #b8c2cc; padding: 5pt 6pt; text-align: left; }
        th { background: #e8edf2; }
        .absent { color: #a61b1b; }
    </style>
</head>
<body>
    <h1>Liste de présences</h1>
    <div class="infos">
        <strong>Cours :</strong> {{ $seance->cours->code }} – {{ $seance->cours->intitule }}<br>
        <strong>Filière :</strong> {{ $seance->cours->filiere->nom }}<br>
        <strong>Enseignant :</strong> {{ $seance->cours->enseignant->name }}<br>
        <strong>Séance :</strong> {{ $seance->debut->timezone($fuseau)->format('d/m/Y, H:i') }}
        à {{ $seance->fin->timezone($fuseau)->format('H:i') }}<br>
        <strong>Présents :</strong> {{ $lignes->where('statut', 'Présent')->count() }} sur {{ $lignes->count() }}
    </div>
    <table>
        <thead>
            <tr><th>N°</th><th>Nom</th><th>E-mail</th><th>Statut</th><th>Heure</th></tr>
        </thead>
        <tbody>
            @forelse ($lignes as $ligne)
                <tr>
                    <td>{{ $loop->iteration }}</td>
                    <td>{{ $ligne['nom'] }}</td>
                    <td>{{ $ligne['email'] }}</td>
                    <td class="{{ $ligne['statut'] === 'Absent' ? 'absent' : '' }}">{{ $ligne['statut'] }}</td>
                    <td>{{ $ligne['heure'] ?: '–' }}</td>
                </tr>
            @empty
                <tr><td colspan="5">Aucun étudiant inscrit.</td></tr>
            @endforelse
        </tbody>
    </table>
</body>
</html>
