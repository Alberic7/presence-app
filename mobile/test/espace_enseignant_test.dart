import 'dart:typed_data';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presence_app/models/cours.dart';
import 'package:presence_app/models/creneau.dart';
import 'package:presence_app/screens/enseignant/nouvelle_seance.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'aide.dart';

Map<String, Object?> _seance(int id, {String? ouverteA, String? fermeeA}) => {
      'id': id,
      'debut': '2026-12-22T08:00:00.000000Z',
      'fin': '2026-12-22T10:00:00.000000Z',
      'ouverte_a': ouverteA,
      'fermee_a': fermeeA,
      'cours': {'code': 'INF101', 'intitule': 'Développement mobile'},
    };

const _heure = '2026-12-22T08:01:00.000000Z';

// Réponses au format du vrai backend.
final _serveur = <String, (int, Object?)>{
  'GET /me': (200, enseignant),
  'GET /seances': (200, [_seance(1), _seance(2, ouverteA: _heure)]),
  'GET /cours': (
    200,
    [
      {
        'id': 1,
        'code': 'INF101',
        'intitule': 'Développement mobile',
        'filiere_id': 1,
        'enseignant_id': 2,
        'creneaux': [
          {
            'jour': 1,
            'heure_debut': '08:00:00',
            'heure_fin': '10:00:00',
            'salle': {'nom': 'Salle A1'},
          },
        ],
      },
    ]
  ),
  'POST /seances/1/ouvrir': (200, _seance(1, ouverteA: _heure)),
  'GET /seances/1/qr': (
    200,
    {'contenu': 'PRESENCE:1:abc', 'expire_dans': 115}
  ),
  'GET /seances/1/presences': (
    200,
    {
      'seance': {
        'id': 1,
        'cours': 'Développement mobile',
        'debut': '2026-12-22T08:00:00.000000Z',
        'fin': '2026-12-22T10:00:00.000000Z',
      },
      'total': 2,
      'presents': 1,
      'etudiants': [
        {'id': 4, 'nom': 'Étudiant 1', 'present': true, 'pointee_a': _heure},
        {'id': 5, 'nom': 'Étudiant 2', 'present': false, 'pointee_a': null},
      ],
    }
  ),
  'GET /dashboard/enseignant': (
    200,
    {
      'indicateurs': {
        'cours': 1,
        'etudiants': 2,
        'seances_terminees': 0,
        'taux_presence': null,
      },
      'par_cours': [],
      'dernieres_seances': [
        {'id': 3, 'code': 'INF101', 'debut': _heure, 'taux': 50},
      ],
    }
  ),
};

class _FauxFichiers extends FilePickerPlatform {
  String? nom;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    String mimeType = 'application/octet-stream',
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    nom = fileName;
    return Uri.file('/$fileName');
  }
}

