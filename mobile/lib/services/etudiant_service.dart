import '../core/api_client.dart';
import '../core/constants.dart';

class EtudiantService {
  final ApiClient _apiClient;

  EtudiantService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<Map<String, dynamic>> getProfile() async {
    return _apiClient.get(AppConstants.meEndpoint);
  }

  Future<Map<String, dynamic>> getDashboard() async {
    return _apiClient.get(AppConstants.dashboardEtudiantEndpoint);
  }

  Future<List<dynamic>> getSeances() async {
    final response = await _apiClient.get(AppConstants.seancesEndpoint);
    final data = response['data'] ?? response['seances'] ?? [];
    if (data is List) return data;
    return [];
  }

  Future<List<dynamic>> getPresences() async {
    final response = await _apiClient.get(AppConstants.mesPresencesEndpoint);
    final data = response['data'] ?? response['presences'] ?? [];
    if (data is List) return data;
    return [];
  }
}