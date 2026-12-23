import 'dart:convert';
import 'package:cross_file/cross_file.dart';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'aide.dart';

const _admin = {
  'id': 1,
  'name': 'Admin Démo',
  'email': 'admin@example.com',
  'role': 'admin',
};

// Réponses au format du vrai backend.
const _serveur = <String, (int, Object?)>{
  'GET /me': (200, _admin),
  'GET /cours': (
    200,
    [
      {
        'id': 1,
        'code': 'INF101',
        'intitule': 'Développement mobile',
        'filiere_id': 1,
        'enseignant_id': 2,
        'filiere': {'id': 1, 'nom': 'Génie logiciel'},
        'enseignant': {'id': 2, 'name': 'Enseignant Un'},
        'creneaux': [
          {
            'jour': 1,
            'heure_debut': '08:00:00',
            'heure_fin': '10:00:00',
            'salle': {'nom': 'Salle A1'},
          },
        ],
      },
      {
        'id': 2,
        'code': 'RES201',
        'intitule': 'Sécurité des réseaux',
        'filiere_id': 1,
        'enseignant_id': 2,
        'creneaux': [],
      },
    ]
  ),
  'GET /filieres': (
    200,
    [
      {'id': 1, 'nom': 'Génie logiciel'},
    ]
  ),
  'GET /enseignants': (
    200,
    [
      {'id': 2, 'name': 'Enseignant Un', 'email': 'enseignant1@example.com'},
    ]
  ),
  'GET /etudiants': (
    200,
    [
      {
        'id': 4,
        'name': 'Étudiant 1',
        'email': 'etudiant1@example.com',
        'cours_suivis': [
          {'id': 1, 'code': 'INF101', 'intitule': 'Développement mobile'},
        ],
      },
    ]
  ),
  'GET /dashboard/admin': (
    200,
    {
      'indicateurs': {
        'etudiants': 10,
        'enseignants': 2,
        'cours': 3,
        'taux_presence': 62.5,
        'pointages_refuses': 4,
      },
      'par_filiere': [
        {'id': 1, 'nom': 'Génie logiciel', 'taux': 62.5},
      ],
      'presences_par_jour': [
        {'date': '2026-12-22', 'presences': 5},
        {'date': '2026-12-23', 'presences': 0},
      ],
    }
  ),
};

final class _Fichier extends PlatformFile {
  @override
  final String name;

  _Fichier(this.name);

  final _contenu = utf8.encode('code_cours;intitulé');

  @override
  Uri get uri => Uri.parse('content://edt'); // comme Android : aucun chemin

  @override
  XFile get xFile => XFile.fromData(_contenu, name: name);

  @override
  int? lengthSync() => _contenu.length;

  @override
  Future<int?> length() async => _contenu.length;

  @override
  Future<Uint8List> readAsBytes() async => _contenu;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(_contenu);
}

class _FauxFichiers extends FilePickerPlatform {
  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async =>
      _Fichier('edt.csv');
}

void main() {
  setUp(() => preparer({'auth_token': 'final'}));

  Future<void> ouvrir(WidgetTester tester, String page) async {
    await tester.tap(find.text(page));
    await tester.pumpAndSettle();
  }

  testWidgets('tableau de bord', (tester) async {
    await avecApp(tester, FauxServeur(_serveur), () async {
      await ouvrir(tester, 'Tableau de bord');
      expect(find.text('62.5 %'), findsNWidgets(2)); // carte et filière
      expect(find.text('22/12'), findsOneWidget);
    });
  });

  testWidgets('cours : créneaux affichés, code déjà pris expliqué',
      (tester) async {
    final serveur = FauxServeur({
      ..._serveur,
      'PUT /cours/1': (
        422,
        {
          'message': 'The code has already been taken.',
          'errors': {
            'code': ['The code has already been taken.'],
          },
        }
      ),
    });

    await avecApp(tester, serveur, () async {
      await ouvrir(tester, 'Cours');
      expect(find.textContaining('lun. 08:00 - 10:00, Salle A1'),
          findsOneWidget);

      await tester.tap(find.text('INF101 – Développement mobile'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'RES201');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      expect(jsonDecode(serveur.requetes.last.body), {
        'code': 'RES201',
        'intitule': 'Développement mobile',
        'filiere_id': 1,
        'enseignant_id': 2,
      });
      expect(find.text('Ce code est déjà utilisé par un autre cours.'),
          findsOneWidget);
    });
  });

  testWidgets('suppression refusée : la raison du serveur est affichée',
      (tester) async {
    final serveur = FauxServeur({
      ..._serveur,
      'DELETE /cours/1': (409, {'message': 'Ce cours a déjà des séances.'}),
    });

    await avecApp(tester, serveur, () async {
      await ouvrir(tester, 'Cours');
      await tester.tap(find.byTooltip('Supprimer').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmer'));
      await tester.pumpAndSettle();
      expect(find.text('Ce cours a déjà des séances.'), findsOneWidget);
    });
  });

  testWidgets('modifier un étudiant garde ses inscriptions', (tester) async {
    final serveur =
        FauxServeur({..._serveur, 'PUT /etudiants/4': (200, <String, Object?>{})});

    await avecApp(tester, serveur, () async {
      await ouvrir(tester, 'Étudiants');
      await tester.tap(find.text('Étudiant 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('RES201 – Sécurité des réseaux'));
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      final envoi =
          serveur.requetes.firstWhere((r) => r.method == 'PUT');
      expect(jsonDecode(envoi.body), {
        'name': 'Étudiant 1',
        'email': 'etudiant1@example.com',
        'cours_ids': [1, 2], // sans mot de passe
      });
    });
  });

  testWidgets('détacher le téléphone d\'un étudiant', (tester) async {
    final serveur =
        FauxServeur({..._serveur, 'DELETE /users/4/appareil': (204, null)});

    await avecApp(tester, serveur, () async {
      await ouvrir(tester, 'Étudiants');
      await tester.tap(find.byTooltip('Détacher le téléphone'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmer'));
      await tester.pumpAndSettle();
      expect(find.text('Téléphone détaché.'), findsOneWidget);
    });
  });

  testWidgets('import : lignes à corriger, puis réussite', (tester) async {
    FilePickerPlatform.instance = _FauxFichiers();
    final serveur = FauxServeur({
      ..._serveur,
      'POST /import/emploi-temps': (
        422,
        {
          'message': '…',
          'errors': {
            'ligne 3': ['Salle inconnue : B9.'],
          },
        }
      ),
    });

    await avecApp(tester, serveur, () async {
      await ouvrir(tester, 'Import de l\'emploi du temps');
      await tester.tap(find.text('Choisir un fichier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Importer'));
      await tester.pumpAndSettle();
      expect(find.text('Ligne 3 : Salle inconnue : B9.'), findsOneWidget);
      expect(serveur.requetes.last.body, contains('filename="edt.csv"'));

      serveur.reponses['POST /import/emploi-temps'] =
          (200, {'message': '…', 'lignes': 12});
      await tester.tap(find.text('Importer'));
      await tester.pumpAndSettle();
      expect(find.text('Emploi du temps importé : 12 lignes.'), findsOneWidget);
    });
  });
}