void main() {
  setUp(() => preparer({'auth_token': 'final'}));

  /// Ferme la page du QR ou des présences, donc aussi ses minuteurs.
  Future<void> retour(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
  }

  testWidgets('ouvrir une séance affiche son QR, redemandé à l\'expiration',
      (tester) async {
    final serveur = FauxServeur({
      ..._serveur,
      'GET /seances/1/qr': (200, {'contenu': 'PRESENCE:1:abc', 'expire_dans': 0}),
    });

    await avecApp(tester, serveur, () async {
      await tester.tap(find.widgetWithText(FilledButton, 'Ouvrir'));
      await tester.pumpAndSettle();
      expect(serveur.routes, contains('POST /seances/1/ouvrir'));
      expect(find.byType(QrImageView), findsOneWidget);

      int demandes() =>
          serveur.routes.where((r) => r == 'GET /seances/1/qr').length;
      final avant = demandes();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(demandes(), avant + 1);

      await retour(tester);
      expect(find.text('Mon espace enseignant'), findsOneWidget);
    });
  });

  testWidgets('QR refusé : la page s\'arrête et montre le message',
      (tester) async {
    final serveur = FauxServeur({
      ..._serveur,
      'GET /seances/1/qr': (409, {'message': "La séance n'est pas ouverte."}),
    });

    await avecApp(tester, serveur, () async {
      await tester.tap(find.widgetWithText(FilledButton, 'Ouvrir'));
      await tester.pumpAndSettle();
      expect(find.text("La séance n'est pas ouverte."), findsOneWidget);
      expect(find.byType(QrImageView), findsNothing);

      final avant = serveur.routes.length;
      await tester.pump(const Duration(seconds: 10));
      expect(serveur.routes.length, avant);
      await retour(tester);
    });
  });

  testWidgets('fermer une séance demande une confirmation', (tester) async {
    final serveur = FauxServeur({
      ..._serveur,
      'POST /seances/2/fermer': (200, _seance(2, ouverteA: _heure, fermeeA: _heure)),
    });

    await avecApp(tester, serveur, () async {
      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();
      expect(serveur.routes, isNot(contains('POST /seances/2/fermer')));
      await tester.tap(find.text('Confirmer'));
      await tester.pumpAndSettle();
      expect(serveur.routes, contains('POST /seances/2/fermer'));
    });
  });

  testWidgets('nouvelle séance : un refus garde le formulaire ouvert',
      (tester) async {
    final serveur = FauxServeur({
      ..._serveur,
      'POST /seances': (
        409,
        {'message': 'Ce cours a déjà une séance à cette heure.'}
      ),
    });

    await avecApp(tester, serveur, () async {
      await tester.tap(find.text('Nouvelle séance'));
      await tester.pumpAndSettle();
      expect(find.text('08:00'), findsOneWidget); // proposé par le créneau
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.text('Ce cours a déjà une séance à cette heure.'),
          findsOneWidget);

      serveur.reponses['POST /seances'] = (201, _seance(3));
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  testWidgets('présences : présents, absents et actualisation automatique',
      (tester) async {
    final serveur = FauxServeur({
      ..._serveur,
      'GET /seances': (200, [_seance(1, ouverteA: _heure)]),
    });

    await avecApp(tester, serveur, () async {
      await tester.tap(find.text('Présences'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Pas de pointage'), findsOneWidget);

      final avant = serveur.routes.length;
      await tester.pump(const Duration(seconds: 10));
      expect(serveur.routes.length, avant + 1);
      await retour(tester);
    });
  });

  testWidgets('export : le fichier porte le code du cours et la date',
      (tester) async {
    final fichiers = _FauxFichiers();
    FilePickerPlatform.instance = fichiers;
    final serveur = FauxServeur({
      ..._serveur,
      'GET /export/seances/1': (200, 'contenu'),
    });

    await avecApp(tester, serveur, () async {
      await tester.tap(find.text('Séances terminées'));
      await tester.pumpAndSettle();
      expect(serveur.requetes.last.url.query, 'terminees=1');
      await tester.tap(find.text('PDF').first);
      await tester.pumpAndSettle();
      expect(serveur.requetes.last.url.query, 'format=pdf');
      expect(fichiers.nom, 'presences-INF101-2026-12-22.pdf');
      expect(find.text('Fichier enregistré.'), findsOneWidget);
    });
  });

  testWidgets('tableau de bord : – sans séance terminée', (tester) async {
    await avecApp(tester, FauxServeur(_serveur), () async {
      await tester.tap(find.text('Tableau de bord'));
      await tester.pumpAndSettle();
      expect(find.text('–'), findsOneWidget);
      expect(find.text('Aucune donnée'), findsOneWidget);
      expect(find.text('22/12'), findsOneWidget);
    });
  });

  group('horaires proposés', () {
    const lundi = Creneau(jour: 1, debut: '08:00', fin: '10:00');
    const vendredi = Creneau(jour: 5, debut: '14:00', fin: '16:00');
    Cours cours(List<Creneau> creneaux) =>
        Cours(id: 1, code: 'A', intitule: 'B', creneaux: creneaux);

    test('prochain créneau de la semaine', () {
      final (:debut, :fin) = horairesProposes(
          cours([lundi, vendredi]), DateTime(2026, 12, 23, 9)); // mercredi
      expect(debut, DateTime(2026, 12, 25, 14));
      expect(fin, DateTime(2026, 12, 25, 16));
    });

    test('le créneau du jour compte jusqu\'à sa fin', () {
      expect(horairesProposes(cours([lundi]), DateTime(2026, 12, 21, 9)).debut,
          DateTime(2026, 12, 21, 8));
      expect(horairesProposes(cours([lundi]), DateTime(2026, 12, 21, 10)).debut,
          DateTime(2026, 12, 28, 8));
    });

    test('deux heures dès maintenant sans emploi du temps', () {
      final (:debut, :fin) =
          horairesProposes(cours([]), DateTime(2026, 12, 23, 9, 30, 12));
      expect(debut, DateTime(2026, 12, 23, 9, 30));
      expect(fin, DateTime(2026, 12, 23, 11, 30));
    });
  });
}
