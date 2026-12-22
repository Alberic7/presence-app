import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/presence.dart';
import '../models/seance.dart';

/// Données affichées dans l'espace étudiant.
class EtudiantService {
  final ApiClient _apiClient;

  EtudiantService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Séances en cours ou à venir des cours de l'étudiant.
  Future<List<Seance>> getSeances() async =>
      _liste(await _apiClient.get(AppConstants.seancesEndpoint))
          .map(Seance.fromJson)
          .toList();

  /// Les 100 derniers pointages acceptés, du plus récent au plus ancien.
  Future<List<Presence>> getPresences() async =>
      _liste(await _apiClient.get(AppConstants.mesPresencesEndpoint))
          .map(Presence.fromJson)
          .toList();

  /// `indicateurs` et `par_cours`. Les taux sont null sans séance terminée.
  Future<Map<String, dynamic>> getDashboard() =>
      _apiClient.get(AppConstants.dashboardEtudiantEndpoint);

  // ApiClient range une réponse en liste sous la clé "data".
  List<Map<String, dynamic>> _liste(Map<String, dynamic> response) =>
      (response['data'] as List).cast<Map<String, dynamic>>();
}
