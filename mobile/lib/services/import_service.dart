import 'package:file_picker/file_picker.dart';
import '../core/api_client.dart';
import '../core/constants.dart';

class ImportService {
  static const tailleMax = 2 * 1024 * 1024; // limite du serveur

  final ApiClient _apiClient;

  ImportService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  /// Fait choisir un fichier CSV ou Excel. Retourne null si l'utilisateur annule.
  Future<PlatformFile?> choisir() => FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xlsx'],
      );

  /// Envoie l'emploi du temps et retourne le nombre de lignes importées. En cas
  /// d'erreur, rien n'est enregistré et [erreurs] donne les lignes à corriger.
  Future<int> envoyer(PlatformFile fichier) async {
    if (!['csv', 'xlsx'].contains(fichier.extension?.toLowerCase())) {
      throw const AppException('Choisis un fichier CSV ou XLSX.');
    }
    final contenu = await fichier.readAsBytes();
    if (contenu.length > tailleMax) {
      throw const AppException('Le fichier dépasse 2 Mo.');
    }

    final response = await _apiClient.postFichier(
      AppConstants.importEndpoint,
      nom: fichier.name,
      contenu: contenu,
    );
    return response['lignes'] as int;
  }

  /// « Ligne 3 : Salle inconnue : B9. », une entrée par problème.
  static List<String> erreurs(Object erreur) {
    final details = erreur is ApiException ? erreur.data['errors'] : null;
    if (details is! Map) return [messageErreur(erreur)];

    return [
      for (final MapEntry(:key, :value) in details.entries)
        for (final message in value as List)
          key == 'fichier'
              ? '$message'
              : 'L${'$key'.substring(1)} : $message',
    ];
  }
}
