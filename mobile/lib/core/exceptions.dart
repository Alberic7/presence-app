/// Erreur dont le message peut être affiché tel quel à l'utilisateur.
class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

/// Réponse d'erreur du serveur. [data] garde le corps complet, par exemple
/// `errors` pour l'import.
class ApiException extends AppException {
  final int statusCode;
  final Map<String, dynamic> data;

  const ApiException({
    required String message,
    required this.statusCode,
    this.data = const {},
  }) : super(message);
}

/// Texte à afficher pour n'importe quelle erreur.
String messageErreur(Object erreur) => erreur is AppException
    ? erreur.message
    : 'Une erreur inattendue est survenue. Réessaie.';
