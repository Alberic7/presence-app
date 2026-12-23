import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/cours.dart';
import '../models/presences_seance.dart';
import '../models/qr_reponse.dart';
import '../models/seance.dart';

/// Séances vues par l'enseignant : création, ouverture, QR, présences.
class SeanceService {
  final ApiClient _apiClient;

  SeanceService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  /// Séances en cours ou à venir.
  Future<List<Seance>> getSeances() => _lire(AppConstants.seancesEndpoint);

  /// Les 50 dernières séances terminées, de la plus récente à la plus ancienne.
  Future<List<Seance>> getTerminees() =>
      _lire('${AppConstants.seancesEndpoint}?terminees=1');

  /// Cours de l'enseignant connecté, avec leurs créneaux.
  Future<List<Cours>> getCours() async =>
      (await _apiClient.getListe(AppConstants.coursEndpoint))
          .map(Cours.fromJson)
          .toList();

  Future<void> creer({
    required int coursId,
    required DateTime debut,
    required DateTime fin,
  }) =>
      _apiClient.post(AppConstants.seancesEndpoint, body: {
        'cours_id': coursId,
        'debut': debut.toUtc().toIso8601String(),
        'fin': fin.toUtc().toIso8601String(),
      });

  Future<void> ouvrir(int id) => _apiClient.post('${_route(id)}/ouvrir');

  Future<void> fermer(int id) => _apiClient.post('${_route(id)}/fermer');

  Future<QrReponse> getQr(int id) async =>
      QrReponse.fromJson(await _apiClient.get('${_route(id)}/qr'));

  Future<PresencesSeance> getPresences(int id) async =>
      PresencesSeance.fromJson(await _apiClient.get('${_route(id)}/presences'));

  String _route(int id) => '${AppConstants.seancesEndpoint}/$id';

  Future<List<Seance>> _lire(String route) async =>
      (await _apiClient.getListe(route)).map(Seance.fromJson).toList();
}
