import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:presence_app/core/exceptions.dart';
import 'package:presence_app/core/router.dart';
import 'package:presence_app/core/session.dart';
import 'package:presence_app/models/user.dart';
import 'package:presence_app/screens/etudiant/pointage_screen.dart';
import 'package:presence_app/services/pointage_service.dart';
import 'aide.dart';

const _cours = {'code': 'INF101', 'intitule': 'Développement mobile'};

// Réponses au format du vrai backend.
const _serveur = <String, (int, Object?)>{
  'GET /me': (200, etudiant),
  'GET /seances': (
    200,
    [
      {
        'id': 1,
        'debut': '2026-12-22T08:00:00.000000Z',
        'fin': '2026-12-22T10:00:00.000000Z',
        'ouverte_a': '2026-12-22T08:01:00.000000Z',
        'fermee_a': null,
        'cours': _cours,
      },
      {
        'id': 2,
        'debut': '2026-12-23T08:00:00.000000Z',
        'fin': '2026-12-23T10:00:00.000000Z',
        'ouverte_a': null,
        'fermee_a': null,
        'cours': _cours,
      },
    ]
  ),
  'GET /mes-presences': (
    200,
    [
      {
        'id': 9,
        'seance_id': 1,
        'cours': 'Développement mobile',
        'debut': '2026-12-21T08:00:00.000000Z',
        'pointee_a': '2026-12-21T08:05:00.000000Z',
      },
    ]
  ),
  'GET /dashboard/etudiant': (
    200,
    {
      'indicateurs': {
        'cours_suivis': 1,
        'seances_terminees': 4,
        'presences': 3,
        'absences': 1,
        'taux_presence': 75,
      },
      'par_cours': [
        {
          'attendues': 4,
          'presences': 3,
          'taux': 75,
          'id': 1,
          'code': 'INF101',
          'intitule': 'Développement mobile',
        },
      ],
    }
  ),
};

class _FauxPointage extends PointageService {
  final Object resultat;

  _FauxPointage(this.resultat);

  @override
  Future<DateTime> pointer({
    required int seanceId,
    required String qr,
    void Function(EtapePointage)? onEtape,
  }) async =>
      resultat is DateTime ? resultat as DateTime : throw resultat;
}

void main() {
  setUp(() => preparer({'auth_token': 'final'}));

  testWidgets('« Pointer » n\'est actif que pour une séance ouverte',
      (tester) async {
    await avecApp(tester, FauxServeur(_serveur), () async {
      expect(find.text('INF101 – Développement mobile'), findsNWidgets(2));
      final actifs = tester
          .widgetList<FilledButton>(find.widgetWithText(FilledButton, 'Pointer'))
          .map((b) => b.enabled);
      expect(actifs, [true, false]);
    });
  });

  testWidgets('historique : cours et date de la séance', (tester) async {
    await avecApp(tester, FauxServeur(_serveur), () async {
      await tester.tap(find.byIcon(Icons.history).last);
      await tester.pumpAndSettle();
      expect(find.text('Développement mobile'), findsOneWidget);
      expect(find.textContaining('Séance du 21/12/2026'), findsOneWidget);
    });
  });

  testWidgets('tableau de bord : absences calculées par cours',
      (tester) async {
    await avecApp(tester, FauxServeur(_serveur), () async {
      await tester.tap(find.byIcon(Icons.bar_chart).last);
      await tester.pumpAndSettle();
      expect(find.text('Présences : 3 • Absences : 1'), findsOneWidget);
      expect(find.text('INF101 – Développement mobile'), findsOneWidget);
    });
  });

  testWidgets('le QR scanné lance le pointage de la séance choisie',
      (tester) async {
    final serveur = FauxServeur({
      ..._serveur,
      'POST /appareils': (403, {'message': 'Appareil déjà lié.'}),
    });

    await avecApp(tester, serveur, () async {
      await tester.tap(find.widgetWithText(FilledButton, 'Pointer').first);
      await tester.pumpAndSettle();
      tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
        const BarcodeCapture(barcodes: [Barcode(rawValue: 'PRESENCE:1:abc')]),
      );
      await tester.pumpAndSettle();

      // Téléphone refusé : message affiché, et aucun pointage envoyé.
      expect(find.text('Appareil déjà lié.'), findsOneWidget);
      expect(serveur.routes, isNot(contains('POST /seances/1/pointer')));
    });
  });

  group('résultat du pointage', () {
    Future<void> afficher(WidgetTester tester, Object resultat) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PointageScreen(
            seanceId: 1,
            qr: 'PRESENCE:1:abc',
            service: _FauxPointage(resultat),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('réussi : heure du serveur', (tester) async {
      await afficher(tester, DateTime(2026, 12, 22, 8, 5));
      expect(find.text('Présence enregistrée à 08:05.'), findsOneWidget);
    });

    testWidgets('422 : scanner de nouveau', (tester) async {
      await afficher(
        tester,
        const ApiException(message: 'QR expiré.', statusCode: 422),
      );
      expect(find.text('QR expiré.'), findsOneWidget);
      expect(find.text('Scanner de nouveau'), findsOneWidget);
    });

    testWidgets('409 : seulement le retour à l\'accueil', (tester) async {
      await afficher(
        tester,
        const ApiException(message: 'Déjà enregistrée.', statusCode: 409),
      );
      expect(find.text('Scanner de nouveau'), findsNothing);
      expect(find.text('Retour à l’accueil'), findsOneWidget);
    });
  });

  test('chaque rôle reste dans son espace', () {
    User user(String role) => User(id: 1, name: '', email: '', role: role);
    final s = Session()..ouvrir(user('enseignant'));

    expect(redirection(s, '/etudiant/accueil'), '/enseignant/accueil');
    expect(redirection(s, '/login'), '/enseignant/accueil');
    expect(redirection(s, '/enseignant/seances/1/qr'), isNull);

    s.ouvrir(user('admin'));
    expect(redirection(s, '/enseignant/accueil'), '/admin/accueil');

    s.attendreCode();
    expect(redirection(s, '/etudiant/accueil'), '/otp');
  });
}
