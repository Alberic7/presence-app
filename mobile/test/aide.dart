import 'dart:convert';
import 'dart:ui';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:presence_app/core/session.dart';
import 'package:presence_app/main.dart';

const etudiant = {
  'id': 4,
  'name': 'Étudiant 1',
  'email': 'etudiant1@example.com',
  'role': 'etudiant',
};
const enseignant = {
  'id': 2,
  'name': 'Enseignant Un',
  'email': 'enseignant1@example.com',
  'role': 'enseignant',
};

/// Faux serveur : « MÉTHODE /route » vers (statut, corps). Garde les requêtes reçues.
class FauxServeur {
  final Map<String, (int, Object?)> reponses;
  final List<http.Request> requetes = [];

  FauxServeur(this.reponses);

  List<String> get routes => [
        for (final r in requetes)
          '${r.method} ${r.url.path.replaceFirst('/api', '')}',
      ];

  http.Client client() => MockClient((requete) async {
        requetes.add(requete);
        final (statut, corps) = reponses[routes.last] ?? (404, null);
        return http.Response.bytes(
          corps == null ? [] : utf8.encode(jsonEncode(corps)),
          statut,
          headers: {'content-type': 'application/json'}, // comme Laravel
        );
      });
}

/// Remet la session et le stockage à zéro avant chaque test.
void preparer([Map<String, String> stockage = const {}]) {
  FlutterSecureStorage.setMockInitialValues({...stockage});
  session.reinitialiser();
}

/// Lance l'application complète avec [serveur] à la place du vrai backend.
Future<void> avecApp(
  WidgetTester tester,
  FauxServeur serveur,
  Future<void> Function() scenario,
) =>
    http.runWithClient(() async {
      // Écran assez haut pour que les listes construisent tout leur contenu.
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(420, 1600);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const PresenceApp());
      await tester.pumpAndSettle();
      await scenario();
    }, serveur.client);
