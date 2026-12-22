import 'package:flutter/foundation.dart';
import '../models/user.dart';

enum EtatSession { inconnue, deconnectee, codeAttendu, connectee }

/// État de la connexion. Le routeur l'écoute et choisit la page à ouvrir.
class Session extends ChangeNotifier {
  EtatSession _etat = EtatSession.inconnue;
  User? _utilisateur;

  EtatSession get etat => _etat;
  User? get utilisateur => _utilisateur;

  /// Étudiant dont le mot de passe est bon, mais pas encore le code e-mail.
  void attendreCode() => _changer(EtatSession.codeAttendu, null);

  void ouvrir(User utilisateur) =>
      _changer(EtatSession.connectee, utilisateur);

  void fermer() => _changer(EtatSession.deconnectee, null);

  @visibleForTesting
  void reinitialiser() => _changer(EtatSession.inconnue, null);

  void _changer(EtatSession etat, User? utilisateur) {
    _etat = etat;
    _utilisateur = utilisateur;
    notifyListeners();
  }
}

final Session session = Session();
