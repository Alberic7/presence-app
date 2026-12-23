import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/cours.dart';
import '../models/etudiant.dart';
import '../models/salle.dart';

/// Entrée des listes de choix (filières, enseignants).
typedef Choix = ({int id, String nom});

/// Gestion des cours, des étudiants et des salles par l'administrateur.
/// Un [id] null ajoute l'élément, sinon il est modifié.
class GestionService {
  final ApiClient _apiClient;

  GestionService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<List<Cours>> getCours() async =>
      (await _apiClient.getListe(AppConstants.coursEndpoint))
          .map(Cours.fromJson)
          .toList();

  Future<List<Choix>> getFilieres() async => [
        for (final f in await _apiClient.getListe(AppConstants.filieresEndpoint))
          (id: f['id'] as int, nom: f['nom'] as String),
      ];

  Future<List<Choix>> getEnseignants() async => [
        for (final e
            in await _apiClient.getListe(AppConstants.enseignantsEndpoint))
          (id: e['id'] as int, nom: e['name'] as String),
      ];

  Future<void> enregistrerCours(int? id, Map<String, dynamic> champs) =>
      _enregistrer(AppConstants.coursEndpoint, id, champs);

  Future<void> supprimerCours(int id) =>
      _apiClient.delete('${AppConstants.coursEndpoint}/$id');

  Future<List<Etudiant>> getEtudiants() async =>
      (await _apiClient.getListe(AppConstants.etudiantsEndpoint))
          .map(Etudiant.fromJson)
          .toList();

  Future<void> enregistrerEtudiant(int? id, Map<String, dynamic> champs) =>
      _enregistrer(AppConstants.etudiantsEndpoint, id, champs);

  Future<void> supprimerEtudiant(int id) =>
      _apiClient.delete('${AppConstants.etudiantsEndpoint}/$id');

  /// Le prochain téléphone de l'étudiant sera enregistré à la place.
  Future<void> detacherTelephone(int etudiantId) =>
      _apiClient.delete('/users/$etudiantId/appareil');

  Future<List<Salle>> getSalles() async =>
      (await _apiClient.getListe(AppConstants.sallesEndpoint))
          .map(Salle.fromJson)
          .toList();

  Future<void> enregistrerSalle(int? id, Map<String, dynamic> champs) =>
      _enregistrer(AppConstants.sallesEndpoint, id, champs);

  Future<void> supprimerSalle(int id) =>
      _apiClient.delete('${AppConstants.sallesEndpoint}/$id');

  Future<void> _enregistrer(
    String route,
    int? id,
    Map<String, dynamic> champs,
  ) =>
      id == null
          ? _apiClient.post(route, body: champs)
          : _apiClient.put('$route/$id', body: champs);
}
