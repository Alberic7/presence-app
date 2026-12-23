import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:presence_app/core/secure_storage.dart';
import 'aide.dart';

const _espaceEtudiant = <String, (int, Object?)>{
  'GET /seances': (200, []),
  'GET /dashboard/etudiant': (
    200,
    {
      'indicateurs': {
        'cours_suivis': 2,
        'seances_terminees': 0,
        'presences': 0,
        'absences': 0,
        'taux_presence': null,
      },
      'par_cours': [],
    }
  ),
};

Future<void> _seConnecter(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'a@example.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'secret');
  await tester.ensureVisible(find.text('Se connecter'));
  await tester.tap(find.text('Se connecter'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(preparer);

  testWidgets('étudiant : code e-mail, téléphone enregistré, puis accueil',
      (tester) async {
    final serveur = FauxServeur({
      'POST /login': (
        200,
        {'token': 'provisoire', 'otp_requis': true, 'user': etudiant}
      ),
      'POST /otp/verify': (200, {'token': 'final', 'user': etudiant}),
      'POST /appareils': (201, {'id': 1}),
      ..._espaceEtudiant,
    });

    await avecApp(tester, serveur, () async {
      await _seConnecter(tester);
      expect(find.text('Vérifier le code'), findsOneWidget);
      // /login a déjà envoyé le code : /otp/send répondrait 429.
      expect(serveur.routes, ['POST /login']);

      await tester.enterText(find.byType(TextFormField), '123456');
      await tester.tap(find.text('Vérifier le code'));
      await tester.pumpAndSettle();

      expect(find.text('Mon espace étudiant'), findsOneWidget);
      expect(find.text('Étudiant 1'), findsOneWidget);
      expect(find.text('–'), findsOneWidget); // taux null
      expect(serveur.requetes[1].headers['Authorization'], 'Bearer provisoire');
      expect(serveur.routes, contains('POST /appareils'));
      expect(await SecureStorage().getToken(), 'final');
      expect(await SecureStorage().getPendingToken(), isNull);
    });
  });

  testWidgets('enseignant : accueil sans code', (tester) async {
    final serveur = FauxServeur({
      'POST /login': (
        200,
        {'token': 'complet', 'otp_requis': false, 'user': enseignant}
      ),
    });

    await avecApp(tester, serveur, () async {
      await _seConnecter(tester);
      expect(find.text('Mon espace enseignant'), findsOneWidget);
      expect(serveur.routes.first, 'POST /login');
      expect(await SecureStorage().getToken(), 'complet');
    });
  });

  testWidgets('mauvais mot de passe : message du serveur', (tester) async {
    final serveur = FauxServeur({
      'POST /login': (401, {'message': 'Identifiants incorrects.'}),
    });

    await avecApp(tester, serveur, () async {
      await _seConnecter(tester);
      expect(find.text('Identifiants incorrects.'), findsOneWidget);
      expect(find.text('Se connecter'), findsOneWidget);
    });
  });

  testWidgets('au démarrage, un jeton valide rouvre l\'espace du rôle',
      (tester) async {
    preparer({'auth_token': 'final'});
    final serveur =
        FauxServeur({'GET /me': (200, etudiant), ..._espaceEtudiant});

    await avecApp(tester, serveur, () async {
      expect(find.text('Mon espace étudiant'), findsOneWidget);
    });
  });

  testWidgets('au démarrage, un jeton refusé ramène à la connexion',
      (tester) async {
    preparer({'auth_token': 'périmé', 'device_identifier': 'tel'});
    final serveur =
        FauxServeur({'GET /me': (401, {'message': 'Unauthenticated.'})});

    await avecApp(tester, serveur, () async {
      expect(find.text('Se connecter'), findsOneWidget);
      expect(await SecureStorage().getToken(), isNull);
    });
  });

  testWidgets('la déconnexion garde l\'identifiant du téléphone',
      (tester) async {
    preparer({'auth_token': 'final', 'device_identifier': 'tel'});
    final serveur = FauxServeur({
      'GET /me': (200, etudiant),
      'POST /logout': (204, null),
      ..._espaceEtudiant,
    });

    await avecApp(tester, serveur, () async {
      await tester.tap(find.byTooltip('Se déconnecter'));
      await tester.pumpAndSettle();
      expect(find.text('Se connecter'), findsOneWidget);
      expect(serveur.routes, contains('POST /logout'));
      expect(await SecureStorage().getToken(), isNull);
      expect(await SecureStorage().getDeviceIdentifier(), 'tel');
    });
  });
}
